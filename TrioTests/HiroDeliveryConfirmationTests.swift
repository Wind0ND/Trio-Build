import Foundation
import LoopKit
import Testing
import UserNotifications
@testable import Trio

@Suite("delivery confirmation integration") struct HiroDeliveryConfirmationTests {
    @Test("Cancellation remains active without showing the preceding pump progress")
    func cancellationWaitsForPump() {
        let status = BolusStatus(.canceling)
        #expect(status.isActive)
        #expect(status.fraction(0.6) == nil)
        #expect(!BolusStatus(.noBolus).isActive)
    }

    private func alert() -> Alert {
        let content = Alert.Content(title: "Unconfirmed", body: "Fixture", acknowledgeActionButtonLabel: "OK")
        return Alert(identifier: HiroPumpDeliveryConfirmation.identifier, foregroundContent: content,
            backgroundContent: content, trigger: .immediate, interruptionLevel: .critical,
            sound: .sound(name: "critical.caf"),
            metadata: [HiroDeliveryConfirmationWindow.markerKey: .init("fixture")])
    }

    @Test("confirmation routing retains its fixed deadline and alarm content") func trigger() {
        let now = Date(timeIntervalSince1970: 100_000)
        let original = alert()
        let deferred = HiroPumpDeliveryConfirmation.replacingTrigger(original, deadline: now.addingTimeInterval(10), now: now)
        if case let .delayed(interval) = deferred.trigger { #expect(interval == 10) } else { Issue.record("Expected delayed alarm") }
        #expect(deferred.identifier == original.identifier && deferred.backgroundContent == original.backgroundContent)
        #expect(deferred.interruptionLevel == .critical && deferred.metadata == original.metadata)
        let expired = HiroPumpDeliveryConfirmation.replacingTrigger(original, deadline: now, now: now.addingTimeInterval(11))
        if case .immediate = expired.trigger {} else { Issue.record("Expired confirmation must alert immediately") }
    }

    @Test("confirmation preceding queued error processing still resolves its original window") func earlyConfirmation() throws {
        let suite = "delivery-order.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let policy = HiroDeliveryConfirmationWindow(defaults: defaults)
        let observed = Date(timeIntervalSince1970: 100_000)
        let confirmed = observed.addingTimeInterval(4)
        // The first status callback runs before the queued error creates its episode.
        #expect(try !policy.resolve(pump: "fixture", confirmedAt: confirmed, deliveryIsUncertain: false))
        let episode = try policy.begin(pump: "fixture", now: observed)
        let delayed = HiroPumpDeliveryConfirmation.replacingTrigger(alert(), deadline: episode.deadline,
            now: observed.addingTimeInterval(6))
        if case let .delayed(interval) = delayed.trigger { #expect(interval == 4) }
        else { Issue.record("Queue delay must count against the original deadline") }
        #expect(try !policy.resolve(pump: "other", confirmedAt: confirmed, deliveryIsUncertain: false))
        #expect(try !policy.resolve(pump: "fixture", confirmedAt: observed.addingTimeInterval(-1), deliveryIsUncertain: false))
        #expect(try policy.resolve(pump: "fixture", confirmedAt: confirmed, deliveryIsUncertain: false))
        #expect(try policy.current() == nil)
    }

    @Test("confirmation notifications use an absolute OS deadline") func absoluteNotification() throws {
        let suite = "delivery-notification.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let policy = HiroDeliveryConfirmationWindow(defaults: defaults)
        let now = Date()
        let episode = try policy.begin(pump: "fixture", now: now)
        let scheduler = TrioUserNotificationAlertScheduler(notificationCenter: .current(), confirmationWindow: policy)
        let deferred = HiroPumpDeliveryConfirmation.replacingTrigger(alert(), deadline: episode.deadline, now: now)
        let request = scheduler.makeRequest(alert: deferred, soundURL: nil)
        let trigger = try #require(request.trigger as? UNCalendarNotificationTrigger)
        let date = try #require(trigger.nextTriggerDate())
        #expect(abs(date.timeIntervalSince(episode.deadline)) < 1)
        try policy.endWaiting(pump: "fixture", now: now)
        #expect(scheduler.makeRequest(alert: deferred, soundURL: nil).trigger == nil)
    }
}
