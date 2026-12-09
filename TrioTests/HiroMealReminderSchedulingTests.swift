import Foundation
import Combine
import LoopKit
import UserNotifications
import PrivacyKit
import Swinject
import Testing
@testable import Trio

@Suite("Hiro meal reminder scheduling", .serialized) struct HiroMealReminderSchedulingTests {
    @MainActor private final class Gate {
        var continuation: CheckedContinuation<Void, Never>?
        var created: [UUID] = []
        var cancelled: [UUID] = []
        var durations: [TimeInterval] = []

        func schedule(_ duration: TimeInterval) async -> UUID {
            let id = UUID()
            created.append(id)
            durations.append(duration)
            if created.count == 1 { await withCheckedContinuation { continuation = $0 } }
            return id
        }
    }

    @MainActor private func fixture(_ gate: Gate) -> BaseMealTimeReminderService {
        let container = Container()
        let spy = SpyAlertManager()
        container.register(TrioAlertManager.self) { _ in spy }
        return BaseMealTimeReminderService(resolver: container,
            alarmScheduler: { duration, _, _ in await gate.schedule(duration) },
            alarmCanceller: { gate.cancelled.append($0) }, restoreOnInit: false)
    }

    @MainActor private func waitForStart(_ gate: Gate) async throws {
        for _ in 0 ..< 200 {
            if gate.continuation != nil { return }
            try await Task.sleep(for: .milliseconds(5))
        }
        Issue.record("Fake system scheduler did not start")
        throw CancellationError()
    }

    @available(iOS 26.0, *) @Test("Cancel invalidates an in-flight system schedule")
    @MainActor func cancelDuringSchedule() async throws {
        let gate = Gate()
        let service = fixture(gate)
        let task = Task { await service.scheduleEatReminder(after: 120, carbs: 45, bolusAmount: 2) }
        try await waitForStart(gate)
        service.cancelPendingReminders()
        gate.continuation?.resume()
        #expect(await task.value == false)
        #expect(service.pendingReminder == nil)
        #expect(gate.cancelled == gate.created)
    }

    @available(iOS 26.0, *) @Test("Privacy change while no pending ID exists discards the old projection")
    @MainActor func privacyDuringSchedule() async throws {
        let gate = Gate()
        let service = fixture(gate)
        let task = Task { await service.scheduleEatReminder(after: 120, carbs: 45, bolusAmount: 2) }
        try await waitForStart(gate)
        #expect(service.pendingReminder == nil)
        PrivacyPreference.notifyChanged()
        // Let the observer run while the fake system call remains suspended.
        try await Task.sleep(for: .milliseconds(30))
        gate.continuation?.resume()
        #expect(await task.value)
        #expect(gate.created.count == 2)
        #expect(gate.cancelled == [gate.created[0]])
        #expect(service.pendingReminder?.alarmID == gate.created.last)
        #expect(gate.durations[1] <= gate.durations[0])
        service.cancelPendingReminders()
    }
    private final class MemoryHistory: AlertHistoryStorage {
        let unacknowledgedAlertsPublisher = PassthroughSubject<Bool, Never>()
        var acknowledgements = 0
        func addAlert(_ alert: AlertEntry) {}
        func acknowledgeAlert(_ issuedAt: Date, _ error: String?) {}
        func acknowledgeAllEntries(managerIdentifier: String, alertIdentifier: String) { acknowledgements += 1 }
        func removeAlert(identifier: String) {}
        func removeAlert(managerIdentifier: String, identifier: String) {}
        func unacknowledgedAlertsWithinLast24Hours() -> [AlertEntry] { [] }
        func broadcastAlertUpdates() {}
        func syncDate() -> Date { Date() }
    }

    @MainActor private func repeatFixture(native: Bool) async throws {
        let key = HiroAlarmControls.key(.meal, "repeatMinutes")
        let old = UserDefaults.standard.object(forKey: key)
        UserDefaults.standard.set(1.0, forKey: key)
        defer {
            if let old { UserDefaults.standard.set(old, forKey: key) } else { UserDefaults.standard.removeObject(forKey: key) }
            UserDefaults.standard.removeObject(forKey: HiroMealAlarmActions.key)
        }
        let container = Container(), spy = SpyAlertManager()
        container.register(TrioAlertManager.self) { _ in spy }
        var live = Set<UUID>(), schedules = 0, cancelled: [UUID] = []
        let service = BaseMealTimeReminderService(resolver: container,
            alarmScheduler: { _, _, _ in
                guard native else { return nil }
                let id = UUID(); live.insert(id); schedules += 1; return id
            }, alarmCanceller: { cancelled.append($0); live.remove($0) }, alarmExists: { live.contains($0) }, restoreOnInit: false)
        #expect(await service.scheduleEatReminder(after: 0.02, carbs: 45, bolusAmount: 2))
        let oldPlan = try #require(service.pendingReminder)
        let id = try #require(oldPlan.alarmID ?? oldPlan.fallbackPlanID)
        try await Task.sleep(for: .milliseconds(40))
        if native { live.remove(id) } // Real AlarmKit Stop deletes an alert-only one-shot.
        if native { HiroMealAlarmActions.stopped(id: id) }
        else {
            let occurrence = UUID(), history = MemoryHistory(), cold = Container()
            cold.register(AlertHistoryStorage.self) { _ in history }
            cold.register(Broadcaster.self) { _ in BaseBroadcaster() }
            let coldManager = BaseTrioAlertManager(resolver: cold) // Empty liveAlerts, as after process death.
            let original = try #require(spy.issuedAlerts.last)
            let alert = Alert(identifier: original.identifier, foregroundContent: original.foregroundContent,
                backgroundContent: original.backgroundContent, trigger: original.trigger,
                metadata: [HiroAlertJournal.occurrenceKey: .init(occurrence.uuidString), "hiroMealPlan": .init(id.uuidString)])
            let request = TrioUserNotificationAlertScheduler(notificationCenter: .current()).makeRequest(alert: alert, soundURL: nil, silenced: false)
            let action = try #require(AlertNotificationSnooze(content: request.content, action: .configuredStop, at: Date()))
            let decoded = try JSONDecoder().decode(AlertNotificationSnooze.self, from: JSONEncoder().encode(action))
            #expect(decoded.mealPlanID == id)
            HiroAlertJournal.shared.issue(JournalAlert(id: occurrence, source: original.identifier.managerIdentifier,
                kind: original.identifier.alertIdentifier, title: "Eat", body: "", issuedAt: Date()))
            coldManager.handleWatchSnooze(decoded) // Phone/watch both enter the real validated response handler.
            #expect(history.acknowledgements == 1)
        }
        for _ in 0 ..< 100 {
            if service.pendingReminder?.fireDate ?? .distantPast > oldPlan.fireDate { break }
            try await Task.sleep(for: .milliseconds(5))
        }
        let next = try #require(service.pendingReminder)
        #expect(next.fireDate > oldPlan.fireDate.addingTimeInterval(50))
        #expect(next.carbs == 45 && next.bolusAmount == 2)
        if native { #expect(schedules == 2 && !cancelled.contains(id)) }
        else {
            #expect(spy.issuedAlerts.count == 2)
            #expect(next.fallbackPlanID != oldPlan.fallbackPlanID)
        }
        let newest = next.alarmID ?? next.fallbackPlanID
        HiroMealAlarmActions.stopped(id: id)
        try await Task.sleep(for: .milliseconds(20))
        #expect((service.pendingReminder?.alarmID ?? service.pendingReminder?.fallbackPlanID) == newest)
        service.cancelPendingReminders()
        #expect(service.pendingReminder == nil)
    }
    @available(iOS 26.0, *) @MainActor @Test("deleted one-shot meal alarm can repeat after system Stop without cancelling a missing ID")
    func nativeRepeatAfterStop() async throws { try await repeatFixture(native: true) }

    @available(iOS 26.0, *) @MainActor @Test("notification fallback meal Stop repeats only the exact pending plan")
    func fallbackRepeatAfterStop() async throws { try await repeatFixture(native: false) }

    @available(iOS 26.0, *) @MainActor @Test("one-shot meal retains cancellation ownership after firing and Stop does not repeat by default") func defaultOneShotOwnership() async throws {
        let key = HiroAlarmControls.key(.meal, "repeatMinutes"), defaults = UserDefaults.standard
        let old = defaults.object(forKey: key)
        defaults.removeObject(forKey: key)
        defer {
            if let old { defaults.set(old, forKey: key) } else { defaults.removeObject(forKey: key) }
            defaults.removeObject(forKey: HiroMealAlarmActions.key)
        }
        let container = Container(), spy = SpyAlertManager(), id = UUID()
        var schedules = 0
        container.register(TrioAlertManager.self) { _ in spy }
        let service = BaseMealTimeReminderService(resolver: container,
            alarmScheduler: { _, _, _ in schedules += 1; return id }, alarmCanceller: { _ in }, restoreOnInit: false)
        #expect(await service.scheduleEatReminder(after: 0.02, carbs: 30, bolusAmount: 1))
        try await Task.sleep(for: .milliseconds(40))
        #expect(service.pendingReminder?.alarmID == id)
        HiroMealAlarmActions.stopped(id: id)
        for _ in 0 ..< 100 {
            if service.pendingReminder == nil { break }
            try await Task.sleep(for: .milliseconds(5))
        }
        #expect(service.pendingReminder == nil && schedules == 1)
    }

}
