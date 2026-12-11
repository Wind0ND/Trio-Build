import Foundation
import Combine
import LoopKit
import PrivacyKit
import Testing
import UserNotifications
@testable import Trio

@Suite("Hiro unified alarm controls", .serialized) struct HiroAlarmControlsTests {
    @Test("configured Stop preserves occurrence and uses the glucose pause") func stopPayload() throws {
        let now = Date(), id = UUID()
        let content = UNMutableNotificationContent()
        content.interruptionLevel = .critical
        content.userInfo = [AlertUserInfoKey.managerIdentifier.rawValue: "Trio",
            AlertUserInfoKey.alertIdentifier.rawValue: "glucose.high.fixture",
            AlertUserInfoKey.occurrence.rawValue: id.uuidString]
        let stop = try #require(AlertNotificationSnooze(content: content, action: .configuredStop, at: now))
        #expect(stop.until(currentOccurrence: id, isCritical: true, now: now) == now.addingTimeInterval(900))
        #expect(stop.until(currentOccurrence: UUID(), isCritical: true, now: now) == nil)
        #expect(stop.until(currentOccurrence: id, isCritical: true, now: now.addingTimeInterval(901)) == nil)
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
    @MainActor @Test("opening a banner stops only its matching occurrence before routing")
    func stopAndOpenHistory() async {
        let occurrence = UUID(), navigation = HiroAlertHistoryNavigation()
        var stopped: [UUID] = []
        await HiroAlertBannerAction.open(occurrence: occurrence, navigation: navigation, stop: {
            stopped.append($0)
            #expect(navigation.focusedOccurrence == nil)
        })
        #expect(stopped == [occurrence])
        #expect(navigation.focusedOccurrence == occurrence)
    }

    @MainActor @Test("an obsolete banner cannot stop a replacement alert")
    func activeBannerOccurrence() {
        let now = Date()
        let old = JournalAlert(source: "Trio", kind: "glucose.high.a", title: "Old", body: "", issuedAt: now)
        let current = JournalAlert(source: old.source, kind: old.kind, title: "New", body: "", issuedAt: now.addingTimeInterval(1))
        #expect(HiroAlertBannerAction.activeRecord(old.id, in: [old, current]) == nil)
        #expect(HiroAlertBannerAction.activeRecord(current.id, in: [old, current])?.id == current.id)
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
    @Test("custom loop repeat survives foreground reconciliation and is cancelled after restart recovery") func loopRepeatOwner() throws {
        let suite = "loop-repeat." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let anchor = Date(), deadline = anchor.addingTimeInterval(80 * 60)
        let window = HiroLoopReminderWindow(defaults: defaults)
        window.beginRecovery(at: anchor)
        let spy = SpyAlertManager()
        let monitor = NotLoopingMonitor(loopDates: Empty().eraseToAnyPublisher(), trioAlertManager: spy,
            window: window, now: { anchor.addingTimeInterval(25 * 60) }, initialLoopDate: anchor.addingTimeInterval(-3600))
        monitor.alarmPaused(identifier: .init(managerIdentifier: "trio.aps", alertIdentifier: "loop.notActive.w1"), until: deadline)
        let repeatID = Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: "loop.notActive.repeat")
        let count = spy.issuedAlerts.count
        monitor.reconcileReminders(pending: [repeatID.value: deadline,
            Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: "loop.notActive").value: anchor.addingTimeInterval(120 * 60)],
            journal: [], expectedAnchor: anchor)
        #expect(spy.issuedAlerts.count == count)
        let restored = HiroLoopReminderWindow(defaults: defaults)
        #expect(restored.repeatPlan(lastSuccess: anchor.addingTimeInterval(-3600))?.deadline == deadline)
        let dates = PassthroughSubject<Date, Never>(), nextSpy = SpyAlertManager()
        let next = NotLoopingMonitor(loopDates: dates.eraseToAnyPublisher(), trioAlertManager: nextSpy,
            window: restored, now: { anchor.addingTimeInterval(25 * 60) }, initialLoopDate: anchor.addingTimeInterval(-3600))
        dates.send(anchor.addingTimeInterval(25 * 60))
        #expect(nextSpy.retractedIdentifiers.contains(repeatID))
        #expect(restored.repeatPlan(lastSuccess: anchor.addingTimeInterval(25 * 60)) == nil)
        #expect(nextSpy.issuedAlerts.count == 6)
        _ = next
    }

    @MainActor @Test("global snooze restores the owned loop repeat and shifts a deadline inside the mute window") func loopRepeatGlobalSnooze() {
        let anchor = Date(), window = HiroLoopReminderWindow(), spy = SpyAlertManager()
        window.beginRecovery(at: anchor)
        let monitor = NotLoopingMonitor(loopDates: Empty().eraseToAnyPublisher(), trioAlertManager: spy,
            window: window, now: { anchor.addingTimeInterval(25 * 60) }, initialLoopDate: anchor.addingTimeInterval(-3600))
        monitor.alarmPaused(identifier: .init(managerIdentifier: "trio.aps", alertIdentifier: "loop.notActive.w1"), until: anchor.addingTimeInterval(80 * 60))
        let count = spy.issuedAlerts.count
        monitor.snoozeDidChange(anchor.addingTimeInterval(30 * 60))
        #expect(spy.issuedAlerts.count == count + 1)
        #expect(spy.issuedAlerts.last?.identifier.alertIdentifier == "loop.notActive.repeat")
        monitor.snoozeDidChange(anchor.addingTimeInterval(90 * 60))
        #expect(window.repeatPlan(lastSuccess: anchor.addingTimeInterval(-3600))?.deadline == anchor.addingTimeInterval(90 * 60))
    }

}
