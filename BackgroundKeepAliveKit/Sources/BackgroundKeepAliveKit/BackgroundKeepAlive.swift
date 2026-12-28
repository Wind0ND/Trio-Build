#if os(iOS)
import AVFoundation
import Combine
import Foundation
import UIKit
import UserNotifications

@MainActor
public protocol BackgroundKeepAliveHost: AnyObject {
    var hasActiveSource: Bool { get }
    var sourceIdentifier: String? { get }
    var sensorWarmup: DateInterval? { get }
    var privateReminderTitle: String? { get }
    var isReminderSoundEnabled: Bool { get }
    func reminderOverridesFocus(at fireDate: Date) -> Bool
    func requestRecovery(using request: BackgroundKeepAlive.RefreshRequest)
    func interruptionChanged(deadline: Date?)
    func interruptionDelivered(deadline: Date, deliveredAt: Date)
    func scheduleSystemReminder(deadline: Date?, fireDate: Date?, title: String) async -> Bool
}

/// Event-driven protection, bounded source recovery and a system-owned freshness reminder.
@MainActor
public final class BackgroundKeepAlive: ObservableObject {
    public static let shared = BackgroundKeepAlive()
    public enum Status: String { case disabled, noSource, foreground, protecting, interrupted, alert, failed, waiting }
    @Published public private(set) var status: Status = .foreground
    @Published public private(set) var audioSessionSeconds: TimeInterval = 0
    @Published public private(set) var audioStarts = 0
    @Published public private(set) var lastCycleDelaySeconds: TimeInterval = 0
    @Published public private(set) var missedAudioWindows = 0

    public enum SettingsKey {
        public static let mode = "backgroundKeepAlive.mode"
        public static let cycleMinutes = "backgroundKeepAlive.cycleMinutes"
        public static let audioMinutes = "backgroundKeepAlive.audioMinutes"
    }

    private enum Stage: String {
        case audio, reminder, data, source, lifecycle, recovery
        case audioMinutes = "audio_minutes", audioStarts = "audio_starts", cycleDelay = "cycle_delay_seconds"
        case missedWindows = "missed_windows"
    }

    private enum Outcome: String {
        case started, stopped, failed, interrupted, scheduled, recovered, received, stored
        case background, foreground, requested, completed, timedOut = "timed_out", reset, overdue, sampled
    }

    public static let sourceActivity = Notification.Name("com.trio.cgm.sourceActivity")

    public struct RefreshRequest: Sendable {
        public let isCurrent: @MainActor @Sendable () -> Bool
        public let complete: @Sendable (Bool) -> Void
    }

    nonisolated public static let reminderID = "background-keep-alive-stall"
    nonisolated public static let globalSnoozeUntilKey = "UserNotificationsManager.snoozeUntilDate"
    nonisolated public static let quietModeUntilKey = "hiro.quietMode.untilDate"
    private static let acknowledgedDeadlineKey = "backgroundKeepAlive.lastScheduledDeadline"

    private let notifications = UNUserNotificationCenter.current()
    private let audio = KeepAliveAudio()
    private let defaults = UserDefaults.standard
    private var policy = KeepAlivePolicy()
    private let clockKey = "backgroundKeepAlive.monitoringClock"
    private lazy var savedClock: KeepAlivePolicy.MonitoringClock? = defaults.data(forKey: clockKey).flatMap {
        try? JSONDecoder().decode(KeepAlivePolicy.MonitoringClock.self, from: $0)
    }

    private weak var host: BackgroundKeepAliveHost?
    private var currentSourceID = UserDefaults.standard.string(forKey: "backgroundKeepAlive.sourceID")
    private var windows = PeriodicAudioWindows()
    private var periodicStartedAt: TimeInterval?
    private var activeOutage: Date?
    private var background = false
    private var playing = false
    private var alertOwnsAudio = false
    private var interruption = KeepAliveInterruptionState()
    private var audioAccountedAt: TimeInterval?
    private var periodicConfiguration: String?
    private var audioRetryAfter: TimeInterval = 0
    private var audioGeneration = 0
    private var audioStartInFlight = false
    private var audioTask: Task<Void, Never>?
    private var check: Task<Void, Never>?
    private var reminderDeadline: Date?
    private var reminderOutcome: Outcome?
    private var clearedReminder = false
    private var observers: [NSObjectProtocol] = []
    private var recentEvents: [Stage: (Outcome, Date)] = [:]
    private var refreshToken: UUID?
    private var refreshLease: UIBackgroundTaskIdentifier = .invalid
    private var refreshTimeout: Task<Void, Never>?
    private var reminderIsPrivate: Bool?
    private var reminderAudible: Bool?
    private var reminderUsesAlarm: Bool?
    private var reminderSnoozeUntil: Date?

    private struct ReminderPlan: Equatable {
        let deadline: Date?
        let privateTitle: String?
        var sourceID: String?
        var fireDate: Date?
        var audible = true
        var useAlarm = false
    }

    private lazy var reminderWriter = LatestAsyncWriter<ReminderPlan> { [weak self] plan in
        await self?.applyReminder(plan)
    }

    private init() {
        observers.append(NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: .main
        ) { [weak self] note in
            guard let rawType = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt else { return }
            let rawOptions = note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            Task { @MainActor [weak self] in
                self?.handleInterruption(type: rawType, options: rawOptions)
            }
        })
        for name in [AVAudioSession.mediaServicesWereResetNotification, Notification.Name.AVAudioEngineConfigurationChange] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] note in
                let engineID = (note.object as? AVAudioEngine).map(ObjectIdentifier.init)
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    if name == Notification.Name.AVAudioEngineConfigurationChange,
                       engineID != self.audio.engineIdentifier || self.audioStartInFlight || self.alertOwnsAudio {
                        return
                    }
                    self.audioGeneration &+= 1
                    self.audioTask?.cancel()
                    self.audioTask = nil
                    self.audioStartInFlight = false
                    self.audio.reset()
                    self.playing = false
                    self.record(.audio, .reset)
                    self.reevaluate()
                }
            })
        }
        observers.append(NotificationCenter.default.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] note in
            let rawReason = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt ?? 0
            Task { @MainActor [weak self] in
                guard let self, self.playing, !self.audioStartInFlight, !self.alertOwnsAudio else { return }
                let reason = AVAudioSession.RouteChangeReason(rawValue: rawReason)
                if reason == .oldDeviceUnavailable || !self.audio.isRunning {
                    self.audioGeneration &+= 1
                    self.audioTask?.cancel()
                    self.audioTask = nil
                    self.audio.reset()
                    self.playing = false
                    self.record(.audio, .reset)
                    self.reevaluate()
                }
            }
        })
        observers.append(NotificationCenter.default.addObserver(forName: Self.sourceActivity, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor [weak self] in self?.noteSourceActivity() }
        })
        observers.append(NotificationCenter.default.addObserver(forName: .init("com.trio.privacy.changed"), object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor [weak self] in self?.settingsChanged() }
        })
    }

    public func configure(host: BackgroundKeepAliveHost) {
        self.host = host
        notifications.removePendingNotificationRequests(withIdentifiers: ["background-keep-alive-expired"])
        reevaluate()
    }

    public func setBackground(_ value: Bool) {
        if !value, interruption.blocked {
            interruption.foreground(otherAudio: AVAudioSession.sharedInstance().isOtherAudioPlaying)
        }
        let clockNow = KeepAliveClock.continuousSeconds()
        if value != background {
            accountMissedWindows(uptime: clockNow)
            windows = PeriodicAudioWindows()
            periodicStartedAt = value ? clockNow : nil
            record(.lifecycle, value ? .background : .foreground)
            policy.backgroundChanged(value, uptime: clockNow)
        }
        background = value
        reevaluate()
    }

    public func settingsChanged() { reevaluate() }

    public func noteSourceActivity() {
        guard host?.hasActiveSource == true else { return }
        record(.source, .received)
        reevaluate()
    }

    /// Called only after accepted CGM storage; the source epoch is captured before the fetch.
    nonisolated public static func reportStoredSample(at timestamp: Date, sourceID: String) {
        AcceptedCGMSnapshotStore.record(timestamp, sourceID: sourceID)
        Task { @MainActor in shared.noteGlucoseSample(at: timestamp, sourceID: sourceID) }
    }

    public func noteGlucoseSample(at timestamp: Date, sourceID: String? = nil) {
        if let expected = host?.sourceIdentifier, sourceID != expected { return }
        let now = Date()
        let configuration = self.configuration
        let interval = KeepAlivePolicy.stallInterval
        let wasStale = policy.isStale(now: now, interval: interval)
        guard policy.accept(timestamp, now: now) else { return }
        record(.data, .stored)
        if !policy.isStale(now: now, interval: interval),
           wasStale,
           configuration.mode != .off,
           host?.hasActiveSource == true {
            record(.data, .recovered)
        }
        reevaluate()
    }

    public func yieldAudioToAlert() {
        alertOwnsAudio = true
        stopAudio(.stopped, notifyOthers: false)
    }

    public func alertAudioDidEnd() {
        guard alertOwnsAudio else { return }
        alertOwnsAudio = false
        reevaluate()
    }

    private func saveClock(_ clock: KeepAlivePolicy.MonitoringClock?) {
        guard savedClock != clock else { return }
        if let clock {
            guard let data = try? JSONEncoder().encode(clock) else { return }
            defaults.set(data, forKey: clockKey)
        } else {
            defaults.removeObject(forKey: clockKey)
        }
        savedClock = clock
    }

    private var configuration: KeepAlivePolicy.Configuration {
        .init(
            mode: defaults.string(forKey: SettingsKey.mode),
            cycleMinutes: defaults.object(forKey: SettingsKey.cycleMinutes) as? Int ?? 30,
            audioMinutes: defaults.object(forKey: SettingsKey.audioMinutes) as? Int ?? 5
        )
    }

    private func reevaluate() {
        guard let host else { return }
        interruption.wake(otherAudio: AVAudioSession.sharedInstance().isOtherAudioPlaying)
        check?.cancel()
        check = nil
        let configuration = self.configuration
        let now = Date()
        synchronizeSource(host: host, now: now)
        guard configuration.mode != .off, host.hasActiveSource else {
            status = configuration.mode == .off ? .disabled : .noSource
            policy.endMonitoring()
            saveClock(nil)
            periodicConfiguration = nil
            clearReminder()
            stopAudio(.stopped)
            finishRefresh(.stopped)
            endOutage()
            return
        }

        let warmup = host.sensorWarmup
        // A storage callback can still be queued on the main actor. Read the accepted store before scheduling.
        if let accepted = acceptedSample(host: host, now: now) { policy.accept(accepted, now: now) }
        policy.restoreMonitoring(savedClock, sourceID: currentSourceID, now: now)
        policy.beginMonitoring(at: now)
        policy.observeWarmup(warmup, now: now)
        saveClock(policy.monitoringClock(sourceID: currentSourceID))

        let oldAcknowledgement = defaults.object(forKey: Self.acknowledgedDeadlineKey) as? Date
        if KeepAliveReminderPolicy.acknowledgementAfterSample(oldAcknowledgement, sample: policy.latestSample, now: now) == nil {
            defaults.removeObject(forKey: Self.acknowledgedDeadlineKey)
        }
        let deadline = policy.interruptionDeadline
        if let deadline { scheduleReminder(host: host, for: deadline, now: now) }

        let clockNow = KeepAliveClock.continuousSeconds()
        accountMissedWindows(uptime: clockNow)
        accountAudio(until: KeepAliveClock.activeSeconds())
        let periodicKey = "\(configuration.mode.rawValue)|\(configuration.cycleInterval)|\(configuration.audioInterval)"
        if periodicConfiguration != periodicKey {
            periodicConfiguration = periodicKey
            policy.backgroundChanged(background, uptime: clockNow)
            windows = PeriodicAudioWindows()
            periodicStartedAt = background ? clockNow : nil
        }
        let stale = policy.isStale(now: now, interval: KeepAlivePolicy.stallInterval)
        let due = policy.interruptionDue(at: now)
        if due, activeOutage == nil, let deadline {
            activeOutage = deadline
            host.interruptionChanged(deadline: deadline)
        } else if !due {
            endOutage()
            host.interruptionChanged(deadline: nil)
        }
        if stale {
            record(.data, .overdue)
            requestRefresh(host: host, now: now)
        }

        guard policy.wantsAudio(
            configuration: configuration,
            now: now,
            background: background,
            blocked: alertOwnsAudio || interruption.blocked,
            uptime: clockNow
        ) else {
            status = !background ? .foreground : (alertOwnsAudio ? .alert : (interruption.blocked ? .interrupted : .waiting))
            stopAudio(.stopped, notifyOthers: !alertOwnsAudio)
            // Timers are only opportunistic; Bluetooth wakes and foreground events also reevaluate.
            if background { armCheck(after: nextCheckDelay(configuration: configuration, now: now, uptime: clockNow)) }
            return
        }

        guard clockNow >= audioRetryAfter else {
            armCheck(after: audioRetryAfter - clockNow)
            return
        }

        if audio.isRunning {
            if configuration.mode == .periodic { accountMissedWindows(uptime: clockNow, started: true) }
            status = .protecting
            armCheck(after: nextCheckDelay(configuration: configuration, now: now, uptime: clockNow))
            return
        }

        guard !audioStartInFlight else {
            armCheck(after: nextCheckDelay(configuration: configuration, now: now, uptime: clockNow))
            return
        }

        startAudioSession(configuration: configuration)
    }

    private func startAudioSession(configuration: KeepAlivePolicy.Configuration) {
        audioGeneration &+= 1
        let generation = audioGeneration
        audioStartInFlight = true
        status = .protecting
        audio.stop(notifyOthers: false)
        audioTask = Task { @MainActor [weak self] in
            guard let self else { return }
            let started = await self.audio.start()
            guard self.audioGeneration == generation else { return }
            self.audioStartInFlight = false
            let now = Date()
            let clockNow = KeepAliveClock.continuousSeconds()
            guard started else {
                self.status = .failed
                if self.audioRetryAfter == 0 { self.record(.audio, .failed) }
                self.playing = false
                self.audioAccountedAt = nil
                self.audioRetryAfter = clockNow + 60
                self.armCheck(after: 60)
                return
            }
            self.playing = true
            self.audioStarts += 1
            self.audioAccountedAt = KeepAliveClock.activeSeconds()
            self.record(.audioStarts, .sampled, count: self.audioStarts, force: true)
            if configuration.mode == .periodic {
                self.accountMissedWindows(uptime: clockNow, started: true)
                self.lastCycleDelaySeconds = self.policy.periodicPhase(configuration: configuration, now: now, uptime: clockNow)
                self.record(.cycleDelay, .sampled, count: Int(self.lastCycleDelaySeconds), force: true)
            }
            self.audioRetryAfter = 0
            self.record(.audio, .started)
            self.status = .protecting
            self.armCheck(after: self.nextCheckDelay(configuration: self.configuration, now: now, uptime: clockNow))
        }
    }

    private func nextCheckDelay(configuration: KeepAlivePolicy.Configuration, now: Date, uptime: TimeInterval) -> TimeInterval {
        if configuration.mode == .periodic {
            let phase = policy.periodicPhase(configuration: configuration, now: now, uptime: uptime)
            let boundary = phase < configuration.audioInterval ? configuration.audioInterval : configuration.cycleInterval
            return min(60, max(1, boundary - phase))
        }
        if let deadline = policy.interruptionDeadline, deadline > now {
            return min(60, max(1, deadline.timeIntervalSince(now)))
        }
        return 60
    }

    private func accountAudio(until clockNow: TimeInterval) {
        guard let previous = audioAccountedAt else { return }
        audioSessionSeconds += max(0, clockNow - previous)
        audioAccountedAt = clockNow
        record(.audioMinutes, .sampled, count: Int(audioSessionSeconds / 60))
    }

    private func synchronizeSource(host: BackgroundKeepAliveHost, now: Date) {
        let selected = host.sourceIdentifier
        if currentSourceID != selected || policy.latestSample.map({ $0 > now }) == true {
            currentSourceID = selected
            policy.endMonitoring()
            saveClock(nil)
            clearReminder()
            endOutage()
            defaults.set(selected, forKey: "backgroundKeepAlive.sourceID")
        }
    }

    private func acceptedSample(host: BackgroundKeepAliveHost, now: Date) -> Date? {
        guard let expectedID = host.sourceIdentifier else { return nil }
        var state = AcceptedCGMSnapshotStore.load()
        state.select(expectedID)
        return state.latest(now: now)
    }

    private func accountMissedWindows(uptime: TimeInterval, started: Bool = false) {
        guard background, configuration.mode == .periodic, let start = periodicStartedAt else { return }
        let key = "\(configuration.mode.rawValue)|\(configuration.cycleInterval)|\(configuration.audioInterval)"
        guard periodicConfiguration == key else { return }
        let skipped = windows.observe(
            elapsed: uptime - start,
            cycle: configuration.cycleInterval,
            on: configuration.audioInterval,
            started: started
        )
        if skipped > 0 {
            missedAudioWindows += skipped
            record(.missedWindows, .sampled, count: missedAudioWindows, force: true)
        }
    }

    private func requestRefresh(host: BackgroundKeepAliveHost, now: Date) {
        guard refreshToken == nil, policy.reserveRefresh(now: now) else { return }
        let token = UUID()
        refreshToken = token
        record(.recovery, .requested)
        refreshLease = UIApplication.shared.beginBackgroundTask(withName: "CGM recovery and presentation") { [weak self] in
            Task { @MainActor [weak self] in
                guard self?.refreshToken == token else { return }
                self?.finishRefresh(.timedOut)
            }
        }
        refreshTimeout = Task { [weak self] in
            do { try await Task.sleep(for: .seconds(20)) } catch { return }
            guard self?.refreshToken == token else { return }
            self?.finishRefresh(.timedOut)
        }
        let request = RefreshRequest(
            isCurrent: { [weak self] in self?.refreshToken == token },
            complete: { [weak self] success in
                Task { @MainActor [weak self] in
                    guard self?.refreshToken == token else { return }
                    self?.finishRefresh(success ? .completed : .failed)
                }
            }
        )
        host.requestRecovery(using: request)
    }

    private func finishRefresh(_ outcome: Outcome) {
        guard refreshToken != nil else { return }
        refreshToken = nil
        refreshTimeout?.cancel()
        refreshTimeout = nil
        if refreshLease != .invalid {
            UIApplication.shared.endBackgroundTask(refreshLease)
            refreshLease = .invalid
        }
        record(.recovery, outcome)
    }

    private func armCheck(after delay: TimeInterval) {
        check?.cancel()
        // This timer can run only when iOS gives the process execution time.
        check = Task { [weak self] in
            do { try await Task.sleep(for: .seconds(max(1, delay))) } catch { return }
            guard !Task.isCancelled else { return }
            self?.reevaluate()
        }
    }

    private func effectiveSnoozeUntil() -> Date? {
        [
            defaults.object(forKey: Self.globalSnoozeUntilKey) as? Date,
            defaults.object(forKey: Self.quietModeUntilKey) as? Date
        ].compactMap { $0 }.max()
    }

    private func scheduleReminder(host: BackgroundKeepAliveHost, for deadline: Date, now: Date) {
        let privateTitle = host.privateReminderTitle
        let isPrivate = privateTitle != nil
        let privacyChanged = reminderIsPrivate.map { $0 != isPrivate } ?? false
        let audible = host.isReminderSoundEnabled
        let snoozeUntil = effectiveSnoozeUntil()
        let fireDate = KeepAliveReminderPolicy.fireDate(deadline: deadline, snoozeUntil: snoozeUntil)
        let useAlarm = audible && host.reminderOverridesFocus(at: max(fireDate, now))
        let channelChanged = reminderUsesAlarm.map { $0 != useAlarm } ?? false
        if privacyChanged || channelChanged || reminderSnoozeUntil != snoozeUntil || reminderAudible != audible {
            reminderDeadline = nil
        }
        reminderUsesAlarm = useAlarm
        reminderAudible = audible
        reminderSnoozeUntil = snoozeUntil
        reminderIsPrivate = isPrivate
        if let current = reminderDeadline, current == deadline || (current <= now && deadline <= now) { return }
        if !KeepAliveReminderPolicy.shouldNotify(
            deadline: deadline,
            now: now,
            acknowledged: defaults.object(forKey: Self.acknowledgedDeadlineKey) as? Date
        ) {
            reminderDeadline = deadline
            if privacyChanged || channelChanged {
                reminderWriter.set(.init(deadline: nil, privateTitle: privateTitle))
            }
            return
        }
        reminderDeadline = deadline
        clearedReminder = false
        reminderWriter.set(
            .init(
                deadline: deadline,
                privateTitle: privateTitle,
                sourceID: currentSourceID,
                fireDate: fireDate,
                audible: audible,
                useAlarm: useAlarm
            ),
            force: reminderOutcome == .failed
        )
    }

    private func applyReminder(_ plan: ReminderPlan) async {
        // Record any delivered freshness notification before replacing or removing it.
        let deliveredDates: [Date] = await notifications.deliveredNotifications()
            .filter { $0.request.identifier == Self.reminderID }
            .map { notification in
                let deadline = (notification.request.content.userInfo["deadline"] as? TimeInterval)
                    .map(Date.init(timeIntervalSince1970:)) ?? notification.date
                host?.interruptionDelivered(deadline: deadline, deliveredAt: notification.date)
                return deadline
            }
        deliveredDates.forEach { host?.interruptionChanged(deadline: $0) }
        if !deliveredDates.isEmpty {
            notifications.removeDeliveredNotifications(withIdentifiers: [Self.reminderID])
        }
        if !policy.interruptionDue(at: Date()) { host?.interruptionChanged(deadline: nil) }

        guard let deadline = plan.deadline else {
            _ = await host?.scheduleSystemReminder(deadline: nil, fireDate: nil, title: "")
            notifications.removePendingNotificationRequests(withIdentifiers: [Self.reminderID])
            return
        }

        guard let host else {
            if reminderDeadline == deadline { reminderDeadline = nil }
            return
        }

        let now = Date()
        if let latest = acceptedSample(host: host, now: now), policy.accept(latest, now: now) {
            Task { @MainActor [weak self] in self?.reevaluate() }
            // Newer backfill that is still stale belongs to the existing due episode.
            guard deadline <= now, policy.interruptionDue(at: now) else {
                if reminderDeadline == deadline { reminderDeadline = nil }
                return
            }
        }

        guard host.hasActiveSource, configuration.mode != .off else {
            if reminderDeadline == deadline { reminderDeadline = nil }
            return
        }

        guard plan.sourceID == currentSourceID,
              let fireDate = plan.fireDate,
              fireDate == KeepAliveReminderPolicy.fireDate(
                deadline: deadline,
                snoozeUntil: effectiveSnoozeUntil()
              ),
              host.sourceIdentifier == nil || plan.sourceID == host.sourceIdentifier,
              plan.privateTitle == host.privateReminderTitle,
              plan.audible == host.isReminderSoundEnabled,
              plan.useAlarm == (plan.audible && host.reminderOverridesFocus(at: max(fireDate, Date()))),
              let current = policy.interruptionDeadline,
              KeepAliveReminderPolicy.canApply(planned: deadline, current: current, now: Date()) else {
            if reminderDeadline == deadline { reminderDeadline = nil }
            Task { @MainActor [weak self] in self?.reevaluate() }
            return
        }

        let content = UNMutableNotificationContent()
        let minutes = 6
        content.title = String(localized: "Glucose Data Interrupted", bundle: .main)
        content.body = String(localized: "No new glucose readings for \(minutes) minutes. Open Trio and check the CGM connection.", bundle: .main)
        if let privateTitle = plan.privateTitle {
            content.title = privateTitle
            content.body = ""
        }
        content.sound = plan.audible ? .default : nil
        content.userInfo = ["deadline": deadline.timeIntervalSince1970]
        content.interruptionLevel = .timeSensitive
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, fireDate.timeIntervalSinceNow), repeats: false)
        let request = UNNotificationRequest(identifier: Self.reminderID, content: content, trigger: trigger)

        do {
            // One serialized writer owns both channels. Keep a notification fallback if AlarmKit rejects or lacks permission.
            let scheduled = await host.scheduleSystemReminder(
                deadline: plan.useAlarm ? deadline : nil,
                fireDate: plan.useAlarm ? fireDate : nil,
                title: content.title
            )
            if plan.useAlarm, scheduled {
                notifications.removePendingNotificationRequests(withIdentifiers: [Self.reminderID])
            } else {
                try await notifications.add(request)
            }
            guard reminderDeadline == deadline else { return }
            defaults.set(fireDate, forKey: Self.acknowledgedDeadlineKey)
            if reminderOutcome != .scheduled {
                reminderOutcome = .scheduled
                record(.reminder, .scheduled)
            }
        } catch {
            guard reminderDeadline == deadline else { return }
            reminderDeadline = nil
            reminderOutcome = .failed
            record(.reminder, .failed)
        }
    }

    private func clearReminder() {
        guard !clearedReminder else { return }
        reminderDeadline = nil
        reminderOutcome = nil
        clearedReminder = true
        defaults.removeObject(forKey: Self.acknowledgedDeadlineKey)
        reminderWriter.set(.init(deadline: nil, privateTitle: nil))
    }

    private func endOutage() {
        guard activeOutage != nil else { return }
        activeOutage = nil
        host?.interruptionChanged(deadline: nil)
    }

    private func stopAudio(_ outcome: Outcome, report: Bool = true, notifyOthers: Bool = true) {
        audioGeneration &+= 1
        audioTask?.cancel()
        audioTask = nil
        audioStartInFlight = false
        accountAudio(until: KeepAliveClock.activeSeconds())
        audioAccountedAt = nil
        audio.stop(notifyOthers: notifyOthers)
        if playing { record(.audioMinutes, .sampled, count: Int(audioSessionSeconds / 60), force: true) }
        if playing, report { record(.audio, outcome) }
        playing = false
    }

    private func handleInterruption(type: UInt, options: UInt) {
        switch AVAudioSession.InterruptionType(rawValue: type) {
        case .began:
            interruption.began()
            stopAudio(.interrupted)
            reevaluate()
        case .ended:
            interruption.ended(
                shouldResume: AVAudioSession.InterruptionOptions(rawValue: options).contains(.shouldResume),
                otherAudio: AVAudioSession.sharedInstance().isOtherAudioPlaying
            )
            reevaluate()
        default:
            break
        }
    }

    private func record(_ stage: Stage, _ outcome: Outcome, count: Int? = nil, force: Bool = false) {
        let now = Date()
        if !force, let (previous, date) = recentEvents[stage], previous == outcome, now.timeIntervalSince(date) < 300 { return }
        recentEvents[stage] = (outcome, now)
        var info: [String: Any] = [
            "schema": 1, "feature": "keep_alive", "stage": stage.rawValue, "outcome": outcome.rawValue
        ]
        if let count { info["count"] = min(9_999, max(0, count)) }
        NotificationCenter.default.post(name: .init("com.trio.diagnostics.event"), object: nil, userInfo: info)
    }
}
#endif
