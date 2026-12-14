import Foundation
import Combine
import LoopKit
import UserNotifications
import PrivacyKit
import Swinject
import Testing
@testable import Trio

@Suite("Hiro meal reminder scheduling", .serialized) struct HiroMealReminderSchedulingTests {
    @Test("Only a confirmed cancellation can retire the matching bolus reminder")
    func cancellationOwnership() {
        let original = PendingMealTimeReminder(fireDate: Date(), carbs: 30, bolusAmount: 1, alarmID: UUID())
        var replacement = original
        replacement.alarmID = UUID()
        #expect(!original.canRetire(afterConfirmedCancellation: false, current: original))
        #expect(!original.canRetire(afterConfirmedCancellation: true, current: replacement))
        #expect(!original.canRetire(afterConfirmedCancellation: true, current: nil))
        #expect(original.canRetire(afterConfirmedCancellation: true, current: original))
        replacement.bolusAmount = 0
        #expect(!replacement.canRetire(afterConfirmedCancellation: true, current: replacement))
    }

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
    @available(iOS 26.0, *) @MainActor @Test("Off sends the meal reminder through the notification path without an AlarmKit alarm")
    func silentMeal() async throws {
        let defaults = UserDefaults.standard, key = HiroAlarmControls.key(.meal, "ringMode")
        let previous = defaults.object(forKey: key)
        defaults.set(HiroAlarmControls.RingMode.off.rawValue, forKey: key)
        defer { defaults.set(previous, forKey: key) }
        let container = Container(), spy = SpyAlertManager()
        container.register(TrioAlertManager.self) { _ in spy }
        let service = BaseMealTimeReminderService(resolver: container, alarmScheduler: { _, _, _ in
            Issue.record("Silent meal scheduled an audible alarm")
            return nil
        }, restoreOnInit: false)
        defer { service.cancelPendingReminders() }
        #expect(await service.scheduleEatReminder(after: 120, carbs: 30, bolusAmount: 1))
        #expect(service.pendingReminder?.alarmID == nil)
        let alert = try #require(spy.issuedAlerts.first)
        #expect(alert.identifier == .mealTimeReminderEat)
        let request = TrioUserNotificationAlertScheduler(notificationCenter: .current()).makeRequest(alert: alert, soundURL: nil)
        #expect(request.content.sound == nil)
        #expect(request.trigger != nil)
    }

    @MainActor @Test("a fallback meal alert expires once and has no repeat payload")
    func fallbackIsOneShot() async throws {
        let container = Container(), spy = SpyAlertManager()
        container.register(TrioAlertManager.self) { _ in spy }
        let service = BaseMealTimeReminderService(resolver: container, alarmScheduler: { _, _, _ in nil },
                                                  restoreOnInit: false)
        defer { service.cancelPendingReminders() }
        #expect(await service.scheduleEatReminder(after: 0.02, carbs: 30, bolusAmount: 1))
        for _ in 0 ..< 100 {
            if service.pendingReminder == nil { break }
            try await Task.sleep(for: .milliseconds(5))
        }
        #expect(service.pendingReminder == nil)
        #expect(spy.issuedAlerts.count == 1)
        #expect(spy.issuedAlerts.first?.identifier == .mealTimeReminderEat)
        #expect(spy.issuedAlerts.first?.metadata?["hiroMealPlan"] == nil)
    }

    @available(iOS 26.0, *) @MainActor @Test("a meal alarm retains its ID until stopped and ignores the legacy repeat setting") func defaultOneShotOwnership() async throws {
        let key = HiroAlarmControls.key(.meal, "repeatMinutes"), defaults = UserDefaults.standard
        let old = defaults.object(forKey: key)
        defaults.set(15.0, forKey: key)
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
        HiroMealAlarmActions.stopped(id: UUID())
        await Task.yield()
        #expect(service.pendingReminder?.alarmID == id)
        HiroMealAlarmActions.stopped(id: id)
        for _ in 0 ..< 100 {
            if service.pendingReminder == nil { break }
            try await Task.sleep(for: .milliseconds(5))
        }
        #expect(service.pendingReminder == nil && schedules == 1)
    }

}
