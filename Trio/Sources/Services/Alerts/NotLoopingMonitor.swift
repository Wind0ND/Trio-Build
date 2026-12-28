import Combine
import Foundation
import HiroCore
import LoopKit
import Swinject
import UIKit
import UserNotifications

/// Escalating watchdog for a stalled loop. On every successful loop the
/// pending alarms are retracted and a fresh ladder is armed: a Time-Sensitive
/// warning at 20, 40, 60, 80 and 100 minutes, then a Critical alarm at 120.
final class NotLoopingMonitor: Injectable {
    private struct AlertActions {
        var retracts: [Alert.Identifier] = []
        var issues: [Alert] = []
    }

    @Injected() private var apsManager: APSManager!
    @Injected() private var trioAlertManager: TrioAlertManager!
    @Injected() private var settingsManager: SettingsManager!
    @Injected() private var broadcaster: Broadcaster!
    @Injected() private var deviceDataManager: DeviceDataManager!

    private var lastLoopDate = Date()
    private var hasLoopAnchor = false
    private var remindersEnabled = true
    private var hasReceivedPreference = false
    private var lastDosingMode: DosingMode?
    private let alarmLock = NSLock()
    private var window = HiroLoopReminderWindow()
    private var now: () -> Date = Date.init
    private var suspended = false
    private var reconciliationInFlight = false

    private static let warningMinutes: [Int] = [20, 40, 60, 80, 100]
    private static let criticalMinutes: Int = 120

    private static let alertID = Alert.Identifier(
        managerIdentifier: "trio.aps",
        alertIdentifier: "loop.notActive"
    )

    private static func warningID(_ step: Int) -> Alert.Identifier {
        Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: "loop.notActive.w\(step)")
    }

    static var focusSteps: [(id: Alert.Identifier, minutes: Int)] {
        warningMinutes.enumerated().map { (warningID($0.offset + 1), $0.element) }
            + [(alertID, criticalMinutes)]
    }

    private static var allIDs: [Alert.Identifier] {
        [alertID] + warningMinutes.indices.map { warningID($0 + 1) }
    }

    private var subscriptions = Set<AnyCancellable>()

    init(resolver: Resolver) {
        injectServices(resolver)
        window = HiroLoopReminderWindow(defaults: .standard)
        let manualChanged = window.setManualTempBasal(apsManager.isManualTempBasal, at: now())
        suspended = apsManager.isSuspended
        // No successful loop yet: start only this reminder's local window now.
        lastLoopDate = window.anchor(lastSuccess: apsManager.lastLoopDate) == .distantPast ? now() : apsManager.lastLoopDate
        lastDosingMode = settingsManager.settings.dosingMode
        hasLoopAnchor = true
        subscribe(to: apsManager.lastLoopDateSubject.eraseToAnyPublisher())
        subscribe(to: HiroLoopReminderPreferences.shared.$enabled.eraseToAnyPublisher())
        subscribe(toManualBasal: deviceDataManager.manualTempBasal.receive(on: DispatchQueue.main).eraseToAnyPublisher())
        subscribe(toSuspended: deviceDataManager.suspended.receive(on: DispatchQueue.main).eraseToAnyPublisher())
        broadcaster.register(SnoozeObserver.self, observer: self)
        broadcaster.register(SettingsObserver.self, observer: self)

        let initialActions: AlertActions = alarmLock.withLock {
            var actions = AlertActions()
            if !expectsAutomaticDosingLocked {
                appendRetractAll(into: &actions)
            } else if manualChanged {
                appendReschedule(into: &actions)
            }
            return actions
        }
        apply(initialActions)

        for name in [
            UIApplication.protectedDataDidBecomeAvailableNotification,
            UIApplication.didBecomeActiveNotification,
            HiroQuietMode.changedNotification
        ] {
            Foundation.NotificationCenter.default.publisher(for: name).receive(on: DispatchQueue.main)
                .sink { [weak self] _ in self?.requestReconciliation() }.store(in: &subscriptions)
        }
        DispatchQueue.main.async { [weak self] in self?.requestReconciliation() }
    }

    /// Publisher-only seam for tests.
    init(
        loopDates: AnyPublisher<Date, Never>,
        trioAlertManager: TrioAlertManager,
        remindersEnabled: AnyPublisher<Bool, Never> = Just(true).eraseToAnyPublisher(),
        manualTempBasal: AnyPublisher<Bool, Never> = Empty().eraseToAnyPublisher(),
        suspended: AnyPublisher<Bool, Never> = Empty().eraseToAnyPublisher(),
        window: HiroLoopReminderWindow = HiroLoopReminderWindow(),
        now: @escaping () -> Date = Date.init,
        initialLoopDate: Date? = nil
    ) {
        self.trioAlertManager = trioAlertManager
        self.window = window
        self.now = now
        if let initialLoopDate {
            lastLoopDate = initialLoopDate
            hasLoopAnchor = true
        }
        subscribe(to: loopDates)
        subscribe(to: remindersEnabled)
        subscribe(toManualBasal: manualTempBasal)
        subscribe(toSuspended: suspended)
    }

    private func subscribe(to loopDates: AnyPublisher<Date, Never>) {
        loopDates
            .sink { [weak self] date in
                guard let self else { return }
                let actions: AlertActions = self.alarmLock.withLock {
                    self.lastLoopDate = date
                    self.hasLoopAnchor = true
                    var actions = AlertActions()
                    self.appendReschedule(into: &actions)
                    return actions
                }
                self.apply(actions)
            }
            .store(in: &subscriptions)
    }

    private func subscribe(to enabled: AnyPublisher<Bool, Never>) {
        enabled.removeDuplicates().sink { [weak self] value in
            guard let self else { return }
            let actions: AlertActions = self.alarmLock.withLock {
                let previous = self.remindersEnabled
                let initialized = self.hasReceivedPreference
                self.remindersEnabled = value
                self.hasReceivedPreference = true
                var actions = AlertActions()
                if !value {
                    self.appendRetractAll(into: &actions)
                } else if initialized, !previous, self.hasLoopAnchor {
                    self.appendReschedule(includeOverdue: true, into: &actions)
                }
                return actions
            }
            self.apply(actions)
        }.store(in: &subscriptions)
    }

    private var expectsAutomaticDosingLocked: Bool {
        let mode = settingsManager?.settings.dosingMode ?? lastDosingMode
        return mode?.automation != AutomationLevel.off && !window.manualActive && !suspended
    }

    private func subscribe(toManualBasal publisher: AnyPublisher<Bool, Never>) {
        publisher.sink { [weak self] active in
            guard let self else { return }
            var recordedOutcome: String?
            let actions: AlertActions = self.alarmLock.withLock {
                guard self.window.setManualTempBasal(active, at: self.now()) else { return AlertActions() }
                recordedOutcome = active ? "paused" : "resumed"
                var actions = AlertActions()
                if active { self.appendRetractAll(into: &actions) }
                else { self.appendReschedule(into: &actions) }
                return actions
            }
            self.apply(actions)
            if let recordedOutcome {
                DiagnosticEventStore.shared.record(feature: "loop", stage: "reminder", outcome: recordedOutcome)
            }
        }.store(in: &subscriptions)
    }

    private func subscribe(toSuspended publisher: AnyPublisher<Bool, Never>) {
        publisher.sink { [weak self] value in
            guard let self else { return }
            let actions: AlertActions = self.alarmLock.withLock {
                guard value != self.suspended else { return AlertActions() }
                self.suspended = value
                var actions = AlertActions()
                if value {
                    self.appendRetractAll(into: &actions)
                } else if !self.window.manualActive {
                    self.window.beginRecovery(at: self.now())
                    self.appendReschedule(into: &actions)
                }
                return actions
            }
            self.apply(actions)
        }.store(in: &subscriptions)
    }

    private func requestReconciliation() {
        let anchor: Date? = alarmLock.withLock { () -> Date? in
            guard !reconciliationInFlight, hasLoopAnchor, window.hasRecoveryWindow,
                  remindersEnabled, expectsAutomaticDosingLocked else { return nil }
            reconciliationInFlight = true
            return window.anchor(lastSuccess: lastLoopDate)
        }
        guard let anchor else { return }
        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { self.alarmLock.withLock { self.reconciliationInFlight = false } }
            let center = UNUserNotificationCenter.current()
            let requests = await center.pendingNotificationRequests()
            for note in await center.deliveredNotifications() {
                HiroAlertJournal.shared.observedNotification(note)
            }
            guard !HiroAlertJournal.shared.unavailable else { return }
            let journal = HiroAlertJournal.shared.recent()
            var pending: [String: Date] = [:]
            for request in requests {
                let nextDate: Date?
                if let interval = request.trigger as? UNTimeIntervalNotificationTrigger {
                    nextDate = interval.nextTriggerDate()
                } else if let calendar = request.trigger as? UNCalendarNotificationTrigger {
                    nextDate = calendar.nextTriggerDate()
                } else {
                    nextDate = nil
                }
                if let date = nextDate {
                    pending[request.identifier] = date
                } else if let raw = request.content.userInfo[HiroAlertJournal.occurrenceKey] as? String,
                          let occurrence = UUID(uuidString: raw),
                          let entry = journal.first(where: { $0.id == occurrence }) {
                    pending[request.identifier] = entry.scheduledFor ?? entry.issuedAt
                }
            }
            let scheduledAlarmIDs = CriticalAlertAlarmScheduler.shared.scheduledAlarmIDs() ?? []
            if !scheduledAlarmIDs.isEmpty {
                let now = self.now()
                for (stepID, stepMinutes) in Self.focusSteps where pending[stepID.value] == nil {
                    guard scheduledAlarmIDs.contains(CriticalAlertAlarmScheduler.alarmID(for: stepID)) else { continue }
                    let expectedDeadline = anchor.addingTimeInterval(TimeInterval(stepMinutes * 60))
                    let fireDate = CriticalAlertAlarmScheduler.shared.scheduledFireDate(for: stepID)
                        ?? journal.first {
                            $0.source == stepID.managerIdentifier && $0.kind == stepID.alertIdentifier &&
                                $0.resolvedAt == nil && $0.acknowledgedAt == nil && $0.systemScheduledAt != nil
                        }.flatMap { $0.scheduledFor ?? $0.issuedAt }
                    guard let fireDate, fireDate > now else { continue }
                    let delta = expectedDeadline.timeIntervalSince(fireDate)
                    let matchesExact = abs(delta) < 2
                    let matchesReused = HiroAlarmReschedulePolicy.isRollingLoopEscalation(stepID)
                        && delta >= 0 && delta <= 15 * 60
                    if matchesExact || matchesReused {
                        pending[stepID.value] = expectedDeadline
                    }
                }
            }
            self.reconcileReminders(pending: pending, journal: journal, expectedAnchor: anchor)
        }
    }

    func reconcileReminders(pending: [String: Date], journal: [JournalAlert], expectedAnchor: Date) {
        let actions: AlertActions = alarmLock.withLock {
            guard hasLoopAnchor, window.hasRecoveryWindow, remindersEnabled, expectsAutomaticDosingLocked,
                  window.anchor(lastSuccess: lastLoopDate) == expectedAnchor else { return AlertActions() }
            let now = self.now()
            let minutes = Self.warningMinutes + [Self.criticalMinutes]
            let latestDue = minutes.lastIndex { expectedAnchor.addingTimeInterval(Double($0 * 60)) <= now }
            var actions = AlertActions()
            for (index, step) in minutes.enumerated() {
                let identifier = index == Self.warningMinutes.count ? Self.alertID : Self.warningID(index + 1)
                let deadline = expectedAnchor.addingTimeInterval(Double(step * 60))
                let installed = pending[identifier.value].map { abs($0.timeIntervalSince(deadline)) < 2 } ?? false
                let observed = journal.contains {
                    $0.source == identifier.managerIdentifier && $0.kind == identifier.alertIdentifier &&
                        abs(($0.scheduledFor ?? $0.issuedAt).timeIntervalSince(deadline)) < 2 &&
                        ($0.acknowledgedAt != nil || $0.deliveredAt != nil || $0.triggeredAt != nil)
                }
                let obsoletePastStep = deadline <= now && index != latestDue
                if pending[identifier.value] != nil, !installed || observed || obsoletePastStep {
                    actions.retracts.append(identifier)
                }
                guard !observed, !installed, !obsoletePastStep else { continue }
                if let alert = makeIssueAlertLocked(
                    identifier: identifier,
                    after: step,
                    level: index == Self.warningMinutes.count ? .critical : .timeSensitive,
                    now: now,
                    allowOverdue: true
                ) {
                    actions.issues.append(alert)
                }
            }
            return actions
        }
        apply(actions)
    }

    private func appendRetractAll(into actions: inout AlertActions) {
        actions.retracts.append(contentsOf: Self.allIDs)
    }

    private func appendReschedule(includeOverdue: Bool = false, into actions: inout AlertActions) {
        appendRetractAll(into: &actions)
        guard hasLoopAnchor, remindersEnabled, expectsAutomaticDosingLocked else { return }

        let now = self.now()
        for (index, minutes) in Self.warningMinutes.enumerated() {
            if let alert = makeIssueAlertLocked(identifier: Self.warningID(index + 1), after: minutes, level: .timeSensitive, now: now) {
                actions.issues.append(alert)
            }
        }
        if let critical = makeIssueAlertLocked(identifier: Self.alertID, after: Self.criticalMinutes, level: .critical, now: now) {
            actions.issues.append(critical)
        }
        if includeOverdue {
            let elapsedMinutes = now.timeIntervalSince(window.anchor(lastSuccess: lastLoopDate)) / 60
            if elapsedMinutes >= Double(Self.criticalMinutes) {
                if let overdue = makeIssueAlertLocked(identifier: Self.alertID, after: Self.criticalMinutes, level: .critical, now: now, allowOverdue: true) {
                    actions.issues.append(overdue)
                }
            } else if let index = Self.warningMinutes.lastIndex(where: { Double($0) <= elapsedMinutes }) {
                if let overdue = makeIssueAlertLocked(identifier: Self.warningID(index + 1), after: Self.warningMinutes[index], level: .timeSensitive, now: now, allowOverdue: true) {
                    actions.issues.append(overdue)
                }
            }
        }
    }

    private func makeIssueAlertLocked(
        identifier: Alert.Identifier,
        after minutes: Int,
        level: Alert.InterruptionLevel,
        now: Date,
        allowOverdue: Bool = false
    ) -> Alert? {
        let fireDate = window.anchor(lastSuccess: lastLoopDate).addingTimeInterval(TimeInterval(minutes * 60))
        guard fireDate > now || allowOverdue else { return nil }
        return Self.makeAlert(identifier: identifier, minutes: minutes, level: level, fireDate: fireDate, now: now)
    }

    private static func makeAlert(
        identifier: Alert.Identifier,
        minutes: Int,
        level: Alert.InterruptionLevel,
        fireDate: Date,
        now: Date
    ) -> Alert {
        let remaining = fireDate.timeIntervalSince(now)
        let content = Alert.Content(
            title: String(localized: "Loop Execution Overdue"),
            body: String(
                format: String(localized: "Last loop was more than %d min ago"),
                minutes
            ),
            acknowledgeActionButtonLabel: String(localized: "OK")
        )
        return Alert(
            identifier: identifier,
            foregroundContent: content,
            backgroundContent: content,
            trigger: remaining > 0 ? .delayed(interval: remaining) : .immediate,
            interruptionLevel: level,
            sound: .sound(name: "honk.caf"),
            metadata: [HiroLoopReminderWindow.deadlineMetadataKey: .init(fireDate.timeIntervalSince1970)]
        )
    }

    private func apply(_ actions: AlertActions) {
        for identifier in actions.retracts {
            trioAlertManager.retractAlert(identifier: identifier)
        }
        for alert in actions.issues {
            trioAlertManager.issueAlert(alert)
        }
    }
}

extension NotLoopingMonitor: SnoozeObserver {
    /// A snooze clears pending non-critical notifications wholesale, so re-arm the warning steps from the same anchor.
    @MainActor func snoozeDidChange(_: Date) {
        let actions: AlertActions = alarmLock.withLock {
            guard remindersEnabled, hasLoopAnchor, expectsAutomaticDosingLocked else { return AlertActions() }
            let now = self.now()
            var actions = AlertActions()
            for (index, minutes) in Self.warningMinutes.enumerated() {
                if let alert = makeIssueAlertLocked(identifier: Self.warningID(index + 1), after: minutes, level: .timeSensitive, now: now) {
                    actions.issues.append(alert)
                }
            }
            return actions
        }
        apply(actions)
    }
}

extension NotLoopingMonitor: SettingsObserver {
    func settingsDidChange(_ settings: TrioSettings) {
        let actions: AlertActions = alarmLock.withLock {
            let previous = lastDosingMode
            lastDosingMode = settings.dosingMode
            guard let previous, previous != settings.dosingMode else { return AlertActions() }
            var actions = AlertActions()
            if settings.dosingMode.automation == .off {
                appendRetractAll(into: &actions)
            } else if previous.automation == .off, remindersEnabled, hasLoopAnchor {
                appendReschedule(includeOverdue: true, into: &actions)
            }
            return actions
        }
        apply(actions)
    }
}
