import CryptoKit
import Foundation
import HiroCore
import LoopKit
import PrivacyKit
import UIKit

#if canImport(AlarmKit)
    import ActivityKit
    import AlarmKit
    import AppIntents
    import struct SwiftUI.Color // Color only; `import SwiftUI` makes `Alert` ambiguous with LoopKit.Alert
#endif

/// Main-actor background execution lease safe to capture across `@Sendable` expiration handlers and async `Task`s.
@MainActor final class CriticalAlertBackgroundLease {
    private var identifier: UIBackgroundTaskIdentifier = .invalid

    init(name: String) {
        identifier = UIApplication.shared.beginBackgroundTask(withName: name) { [weak self] in
            MainActor.assumeIsolated { self?.end() }
        }
    }

    func end() {
        guard identifier != .invalid else { return }
        UIApplication.shared.endBackgroundTask(identifier)
        identifier = .invalid
    }
}

/// Token-guarded registry for AlarmKit burst-stop timers so an expired earlier task never cancels or clears a replacement.
@MainActor struct HiroBurstStopRegistry {
    private var entries: [UUID: (token: UUID, task: Task<Void, Never>)] = [:]

    mutating func register(id: UUID, token: UUID, task: Task<Void, Never>) {
        entries.removeValue(forKey: id)?.task.cancel()
        entries[id] = (token, task)
    }

    func isCurrent(id: UUID, token: UUID) -> Bool {
        entries[id]?.token == token
    }

    mutating func clear(id: UUID, token: UUID) {
        if entries[id]?.token == token {
            entries.removeValue(forKey: id)
        }
    }

    mutating func cancel(id: UUID) {
        entries.removeValue(forKey: id)?.task.cancel()
    }
}

/// Maps deterministic AlarmKit UUIDs back to the exact `JournalAlert` occurrence UUID that armed them.
@MainActor struct HiroScheduledOccurrenceMap {
    private var occurrenceByAlarmID: [UUID: UUID] = [:]

    mutating func record(alarmID: UUID, occurrence: UUID?) {
        occurrenceByAlarmID[alarmID] = occurrence
    }

    mutating func take(alarmID: UUID) -> UUID? {
        occurrenceByAlarmID.removeValue(forKey: alarmID)
    }
}

/// Pure reschedule throttling rules for rolling loop-watchdog AlarmKit escalations.
enum HiroAlarmReschedulePolicy {
    static func isRollingLoopEscalation(_ identifier: Alert.Identifier) -> Bool {
        guard identifier.managerIdentifier == "trio.aps" else { return false }
        if identifier.alertIdentifier == "loop.notActive" { return true }
        return identifier.alertIdentifier.hasPrefix("loop.notActive.w") && identifier.alertIdentifier != "loop.notActive.w1"
    }

    /// Reuse a live scheduled AlarmKit escalation (40–120m steps) when still far from firing and drift < 15m.
    static func shouldReuseScheduledLoopAlarm(
        identifier: Alert.Identifier,
        existingFireDate: Date,
        newFireDate: Date,
        now: Date
    ) -> Bool {
        guard isRollingLoopEscalation(identifier) else { return false }
        guard newFireDate >= existingFireDate else { return false }
        return existingFireDate.timeIntervalSince(now) > 25 * 60
            && newFireDate.timeIntervalSince(existingFireDate) < 15 * 60
    }
}

/// Unified iOS 26+ AlarmKit channel. A single shared instance owns system update streams,
/// burst-stop timers, and occurrence-ID resolution across glucose, device, meal, and data alarms.
@MainActor
final class CriticalAlertAlarmScheduler {
    static let shared = CriticalAlertAlarmScheduler(observeSystemUpdates: true)

    private var observations: Task<Void, Never>?
    private var authObservations: Task<Void, Never>?
    private var systemUpdateObservers: [UUID: @MainActor () -> Void] = [:]
    private var pendingSchedules: [UUID: (token: UUID, task: Task<Void, Never>)] = [:]
    private var scheduledAlarms: [UUID: (fireDate: Date, title: String, soundName: String?)] = [:]
    private var burstStops = HiroBurstStopRegistry()
    private var occurrenceMap = HiroScheduledOccurrenceMap()
    private var retiredLegacyLoopAlarms = false

    init(observeSystemUpdates: Bool = false) {
        guard observeSystemUpdates else { return }
        #if canImport(AlarmKit)
            if #available(iOS 26, *) {
                retireLegacyLoopAlarmsIfNeeded()
                observations = Task { [weak self] in
                    for await alarms in AlarmManager.shared.alarmUpdates {
                        guard !Task.isCancelled, let self else { return }
                        let ids = Set(alarms.filter { $0.state == .alerting }.map(\.id))
                        HiroSystemAlarmObservation.observe(alertingIDs: ids)
                        if let id = HiroDataAlarm.currentID, ids.contains(id) {
                            HiroDataAlarm.observed(id)
                        }
                        self.notifySystemUpdateObservers()
                    }
                }
                authObservations = Task { [weak self] in
                    for await _ in AlarmManager.shared.authorizationUpdates {
                        guard !Task.isCancelled, let self else { return }
                        self.notifySystemUpdateObservers()
                    }
                }
            }
        #endif
    }

    deinit {
        observations?.cancel()
        authObservations?.cancel()
    }

    func addSystemUpdateObserver(id: UUID, handler: @escaping @MainActor () -> Void) {
        systemUpdateObservers[id] = handler
    }

    func removeSystemUpdateObserver(id: UUID) {
        systemUpdateObservers.removeValue(forKey: id)
    }

    func auditSystemAlarms() {
        #if canImport(AlarmKit)
            guard #available(iOS 26, *) else { return }
            retireLegacyLoopAlarmsIfNeeded()
            do {
                let alarms = try AlarmManager.shared.alarms
                let scheduled = alarms.filter { $0.state == .scheduled }.count
                let alerting = alarms.filter { $0.state == .alerting }.count
                debug(.alerts, "AlarmKit audit: total=\(alarms.count) scheduled=\(scheduled) alerting=\(alerting)")
                if let storedID = HiroDataAlarm.currentID, storedID != HiroDataAlarm.deterministicID {
                    if let legacy = alarms.first(where: { $0.id == storedID && $0.state == .scheduled }) {
                        _ = stopOrCancel(id: legacy.id)
                        debug(.alerts, "AlarmKit audit: retired legacy scheduled data alarm \(legacy.id)")
                    }
                }
            } catch {
                debug(.alerts, "AlarmKit audit failed: \(error.localizedDescription)")
            }
        #endif
    }

    /// One-time cleanup on upgrade so scheduled loop-watchdog alarms from earlier builds
    /// are retired without re-querying AlarmKit on every 5-minute loop cycle.
    private func retireLegacyLoopAlarmsIfNeeded() {
        guard !retiredLegacyLoopAlarms else { return }
        #if canImport(AlarmKit)
            guard #available(iOS 26, *), isAuthorizedAndAvailable else { return }
            do {
                let alarms = try AlarmManager.shared.alarms
                let legacyIDs = Set(
                    (["loop.notActive"] + (1 ... 5).map { "loop.notActive.w\($0)" }).map {
                        Self.alarmID(for: Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: $0))
                    }
                )
                var retiredCount = 0
                for alarm in alarms where legacyIDs.contains(alarm.id) && alarm.state == .scheduled {
                    if stopOrCancel(id: alarm.id) {
                        retiredCount += 1
                    }
                }
                retiredLegacyLoopAlarms = true
                if retiredCount > 0 {
                    info(.alerts, "AlarmKit migration: retired \(retiredCount) legacy scheduled loop-watchdog alarms")
                }
            } catch {
                debug(.alerts, "AlarmKit legacy loop-alarm cleanup deferred: \(error.localizedDescription)")
            }
        #endif
    }

    private func notifySystemUpdateObservers() {
        for handler in systemUpdateObservers.values {
            handler()
        }
    }

    nonisolated static func isProtectedShortTemp(_ identifier: Alert.Identifier) -> Bool {
        HiroAlarmControls.isProtectedShortTemp(manager: identifier.managerIdentifier, identifier: identifier.alertIdentifier)
    }

    /// nil means that the system could not be queried. Only a successful read proves absence.
    func shortTempAlarmIDs() -> Set<UUID>? {
        guard #available(iOS 26, *), isAuthorizedAndAvailable else { return nil }
        #if canImport(AlarmKit)
            return try? Set(AlarmManager.shared.alarms.map(\.id))
        #else
            return nil
        #endif
    }

    func alertingAlarmIDs() -> Set<UUID>? {
        guard #available(iOS 26, *) else { return nil }
        #if canImport(AlarmKit)
            guard let alarms = try? AlarmManager.shared.alarms else { return nil }
            return Set(alarms.filter { $0.state == .alerting }.map(\.id))
        #else
            return nil
        #endif
    }

    func scheduledAlarmIDs() -> Set<UUID>? {
        guard #available(iOS 26, *) else { return nil }
        #if canImport(AlarmKit)
            guard let alarms = try? AlarmManager.shared.alarms else { return nil }
            return Set(alarms.filter { $0.state == .scheduled }.map(\.id))
        #else
            return nil
        #endif
    }

    func scheduledFireDate(for identifier: Alert.Identifier) -> Date? {
        guard #available(iOS 26, *) else { return nil }
        let id = Self.alarmID(for: identifier)
        guard let cached = scheduledAlarms[id], scheduledAlarmIDs()?.contains(id) == true else { return nil }
        return cached.fireDate
    }

    func alarmExists(id: UUID) throws -> Bool {
        guard #available(iOS 26, *) else { return false }
        #if canImport(AlarmKit)
            return try AlarmManager.shared.alarms.contains { $0.id == id }
        #else
            return false
        #endif
    }

    @discardableResult
    func stopIfAlerting(id: UUID) throws -> Bool {
        guard #available(iOS 26, *) else { return false }
        #if canImport(AlarmKit)
            guard try AlarmManager.shared.alarms.contains(where: { $0.id == id && $0.state == .alerting }) else {
                return false
            }
            try AlarmManager.shared.stop(id: id)
            return true
        #else
            return false
        #endif
    }

    @discardableResult
    func stopOrCancel(id: UUID) -> Bool {
        guard #available(iOS 26, *) else { return true }
        #if canImport(AlarmKit)
            do {
                guard let alarm = try AlarmManager.shared.alarms.first(where: { $0.id == id }) else { return true }
                if alarm.state == .alerting {
                    try AlarmManager.shared.stop(id: id)
                } else {
                    do {
                        try AlarmManager.shared.cancel(id: id)
                    } catch {
                        try AlarmManager.shared.stop(id: id)
                    }
                }
                scheduledAlarms.removeValue(forKey: id)
                return true
            } catch {
                return false
            }
        #else
            return true
        #endif
    }

    /// Unlike `scheduleAlarm`'s synchronous acceptance, this returns only after the OS accepted the alarm.
    func prearmShortTemp(_ alert: Alert, at deadline: Date) async -> Bool {
        guard #available(iOS 26, *), isAuthorizedAndAvailable, deadline > Date() else { return false }
        #if canImport(AlarmKit)
            let id = Self.alarmID(for: alert.identifier)
            let stopButton = AlarmButton(
                text: LocalizedStringResource(stringLiteral: String(localized: "Stop")),
                textColor: .white,
                systemImageName: "stop.circle"
            )
            let presentation = AlarmPresentation(alert: AlarmPresentation.Alert(
                title: LocalizedStringResource(
                    stringLiteral: TrioPrivacyAlert.content(alert.backgroundContent, for: alert)?.title ?? alert.backgroundContent.title
                ),
                stopButton: stopButton,
                secondaryButton: Self.viewButton,
                secondaryButtonBehavior: .custom
            ))
            let attributes = AlarmAttributes<EmptyAlarmMetadata>(presentation: presentation, tintColor: .red)
            let config = AlarmManager.AlarmConfiguration<EmptyAlarmMetadata>.alarm(
                schedule: .fixed(deadline),
                attributes: attributes,
                stopIntent: StopCriticalAlertIntent(identifier: alert.identifier),
                secondaryIntent: OpenAlertHistoryIntent(occurrence: id.uuidString),
                sound: .named(alert.sound?.filename ?? "honk.caf")
            )
            do {
                _ = try await AlarmManager.shared.schedule(id: id, configuration: config)
                occurrenceMap.record(alarmID: id, occurrence: id)
                DiagnosticEventStore.shared.record(feature: "alerts", stage: "alarm", outcome: "scheduled")
                HiroAlertJournal.shared.issue(JournalAlert(
                    id: id,
                    source: alert.identifier.managerIdentifier,
                    kind: alert.identifier.alertIdentifier,
                    title: alert.backgroundContent.title,
                    body: alert.backgroundContent.body,
                    issuedAt: Date(),
                    scheduledFor: deadline
                ))
                HiroAlertJournal.shared.systemScheduled(id: id)
                armBurstStop(alert, fireDate: deadline)
                return true
            } catch {
                DiagnosticEventStore.shared.record(feature: "alerts", stage: "alarm", outcome: "failed")
                return false
            }
        #else
            return false
        #endif
    }

    /// The AlarmKit alarm ID for an alert, derived from the alert identifier so
    /// a relaunched app can still stop an alarm scheduled by an earlier process.
    nonisolated static func alarmID(for identifier: Alert.Identifier) -> UUID {
        var bytes = Array(SHA256.hash(data: Data(identifier.value.utf8)).prefix(16))
        bytes[6] = (bytes[6] & 0x0F) | 0x50
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }

    var isAuthorizedAndAvailable: Bool {
        guard #available(iOS 26, *) else { return false }
        #if canImport(AlarmKit)
            return AlarmManager.shared.authorizationState == .authorized
        #else
            return false
        #endif
    }

    static func requestAuthorization() async {
        guard #available(iOS 26, *) else { return }
        #if canImport(AlarmKit)
            guard AlarmManager.shared.authorizationState == .notDetermined else { return }
            do {
                _ = try await AlarmManager.shared.requestAuthorization()
            } catch let authorizationError {
                warning(.alerts, "AlarmKit authorization request failed", error: authorizationError)
            }
        #endif
    }

    /// AlarmKit fixed alarms ring at a future wall-clock moment; nudge immediate fires ahead briefly.
    private static let immediateFireDelay: TimeInterval = 2

    @discardableResult
    func scheduleAlarm(
        for alert: Alert,
        at deadline: Date? = nil,
        onScheduled: @escaping () -> Void = {},
        onScheduleFailure: @escaping () -> Void
    ) -> Bool {
        guard #available(iOS 26, *), isAuthorizedAndAvailable else { return false }
        #if canImport(AlarmKit)
            let id = Self.alarmID(for: alert.identifier)
            let privacyContent = TrioPrivacyAlert.content(alert.backgroundContent, for: alert)
            let baseTitle = privacyContent?.title ?? alert.backgroundContent.title
            let resolvedTitle: String = {
                guard privacyContent == nil else { return baseTitle }
                let trimmedBody = alert.backgroundContent.body.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmedBody.isEmpty, !baseTitle.contains(trimmedBody) else { return baseTitle }
                return "\(baseTitle) · \(trimmedBody)"
            }()
            let candidateFireDate = deadline ?? Date().addingTimeInterval(Self.immediateFireDelay)
            let occurrenceString = alert.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String
            let occurrenceUUID = occurrenceString.flatMap(UUID.init(uuidString:))
            if let existing = scheduledAlarms[id],
               existing.title == resolvedTitle,
               existing.soundName == alert.sound?.filename,
               HiroAlarmReschedulePolicy.shouldReuseScheduledLoopAlarm(
                   identifier: alert.identifier,
                   existingFireDate: existing.fireDate,
                   newFireDate: candidateFireDate,
                   now: Date()
               ),
               scheduledAlarmIDs()?.contains(id) == true
            {
                occurrenceMap.record(alarmID: id, occurrence: occurrenceUUID)
                onScheduled()
                armBurstStop(alert, fireDate: existing.fireDate)
                return true
            }
            let previous = pendingSchedules[id]?.task
            cancelAlarm(for: alert.identifier)

            let stopButton = AlarmButton(
                text: LocalizedStringResource(stringLiteral: String(localized: "Stop")),
                textColor: .white,
                systemImageName: "stop.circle"
            )
            let presentation = AlarmPresentation(
                alert: AlarmPresentation.Alert(
                    title: LocalizedStringResource(stringLiteral: resolvedTitle),
                    stopButton: stopButton,
                    secondaryButton: Self.viewButton,
                    secondaryButtonBehavior: .custom
                )
            )
            let attributes = AlarmAttributes<EmptyAlarmMetadata>(
                presentation: presentation,
                tintColor: TrioPrivacyAlert.kind(alert, enabled: true)?.color.swiftUIColor ?? .red
            )
            let sound: AlertConfiguration.AlertSound = alert.sound?.filename.map { .named($0) } ?? .default

            let identifier = alert.identifier
            let token = UUID()
            let backgroundLease = CriticalAlertBackgroundLease(name: "Schedule AlarmKit Alarm")
            let operation = Task {
                defer {
                    if pendingSchedules[id]?.token == token { pendingSchedules[id] = nil }
                    backgroundLease.end()
                }
                await previous?.value
                guard !Task.isCancelled else { return }
                let fireDate = deadline ?? Date().addingTimeInterval(Self.immediateFireDelay)
                guard fireDate > Date() else { onScheduleFailure(); return }
                let configuration = AlarmManager.AlarmConfiguration<EmptyAlarmMetadata>.alarm(
                    schedule: .fixed(fireDate),
                    attributes: attributes,
                    stopIntent: StopCriticalAlertIntent(identifier: alert.identifier, occurrence: occurrenceString),
                    secondaryIntent: OpenAlertHistoryIntent(occurrence: occurrenceString),
                    sound: sound
                )
                do {
                    _ = try await AlarmManager.shared.schedule(id: id, configuration: configuration)
                    guard !Task.isCancelled else {
                        cancelSystemAlarm(for: identifier)
                        return
                    }
                    occurrenceMap.record(alarmID: id, occurrence: occurrenceUUID)
                    scheduledAlarms[id] = (fireDate: fireDate, title: resolvedTitle, soundName: alert.sound?.filename)
                    DiagnosticEventStore.shared.record(feature: "alerts", stage: "alarm", outcome: "scheduled")
                    info(.alerts, "AlarmKit alarm scheduled for \(identifier.value)")
                    onScheduled()
                    armBurstStop(alert, fireDate: fireDate)
                } catch let scheduleError {
                    scheduledAlarms.removeValue(forKey: id)
                    guard !Task.isCancelled else { return }
                    DiagnosticEventStore.shared.record(feature: "alerts", stage: "alarm", outcome: "failed")
                    warning(
                        .alerts,
                        "Scheduling AlarmKit alarm for \(identifier.value) failed, falling back to audio",
                        error: scheduleError
                    )
                    onScheduleFailure()
                }
            }
            pendingSchedules[id] = (token, operation)
            return true
        #else
            return false
        #endif
    }

    #if canImport(AlarmKit)
        @available(iOS 26, *) static var viewButton: AlarmButton {
            AlarmButton(
                text: LocalizedStringResource(stringLiteral: String(localized: "Stop and view")),
                textColor: .white,
                systemImageName: "list.bullet"
            )
        }
    #endif

    @available(iOS 26, *)
    private func armBurstStop(_ alert: Alert, fireDate: Date) {
        let identifier = alert.identifier
        guard let duration = HiroAlarmControls.shared.ringDuration(
            manager: identifier.managerIdentifier,
            identifier: identifier.alertIdentifier
        ) else { return }
        let id = Self.alarmID(for: identifier)
        let token = UUID()
        let task = Task { @MainActor [weak self] in
            do { try await Task.sleep(for: .seconds(max(0, fireDate.timeIntervalSinceNow + duration))) }
            catch { return }
            guard let self, !Task.isCancelled, self.burstStops.isCurrent(id: id, token: token) else { return }
            self.stopIfAlerting(id: id, identifier: identifier)
            self.burstStops.clear(id: id, token: token)
        }
        burstStops.register(id: id, token: token, task: task)
    }

    @available(iOS 26, *)
    private func stopIfAlerting(id: UUID, identifier: Alert.Identifier) {
        #if canImport(AlarmKit)
            do {
                guard try stopIfAlerting(id: id) else { return }
                HiroAlarmControls.shared.pause(
                    manager: identifier.managerIdentifier,
                    identifier: identifier.alertIdentifier,
                    now: Date()
                )
                DiagnosticEventStore.shared.record(feature: "alerts", stage: "alarm", outcome: "stopped")
                debug(.alerts, "AlarmKit alarm for \(identifier.value) stopped after its burst")
            } catch {
                DiagnosticEventStore.shared.record(feature: "alerts", stage: "alarm", outcome: "failed")
            }
        #endif
    }

    @discardableResult
    func cancelAlarm(for identifier: Alert.Identifier) -> Bool {
        let id = Self.alarmID(for: identifier)
        let hadTrackedAlarm = scheduledAlarms.removeValue(forKey: id) != nil
        pendingSchedules[id]?.task.cancel()
        burstStops.cancel(id: id)
        return cancelSystemAlarm(for: identifier, hadTrackedAlarm: hadTrackedAlarm)
    }

    /// Cancels all alerting or scheduled AlarmKit alarms except Medtrum protected short-temp tickets.
    func cancelAllNonProtectedAlarms(protectedIDs: Set<UUID> = []) {
        guard #available(iOS 26, *) else { return }
        #if canImport(AlarmKit)
            for (id, entry) in pendingSchedules where !protectedIDs.contains(id) {
                entry.task.cancel()
                pendingSchedules.removeValue(forKey: id)
            }
            for id in Array(scheduledAlarms.keys) where !protectedIDs.contains(id) {
                scheduledAlarms.removeValue(forKey: id)
                burstStops.cancel(id: id)
            }
            do {
                for alarm in try AlarmManager.shared.alarms where !protectedIDs.contains(alarm.id) {
                    _ = stopOrCancel(id: alarm.id)
                    burstStops.cancel(id: alarm.id)
                    if let tracked = occurrenceMap.take(alarmID: alarm.id) {
                        HiroAlertJournal.shared.resolve(id: tracked)
                    }
                }
            } catch {
                debug(.alerts, "Cancelling non-protected AlarmKit alarms failed: \(error.localizedDescription)")
            }
        #endif
    }

    @discardableResult
    private func cancelSystemAlarm(for identifier: Alert.Identifier, hadTrackedAlarm: Bool = true) -> Bool {
        guard #available(iOS 26, *) else { return true }
        #if canImport(AlarmKit)
            let id = Self.alarmID(for: identifier)
            if !hadTrackedAlarm && retiredLegacyLoopAlarms &&
                HiroAlarmControls.family(manager: identifier.managerIdentifier, identifier: identifier.alertIdentifier) == .loop
            {
                _ = occurrenceMap.take(alarmID: id)
                return true
            }
            do {
                guard try alarmExists(id: id) else {
                    _ = occurrenceMap.take(alarmID: id)
                    return true
                }
                guard stopOrCancel(id: id) else {
                    DiagnosticEventStore.shared.record(feature: "alerts", stage: "alarm", outcome: "failed")
                    return false
                }
                let trackedOccurrence = occurrenceMap.take(alarmID: id)
                if let trackedOccurrence {
                    HiroAlertJournal.shared.resolve(id: trackedOccurrence)
                } else if Self.isProtectedShortTemp(identifier) {
                    HiroAlertJournal.shared.resolve(id: id)
                } else {
                    HiroAlertJournal.shared.resolve(source: identifier.managerIdentifier, kind: identifier.alertIdentifier)
                }
                debug(.alerts, "AlarmKit alarm cancelled for \(identifier.value)")
                DiagnosticEventStore.shared.record(feature: "alerts", stage: "alarm", outcome: "cancelled")
                return true
            } catch let cancelError {
                DiagnosticEventStore.shared.record(feature: "alerts", stage: "alarm", outcome: "failed")
                warning(.alerts, "Cancelling AlarmKit alarm for \(identifier.value) failed", error: cancelError)
                return false
            }
        #else
            return true
        #endif
    }
}

@MainActor final class CriticalAlertAcknowledgementBridge {
    static let shared = CriticalAlertAcknowledgementBridge()
    private init() {}

    private var handler: (@MainActor (Alert.Identifier, String?) async -> Void)?
    private var pending: [(identifier: Alert.Identifier, occurrence: String?)] = []

    func setHandler(_ handler: @escaping @MainActor (Alert.Identifier, String?) async -> Void) {
        self.handler = handler
        guard !pending.isEmpty else { return }
        let queued = pending
        pending = []
        Task { for item in queued { await handler(item.identifier, item.occurrence) } }
    }

    func acknowledge(_ identifier: Alert.Identifier, occurrence: String?) async {
        if let handler {
            await handler(identifier, occurrence)
        } else {
            pending.append((identifier, occurrence))
        }
    }
}

#if canImport(AlarmKit)
    @available(iOS 26, *) struct EmptyAlarmMetadata: AlarmMetadata {
        init() {}
    }

    @available(iOS 26, *) struct StopCriticalAlertIntent: LiveActivityIntent {
        static var title: LocalizedStringResource = "Stop Trio Alarm"
        static var isDiscoverable: Bool = false

        @Parameter(title: "Manager Identifier") var managerIdentifier: String
        @Parameter(title: "Alert Identifier") var alertIdentifier: String
        @Parameter(title: "Occurrence") var occurrence: String?

        init() {}

        init(identifier: Alert.Identifier, occurrence: String? = nil) {
            managerIdentifier = identifier.managerIdentifier
            alertIdentifier = identifier.alertIdentifier
            self.occurrence = occurrence
        }

        func perform() async throws -> some IntentResult {
            let identifier = Alert.Identifier(managerIdentifier: managerIdentifier, alertIdentifier: alertIdentifier)
            if CriticalAlertAlarmScheduler.isProtectedShortTemp(identifier),
               await HiroBasalPulseAlarms.shared.stopped(identifier) {
                let id = CriticalAlertAlarmScheduler.alarmID(for: identifier)
                HiroAlertJournal.shared.triggered(id: id)
                HiroAlertJournal.shared.acknowledge(id: id)
                return .result()
            }
            HiroSystemAlarmObservation.stopped(identifier: identifier, occurrence: occurrence)
            await CriticalAlertAcknowledgementBridge.shared.acknowledge(
                identifier, occurrence: occurrence
            )
            return .result()
        }
    }
#endif

/// The freshness deadline changes on every sample. Only an observed alarm
/// belongs in history. Persist the current token for a cold-launch Stop.
@MainActor enum HiroDataAlarm {
    private static let key = "hiro.dataAlarm.plan"
    static let deterministicID = CriticalAlertAlarmScheduler.alarmID(
        for: Alert.Identifier(managerIdentifier: "hiro", alertIdentifier: "background-keep-alive-stall")
    )
    private static var burst: (token: UUID, task: Task<Void, Never>)?
    private static var lastArmed: (fireDate: Date, title: String)?

    static var currentID: UUID? {
        (UserDefaults.standard.dictionary(forKey: key)?["id"] as? String).flatMap(UUID.init(uuidString:))
    }

    @discardableResult static func observed(_ id: UUID, stopped: Bool = false) -> UUID? {
        guard id == currentID, let date = UserDefaults.standard.dictionary(forKey: key)?["deadline"] as? Date else { return nil }
        let journal = HiroAlertJournal.shared
        journal.dataInterruption(deadline: date)
        let row = journal.recent().first { $0.source == "hiro" && $0.kind == "data-interrupted" && $0.resolvedAt == nil }
        if let row {
            journal.triggered(id: row.id)
            if stopped { journal.acknowledge(id: row.id) }
        }
        if stopped { clear() }
        return row?.id
    }

    private static func clear() {
        burst?.task.cancel()
        burst = nil
        lastArmed = nil
        UserDefaults.standard.removeObject(forKey: key)
    }

    static func replace(_ deadline: Date?, _ fire: Date?, _ title: String) async -> Bool {
        #if canImport(AlarmKit)
        guard #available(iOS 26, *) else { return false }
        let manager = AlarmManager.shared
        let id = deterministicID
        let alarmKitAllowed = HiroAlarmControls.shared.allowsAlarmKit(
            manager: "hiro",
            identifier: "background-keep-alive-stall"
        ) && !HiroQuietMode.shared.silences(
            manager: "hiro",
            identifier: "background-keep-alive-stall",
            at: fire ?? Date()
        )
        if !alarmKitAllowed {
            if let existingID = currentID {
                _ = CriticalAlertAlarmScheduler.shared.stopOrCancel(id: existingID)
                clear()
            } else if lastArmed != nil {
                _ = CriticalAlertAlarmScheduler.shared.stopOrCancel(id: id)
                clear()
            }
            return false
        }
        do {
            if let existingID = currentID, existingID != id {
                _ = CriticalAlertAlarmScheduler.shared.stopOrCancel(id: existingID)
                clear()
            }
            guard let deadline, let fire, manager.authorizationState == .authorized else {
                guard CriticalAlertAlarmScheduler.shared.stopOrCancel(id: id) else { return false }
                clear()
                return false
            }
            let date = max(fire, Date().addingTimeInterval(2))
            if let armed = lastArmed,
               armed.title == title,
               date >= armed.fireDate,
               armed.fireDate.timeIntervalSinceNow > 180,
               (try? manager.alarms.contains(where: { $0.id == id && $0.state == .scheduled })) == true
            {
                // Avoid per-minute AlarmKit churn in foreground or background while safely keeping the deadline ahead.
                UserDefaults.standard.set(
                    ["id": id.uuidString, "deadline": deadline, "fire": armed.fireDate, "title": title],
                    forKey: key
                )
                return true
            }
            guard CriticalAlertAlarmScheduler.shared.stopOrCancel(id: id) else { return false }
            clear()
            let stop = AlarmButton(
                text: LocalizedStringResource(stringLiteral: String(localized: "Stop")),
                textColor: .white,
                systemImageName: "stop.circle"
            )
            let presentation = AlarmPresentation(alert: AlarmPresentation.Alert(
                title: LocalizedStringResource(stringLiteral: title),
                stopButton: stop,
                secondaryButton: CriticalAlertAlarmScheduler.viewButton,
                secondaryButtonBehavior: .custom
            ))
            let attributes = AlarmAttributes<EmptyAlarmMetadata>(presentation: presentation, tintColor: .red)
            let configuration = AlarmManager.AlarmConfiguration<EmptyAlarmMetadata>.alarm(
                schedule: .fixed(date),
                attributes: attributes,
                stopIntent: StopDataAlarmIntent(id: id),
                secondaryIntent: OpenAlertHistoryIntent(occurrence: id.uuidString),
                sound: .default
            )
            UserDefaults.standard.set(
                ["id": id.uuidString, "deadline": deadline, "fire": date, "title": title],
                forKey: key
            )
            do {
                _ = try await manager.schedule(id: id, configuration: configuration)
                lastArmed = (date, title)
            } catch {
                clear()
                throw error
            }
            if let duration = HiroAlarmControls.shared.ringDuration(manager: "hiro", identifier: "background-keep-alive-stall") {
                let token = UUID()
                let task = Task {
                    do { try await Task.sleep(for: .seconds(max(0, date.timeIntervalSinceNow + duration))) }
                    catch { return }
                    guard burst?.token == token, currentID == id,
                          (try? CriticalAlertAlarmScheduler.shared.stopIfAlerting(id: id)) == true else { return }
                    observed(id)
                    burst = nil
                }
                burst = (token, task)
            }
            return true
        } catch {
            warning(.alerts, "Could not update the data interruption alarm", error: error)
        }
        #endif
        return false
    }
}

#if canImport(AlarmKit)
@available(iOS 26, *) struct StopDataAlarmIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Stop Trio Alarm"
    static var isDiscoverable: Bool = false
    @Parameter(title: "Alarm") var alarm: String
    init() {}
    init(id: UUID) { alarm = id.uuidString }
    func perform() async throws -> some IntentResult {
        if let id = UUID(uuidString: alarm) { await HiroDataAlarm.observed(id, stopped: true) }
        return .result()
    }
}
#endif
