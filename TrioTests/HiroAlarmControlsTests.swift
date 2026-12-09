import Foundation
import LoopKit
import PrivacyKit
import Testing
import UserNotifications
@testable import Trio

@Suite("Hiro unified alarm controls", .serialized) struct HiroAlarmControlsTests {
    @Test("configured Stop preserves occurrence and uses the chosen pause") func stopPayload() throws {
        let key = HiroAlarmControls.key(.high, "repeatMinutes")
        let defaults = UserDefaults.standard
        let old = defaults.object(forKey: key)
        defer { if let old { defaults.set(old, forKey: key) } else { defaults.removeObject(forKey: key) } }
        defaults.set(45.0, forKey: key)
        let now = Date(), id = UUID()
        let content = UNMutableNotificationContent()
        content.interruptionLevel = .critical
        content.userInfo = [AlertUserInfoKey.managerIdentifier.rawValue: "Trio",
            AlertUserInfoKey.alertIdentifier.rawValue: "glucose.high.fixture",
            AlertUserInfoKey.occurrence.rawValue: id.uuidString]
        let stop = try #require(AlertNotificationSnooze(content: content, action: .configuredStop, at: now))
        #expect(stop.until(currentOccurrence: id, isCritical: true, now: now) == now.addingTimeInterval(2700))
        #expect(stop.until(currentOccurrence: UUID(), isCritical: true, now: now) == nil)
        #expect(stop.until(currentOccurrence: id, isCritical: true, now: now.addingTimeInterval(2701)) == nil)
        #expect(NotificationCategoryFactory.makeCategory(.currentLow).actions.map(\.identifier) == [NotificationResponseAction.configuredStop.rawValue])
    }
    @MainActor @Test("view routes to the same history without acting as Stop") func historyRoute() async {
        let id = UUID(), owner = UUID()
        let navigation = HiroAlertHistoryNavigation()
        var opens = 0
        navigation.request(occurrence: id)
        navigation.attach(owner: owner) { opens += 1 }
        try? await Task.sleep(for: .milliseconds(25))
        #expect(opens == 1 && navigation.focusedOccurrence == id)
        let info: [AnyHashable: Any] = [AlertUserInfoKey.occurrence.rawValue: id.uuidString]
        #expect(HiroAlertHistoryNavigation.shouldOpenHistory(actionIdentifier: UNNotificationDefaultActionIdentifier,
            requestIdentifier: "fixture", userInfo: info))
        #expect(!HiroAlertHistoryNavigation.shouldOpenHistory(actionIdentifier: NotificationResponseAction.configuredStop.rawValue,
            requestIdentifier: "fixture", userInfo: info))
        navigation.detach(owner: owner)
    }
    @Test("closing an old direct alarm occurrence leaves the replacement open") func exactJournal() {
        let now = Date()
        let old = JournalAlert(source: "Trio.mealTimeReminder", kind: "eatReminder", title: "Eat", body: "", issuedAt: now)
        let new = JournalAlert(source: old.source, kind: old.kind, title: "Eat later", body: "", issuedAt: now)
        var journal = AlertJournal()
        journal.issue(old, now: now); journal.issue(new, now: now)
        journal.acknowledge(id: old.id, at: now)
        journal.resolve(id: old.id, at: now)
        #expect(journal.entries[0].acknowledgedAt == now)
        #expect(journal.entries[1].resolvedAt == nil && journal.entries[1].acknowledgedAt == nil)
    }
    @Test("meal Stop handoff cannot consume a replacement alarm or replay an expired tap") func mealHandoff() {
        let now = Date(), id = UUID()
        defer { UserDefaults.standard.removeObject(forKey: HiroMealAlarmActions.key) }
        HiroMealAlarmActions.stopped(id: id, at: now)
        #expect(HiroMealAlarmActions.take(for: UUID(), now: now) == nil)
        #expect(HiroMealAlarmActions.take(for: id, now: now) == now)
        #expect(HiroMealAlarmActions.take(for: id, now: now) == nil)
        HiroMealAlarmActions.stopped(id: id, at: now.addingTimeInterval(-22000))
        #expect(HiroMealAlarmActions.take(for: id, now: now) == nil)
    }
}
