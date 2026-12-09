import Foundation
import LoopKit
import PrivacyKit
import Swinject

#if canImport(AlarmKit)
    import AlarmKit
#endif

struct PendingMealTimeReminder: Equatable, Codable {
    var fireDate: Date
    var carbs: Decimal
    var bolusAmount: Decimal
    /// The AlarmKit alarm backing this reminder (iOS 26+ path only), persisted so a cancel
    /// after an app restart can still reach it.
    var alarmID: UUID?
    var fallbackPlanID: UUID?
}

protocol MealTimeReminderService: AnyObject {
    func requestAuthorization() async

    /// Schedules the reminder `after` from now.
    @discardableResult func scheduleEatReminder(after leadTime: TimeInterval, carbs: Decimal, bolusAmount: Decimal) async -> Bool

    @MainActor func cancelPendingReminders()

    @MainActor var pendingReminder: PendingMealTimeReminder? { get }
}

@Observable final class BaseMealTimeReminderService: MealTimeReminderService, Injectable {
    @ObservationIgnored @Injected() private var trioAlertManager: TrioAlertManager!

    private static let pendingReminderDefaultsKey = "Trio.mealTimeReminderPending"

    /// LoopKit alert identifier for the pre-iOS 26 path.
    private static let alertIdentifier = Alert.Identifier.mealTimeReminderEat

    @MainActor private(set) var pendingReminder: PendingMealTimeReminder?

    @ObservationIgnored private var expiryTask: Task<Void, Never>?
    @ObservationIgnored private var privacyObserver: NSObjectProtocol?
    @ObservationIgnored private var stopObserver: NSObjectProtocol?
    @ObservationIgnored private var ringTask: Task<Void, Never>?
    @ObservationIgnored private let alarmSchedulerOverride: (@MainActor (TimeInterval, Decimal, Decimal) async -> UUID?)?
    @ObservationIgnored private let alarmExistsOverride: (@MainActor (UUID) -> Bool)?
    @ObservationIgnored private let alarmCancellerOverride: (@MainActor (UUID) -> Void)?
    @MainActor private var operationRevision: UInt64 = 0
    @MainActor private var privacyRevision: UInt64 = 0

    /// The AlarmKit alarm this service scheduled, so cancel never touches foreign alarms (e.g.
    /// the critical safety alarms that share `AlarmManager.shared`).
    @MainActor private var scheduledAlarmID: UUID? { pendingReminder?.alarmID }

    init(resolver: Resolver,
         alarmScheduler: (@MainActor (TimeInterval, Decimal, Decimal) async -> UUID?)? = nil,
         alarmCanceller: (@MainActor (UUID) -> Void)? = nil,
         alarmExists: (@MainActor (UUID) -> Bool)? = nil,
         restoreOnInit: Bool = true) {
        alarmSchedulerOverride = alarmScheduler
        alarmCancellerOverride = alarmCanceller
        alarmExistsOverride = alarmExists
        injectServices(resolver)
        if restoreOnInit { Task { await restorePendingReminder(); await consumeStop() } }
        stopObserver = Foundation.NotificationCenter.default.addObserver(forName: HiroMealAlarmActions.changed, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor [weak self] in await self?.consumeStop() }
        }
        privacyObserver = Foundation.NotificationCenter.default.addObserver(forName: PrivacyPreference.changed, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.privacyRevision &+= 1
                guard let pending = self.pendingReminder, pending.fireDate > Date() else { return }
                await self.scheduleEatReminder(after: pending.fireDate.timeIntervalSinceNow, carbs: pending.carbs, bolusAmount: pending.bolusAmount)
            }
        }
    }

    deinit {
        if let privacyObserver { Foundation.NotificationCenter.default.removeObserver(privacyObserver) }
        if let stopObserver { Foundation.NotificationCenter.default.removeObserver(stopObserver) }
        expiryTask?.cancel(); ringTask?.cancel()
    }

    func requestAuthorization() async {
        #if canImport(AlarmKit)
            if #available(iOS 26.0, *) {
                let manager = AlarmManager.shared
                if manager.authorizationState == .notDetermined {
                    _ = try? await manager.requestAuthorization()
                }
            }
        #endif
    }

    @MainActor @discardableResult func scheduleEatReminder(
        after leadTime: TimeInterval,
        carbs: Decimal,
        bolusAmount: Decimal
    ) async -> Bool {
        guard leadTime > 0 else { return false }
        let fireDate = Date().addingTimeInterval(leadTime)
        cancelPendingReminders()
        guard pendingReminder == nil else { return false }
        let revision = operationRevision

        #if canImport(AlarmKit)
            if #available(iOS 26.0, *) {
                while fireDate > Date() {
                    let displayRevision = privacyRevision
                    let remaining = fireDate.timeIntervalSinceNow
                    let alarmID: UUID?
                    if let alarmSchedulerOverride {
                        alarmID = await alarmSchedulerOverride(remaining, carbs, bolusAmount)
                    } else {
                        alarmID = await scheduleAlarm(leadTime: remaining, carbs: carbs, bolusAmount: bolusAmount)
                    }
                    guard revision == operationRevision else {
                        if let alarmID { cancelAlarm(alarmID) }
                        return false
                    }
                    guard displayRevision == privacyRevision else {
                        if let alarmID { cancelAlarm(alarmID) }
                        continue
                    }
                    guard let alarmID else { break }
                    setPendingReminder(PendingMealTimeReminder(
                        fireDate: fireDate,
                        carbs: carbs,
                        bolusAmount: bolusAmount,
                        alarmID: alarmID
                    ))
                    if alarmSchedulerOverride == nil {
                        HiroAlertJournal.shared.issue(JournalAlert(id: alarmID, source: Self.alertIdentifier.managerIdentifier,
                            kind: Self.alertIdentifier.alertIdentifier, title: String(localized: "Meal-Time Reminder"),
                            body: Self.reminderBody(carbs: carbs, bolusAmount: bolusAmount), issuedAt: Date(), scheduledFor: fireDate))
                        HiroAlertJournal.shared.systemScheduled(id: alarmID)
                    }
                    armRingTimeout(id: alarmID, fireDate: fireDate)
                    return true
                }
                // Fall through to a LoopKit alert so the user still gets told when to eat.
            }
        #endif

        guard revision == operationRevision else { return false }
        let planID = UUID()
        issueEatAlert(leadTime: max(fireDate.timeIntervalSinceNow, 1), carbs: carbs, bolusAmount: bolusAmount, planID: planID)
        setPendingReminder(PendingMealTimeReminder(
            fireDate: fireDate,
            carbs: carbs,
            bolusAmount: bolusAmount,
            alarmID: nil, fallbackPlanID: planID
        ))
        return true
    }

    @MainActor func cancelPendingReminders() {
        operationRevision &+= 1
        ringTask?.cancel(); ringTask = nil
        // Must run before setPendingReminder(nil), which is what scheduledAlarmID mirrors.
        #if canImport(AlarmKit)
            if #available(iOS 26.0, *), let alarmID = scheduledAlarmID {
                guard cancelAlarm(alarmID) else { return }
            }
        #endif

        setPendingReminder(nil)
        trioAlertManager.retractAlert(identifier: Self.alertIdentifier)
    }

    @MainActor @discardableResult private func cancelAlarm(_ alarmID: UUID) -> Bool {
        if let alarmExistsOverride, !alarmExistsOverride(alarmID) {
            HiroAlertJournal.shared.resolve(id: alarmID)
            return true
        }
        if let alarmCancellerOverride { alarmCancellerOverride(alarmID); return true }
        #if canImport(AlarmKit)
            if #available(iOS 26.0, *) {
                // cancel clears a scheduled or counting-down alarm; an already alerting one
                // rejects cancel and needs stop instead.
                do {
                    guard try AlarmManager.shared.alarms.contains(where: { $0.id == alarmID }) else {
                        HiroAlertJournal.shared.resolve(id: alarmID)
                        return true
                    }
                    try AlarmManager.shared.cancel(id: alarmID)
                    debug(.bolus, "Meal-time reminder alarm canceled: \(alarmID)")
                    HiroAlertJournal.shared.resolve(id: alarmID)
                    return true
                } catch {
                    do {
                        try AlarmManager.shared.stop(id: alarmID)
                        debug(.bolus, "Meal-time reminder alarm stopped: \(alarmID)")
                        HiroAlertJournal.shared.resolve(id: alarmID)
                        return true
                    } catch {
                        warning(.bolus, "Meal-time reminder alarm cancel/stop failed", error: error)
                        return false
                    }
                }
            }
        #endif
        return true
    }

    // MARK: - Pending-reminder state (in-app banner)

    @MainActor private func setPendingReminder(_ reminder: PendingMealTimeReminder?) {
        expiryTask?.cancel()
        expiryTask = nil
        pendingReminder = reminder

        guard let reminder else {
            UserDefaults.standard.removeObject(forKey: Self.pendingReminderDefaultsKey)
            return
        }

        UserDefaults.standard.set(try? JSONEncoder().encode(reminder), forKey: Self.pendingReminderDefaultsKey)

        expiryTask = Task { [weak self] in
            let delay = reminder.fireDate.timeIntervalSinceNow
            if delay > 0 {
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            }
            guard !Task.isCancelled else { return }
            await MainActor.run {
                guard let self, self.pendingReminder == reminder else { return }
                // An alert-only system alarm still needs its ID after it starts ringing.
                if reminder.alarmID == nil && HiroAlarmControls.shared.customRepeat(manager: Self.alertIdentifier.managerIdentifier,
                    identifier: Self.alertIdentifier.alertIdentifier) == nil { self.setPendingReminder(nil) }
            }
        }
    }

    @MainActor private func consumeStop() async {
        guard let pending = pendingReminder, let id = pending.alarmID ?? pending.fallbackPlanID,
              let stoppedAt = HiroMealAlarmActions.take(for: id), stoppedAt >= pending.fireDate.addingTimeInterval(-1) else { return }
        await repeatMeal(pending, stoppedAt: stoppedAt)
    }

    @MainActor private func repeatMeal(_ pending: PendingMealTimeReminder, stoppedAt: Date) async {
        guard pendingReminder == pending else { return }
        guard let interval = HiroAlarmControls.shared.customRepeat(manager: Self.alertIdentifier.managerIdentifier,
            identifier: Self.alertIdentifier.alertIdentifier) else { setPendingReminder(nil); return }
        let deadline = stoppedAt.addingTimeInterval(interval)
        // A delayed Stop delivery must not revive an old meal hours later.
        guard deadline > Date() else { setPendingReminder(nil); return }
        await scheduleEatReminder(after: deadline.timeIntervalSinceNow, carbs: pending.carbs, bolusAmount: pending.bolusAmount)
    }

    @MainActor private func armRingTimeout(id: UUID, fireDate: Date) {
        ringTask?.cancel()
        guard let duration = HiroAlarmControls.shared.ringDuration(manager: Self.alertIdentifier.managerIdentifier,
            identifier: Self.alertIdentifier.alertIdentifier, fallback: nil) else { return }
        ringTask = Task { @MainActor [weak self] in
            do { try await Task.sleep(for: .seconds(max(0, fireDate.timeIntervalSinceNow + duration))) }
            catch { return }
            guard let self else { return }
            #if canImport(AlarmKit)
            if #available(iOS 26, *) {
                do {
                    guard try AlarmManager.shared.alarms.contains(where: { $0.id == id && $0.state == .alerting }) else { return }
                    try AlarmManager.shared.stop(id: id)
                    HiroAlertJournal.shared.triggered(id: id)
                    if let pending = self.pendingReminder, pending.alarmID == id {
                        // The completed timer must not cancel its own replacement schedule.
                        self.ringTask = nil
                        await self.repeatMeal(pending, stoppedAt: Date())
                    }
                } catch { warning(.bolus, "Timed meal alarm stop failed", error: error) }
            }
            #endif
        }
    }

    /// Reloads the persisted reminder after a cold start, dropping it if it already fired.
    @MainActor private func restorePendingReminder() {
        guard let data = UserDefaults.standard.data(forKey: Self.pendingReminderDefaultsKey),
              let reminder = try? JSONDecoder().decode(PendingMealTimeReminder.self, from: data)
        else { return }

        var systemStillOwnsAlarm = false
        #if canImport(AlarmKit)
            if #available(iOS 26, *), let id = reminder.alarmID {
                // A read failure does not prove that the system removed our alarm.
                do { systemStillOwnsAlarm = try AlarmManager.shared.alarms.contains { $0.id == id } }
                catch {
                    systemStillOwnsAlarm = true
                    warning(.bolus, "Could not verify the restored meal alarm", error: error)
                }
            }
        #endif
        guard reminder.fireDate > Date() || systemStillOwnsAlarm || (HiroAlarmControls.shared.customRepeat(
            manager: Self.alertIdentifier.managerIdentifier, identifier: Self.alertIdentifier.alertIdentifier) != nil &&
            Date().timeIntervalSince(reminder.fireDate) < 360 * 60) else {
            UserDefaults.standard.removeObject(forKey: Self.pendingReminderDefaultsKey)
            return
        }

        setPendingReminder(reminder)
        if let id = reminder.alarmID { armRingTimeout(id: id, fireDate: reminder.fireDate) }
        debug(
            .bolus,
            "Meal-time reminder restored: fires at \(reminder.fireDate), alarmID \(reminder.alarmID?.uuidString ?? "none")"
        )

        #if canImport(AlarmKit)
            if #available(iOS 26.0, *) {
                let alarmCount = (try? AlarmManager.shared.alarms.count) ?? 0
                debug(.bolus, "Meal-time reminder sees \(alarmCount) system alarm(s)")
            }
        #endif
    }

    // MARK: - AlarmKit (iOS 26+)

    #if canImport(AlarmKit)
        @available(iOS 26.0, *) private func scheduleAlarm(
            leadTime: TimeInterval,
            carbs: Decimal,
            bolusAmount: Decimal
        ) async -> UUID? {
            let manager = AlarmManager.shared
            let fireDate = Date().addingTimeInterval(leadTime)

            var authorization = manager.authorizationState
            if authorization == .notDetermined {
                authorization = (try? await manager.requestAuthorization()) ?? .denied
            }
            guard authorization == .authorized else {
                debug(.bolus, "Meal-time reminder alarm not scheduled: AlarmKit authorization is \(authorization)")
                return nil
            }

            guard fireDate > Date() else { return nil }
            let privateDisplay = PrivacyPreference.displayEnabled
            let values = HiroMealReminderPrivacy.values(carbs: NSDecimalNumber(decimal: carbs).doubleValue,
                bolusAmount: NSDecimalNumber(decimal: bolusAmount).doubleValue, privateDisplay: privateDisplay)
            let alarmID = UUID()
            let presentation = AlarmPresentation(alert: makeAlert())

            let attributes = AlarmAttributes<MealTimeReminderMetadata>(
                presentation: presentation,
                metadata: MealTimeReminderMetadata(
                    carbs: values.carbs,
                    bolusAmount: values.bolusAmount,
                    privateDisplay: privateDisplay
                ),
                tintColor: MealTimeReminderStyle.tint
            )

            // An alert-only fixed schedule keeps the waiting timer off the Dynamic Island.
            let configuration = AlarmManager.AlarmConfiguration<MealTimeReminderMetadata>.alarm(
                schedule: .fixed(fireDate),
                attributes: attributes,
                stopIntent: StopMealReminderIntent(id: alarmID),
                secondaryIntent: OpenAlertHistoryIntent(occurrence: alarmID.uuidString),
                sound: .default
            )

            do {
                _ = try await manager.schedule(id: alarmID, configuration: configuration)
                debug(.bolus, "Meal-time reminder alarm scheduled for \(Int(leadTime / 60)) min")
                return alarmID
            } catch {
                warning(.bolus, "Failed to schedule meal-time reminder alarm", error: error)
                return nil
            }
        }

        /// `AlarmPresentation.Alert`'s initializer without a stop button is iOS 26.1+; on 26.0 we have to
        /// supply one even though the system no longer renders it.
        @available(iOS 26.0, *) private func makeAlert() -> AlarmPresentation.Alert {
            let title: LocalizedStringResource = PrivacyPreference.displayEnabled ? "Attention" : "Time to eat"

            return AlarmPresentation.Alert(title: title,
                stopButton: AlarmButton(text: "Stop", textColor: .white, systemImageName: "stop.circle"),
                secondaryButton: AlarmButton(text: "View", textColor: .white, systemImageName: "list.bullet"),
                secondaryButtonBehavior: .custom)
        }
    #endif

    // MARK: - LoopKit alert (pre-iOS 26)

    /// Routes the reminder through Trio's alert pipeline: an in-app banner while the app is
    /// open, a time-sensitive notification otherwise. Cancellation goes through
    /// `retractAlert`, which also resets the throttler so an immediate re-issue isn't dropped.
    private func issueEatAlert(leadTime: TimeInterval, carbs: Decimal, bolusAmount: Decimal, planID: UUID) {
        let content = Alert.Content(
            title: String(localized: "Meal-Time Reminder"),
            body: Self.reminderBody(carbs: carbs, bolusAmount: bolusAmount),
            acknowledgeActionButtonLabel: String(localized: "OK")
        )
        let alert = Alert(
            identifier: Self.alertIdentifier,
            foregroundContent: content,
            backgroundContent: content,
            trigger: .delayed(interval: max(leadTime, 1)),
            interruptionLevel: .timeSensitive,
            sound: .sound(name: "chime.caf"), metadata: ["hiroMealPlan": .init(planID.uuidString)]
        )
        trioAlertManager.issueAlert(alert)
    }

    private static func reminderBody(carbs: Decimal, bolusAmount: Decimal) -> String {
        let carbsText = Formatter.integerFormatter.string(from: carbs as NSDecimalNumber) ?? "\(carbs)"
        let bolusText = Formatter.decimalFormatterWithTwoFractionDigits
            .string(from: bolusAmount as NSDecimalNumber) ?? "\(bolusAmount)"

        switch (bolusAmount > 0, carbs > 0) {
        case (true, true):
            return String(
                localized: "Time to eat! You bolused \(bolusText) U for \(carbsText) g of carbs."
            )
        case (true, false):
            return String(localized: "Time to eat! You bolused \(bolusText) U.")
        case (false, true):
            return String(localized: "Time to eat! You logged \(carbsText) g of carbs.")
        case (false, false):
            return String(localized: "Time to eat!")
        }
    }
}

extension Alert.Identifier {
    /// Fallback alert for the pre-iOS 26 meal-time reminder. The user arms the reminder
    /// explicitly, so the alert pipeline lets it pierce the global snooze the same way
    /// critical alerts do (see `BaseTrioAlertManager.issueAlert`).
    static let mealTimeReminderEat = Alert.Identifier(
        managerIdentifier: "Trio.mealTimeReminder",
        alertIdentifier: "eatReminder"
    )
}
