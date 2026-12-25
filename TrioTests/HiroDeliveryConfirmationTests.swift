import Combine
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

    @Test("PluginFetchPublisher completes safely under concurrent queues without Combine Future race")
    func pluginFetchPublisherConcurrency() async {
        let queue = DispatchQueue(label: "test.pluginFetch.worker")
        let caller = DispatchQueue(label: "test.pluginFetch.caller", attributes: .concurrent)

        await withCheckedContinuation { (outer: CheckedContinuation<Void, Never>) in
            let group = DispatchGroup()
            let lock = NSLock()
            var finishedCount = 0
            var cancellables = Set<AnyCancellable>()
            let iterations = 200

            for idx in 0 ..< iterations {
                group.enter()
                caller.async {
                    var completed = false
                    let pub = PluginFetchPublisher(queue: queue) { done in
                        if idx % 3 == 0 {
                            done()
                        } else {
                            DispatchQueue.global(qos: .userInitiated).async {
                                done()
                            }
                        }
                    }
                    let token = pub
                        .timeout(5, scheduler: queue, options: nil, customError: nil)
                        .replaceError(with: [])
                        .sink(
                            receiveCompletion: { _ in
                                lock.lock()
                                if !completed {
                                    completed = true
                                    finishedCount += 1
                                    lock.unlock()
                                    group.leave()
                                } else {
                                    lock.unlock()
                                }
                            },
                            receiveValue: { values in
                                #expect(values.isEmpty)
                            }
                        )
                    lock.lock()
                    cancellables.insert(token)
                    lock.unlock()
                    if idx % 7 == 0 {
                        token.cancel()
                        lock.lock()
                        if !completed {
                            completed = true
                            finishedCount += 1
                            lock.unlock()
                            group.leave()
                        } else {
                            lock.unlock()
                        }
                    }
                }
            }

            group.notify(queue: .global()) {
                lock.lock()
                let total = finishedCount
                cancellables.removeAll()
                lock.unlock()
                #expect(total == iterations)
                outer.resume()
            }
        }
    }

    @Test("Live Activity proactive recreation avoids 6h shortcuts at 6.5 hours and completes in-flight rebuilds")
    @MainActor func liveActivityProactiveWindow() {
        let now = Date()
        #expect(LiveActivityLifecycle.proactiveRecreationAge == 6.5 * 3600)
        #expect(!LiveActivityLifecycle.needsProactiveRecreation(startedAt: now.addingTimeInterval(-6.0 * 3600), now: now))
        #expect(!LiveActivityLifecycle.needsProactiveRecreation(startedAt: now.addingTimeInterval(-6.5 * 3600), now: now))
        #expect(LiveActivityLifecycle.needsProactiveRecreation(startedAt: now.addingTimeInterval(-(6.5 * 3600 + 1)), now: now))
        #expect(LiveActivityLifecycle.shouldAttemptCreationAfterCooldown(
            allowBackgroundRequest: false,
            startedRecreationInForeground: true,
            isAppActive: false
        ))
        #expect(!LiveActivityLifecycle.shouldAttemptCreationAfterCooldown(
            allowBackgroundRequest: false,
            startedRecreationInForeground: false,
            isAppActive: false
        ))
    }

    @Test("Live Activity reattaches with a fresh ID after AlarmKit dismissal or rapid foreground revisit")
    @MainActor func liveActivityAlarmKitAndRapidRevisitRecovery() {
        let now = Date()
        let oldStart = now.addingTimeInterval(-2 * 3600)
        let recentAlarmEnd = now.addingTimeInterval(-60)
        #expect(LiveActivityLifecycle.needsReattachAfterAlarmKit(
            alarmEndedAt: recentAlarmEnd,
            activityStartedAt: oldStart,
            now: now
        ))
        // A fresh activity started after AlarmKit ended must not be recreated again.
        #expect(!LiveActivityLifecycle.needsReattachAfterAlarmKit(
            alarmEndedAt: recentAlarmEnd,
            activityStartedAt: recentAlarmEnd.addingTimeInterval(3),
            now: now
        ))
        // An expired AlarmKit window (>30m ago) does not trigger recreation.
        #expect(!LiveActivityLifecycle.needsReattachAfterAlarmKit(
            alarmEndedAt: now.addingTimeInterval(-35 * 60),
            activityStartedAt: oldStart,
            now: now
        ))

        // Rapid revisit (e.g. 5s between two foreground entries) forces recreation for an older activity.
        #expect(LiveActivityLifecycle.shouldForceRecreateOnRapidForegroundRevisit(
            previousActivationAt: now.addingTimeInterval(-5),
            currentActivationAt: now,
            activityStartedAt: oldStart,
            lastForcedRecreationAt: nil
        ))
        // Normal single visit (>20s apart) or sub-2.5s system flicker does not trigger forced recreation.
        #expect(!LiveActivityLifecycle.shouldForceRecreateOnRapidForegroundRevisit(
            previousActivationAt: now.addingTimeInterval(-45),
            currentActivationAt: now,
            activityStartedAt: oldStart,
            lastForcedRecreationAt: nil
        ))
        #expect(!LiveActivityLifecycle.shouldForceRecreateOnRapidForegroundRevisit(
            previousActivationAt: now.addingTimeInterval(-1.0),
            currentActivationAt: now,
            activityStartedAt: oldStart,
            lastForcedRecreationAt: nil
        ))
        // Cooldown prevents repeated forced recreations within 20s or on a freshly started activity.
        #expect(!LiveActivityLifecycle.shouldForceRecreateOnRapidForegroundRevisit(
            previousActivationAt: now.addingTimeInterval(-5),
            currentActivationAt: now,
            activityStartedAt: now.addingTimeInterval(-8),
            lastForcedRecreationAt: nil
        ))
        #expect(!LiveActivityLifecycle.shouldForceRecreateOnRapidForegroundRevisit(
            previousActivationAt: now.addingTimeInterval(-5),
            currentActivationAt: now,
            activityStartedAt: oldStart,
            lastForcedRecreationAt: now.addingTimeInterval(-10)
        ))
    }
}
