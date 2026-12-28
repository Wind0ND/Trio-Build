import BackgroundKeepAliveKit
import Combine
import Foundation
import HiroCore
import LoopKit
import PrivacyKit
import Swinject
import UIKit
import UserNotifications

extension LoopKit.Alert {
    /// Critical alerts pierce the snooze/mute window, and so does the meal-time reminder: the
    /// user armed it explicitly, so a snooze started before arming must not swallow it. Shared by
    /// every snooze/mute gate (`issueAlert`, the modal scheduler's fire timer, the snooze-clear
    /// paths, and cold-start replay) so they can't drift out of sync with each other.
    static func piercesSnooze(level: InterruptionLevel, identifier: Identifier) -> Bool {
        level == .critical || identifier == .mealTimeReminderEat
    }

    var piercesSnooze: Bool { Self.piercesSnooze(level: interruptionLevel, identifier: identifier) }
}

protocol TrioAlertManager: AnyObject {
    func issueAlert(_ alert: Alert)
    func retractAlert(identifier: Alert.Identifier)
    /// Re-presents unacknowledged history alerts after a cold start — the
    /// in-app presentation state dies with the process, but the history
    /// entry and the OS-side notifications survive.
    func replayUnacknowledgedAlerts()

    func register(responder: AlertResponder, for managerIdentifier: String)
    func register(soundVendor: AlertSoundVendor, for managerIdentifier: String)
    func unregister(managerIdentifier: String)

    func handleAcknowledgement(identifier: Alert.Identifier)
    @MainActor func handleNotificationResponse(_ response: UNNotificationResponse)
    @MainActor func handleWatchSnooze(_ request: AlertNotificationSnooze)
    func acknowledgeAllOutstanding()
    /// Canonical snooze entry point used by every snooze surface:
    /// Snooze module, phone UN action, watch UN action, in-app banner.
    /// Persists snoozeUntilDate, mutes AlertMuter, clears any pending
    /// non-critical UNs, broadcasts `SnoozeObserver`.
    @MainActor func applySnooze(for duration: TimeInterval) async
    /// Activates or ends time-bounded Emergency Quiet Mode (exam/meeting silence across all alerts).
    @MainActor func applyQuietMode(for duration: TimeInterval) async
    /// Removes pending + already-delivered non-critical user notifications
    /// posted via the new alert pipeline. Used internally when a snooze
    /// begins so previously-scheduled delayed alerts (e.g. not-looping)
    /// don't fire during the snooze window. Critical UNs are left in
    /// place — they pierce snooze by design.
    func clearPendingNonCriticalNotifications()

    var muter: AlertMuter { get }
    var modalScheduler: TrioModalAlertScheduler { get }

    func soundURL(for alert: Alert) -> URL?
}

extension TrioAlertManager {
    @MainActor func applyQuietMode(for _: TimeInterval) async {}
}

final class BaseTrioAlertManager: TrioAlertManager, Injectable, HiroDeliveryConfirmationResolving {
    private struct WeakRef {
        weak var ref: AnyObject?
    }

    static let managerIdentifier = "Trio"
    static let soundsDirectoryName = "Sounds"

    @Injected() private var alertHistoryStorage: AlertHistoryStorage!
    @Injected() private var broadcaster: Broadcaster!

    let muter: AlertMuter
    private var throttler = HiroAlertThrottle()
    private let soundLoader: AlertSoundLoader
    /// Created lazily on first main-actor access. `CriticalAlertAudioPlayer`
    /// is `@MainActor` (its `MPVolumeView` + `Timer` members require main),
    /// but `BaseTrioAlertManager.init` runs on the Swinject resolve thread.
    @MainActor private var criticalAudioPlayer: CriticalAlertAudioPlayer?
    /// Owns fallback interruption recovery; unrelated acknowledgements leave playback alone.
    @MainActor private var criticalAudioState = HiroLowGlucoseAudioRecovery()
    /// Preferred audible channel on iOS 26+. Falls back to `criticalAudioPlayer`
    /// when AlarmKit is unavailable or the user hasn't authorized it.
    @MainActor private var alarmScheduler: CriticalAlertAlarmScheduler { .shared }
    @MainActor private var delayedAlarmOccurrences: [Alert.Identifier: String] = [:]
    @MainActor private var quietModeExpiryTask: Task<Void, Never>?
    private var lastQuietJournalByAlert: [Alert.Identifier: Date] = [:]

    let modalScheduler: TrioModalAlertScheduler
    private let userNotificationScheduler: TrioUserNotificationAlertScheduler

    private let queue = DispatchQueue(label: "BaseTrioAlertManager.queue")
    // Retraction and replacement use the same identifier. Keep occurrence
    // validation and its acknowledgement together across producer queues.
    private let stateLock = NSLock()
    private var responders: [String: WeakRef] = [:]
    private var soundVendors: [String: WeakRef] = [:]
    private var liveAlerts: [Alert.Identifier: Alert] = [:]

    init(resolver: Resolver) {
        muter = AlertMuter()
        let soundsRoot = FileManager.default
            .urls(for: .libraryDirectory, in: .userDomainMask)
            .last!
            .appendingPathComponent(Self.soundsDirectoryName, isDirectory: true)
        soundLoader = AlertSoundLoader(destination: soundsRoot)
        modalScheduler = TrioModalAlertScheduler()
        userNotificationScheduler = TrioUserNotificationAlertScheduler(
            notificationCenter: UNUserNotificationCenter.current()
        )
        injectServices(resolver)
        modalScheduler.responder = self
        // Rehydrate the in-memory mute window from the persisted snoozeUntilDate
        // so a force-quit + relaunch during an active snooze still suppresses
        // non-critical alerts until the originally-chosen end time.
        let persistedSnoozeUntil = UserDefaults.standard
            .object(forKey: "UserNotificationsManager.snoozeUntilDate") as? Date
        if let until = persistedSnoozeUntil, until > Date() {
            muter.mute(for: until.timeIntervalSinceNow)
        }

        // AlarmKit's Stop button runs an AppIntent in a fresh process slice
        // with no reference to this manager, so it routes through the shared
        // bridge. Register here; taps queued before this point are flushed.
        Task { @MainActor [weak self] in
            // Start observing system alarms, including ones scheduled before launch.
            _ = CriticalAlertAlarmScheduler.shared
            CriticalAlertAcknowledgementBridge.shared.setHandler { identifier, occurrence in
                self?.handleAlarmStop(identifier: identifier, occurrence: occurrence)
            }
            if let until = HiroQuietMode.shared.untilDate() {
                self?.scheduleQuietModeExpiryReconciliation(until: until)
            }
        }

        // iOS doesn't fire `didReceive` on swipe for critical UNs, so we
        // can't rely on the callback for alerts that override Silence & DnD.
        // On foreground, mirror iOS: any banner whose UN is no longer in the
        // delivered list gets hidden, and actively ringing non-protected audio
        // stops immediately since the user has opened the app.
        Foundation.NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAppDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    @objc private func handleAppDidBecomeActive() {
        reconcileBannersWithDeliveredNotifications()
        Task { @MainActor [weak self] in
            self?.silenceActiveAudioOnForegroundEntry()
        }
    }

    /// When the user unlocks the phone and brings Trio to foreground while an alert
    /// is already ringing via `CriticalAlertAudioPlayer`, silence the sound/vibration
    /// immediately instead of forcing a trip to Notification Center.
    /// Medtrum protected short-temp alarms stay exempt for hardware safety.
    @MainActor private func silenceActiveAudioOnForegroundEntry() {
        guard criticalAudioPlayer?.isActiveOrPending == true else { return }
        let current = criticalAudioState.current
        if let current,
           HiroAlarmControls.isProtectedShortTemp(
               manager: current.managerIdentifier,
               identifier: current.alertIdentifier
           )
        {
            return
        }
        criticalAudioState.clearAll()
        criticalAudioPlayer?.stop()
        modalScheduler.setActiveRingingTitle(nil)
        if let current {
            let identifier = Alert.Identifier(
                managerIdentifier: current.managerIdentifier,
                alertIdentifier: current.alertIdentifier
            )
            HiroAlarmControls.shared.pause(
                manager: current.managerIdentifier,
                identifier: current.alertIdentifier,
                now: Date()
            )
            modalScheduler.unschedule(identifier: identifier)
            userNotificationScheduler.unschedule(identifier: identifier)
            info(.alerts, "Silenced active alert audio on foreground entry for \(identifier.value)")
        }
    }

    @objc private func reconcileBannersWithDeliveredNotifications() {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { [weak self] settings in
            // Without authorization nothing is ever "delivered", so a missing
            // notification carries no dismissal signal — bail entirely.
            guard settings.authorizationStatus == .authorized else { return }
            center.getDeliveredNotifications { delivered in
                center.getPendingNotificationRequests { pending in
                    guard let self else { return }
                    // Delivered ∪ pending — a replayed .delayed banner may fire
                    // moments before its OS notification moves pending→delivered.
                    let knownIDs = Set(
                        (delivered.map(\.request) + pending).compactMap { request -> Alert.Identifier? in
                            let userInfo = request.content.userInfo
                            guard
                                let managerId = userInfo[AlertUserInfoKey.managerIdentifier.rawValue] as? String,
                                let alertId = userInfo[AlertUserInfoKey.alertIdentifier.rawValue] as? String
                            else { return nil }
                            return Alert.Identifier(managerIdentifier: managerId, alertIdentifier: alertId)
                        }
                    )
                    DispatchQueue.main.async {
                        let stale = self.modalScheduler.active
                            .map(\.identifier)
                            .filter { !knownIDs.contains($0) }
                        for identifier in stale {
                            // Missing UN delivery is not explicit confirmation of a sustained low alarm.
                            if HiroLowGlucoseAlarmPolicy.isCurrentLow(managerIdentifier: identifier.managerIdentifier,
                                                                    alertIdentifier: identifier.alertIdentifier) { continue }
                            // A viewed notification disappears too. Absence is not a Stop action.
                            self.modalScheduler.unschedule(identifier: identifier)
                        }
                    }
                }
            }
        }
    }

    /// Falls back to in-process AVAudioPlayer for `.critical` alerts on
    /// builds without the Critical Alerts entitlement. iOS silently
    /// downgrades `.criticalSoundNamed` and `.defaultCritical` to a regular
    /// notification without the entitlement, which DnD / silent switch /
    /// Focus modes then mute — dangerous for an overnight urgent-low.
    /// `.playback` audio session bypasses those.
    ///
    /// Called on an actual fire. A delayed alarm already owned by AlarmKit
    /// needs no second audible channel when its in-app timer also fires.
    private func playCriticalAudioFallbackIfNeeded(_ alert: Alert, presentationAlreadyScheduled: Bool = false) {
        guard alert.hiroOverridesFocus, let soundName = alert.sound?.filename else { return }
        guard !HiroQuietMode.shared.silences(
            manager: alert.identifier.managerIdentifier,
            identifier: alert.identifier.alertIdentifier
        ) else { return }
        let useAlarmKit = HiroAlarmControls.shared.allowsAlarmKit(
            manager: alert.identifier.managerIdentifier,
            identifier: alert.identifier.alertIdentifier
        )
        Task { @MainActor in
            let backgroundLease = CriticalAlertBackgroundLease(name: "Critical Alert AlarmKit Handoff")
            guard self.isCurrentOccurrence(alert) else {
                backgroundLease.end()
                return
            }
            guard useAlarmKit else {
                if !presentationAlreadyScheduled {
                    self.modalScheduler.schedule(alert)
                    self.userNotificationScheduler.schedule(alert, soundURL: self.soundLoader.url(for: alert))
                }
                self.playAudioFallback(soundNamed: soundName, for: alert)
                backgroundLease.end()
                return
            }
            // Provider-owned repeating plans retain their OS repeat/timer contract.
            if case .repeating = alert.trigger {
                let accepted = self.alarmScheduler.scheduleAlarm(for: alert, onScheduled: {
                    Task { @MainActor in backgroundLease.end() }
                }, onScheduleFailure: { [weak self] in
                    defer { Task { @MainActor in backgroundLease.end() } }
                    guard let self, self.isCurrentOccurrence(alert) else { return }
                    self.playAudioFallback(soundNamed: soundName, for: alert)
                })
                if !accepted {
                    self.playAudioFallback(soundNamed: soundName, for: alert)
                    backgroundLease.end()
                }
                return
            }
            if let occurrence = alert.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String,
               self.delayedAlarmOccurrences[alert.identifier] == occurrence {
                backgroundLease.end()
                return
            }
            HiroAlarmHandoff.start(schedule: { success, failure in
                let accepted = self.alarmScheduler.scheduleAlarm(for: alert, onScheduled: success,
                    onScheduleFailure: failure)
                if accepted, let occurrence = alert.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String {
                    self.delayedAlarmOccurrences[alert.identifier] = occurrence
                }
                return accepted
            }, isCurrent: { self.isCurrentOccurrence(alert) }, confirmed: {
                defer { backgroundLease.end() }
                let shouldClear = self.stateLock.withLock { self.isCurrentOccurrenceLocked(alert) }
                guard shouldClear else { return }
                if let raw = alert.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String,
                   let id = UUID(uuidString: raw) { HiroAlertJournal.shared.systemScheduled(id: id) }
                self.modalScheduler.unschedule(identifier: alert.identifier)
                self.userNotificationScheduler.unschedule(identifier: alert.identifier)
            }, fallback: {
                defer { backgroundLease.end() }
                let shouldFallback = self.stateLock.withLock { self.isCurrentOccurrenceLocked(alert) }
                guard shouldFallback else { return }
                self.delayedAlarmOccurrences.removeValue(forKey: alert.identifier)
                if !presentationAlreadyScheduled {
                    self.modalScheduler.schedule(alert)
                    self.userNotificationScheduler.schedule(alert, soundURL: self.soundLoader.url(for: alert))
                }
                self.playAudioFallback(soundNamed: soundName, for: alert)
            })
        }
    }

    private func isCurrentOccurrence(_ alert: Alert) -> Bool {
        stateLock.withLock { isCurrentOccurrenceLocked(alert) }
    }

    private func isCurrentOccurrenceLocked(_ alert: Alert) -> Bool {
        guard let occurrence = alert.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String else { return false }
        return liveAlerts[alert.identifier]?.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String == occurrence
    }

    @MainActor private func armDelayedAlarm(_ alert: Alert, fireDate: Date, occurrence: String, revision: UInt64) {
        guard HiroAlarmControls.shared.allowsAlarmKit(
            manager: alert.identifier.managerIdentifier,
            identifier: alert.identifier.alertIdentifier
        ) else { return }
        guard !HiroQuietMode.shared.silences(
            manager: alert.identifier.managerIdentifier,
            identifier: alert.identifier.alertIdentifier,
            at: fireDate
        ) else { return }
        guard isCurrentOccurrence(alert), fireDate > Date() else { return }
        HiroAlarmHandoff.start(schedule: { success, failure in
            let accepted = self.alarmScheduler.scheduleAlarm(for: alert, at: fireDate,
                onScheduled: success, onScheduleFailure: failure)
            if accepted { self.delayedAlarmOccurrences[alert.identifier] = occurrence }
            return accepted
        }, isCurrent: { self.isCurrentOccurrence(alert) }, confirmed: {
            let shouldClear = self.stateLock.withLock { self.isCurrentOccurrenceLocked(alert) }
            guard shouldClear else { return }
            if let id = UUID(uuidString: occurrence) { HiroAlertJournal.shared.systemScheduled(id: id) }
            self.modalScheduler.unschedule(identifier: alert.identifier)
            PrivacyNotificationLifecycle.removeBackup(identifier: alert.identifier.value,
                revision: revision, center: .current())
        }, fallback: {
            let shouldFallback = self.stateLock.withLock { self.isCurrentOccurrenceLocked(alert) }
            guard shouldFallback else { return }
            self.delayedAlarmOccurrences.removeValue(forKey: alert.identifier)
            // The audible OS backup and its original deadline remain armed.
        })
    }

    @MainActor private func playAudioFallback(soundNamed soundName: String, for alert: Alert) {
        guard let token = (alert.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String).flatMap(UUID.init(uuidString:)) else { return }
        if criticalAudioPlayer == nil {
            let player = CriticalAlertAudioPlayer()
            player.onStopped = { [weak self] in
                self?.modalScheduler.setActiveRingingTitle(nil)
                self?.resumeInterruptedLowAudio()
            }
            criticalAudioPlayer = player
        }
        let identifier = alert.identifier
        criticalAudioState.willPlay(.init(managerIdentifier: identifier.managerIdentifier,
                                         alertIdentifier: identifier.alertIdentifier, token: token))
        let duration = HiroAlarmControls.shared.ringDuration(manager: identifier.managerIdentifier,
            identifier: identifier.alertIdentifier)
        criticalAudioPlayer?.onTimedStop = {
            HiroAlarmControls.shared.pause(manager: identifier.managerIdentifier, identifier: identifier.alertIdentifier, now: Date())
        }
        let title = alert.foregroundContent?.title ?? alert.backgroundContent.title
        modalScheduler.setActiveRingingTitle(title)
        criticalAudioPlayer?.play(soundNamed: soundName, duration: duration)
    }

    @MainActor private func stopCriticalAudio(for identifier: Alert.Identifier) {
        guard let current = criticalAudioState.current,
              current.managerIdentifier == identifier.managerIdentifier,
              current.alertIdentifier == identifier.alertIdentifier else { return }
        criticalAudioPlayer?.stop()
        modalScheduler.setActiveRingingTitle(nil)
    }

    @MainActor private func resumeInterruptedLowAudio() {
        guard let interrupted = criticalAudioState.finished(),
              !HiroLowGlucoseAlarmPolicy.shared.isPaused(at: Date()) else { return }
        let identifier = Alert.Identifier(managerIdentifier: interrupted.managerIdentifier, alertIdentifier: interrupted.alertIdentifier)
        guard let alert = stateLock.withLock({ liveAlerts[identifier] }),
              HiroLowGlucoseAlarmPolicy.acceptsStop(
                occurrence: alert.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String, current: interrupted.token
              ) else { return }
        playCriticalAudioFallbackIfNeeded(alert, presentationAlreadyScheduled: true)
    }

    // MARK: - Issue / Retract

    func issueAlert(_ original: Alert) {
        stateLock.lock()
        defer { stateLock.unlock() }
        let now = Date()
        if HiroLowGlucoseAlarmPolicy.isCurrentLow(managerIdentifier: original.identifier.managerIdentifier,
                                                 alertIdentifier: original.identifier.alertIdentifier),
           HiroLowGlucoseAlarmPolicy.shared.isPaused(at: now) {
            debug(.alerts, "Current-low alert suppressed by the shared acknowledgement pause")
            return
        }
        var alert = Self.normalizedLoopReminder(original, at: now)
        if alert.identifier == HiroPumpDeliveryConfirmation.identifier,
           let pump = alert.metadata?[HiroDeliveryConfirmationWindow.markerKey]?.wrapped as? String {
            do {
                let observedAt = (alert.metadata?[HiroPumpDeliveryConfirmation.observedAtKey]?.wrapped as? Double)
                    .map(Date.init(timeIntervalSince1970:)) ?? now
                let episode = try HiroDeliveryConfirmationWindow.shared.begin(pump: pump, now: min(observedAt, now))
                // Duplicates keep the original OS request and its deadline.
                if liveAlerts[alert.identifier]?.metadata?[HiroDeliveryConfirmationWindow.markerKey]?.wrapped as? String == pump {
                    return
                }
                alert = HiroPumpDeliveryConfirmation.replacingTrigger(alert, deadline: episode.deadline, now: now)
                info(.alerts, "Delivery result unconfirmed; fixed confirmation deadline \(episode.deadline)")
            } catch {
                warning(.alerts, "Delivery confirmation window unavailable; alerting immediately", error: error)
            }
        }
        let fireDate: Date
        switch alert.trigger {
        case .immediate: fireDate = now
        case let .delayed(interval),
             let .repeating(interval): fireDate = now.addingTimeInterval(interval)
        }

        // Catalog-known alerts (pump, CGM lifecycle, Trio algorithm) get the
        // user's Device Alarms tier config applied — tone, Play Sound,
        // Override Silence & Focus, day/night window. Everything else
        // (Trio-internal glucose, owned by `GlucoseAlertCoordinator`) is
        // passed through with the level and sound its producer chose.
        var effective: Alert
        var focusOverride: Bool?
        let isNight = GlucoseAlertsStore.shared.configuration.isNight(at: fireDate)
        if let entry = AlertCatalogRegistry.lookup(alert.identifier) {
            // Tier comes from the catalog, never from the post-override
            // level: a Time-Sensitive alarm with "Override Silence & Focus"
            // on still snoozes and configures as Time-Sensitive.
            guard let tier = DeviceAlertSeverity(level: entry.interruptionLevel) else { return }

            // Per-tier snooze. Critical tier ignores snooze.
            if tier != .critical, DeviceAlertsStore.shared.isTierSnoozed(tier, at: fireDate) {
                debug(.alerts, "Alert \(alert.identifier.value) dropped, tier \(tier) snoozed")
                return
            }
            // nil = every variant in the tier disabled, user opted out.
            guard let config = DeviceAlertsStore.shared.config(for: tier, at: fireDate, isNight: isNight) else {
                debug(.alerts, "Alert \(alert.identifier.value) dropped, all variants in tier \(tier) disabled")
                return
            }
            effective = Self.applyDeviceSeverityConfig(config, entry: entry, to: alert)
            focusOverride = HiroAlarmControls.shared.focusOverride(event: AlertCatalogRegistry.focusID(for: entry), isNight: isNight)
        } else {
            effective = alert
            let id = alert.identifier
            let family = HiroAlarmControls.family(manager: id.managerIdentifier, identifier: id.alertIdentifier)
            if !HiroAlarmControls.isGlucose(family), family != .meal,
               !HiroAlarmControls.isProtectedShortTemp(manager: id.managerIdentifier, identifier: id.alertIdentifier) {
                focusOverride = HiroAlarmControls.shared.focusOverride(event: "uncatalogued." + family.rawValue, isNight: isNight)
            }
        }

        // Emergency Quiet Mode (exam/meeting override) suppresses all routine and critical
        // alerts cleanly until expiry without advancing the repeat throttler, while keeping
        // a silent resolved entry in Alert History for immediate events.
        if HiroQuietMode.shared.silences(
            manager: effective.identifier.managerIdentifier,
            identifier: effective.identifier.alertIdentifier,
            at: fireDate
        ) {
            debug(.alerts, "Alert \(effective.identifier.value) silenced by Emergency Quiet Mode")
            if case .immediate = effective.trigger {
                let lastLogged = lastQuietJournalByAlert[effective.identifier] ?? .distantPast
                if now.timeIntervalSince(lastLogged) >= 5 * 60 {
                    lastQuietJournalByAlert[effective.identifier] = now
                    let occurrence = UUID()
                    HiroAlertJournal.shared.issue(JournalAlert(
                        id: occurrence,
                        source: effective.identifier.managerIdentifier,
                        kind: effective.identifier.alertIdentifier,
                        title: effective.foregroundContent?.title ?? effective.backgroundContent.title,
                        body: effective.foregroundContent?.body ?? effective.backgroundContent.body,
                        issuedAt: now
                    ))
                    HiroAlertJournal.shared.resolve(id: occurrence)
                }
            }
            return
        }

        // Everything that doesn't pierce the snooze/mute window is suppressed entirely while
        // muted (no modal, no UN sound, no critical audio fallback).
        let piercesSnooze = effective.piercesSnooze
        if !piercesSnooze, muter.shouldMute(at: fireDate) {
            debug(.alerts, "Alert \(effective.identifier.value) muted, snooze window active")
            return
        }
        guard throttler.admit(manager: effective.identifier.managerIdentifier,
                              identifier: effective.identifier.alertIdentifier, now: now) else {
            debug(.alerts, "Alert \(effective.identifier.value) throttled")
            return
        }
        info(.alerts, "Alert \(effective.identifier.value) issued, level \(effective.interruptionLevel)")
        if effective.identifier.managerIdentifier == Self.managerIdentifier {
            HiroHighRepeatPolicy.accepted(effective.identifier.alertIdentifier, at: now)
        }
        var metadata = effective.metadata ?? [:]
        let occurrence = UUID()
        metadata[HiroAlertJournal.occurrenceKey] = .init(occurrence.uuidString)
        if let focusOverride { metadata[Alert.hiroFocusKey] = .init(focusOverride) }
        // Apply after device overrides. Keep the occurrence and visual delivery, skip audible handoff.
        let silent = HiroAlarmControls.shared.isSilent(effective.identifier)
        effective = Alert(identifier: effective.identifier, foregroundContent: effective.foregroundContent,
                          backgroundContent: effective.backgroundContent, trigger: effective.trigger,
                          interruptionLevel: effective.interruptionLevel, sound: silent ? nil : effective.sound,
                          metadata: metadata, categoryIdentifier: effective.categoryIdentifier)
        let tracked = effective
        liveAlerts[tracked.identifier] = tracked
        recordIssued(effective)

        let soundURL = soundLoader.url(for: effective)
        let criticalTone = effective.hiroUsesAlarm
        var handleFailure: (() -> Void)?
        if tracked.identifier == HiroPumpDeliveryConfirmation.identifier,
           tracked.metadata?[HiroDeliveryConfirmationWindow.markerKey] != nil {
            handleFailure = { [weak self] in self?.confirmationSchedulingFailed(tracked) }
        }
        switch effective.trigger {
        case .immediate:
            HiroAlertJournal.shared.triggered(id: occurrence)
            modalScheduler.schedule(effective)
            userNotificationScheduler.schedule(effective, soundURL: soundURL, onFailure: handleFailure)
            if criticalTone {
                playCriticalAudioFallbackIfNeeded(effective, presentationAlreadyScheduled: true)
            }
        case .delayed where criticalTone:
            modalScheduler.schedule(effective)
            // Arm an audible OS notification first. Only a successful AlarmKit
            // submission can take over its sound, and both target the same date.
            userNotificationScheduler.schedule(tracked, soundURL: soundURL, onFailure: handleFailure) { [weak self] revision in
                Task { @MainActor in self?.armDelayedAlarm(tracked, fireDate: fireDate, occurrence: occurrence.uuidString, revision: revision) }
            }
        default:
            modalScheduler.schedule(effective)
            userNotificationScheduler.schedule(effective, soundURL: soundURL, onFailure: handleFailure)
        }
    }

    /// Overlays the user's Device Alarms tier config onto a catalog-known
    /// alert. Plugins issue their alerts without a sound, so this is what
    /// gives a pump/CGM alarm the tone the user picked — and what engages
    /// `CriticalAlertAudioPlayer`, which needs a filename to play.
    /// Static so tests can exercise it without the Swinject graph.
    static func applyDeviceSeverityConfig(
        _ config: DeviceAlertSeverityConfig,
        entry: Alert.CatalogEntry,
        to alert: Alert
    ) -> Alert {
        Alert(
            identifier: alert.identifier,
            foregroundContent: alert.foregroundContent,
            backgroundContent: alert.backgroundContent,
            trigger: alert.trigger,
            // Escalate only — the catalog level is the floor, so the override
            // toggle can't demote a Critical alarm or promote a Normal one
            // past what the catalog says it is.
            interruptionLevel: config.overridesSilenceAndDND ? .critical : entry.interruptionLevel,
            sound: config.playsSound ? .sound(name: config.soundFilename) : nil,
            metadata: alert.metadata,
            categoryIdentifier: alert.categoryIdentifier
        )
    }

    private func confirmationSchedulingFailed(_ original: Alert) {
        let immediate: Alert? = stateLock.withLock {
            guard original.identifier == HiroPumpDeliveryConfirmation.identifier,
                  isCurrentOccurrenceLocked(original),
                  let pump = original.metadata?[HiroDeliveryConfirmationWindow.markerKey]?.wrapped as? String else { return nil }
            do { try HiroDeliveryConfirmationWindow.shared.endWaiting(pump: pump, now: Date()) }
            catch { warning(.alerts, "Could not persist immediate delivery alert deadline", error: error) }
            let alert = HiroPumpDeliveryConfirmation.replacingTrigger(original, deadline: Date(), now: Date())
            liveAlerts[alert.identifier] = alert
            modalScheduler.unschedule(identifier: alert.identifier)
            if !alert.hiroUsesAlarm {
                modalScheduler.schedule(alert)
                userNotificationScheduler.schedule(alert, soundURL: soundLoader.url(for: alert))
            }
            return alert
        }
        guard let immediate else { return }
        warning(.alerts, "OS confirmation notification failed; delivery uncertainty alerting immediately")
        playCriticalAudioFallbackIfNeeded(immediate)
    }

    func resolveDeliveryConfirmation(pump: String, confirmedAt: Date, deliveryIsUncertain: Bool) {
        let resolved: Bool = stateLock.withLock {
            do {
                guard try HiroDeliveryConfirmationWindow.shared.resolve(pump: pump, confirmedAt: confirmedAt,
                    deliveryIsUncertain: deliveryIsUncertain) else { return false }
                info(.alerts, "Fresh pump delivery confirmation received; retracting uncertainty alert")
                retractAlertLocked(identifier: HiroPumpDeliveryConfirmation.identifier)
                return true
            } catch {
                warning(.alerts, "Could not resolve persisted delivery confirmation window", error: error)
                return false
            }
        }
        if resolved {
            Foundation.NotificationCenter.default.post(name: HiroPumpDeliveryConfirmation.resolvedNotification, object: nil)
        }
    }

    func retractAlert(identifier: Alert.Identifier) {
        stateLock.withLock {
            retractAlertLocked(identifier: identifier)
        }
    }

    private func retractAlertLocked(identifier: Alert.Identifier) {
        if identifier == HiroPumpDeliveryConfirmation.identifier {
            HiroDeliveryConfirmationWindow.shared.clear()
        }
        HiroAlertJournal.shared.resolve(source: identifier.managerIdentifier, kind: identifier.alertIdentifier)
        liveAlerts.removeValue(forKey: identifier)
        modalScheduler.unschedule(identifier: identifier)
        userNotificationScheduler.unschedule(identifier: identifier)
        throttler.reset(manager: identifier.managerIdentifier, identifier: identifier.alertIdentifier)
        Task { @MainActor in
            let cleared = self.stateLock.withLock { self.liveAlerts[identifier] == nil }
            guard cleared else { return }
            self.stopCriticalAudio(for: identifier)
            self.delayedAlarmOccurrences.removeValue(forKey: identifier)
            self.alarmScheduler.cancelAlarm(for: identifier)
        }
        alertHistoryStorage.removeAlert(managerIdentifier: identifier.managerIdentifier, identifier: identifier.alertIdentifier)
    }

    /// Cold-start replay. Deliberately skips `recordIssued` (entry already
    /// exists), the UN scheduler (pending/delivered notifications survive
    /// termination at OS level), the throttler (a genuine producer re-issue
    /// must still deliver fully), and critical audio.
    func replayUnacknowledgedAlerts() {
        stateLock.lock()
        defer { stateLock.unlock() }
        let now = Date()
        let entries = AlertColdStartReplay.newestPerIdentifier(
            alertHistoryStorage.unacknowledgedAlertsWithinLast24Hours()
        )
        let muted = muter.shouldMute(at: now)
        for entry in entries {
            let identifier = Alert.Identifier(managerIdentifier: entry.managerIdentifier, alertIdentifier: entry.alertIdentifier)
            guard HiroLoopReminderPreferences.shared.allows(identifier) else {
                alertHistoryStorage.acknowledgeAlert(entry.issuedDate, nil)
                continue
            }
            switch AlertColdStartReplay.decision(
                for: entry,
                now: now,
                isTierSnoozed: { DeviceAlertsStore.shared.isTierSnoozed($0, at: now) },
                isMuted: muted
            ) {
            case let .replay(alert):
                debug(.alerts, "Alert \(alert.identifier.value) replayed after launch")
                var replay = alert
                if alert.identifier == HiroPumpDeliveryConfirmation.identifier {
                    do {
                        if let episode = try HiroDeliveryConfirmationWindow.shared.current() {
                            replay = HiroPumpDeliveryConfirmation.replacingTrigger(alert, deadline: episode.deadline, now: now)
                        }
                    } catch {
                        warning(.alerts, "Could not restore delivery confirmation deadline; showing immediately", error: error)
                        replay = HiroPumpDeliveryConfirmation.replacingTrigger(alert, deadline: now, now: now)
                    }
                }
                liveAlerts[replay.identifier] = replay
                let systemOwned = HiroSystemAlarmObservation.ownsReplay(replay, rows: HiroAlertJournal.shared.recent())
                if !systemOwned { modalScheduler.schedule(replay) }
            case .acknowledgeSilently:
                alertHistoryStorage.acknowledgeAlert(entry.issuedDate, nil)
            case .skip:
                break
            }
        }
    }

    // MARK: - Acknowledgement

    func handleAcknowledgement(identifier: Alert.Identifier) {
        acknowledge(identifier: identifier, pauseUntil: nil)
    }

    private func acknowledge(identifier: Alert.Identifier, pauseUntil: Date?, bannerOccurrence: UUID? = nil) {
        stateLock.withLock {
            acknowledgeLocked(identifier: identifier, pauseUntil: pauseUntil, bannerOccurrence: bannerOccurrence)
        }
    }

    private func acknowledgeLocked(identifier: Alert.Identifier, pauseUntil: Date?, bannerOccurrence: UUID?) {
        if identifier == HiroPumpDeliveryConfirmation.identifier {
            HiroDeliveryConfirmationWindow.shared.clear()
        }
        if HiroLowGlucoseAlarmPolicy.isCurrentLow(managerIdentifier: identifier.managerIdentifier,
                                                  alertIdentifier: identifier.alertIdentifier),
           let type = GlucoseAlertType(slug: identifier.alertIdentifier) {
            let now = Date()
            let until = pauseUntil ?? now.addingTimeInterval(HiroLowGlucoseAlarmPolicy.pauseDuration)
            HiroLowGlucoseAlarmPolicy.shared.pause(until: until, now: now)
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.broadcaster.notify(GlucoseSnoozeObserver.self, on: .main) { observer in
                    observer.snoozeGlucoseType(type, until: until)
                }
            }
        } else if bannerOccurrence == nil {
            HiroAlarmControls.shared.pause(manager: identifier.managerIdentifier, identifier: identifier.alertIdentifier,
                                           now: Date(), until: pauseUntil)
        }
        // Acknowledgement ends the active occurrence. The persisted Stop window
        // still applies, including when a sustained ring is stopped manually.
        if HiroAlarmControls.isGlucose(manager: identifier.managerIdentifier, identifier: identifier.alertIdentifier) {
            throttler.reset(manager: identifier.managerIdentifier, identifier: identifier.alertIdentifier)
        }
        if let bannerOccurrence {
            HiroAlertJournal.shared.acknowledge(id: bannerOccurrence)
        } else {
            HiroAlertJournal.shared.acknowledge(source: identifier.managerIdentifier, kind: identifier.alertIdentifier)
        }
        modalScheduler.unschedule(identifier: identifier)
        userNotificationScheduler.unschedule(identifier: identifier)
        if bannerOccurrence == nil {
            Task { @MainActor in
                self.stopCriticalAudio(for: identifier)
                self.delayedAlarmOccurrences.removeValue(forKey: identifier)
                self.alarmScheduler.cancelAlarm(for: identifier)
            }
        }
        // All matching entries — replay + a genuine re-issue can coexist.
        alertHistoryStorage.acknowledgeAllEntries(
            managerIdentifier: identifier.managerIdentifier,
            alertIdentifier: identifier.alertIdentifier
        )
        liveAlerts.removeValue(forKey: identifier)
        acknowledgeOnDevice(identifier: identifier)
    }

    @MainActor func stopFromHiroBanner(identifier: Alert.Identifier, occurrence: UUID, issuedAt: Date?) {
        let shouldStop: Bool = stateLock.withLock {
            let live = liveAlerts[identifier]?.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String
            let current = live.flatMap(UUID.init(uuidString:)) ??
                Self.latestOpenOccurrence(for: identifier, in: HiroAlertJournal.shared.recent())
            guard current == occurrence else { return false }

            HiroAlarmControls.shared.pause(
                manager: identifier.managerIdentifier,
                identifier: identifier.alertIdentifier,
                now: Date(),
                preservingStopAfter: issuedAt
            )
            acknowledgeLocked(identifier: identifier, pauseUntil: nil, bannerOccurrence: occurrence)
            return true
        }
        guard shouldStop else { return }
        stopCriticalAudio(for: identifier)
        delayedAlarmOccurrences.removeValue(forKey: identifier)
        alarmScheduler.cancelAlarm(for: identifier)
    }

    @MainActor private func handleAlarmStop(identifier: Alert.Identifier, occurrence: String?) {
        let accepted: Bool = stateLock.withLock {
            if occurrence != nil || HiroLowGlucoseAlarmPolicy.isCurrentLow(managerIdentifier: identifier.managerIdentifier,
                                                     alertIdentifier: identifier.alertIdentifier) {
                let live = (liveAlerts[identifier]?.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String)
                    .flatMap(UUID.init(uuidString:))
                let current = live ?? Self.latestOpenOccurrence(for: identifier, in: HiroAlertJournal.shared.recent())
                guard HiroLowGlucoseAlarmPolicy.acceptsStop(occurrence: occurrence, current: current) else {
                    debug(.alerts, "Ignoring a Stop action for an obsolete low-glucose occurrence")
                    return false
                }
            }
            return true
        }
        guard accepted else { return }
        requestSnooze(identifier: identifier, duration: Self.quickSnooze)
    }

    /// Forwards the user's response to the issuing device manager — pump alerts
    /// need this to also clear the alert on the device itself (e.g. pod beeps).
    /// Only device managers register as responders (currently just the pump
    /// manager), so Trio-internal alerts (glucose, not-looping, algorithm)
    /// never match and bail out here.
    private func acknowledgeOnDevice(identifier: Alert.Identifier) {
        guard let responder = queue.sync(execute: { responders[identifier.managerIdentifier]?.ref as? AlertResponder })
        else { return }
        Task {
            do {
                try await responder.acknowledgeAlert(alertIdentifier: identifier.alertIdentifier)
            } catch {
                warning(.alerts, "Acknowledging alert \(identifier.value) on device failed", error: error)
            }
        }
    }

    /// What a dismissal buys when the user didn't name a duration.
    static let quickSnooze: TimeInterval = NotificationResponseAction.snooze15.duration

    /// How long a notification response snoozes for: the action's own
    /// duration if the user picked one, the quick 15 minutes for a swipe, a
    /// tap or OK. Extracted for unit testing.
    static func snoozeDuration(forActionIdentifier actionIdentifier: String) -> TimeInterval {
        NotificationResponseAction(rawValue: actionIdentifier)?.duration ?? quickSnooze
    }

    @MainActor func handleNotificationResponse(_ response: UNNotificationResponse) {
        // Viewing the record is navigation, never an acknowledgement.
        guard response.actionIdentifier != UNNotificationDefaultActionIdentifier else { return }
        let content = response.notification.request.content
        let userInfo = content.userInfo
        guard HiroLowGlucoseAlarmPolicy.acceptsNotificationResponse(
            managerIdentifier: userInfo[AlertUserInfoKey.managerIdentifier.rawValue] as? String ?? "",
            alertIdentifier: userInfo[AlertUserInfoKey.alertIdentifier.rawValue] as? String ?? "",
            explicitAction: NotificationResponseAction(rawValue: response.actionIdentifier) != nil,
            occurrence: userInfo[AlertUserInfoKey.occurrence.rawValue] as? String
        ) else { return }
        if userInfo[AlertUserInfoKey.occurrence.rawValue] != nil {
            let action = NotificationResponseAction(rawValue: response.actionIdentifier) ?? .snooze15
            guard let request = AlertNotificationSnooze(content: content, action: action, at: Date()) else { return }
            applyNotificationSnooze(request)
            return
        }
        guard
            let managerId = userInfo[AlertUserInfoKey.managerIdentifier.rawValue] as? String,
            let alertId = userInfo[AlertUserInfoKey.alertIdentifier.rawValue] as? String
        else { return }
        let identifier = Alert.Identifier(managerIdentifier: managerId, alertIdentifier: alertId)

        // Clearing an alert is always a snooze, never a permanent dismissal:
        // the chosen duration if the user picked one, the quick 15 minutes for
        // a swipe, a tap or the OK button. The in-app banner already works
        // this way; only the notification didn't, so acknowledging a High
        // meant never hearing it again for that whole excursion.
        //
        // The snooze path acknowledges too, so history and the issuing device
        // still see the user's response.
        let category = NotificationCategoryIdentifier.alert(isCritical: response.notification.request.content.interruptionLevel == .critical,
            slug: alertId, managerIdentifier: managerId)
        let duration = category.limitSnooze(Self.snoozeDuration(forActionIdentifier: response.actionIdentifier))
        modalScheduler.snooze(identifier: identifier, duration: duration)
        userNotificationScheduler.unschedule(identifier: identifier)
    }

    func acknowledgeAllOutstanding() {
        let outstanding = alertHistoryStorage.unacknowledgedAlertsWithinLast24Hours()
        for entry in outstanding {
            let identifier = Alert.Identifier(
                managerIdentifier: entry.managerIdentifier,
                alertIdentifier: entry.alertIdentifier
            )
            handleAcknowledgement(identifier: identifier)
        }
    }

    @MainActor func handleWatchSnooze(_ request: AlertNotificationSnooze) {
        applyNotificationSnooze(request)
    }

    @MainActor private func applyNotificationSnooze(_ request: AlertNotificationSnooze) {
        let id = Alert.Identifier(managerIdentifier: request.managerIdentifier, alertIdentifier: request.alertIdentifier)
        let until: Date? = stateLock.withLock {
            let occurrence: UUID?
            let critical: Bool
            if let live = liveAlerts[id] {
                occurrence = (live.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String).flatMap(UUID.init(uuidString:))
                critical = live.interruptionLevel == .critical
            } else {
                // The system notification survives process death. Inspect the
                // newest occurrence including closed ones; an older pending row
                // must not become eligible just because its replacement was closed.
                guard let newest = Self.latestOpenOccurrence(for: id, in: HiroAlertJournal.shared.recent()) else { return nil }
                occurrence = newest
                let entry = alertHistoryStorage.unacknowledgedAlertsWithinLast24Hours().first { $0.journalOccurrenceID == newest }
                let level = entry?.primitiveInterruptionLevel.flatMap { Alert.InterruptionLevel(storedValue: NSDecimalNumber(decimal: $0)) }
                critical = (level ?? .critical) == .critical
            }
            return request.until(currentOccurrence: occurrence, isCritical: critical, now: Date())
        }
        guard let until else { return }
        requestSnooze(identifier: id, until: until)
    }

    static func latestOpenOccurrence(for id: Alert.Identifier, in rows: [JournalAlert]) -> UUID? {
        let newest = rows.filter { $0.source == id.managerIdentifier && $0.kind == id.alertIdentifier }
            .max { $0.issuedAt < $1.issuedAt }
        guard let newest, newest.acknowledgedAt == nil, newest.resolvedAt == nil, newest.cancelledAt == nil else { return nil }
        return newest.id
    }

    /// Mirrors `Alert.piercesSnooze` for the raw `UserNotifications` requests this clears:
    /// identifiers are compared against `Alert.Identifier.value`, the string a request is
    /// actually scheduled under (see `TrioUserNotificationAlertScheduler.makeRequest`).
    private func clearsOnSnooze(interruptionLevel: UNNotificationInterruptionLevel, identifier: String) -> Bool {
        interruptionLevel != .critical && identifier != Alert.Identifier.mealTimeReminderEat.value && identifier != BackgroundKeepAlive.reminderID
    }

    private func clearPendingNonCriticalNotificationsAndWait() async {
        await withCheckedContinuation { continuation in
            let center = UNUserNotificationCenter.current()
            center.getPendingNotificationRequests { requests in
                let ids = requests
                    .filter { self.clearsOnSnooze(interruptionLevel: $0.content.interruptionLevel, identifier: $0.identifier) }
                    .map(\.identifier)
                if !ids.isEmpty {
                    PrivacyNotificationLifecycle.invalidate(ids)
                    center.removePendingNotificationRequests(withIdentifiers: ids)
                }
                center.getDeliveredNotifications { delivered in
                    delivered.forEach { HiroAlertJournal.shared.observedNotification($0) }
                    let ids = delivered
                        .filter {
                            self.clearsOnSnooze(
                                interruptionLevel: $0.request.content.interruptionLevel,
                                identifier: $0.request.identifier
                            )
                        }
                        .map(\.request.identifier)
                    if !ids.isEmpty {
                        PrivacyNotificationLifecycle.invalidate(ids)
                        center.removeDeliveredNotifications(withIdentifiers: ids)
                    }
                    continuation.resume()
                }
            }
        }
    }

    func clearPendingNonCriticalNotifications() {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let ids = requests
                .filter { self.clearsOnSnooze(interruptionLevel: $0.content.interruptionLevel, identifier: $0.identifier) }
                .map(\.identifier)
            guard !ids.isEmpty else { return }
            PrivacyNotificationLifecycle.invalidate(ids)
            center.removePendingNotificationRequests(withIdentifiers: ids)
        }
        center.getDeliveredNotifications { delivered in
            delivered.forEach { HiroAlertJournal.shared.observedNotification($0) }
            let ids = delivered
                .filter {
                    self.clearsOnSnooze(
                        interruptionLevel: $0.request.content.interruptionLevel,
                        identifier: $0.request.identifier
                    )
                }
                .map(\.request.identifier)
            guard !ids.isEmpty else { return }
            PrivacyNotificationLifecycle.invalidate(ids)
            center.removeDeliveredNotifications(withIdentifiers: ids)
        }
    }

    /// Persisted under the same key UN reads, so a force-quit + relaunch
    /// during a snooze sees the same end-date.
    private static let snoozeUntilDateKey = BackgroundKeepAlive.globalSnoozeUntilKey
    private static let legacyGlucoseNotificationID = "Trio.glucoseNotification"

    @MainActor func applySnooze(for duration: TimeInterval) async {
        let untilDate = duration > 0 ? Date().addingTimeInterval(duration) : .distantPast
        UserDefaults.standard.set(untilDate, forKey: Self.snoozeUntilDateKey)
        // The watchdog owns its single pending notification and shifts it to
        // the end of the snooze if the outage would otherwise ring during it.
        BackgroundKeepAlive.shared.settingsChanged()

        // Legacy glucose-notification UN cleanup (the new pipeline uses
        // per-alarm identifiers; this catches anything still lingering
        // from older installs).
        let center = UNUserNotificationCenter.current()
        center.removeDeliveredNotifications(withIdentifiers: [Self.legacyGlucoseNotificationID])
        center.removePendingNotificationRequests(withIdentifiers: [Self.legacyGlucoseNotificationID])

        if duration > 0 {
            muter.mute(for: duration)
            await clearPendingNonCriticalNotificationsAndWait()
            modalScheduler.clearNonCriticalBanners()
        } else {
            muter.unmute()
        }

        broadcaster.notify(SnoozeObserver.self, on: .main) { (observer: SnoozeObserver) in
            observer.snoozeDidChange(untilDate)
        }
    }

    @MainActor func applyQuietMode(for duration: TimeInterval) async {
        quietModeExpiryTask?.cancel()
        quietModeExpiryTask = nil

        if duration > 0 {
            let until = HiroQuietMode.shared.activate(for: duration)
            criticalAudioState.clearAll()
            criticalAudioPlayer?.stop()
            delayedAlarmOccurrences.removeAll()
            let protectedIDs = HiroBasalPulseAlarms.shared.activeProtectedAlarmIDs
            alarmScheduler.cancelAllNonProtectedAlarms(protectedIDs: protectedIDs)
            await clearAllNotificationsForQuietModeAndWait()
            modalScheduler.clearAllBanners()
            BackgroundKeepAlive.shared.settingsChanged()
            scheduleQuietModeExpiryReconciliation(until: until)
            info(.alerts, "Emergency Quiet Mode activated until \(until)")
        } else {
            HiroQuietMode.shared.deactivate()
            BackgroundKeepAlive.shared.settingsChanged()
            info(.alerts, "Emergency Quiet Mode ended")
        }
    }

    @MainActor private func scheduleQuietModeExpiryReconciliation(until: Date) {
        quietModeExpiryTask?.cancel()
        let delay = max(1, until.timeIntervalSinceNow + 1)
        quietModeExpiryTask = Task { @MainActor [weak self] in
            do { try await Task.sleep(for: .seconds(delay)) }
            catch { return }
            guard !Task.isCancelled, let self else { return }
            guard !HiroQuietMode.shared.isActive() else { return }
            HiroQuietMode.shared.deactivate()
            BackgroundKeepAlive.shared.settingsChanged()
            info(.alerts, "Emergency Quiet Mode expired; normal alerts restored")
        }
    }

    private func clearAllNotificationsForQuietModeAndWait() async {
        await withCheckedContinuation { continuation in
            let center = UNUserNotificationCenter.current()
            center.getPendingNotificationRequests { requests in
                let ids = requests
                    .filter { request in
                        let manager = request.content.userInfo[AlertUserInfoKey.managerIdentifier.rawValue] as? String ?? ""
                        let alertID = request.content.userInfo[AlertUserInfoKey.alertIdentifier.rawValue] as? String ?? request.identifier
                        return !HiroAlarmControls.isProtectedShortTemp(manager: manager, identifier: alertID)
                            && request.identifier != BackgroundKeepAlive.reminderID
                    }
                    .map(\.identifier)
                if !ids.isEmpty {
                    PrivacyNotificationLifecycle.invalidate(ids)
                    center.removePendingNotificationRequests(withIdentifiers: ids)
                }
                center.getDeliveredNotifications { delivered in
                    delivered.forEach { HiroAlertJournal.shared.observedNotification($0) }
                    let deliveredIDs = delivered
                        .filter { notification in
                            let manager = notification.request.content.userInfo[AlertUserInfoKey.managerIdentifier.rawValue] as? String ?? ""
                            let alertID = notification.request.content.userInfo[AlertUserInfoKey.alertIdentifier.rawValue] as? String ?? notification.request.identifier
                            return !HiroAlarmControls.isProtectedShortTemp(manager: manager, identifier: alertID)
                        }
                        .map(\.request.identifier)
                    if !deliveredIDs.isEmpty {
                        PrivacyNotificationLifecycle.invalidate(deliveredIDs)
                        center.removeDeliveredNotifications(withIdentifiers: deliveredIDs)
                    }
                    continuation.resume()
                }
            }
        }
    }

    // MARK: - Registry

    func register(responder: AlertResponder, for managerIdentifier: String) {
        queue.async {
            self.responders[managerIdentifier] = WeakRef(ref: responder as AnyObject)
        }
    }

    func register(soundVendor: AlertSoundVendor, for managerIdentifier: String) {
        queue.async {
            self.soundVendors[managerIdentifier] = WeakRef(ref: soundVendor as AnyObject)
        }
        soundLoader.copySounds(from: soundVendor, managerIdentifier: managerIdentifier)
    }

    func unregister(managerIdentifier: String) {
        queue.async {
            self.responders.removeValue(forKey: managerIdentifier)
            self.soundVendors.removeValue(forKey: managerIdentifier)
        }
    }

    func soundURL(for alert: Alert) -> URL? {
        soundLoader.url(for: alert)
    }

    // MARK: - Persistence bridge

    private static func normalizedLoopReminder(_ alert: Alert, at now: Date) -> Alert {
        guard alert.metadata?[HiroLoopReminderWindow.deadlineMetadataKey] != nil,
              alert.identifier.managerIdentifier == "trio.aps",
              AlertCatalogRegistry.lookup(alert.identifier)?.concept == .notLooping,
              let deadline = reminderDeadline(for: alert, issuedAt: now) else { return alert }
        return Alert(identifier: alert.identifier, foregroundContent: alert.foregroundContent, backgroundContent: alert.backgroundContent,
                     trigger: deadline > now ? .delayed(interval: deadline.timeIntervalSince(now)) : .immediate,
                     interruptionLevel: alert.interruptionLevel, sound: alert.sound, metadata: alert.metadata,
                     categoryIdentifier: alert.categoryIdentifier)
    }

    static func reminderDeadline(for alert: Alert, issuedAt: Date) -> Date? {
        if alert.identifier.managerIdentifier == "trio.aps",
           AlertCatalogRegistry.lookup(alert.identifier)?.concept == .notLooping,
           let seconds = alert.metadata?[HiroLoopReminderWindow.deadlineMetadataKey]?.wrapped as? TimeInterval,
           seconds.isFinite {
            return Date(timeIntervalSince1970: seconds)
        }
        return alert.trigger.storedInterval.map { issuedAt.addingTimeInterval($0.doubleValue) }
    }

    private func recordIssued(_ alert: Alert) {
        var entry = AlertEntry(
            alertIdentifier: alert.identifier.alertIdentifier,
            primitiveInterruptionLevel: alert.interruptionLevel.storedValue as? Decimal,
            issuedDate: Date(),
            managerIdentifier: alert.identifier.managerIdentifier,
            triggerType: alert.trigger.storedType,
            triggerInterval: alert.trigger.storedInterval as? Decimal,
            contentTitle: alert.foregroundContent?.title ?? alert.backgroundContent.title,
            contentBody: alert.foregroundContent?.body ?? alert.backgroundContent.body
        )
        let occurrence = (alert.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String).flatMap(UUID.init(uuidString:)) ?? UUID()
        entry.journalOccurrenceID = occurrence
        alertHistoryStorage.addAlert(entry)
        HiroAlertJournal.shared.issue(JournalAlert(
            id: occurrence,
            source: entry.managerIdentifier, kind: entry.alertIdentifier,
            title: entry.contentTitle ?? "", body: entry.contentBody ?? "", issuedAt: entry.issuedDate,
            scheduledFor: Self.reminderDeadline(for: alert, issuedAt: entry.issuedDate)
        ))
    }
}

/// What a dismissal snoozes. Never global: that's only the Snooze screen / Watch.
enum DismissalSnoozeScope: Equatable {
    case acknowledgeOnly
    case glucoseType(GlucoseAlertType)
    case deviceTier(DeviceAlertSeverity)
}

extension BaseTrioAlertManager: TrioModalAlertResponder {
    /// Critical, escalation-step and uncatalogued alerts are only acknowledged.
    static func dismissalSnoozeScope(for identifier: Alert.Identifier) -> DismissalSnoozeScope {
        if let glucoseType = GlucoseAlertType(slug: identifier.alertIdentifier) {
            return .glucoseType(glucoseType)
        }
        guard let entry = AlertCatalogRegistry.lookup(identifier),
              let tier = DeviceAlertSeverity(level: entry.interruptionLevel),
              tier != .critical,
              !entry.concept.isEscalationStep
        else { return .acknowledgeOnly }
        return .deviceTier(tier)
    }

    func requestSnooze(identifier: Alert.Identifier, duration: TimeInterval) {
        let until = duration > 0 ? Date().addingTimeInterval(duration) : .distantPast
        requestSnooze(identifier: identifier, until: until)
    }

    private func requestSnooze(identifier: Alert.Identifier, until untilDate: Date) {
        acknowledge(identifier: identifier, pauseUntil: untilDate)
        // Acknowledgement already handles both current-low severities together.
        if HiroLowGlucoseAlarmPolicy.isCurrentLow(managerIdentifier: identifier.managerIdentifier,
                                                 alertIdentifier: identifier.alertIdentifier) { return }
        switch Self.dismissalSnoozeScope(for: identifier) {
        case .acknowledgeOnly:
            return
        case let .glucoseType(glucoseType):
            // Per-type snooze for glucose alarms — the coordinator stamps
            // `snoozedUntil` on every matching alarm AND retracts each of
            // their in-flight alerts, so a stacked deck of multiple lows
            // dismisses together rather than one card at a time.
            broadcaster.notify(GlucoseSnoozeObserver.self, on: .main) { (observer: GlucoseSnoozeObserver) in
                observer.snoozeGlucoseType(glucoseType, until: untilDate)
            }
        case let .deviceTier(tier):
            // Per-tier snooze for device alarms — mirrors the glucose
            // behavior. Records the tier snooze on `DeviceAlertsStore`,
            // dismisses every in-flight alert in this tier so any
            // stacked siblings dismiss together.
            DeviceAlertsStore.shared.snoozeTier(tier, until: untilDate)
            dismissAlertsInTier(tier, excluding: identifier)
        }
    }

    /// Same-tier siblings visible when the user snoozes one alert get the
    /// same treatment — acknowledged (history + device), not silently
    /// retracted with their history entries deleted.
    private func dismissAlertsInTier(_ tier: DeviceAlertSeverity, excluding: Alert.Identifier) {
        let toDismiss: [Alert.Identifier] = stateLock.withLock {
            liveAlerts.compactMap { id, _ in
                guard id != excluding,
                      let entry = AlertCatalogRegistry.lookup(id),
                      !entry.concept.isEscalationStep,
                      DeviceAlertSeverity(level: entry.interruptionLevel) == tier
                else { return nil }
                return id
            }
        }
        for id in toDismiss {
            handleAcknowledgement(identifier: id)
        }
    }

    func alertDidFire(_ alert: Alert) {
        if let raw = alert.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String,
           let id = UUID(uuidString: raw) { HiroAlertJournal.shared.triggered(id: id) }
        playCriticalAudioFallbackIfNeeded(alert, presentationAlreadyScheduled: true)
    }

    func isAlertActive(identifier: Alert.Identifier) -> Bool {
        stateLock.withLock { liveAlerts[identifier] != nil }
    }

    func isSnoozeActive(at date: Date) -> Bool {
        muter.shouldMute(at: date)
    }

    func stopActiveRingingAudio() {
        Task { @MainActor in
            let current = self.criticalAudioState.current
            self.criticalAudioState.clearAll()
            self.criticalAudioPlayer?.stop()
            self.modalScheduler.setActiveRingingTitle(nil)
            if let current {
                let identifier = Alert.Identifier(
                    managerIdentifier: current.managerIdentifier,
                    alertIdentifier: current.alertIdentifier
                )
                self.acknowledge(identifier: identifier, pauseUntil: nil)
                info(.alerts, "Stopped active alert audio from foreground banner for \(identifier.value)")
            }
        }
    }
}

/// Observer for per-type glucose snoozes triggered from an in-app banner.
/// `GlucoseAlertCoordinator` registers and applies the snooze to its
/// `snoozedUntil` field on every matching `GlucoseAlert`.
protocol GlucoseSnoozeObserver {
    func snoozeGlucoseType(_ type: GlucoseAlertType, until: Date)
}

// MARK: - Muter

final class AlertMuter: ObservableObject {
    @Published private(set) var startDate: Date?
    @Published private(set) var duration: TimeInterval = 0

    func mute(for duration: TimeInterval, from start: Date = Date()) {
        startDate = start
        self.duration = duration
    }

    func unmute() {
        startDate = nil
        duration = 0
    }

    func shouldMute(at date: Date) -> Bool {
        guard let start = startDate else { return false }
        return date >= start && date < start.addingTimeInterval(duration)
    }

    var endsAt: Date? {
        guard let start = startDate else { return nil }
        return start.addingTimeInterval(duration)
    }
}

// MARK: - Sound loader

final class AlertSoundLoader {
    private let destination: URL
    private let fileManager: FileManager

    init(destination: URL, fileManager: FileManager = .default) {
        self.destination = destination
        self.fileManager = fileManager
        try? fileManager.createDirectory(at: destination, withIntermediateDirectories: true)
    }

    func copySounds(from vendor: AlertSoundVendor, managerIdentifier: String) {
        guard let sourceBase = vendor.getSoundBaseURL() else { return }
        for sound in vendor.getSounds() {
            guard let filename = sound.filename else { continue }
            let source = sourceBase.appendingPathComponent(filename)
            let dest = destination.appendingPathComponent(Self.namespaced(managerIdentifier, filename))
            guard fileManager.fileExists(atPath: source.path) else { continue }
            if fileManager.fileExists(atPath: dest.path) { continue }
            try? fileManager.copyItem(at: source, to: dest)
        }
    }

    func url(for alert: Alert) -> URL? {
        guard let filename = alert.sound?.filename else { return nil }
        let url = destination
            .appendingPathComponent(Self.namespaced(alert.identifier.managerIdentifier, filename))
        return fileManager.fileExists(atPath: url.path) ? url : nil
    }

    /// iOS only resolves `UNNotificationSoundName` against the flat top level of
    /// `Library/Sounds`, so vendor sounds are namespaced instead of nested.
    static func namespaced(_ managerIdentifier: String, _ filename: String) -> String {
        "\(managerIdentifier)-\(filename)"
    }
}
