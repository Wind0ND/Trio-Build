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

    @Test("Live Activity proactive recreation acts as a 7-hour safety net and never requests in background after cooldown")
    @MainActor func liveActivityProactiveWindow() {
        let now = Date()
        #expect(LiveActivityLifecycle.proactiveRecreationAge == 7.0 * 3600)
        #expect(!LiveActivityLifecycle.needsProactiveRecreation(startedAt: now.addingTimeInterval(-6.0 * 3600), now: now))
        #expect(!LiveActivityLifecycle.needsProactiveRecreation(startedAt: now.addingTimeInterval(-7.0 * 3600), now: now))
        #expect(LiveActivityLifecycle.needsProactiveRecreation(startedAt: now.addingTimeInterval(-(7.0 * 3600 + 1)), now: now))
        #expect(LiveActivityLifecycle.shouldAttemptCreationAfterCooldown(
            allowBackgroundRequest: false,
            isAppActive: true
        ))
        #expect(LiveActivityLifecycle.shouldAttemptCreationAfterCooldown(
            allowBackgroundRequest: true,
            isAppActive: false
        ))
        #expect(!LiveActivityLifecycle.shouldAttemptCreationAfterCooldown(
            allowBackgroundRequest: false,
            isAppActive: false
        ))
    }

    @Test("AlarmKit routing isolates loop watchdogs and routine alerts while preserving protected short-temp and meal alarms")
    func alarmKitRoutingPolicy() {
        let suite = "alarmkit-routing.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let controls = HiroAlarmControls(defaults: defaults)

        // Default: AlarmKit off for routine alerts, always off for loop watchdog, always on for protected short-temp & meal.
        #expect(!controls.alarmKitEnabledForAlerts)
        #expect(controls.allowsAlarmKit(manager: "Medtrum", identifier: "com.nightscout.medtrumkit.short-temp-cancel.1"))
        #expect(controls.allowsAlarmKit(manager: "Trio.mealTimeReminder", identifier: "eatReminder"))
        #expect(!controls.allowsAlarmKit(manager: "trio.aps", identifier: "loop.notActive"))
        #expect(!controls.allowsAlarmKit(manager: "trio.aps", identifier: "loop.notActive.w1"))
        #expect(!controls.allowsAlarmKit(manager: "Trio", identifier: "glucose.high.1"))
        #expect(!controls.allowsAlarmKit(manager: "Trio", identifier: "glucose.low.1"))
        #expect(!controls.allowsAlarmKit(manager: "Trio", identifier: "glucose.urgentLow.1"))
        #expect(!controls.allowsAlarmKit(manager: "hiro", identifier: "background-keep-alive-stall"))

        // Opting in re-enables AlarmKit for glucose/device/data alerts while still keeping loop watchdogs out of AlarmKit.
        defaults.set(true, forKey: HiroAlarmControls.alarmKitEnabledKey)
        #expect(controls.alarmKitEnabledForAlerts)
        #expect(controls.allowsAlarmKit(manager: "Trio", identifier: "glucose.high.1"))
        #expect(controls.allowsAlarmKit(manager: "Trio", identifier: "glucose.urgentLow.1"))
        #expect(controls.allowsAlarmKit(manager: "hiro", identifier: "background-keep-alive-stall"))
        #expect(!controls.allowsAlarmKit(manager: "trio.aps", identifier: "loop.notActive"))
        #expect(!controls.allowsAlarmKit(manager: "trio.aps", identifier: "loop.notActive.w3"))
    }

    @Test("Emergency Quiet Mode bounds duration, silences routine and critical alerts, auto-expires, and preserves short-temp protection")
    func emergencyQuietModePolicy() {
        let suite = "quiet-mode.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let quiet = HiroQuietMode(defaults: defaults)
        let now = Date(timeIntervalSince1970: 1_800_000_000)

        #expect(!quiet.isActive(at: now))
        #expect(!quiet.silences(manager: "Trio", identifier: "glucose.urgentLow.1", at: now))

        // Clamp excessively long request to hard 6-hour safety cap.
        let capped = quiet.activate(for: 24 * 3600, now: now)
        #expect(capped == now.addingTimeInterval(HiroQuietMode.maxDuration))
        #expect(quiet.isActive(at: now.addingTimeInterval(60)))

        // Silences urgent low, high, rapid rate, loop watchdog, hardware fault, data stall, and meal reminders.
        #expect(quiet.silences(manager: "Trio", identifier: "glucose.urgentLow.1", at: now.addingTimeInterval(60)))
        #expect(quiet.silences(manager: "Trio", identifier: "glucose.low.1", at: now.addingTimeInterval(60)))
        #expect(quiet.silences(manager: "Trio", identifier: "glucose.high.1", at: now.addingTimeInterval(60)))
        #expect(quiet.silences(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", at: now.addingTimeInterval(60)))
        #expect(quiet.silences(manager: "trio.aps", identifier: "loop.notActive", at: now.addingTimeInterval(60)))
        #expect(quiet.silences(manager: "trio.aps", identifier: "hardwareFault", at: now.addingTimeInterval(60)))
        #expect(quiet.silences(manager: "hiro", identifier: "background-keep-alive-stall", at: now.addingTimeInterval(60)))
        #expect(quiet.silences(manager: "Trio.mealTimeReminder", identifier: "eatReminder", at: now.addingTimeInterval(60)))

        // Medtrum protected short-temp cancellation hardware alarm remains exempt.
        #expect(!quiet.silences(manager: "Medtrum", identifier: "com.nightscout.medtrumkit.short-temp-cancel.1", at: now.addingTimeInterval(60)))

        // Auto-expires cleanly at deadline.
        #expect(!quiet.isActive(at: capped))
        #expect(!quiet.silences(manager: "Trio", identifier: "glucose.urgentLow.1", at: capped))

        // Deactivate ends immediately.
        _ = quiet.activate(for: 3600, now: now)
        #expect(quiet.isActive(at: now.addingTimeInterval(10)))
        quiet.deactivate()
        #expect(!quiet.isActive(at: now.addingTimeInterval(10)))
    }

    @Test("Foreground audio silence clears interrupted low-glucose replay state cleanly")
    func foregroundSilenceClearsAudioRecovery() {
        var recovery = HiroLowGlucoseAudioRecovery()
        recovery.willPlay(.init(managerIdentifier: "Trio", alertIdentifier: "glucose.low.1", token: UUID()))
        recovery.willPlay(.init(managerIdentifier: "trio.aps", alertIdentifier: "hardwareFault", token: UUID()))
        recovery.clearAll()
        #expect(recovery.current == nil)
        #expect(recovery.finished() == nil)
    }

    @Test("Pump fault alerts are suppressed while no pump or patch session is active, and preserved during active wear")
    func suppressesPumpFaultAlertsDuringReplacement() {
        #expect(BaseAPSManager.shouldSuppressPumpFaultAlert(
            category: .hardwareFault, hasPumpManager: false, isOnboarded: false, hasNoActiveSession: false
        ))
        #expect(BaseAPSManager.shouldSuppressPumpFaultAlert(
            category: .hardwareFault, hasPumpManager: true, isOnboarded: false, hasNoActiveSession: false
        ))
        #expect(BaseAPSManager.shouldSuppressPumpFaultAlert(
            category: .hardwareFault, hasPumpManager: true, isOnboarded: true, hasNoActiveSession: true
        ))
        #expect(BaseAPSManager.shouldSuppressPumpFaultAlert(
            category: .suspendTimeExpired, hasPumpManager: true, isOnboarded: true, hasNoActiveSession: true
        ))
        // Genuine fault while an active patch is running must still alert.
        #expect(!BaseAPSManager.shouldSuppressPumpFaultAlert(
            category: .hardwareFault, hasPumpManager: true, isOnboarded: true, hasNoActiveSession: false
        ))
        // Non-pump-fault alerts (e.g. glucose alerts) are never suppressed by pump replacement state.
        #expect(!BaseAPSManager.shouldSuppressPumpFaultAlert(
            category: .glucoseLow, hasPumpManager: false, isOnboarded: false, hasNoActiveSession: true
        ))
    }
}
