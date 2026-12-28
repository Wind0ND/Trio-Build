import Combine
import CoreData
import Foundation
import LoopKit
import Swinject
import UIKit

/// Evaluates user-configured `GlucoseAlert`s on every new CGM reading and every
/// new determination, then issues / retracts alerts via `TrioAlertManager`.
/// Mirrors the LoopFollow alarm-list model — multiple alarms of the same type
/// are allowed, each with its own threshold / schedule / sound.
///
/// Lookup flow:
///   1. CGM update → fetch latest `GlucoseStored` + prior readings.
///      For each enabled alarm matching the current day/night window:
///        - urgentLow / low: latest ≤ threshold (+ optional persistence)
///        - high: latest ≥ threshold (+ optional persistence)
///        - fallingFast / risingFast: rate over the last 15 min ≥ threshold mg/dL per 5 min, within the glucose limit
///   2. Determination update → blend forecast at the alarm's predictive horizon
///      (forecastedLow: fixed 20 min) and compare to threshold.
///
/// Throttling + snooze are inherited from `TrioAlertManager.issueAlert`. The
/// coordinator additionally tracks per-alarm firing state so it can retract
/// the alert when the condition recovers (no flap-spam).
final class GlucoseAlertCoordinator: Injectable {
    @Injected() private var broadcaster: Broadcaster!
    @Injected() private var glucoseStorage: GlucoseStorage!
    @Injected() private var trioAlertManager: TrioAlertManager!
    @Injected() private var settingsManager: SettingsManager!
    @Injected() private var fetchGlucoseManager: FetchGlucoseManager!

    private let evaluationQueue = DispatchQueue(label: "GlucoseAlertCoordinator.queue")
    private var firingAlertIDs: Set<UUID> = []
    private var subscriptions = Set<AnyCancellable>()
    @SyncAccess private var alertsSnapshot: [GlucoseAlert] = []
    @SyncAccess private var configurationSnapshot = GlucoseAlertConfiguration()

    /// 5 mg/dL recovery margin before we retract a fired alert. Prevents flap
    /// at the threshold boundary.
    static let recoveryMarginMgDL: Decimal = 5

    /// Pure breach predicate. Low family (low/urgentLow/forecastedLow) breaches
    /// when the value is at or below threshold; high breaches at or above.
    /// `carbsRequired` is determination-driven and evaluated separately.
    /// Extracted for unit testing — the instance evaluators call through here.
    static func breached(type: GlucoseAlertType, latestMgDL: Decimal, thresholdMgDL: Decimal) -> Bool {
        switch type {
        case .forecastedLow,
             .low,
             .urgentLow:
            return latestMgDL <= thresholdMgDL
        case .high:
            return latestMgDL >= thresholdMgDL
        case .carbsRequired,
             .fallingFast,
             .risingFast:
            return false
        }
    }

    /// Pure retract predicate. A fired low-family alert retracts once the value
    /// recovers to threshold + margin; a high alert once it falls to
    /// threshold - margin. Extracted for unit testing.
    static func shouldRetract(
        type: GlucoseAlertType,
        latestMgDL: Decimal,
        thresholdMgDL: Decimal,
        recoveryMarginMgDL: Decimal = recoveryMarginMgDL
    ) -> Bool {
        switch type {
        case .forecastedLow,
             .low,
             .urgentLow:
            return latestMgDL >= thresholdMgDL + recoveryMarginMgDL
        case .high:
            return latestMgDL <= thresholdMgDL - recoveryMarginMgDL
        case .carbsRequired,
             .fallingFast,
             .risingFast:
            return false
        }
    }

    /// Window the rate is measured over, ending at the latest reading.
    static let rateWindow: TimeInterval = 15 * 60
    /// Shortest span the rate is computed over. Rejects single-reading jumps.
    static let minimumRateSpan: TimeInterval = 10 * 60
    /// 5 mg/dL per 5 minutes recovery margin before a fired rate alert retracts.
    static let rateRecoveryMarginMgDLPer5Minutes: Decimal = 5

    /// Glucose rate of change in mg/dL per 5 minutes (negative = falling) between the
    /// newest reading and the oldest one within `rateWindow` of it. Nil with
    /// fewer than 3 readings, a span under `minimumRateSpan`, or when the
    /// latest reading no longer moves in the rate's direction. `readings` is
    /// newest first.
    static func rateMgDLPer5Minutes(readings: [(date: Date, glucose: Decimal)]) -> Decimal? {
        guard let newest = readings.first else { return nil }
        let windowed = readings.filter { newest.date.timeIntervalSince($0.date) <= rateWindow }
        guard windowed.count >= 3, let oldest = windowed.last else { return nil }
        let span = newest.date.timeIntervalSince(oldest.date)
        guard span >= minimumRateSpan else { return nil }
        let rate = (newest.glucose - oldest.glucose) / Decimal(span / (5 * 60))
        let latestDelta = windowed[0].glucose - windowed[1].glucose
        guard rate != 0, latestDelta != 0, (rate > 0) == (latestDelta > 0) else { return nil }
        return rate
    }

    /// Falling Fast breaches at or below -threshold while glucose is at or
    /// below its limit, Rising Fast at or above threshold while glucose is at
    /// or above its limit. Level-driven types never breach here.
    static func rateBreached(
        type: GlucoseAlertType,
        rateMgDLPer5Minutes: Decimal?,
        thresholdMgDLPer5Minutes: Decimal,
        latestMgDL: Decimal,
        glucoseLimitMgDL: Decimal?
    ) -> Bool {
        guard let rateMgDLPer5Minutes else { return false }
        switch type {
        case .fallingFast:
            return rateMgDLPer5Minutes <= -thresholdMgDLPer5Minutes && latestMgDL <= (glucoseLimitMgDL ?? latestMgDL)
        case .risingFast:
            return rateMgDLPer5Minutes >= thresholdMgDLPer5Minutes && latestMgDL >= (glucoseLimitMgDL ?? latestMgDL)
        default: return false
        }
    }

    /// Retracts once the rate slows by the margin, or can no longer be
    /// computed.
    static func rateShouldRetract(
        type: GlucoseAlertType,
        rateMgDLPer5Minutes: Decimal?,
        thresholdMgDLPer5Minutes: Decimal
    ) -> Bool {
        guard let rateMgDLPer5Minutes else { return true }
        switch type {
        case .fallingFast: return rateMgDLPer5Minutes > -thresholdMgDLPer5Minutes + rateRecoveryMarginMgDLPer5Minutes
        case .risingFast: return rateMgDLPer5Minutes < thresholdMgDLPer5Minutes - rateRecoveryMarginMgDLPer5Minutes
        default: return false
        }
    }

    static func alarmsToRetractWhenCGMOwnsAlerts(firing: Set<UUID>, in alarms: [GlucoseAlert]) -> [GlucoseAlert] {
        alarms.filter { firing.contains($0.id) && $0.type.isReadingDriven }
    }

    /// Readings older than this are considered stale and won't drive new
    /// alarms — matches `APSManager`'s loop-input freshness gate (12 min,
    /// allowing for one missed CGM transmission on a 5-min schedule).
    /// Without this gate, force-quitting the app and reopening it after a
    /// CGM blackout could fire an alarm based on a 19-min-old reading.
    private static let readingFreshnessWindow: TimeInterval = 12 * 60

    /// Suppresses evaluations for a short window after launch. `firingAlertIDs`
    /// isn't persisted across relaunches, so without this quiet window the
    /// first reading after launch would re-fire any in-flight alarm whose
    /// glucose is still past threshold. UN throttle dedupes the lock-screen
    /// notification (5-min window), but the in-app banner can re-pop. Skipping
    /// the first ~30s lets the picture settle.
    private static let launchQuietWindow: TimeInterval = 30
    private let launchedAt = Date()
    private let postLaunchLock = NSLock()
    private var postLaunchEvaluationTask: Task<Void, Never>?
    private var postLaunchBackgroundTaskID: UIBackgroundTaskIdentifier = .invalid
    private var pendingLaunchDetermination: Determination?
    private var isInLaunchQuietWindow: Bool {
        Date().timeIntervalSince(launchedAt) < Self.launchQuietWindow
    }

    private var effectiveTrioAlertsEnabled: Bool {
        if configurationSnapshot.forceTrioAlertsWhenCGMProvidesOwn { return true }
        return !CGMManagerAlertOwnership.providesOwnGlucoseAlerts(
            manager: fetchGlucoseManager?.cgmManager,
            sourceType: fetchGlucoseManager?.cgmGlucoseSourceType ?? .none
        )
    }

    init(resolver: Resolver) {
        injectServices(resolver)
        let store = GlucoseAlertsStore.shared
        alertsSnapshot = store.alerts
        configurationSnapshot = store.configuration
        let now = Date()
        for alarm in store.alerts where alarm.type.isCurrentLow {
            if let until = alarm.snoozedUntil {
                HiroLowGlucoseAlarmPolicy.shared.pause(until: until, now: now)
            }
        }
        store.$alerts
            .sink { [weak self] new in self?.alertsSnapshot = new }
            .store(in: &subscriptions)
        store.$configuration
            .sink { [weak self] new in self?.configurationSnapshot = new }
            .store(in: &subscriptions)
        broadcaster.register(DeterminationObserver.self, observer: self)
        broadcaster.register(SnoozeObserver.self, observer: self)
        broadcaster.register(GlucoseSnoozeObserver.self, observer: self)
        glucoseStorage.updatePublisher
            .sink { [weak self] _ in
                Task { [weak self] in await self?.evaluateGlucoseAlarms() }
            }
            .store(in: &subscriptions)
    }

    // MARK: - Reading-based evaluation

    typealias AlertReading = (date: Date, glucose: Decimal, isManual: Bool, noise: Int)

    /// A fault marker is evidence of an unavailable reading, never evidence of
    /// either a threshold breach or a recovery. Do not replay the earlier value.
    static func readingInput(_ readings: [AlertReading], at now: Date)
        -> (level: Decimal, evaluateRate: Bool, rate: Decimal?)?
    {
        guard let latest = readings.first,
              (-BaseGlucoseStorage.maxFutureClockSkew ... readingFreshnessWindow).contains(now.timeIntervalSince(latest.date)),
              latest.noise < 3, latest.glucose > 0 else { return nil }
        // A fingerstick can inform level alarms, but cannot renew, cancel or
        // supply a glucose limit for a trend from a different measurement.
        guard !latest.isManual else { return (latest.glucose, false, nil) }
        let sensor = readings.filter { !$0.isManual && latest.date.timeIntervalSince($0.date) <= rateWindow }
        let contiguous = sensor.prefix { $0.noise < 3 && $0.glucose > 0 }
        let rate = rateMgDLPer5Minutes(readings: contiguous.map { (date: $0.date, glucose: $0.glucose) })
        return (latest.glucose, rate != nil || contiguous.count == sensor.count, rate)
    }

    /// Schedules a single deferred evaluation for when `launchQuietWindow` ends so
    /// cold-start BLE wakeups never drop non-urgent alarms, flushing immediately if
    /// iOS reclaims background execution time before the 30s window elapses.
    private func schedulePostLaunchEvaluationIfNeeded(determination: Determination? = nil) {
        let remaining = launchedAt.addingTimeInterval(Self.launchQuietWindow).timeIntervalSinceNow
        guard remaining > 0 else { return }

        var shouldStartTask = false
        postLaunchLock.withLock {
            if let determination {
                pendingLaunchDetermination = determination
            }
            if postLaunchEvaluationTask == nil {
                shouldStartTask = true
            }
        }
        guard shouldStartTask else { return }

        Task { @MainActor [weak self] in
            guard let self else { return }
            let bgID = UIApplication.shared.beginBackgroundTask(withName: "Post-Launch Glucose Alert Evaluation") { [weak self] in
                self?.flushPostLaunchEvaluationNow()
            }
            self.postLaunchLock.withLock {
                if self.postLaunchBackgroundTaskID != .invalid, bgID != .invalid {
                    UIApplication.shared.endBackgroundTask(bgID)
                } else {
                    self.postLaunchBackgroundTaskID = bgID
                }
            }
        }

        let task = Task { [weak self] in
            try? await Task.sleep(for: .seconds(max(0.05, remaining)))
            guard !Task.isCancelled else { return }
            await self?.runFlushedPostLaunchEvaluation()
        }
        postLaunchLock.withLock {
            postLaunchEvaluationTask = task
        }
    }

    private func flushPostLaunchEvaluationNow() {
        let taskToCancel: Task<Void, Never>? = postLaunchLock.withLock {
            let existing = postLaunchEvaluationTask
            postLaunchEvaluationTask = nil
            return existing
        }
        taskToCancel?.cancel()
        Task { [weak self] in
            await self?.runFlushedPostLaunchEvaluation()
        }
    }

    private func runFlushedPostLaunchEvaluation() async {
        let determination: Determination? = postLaunchLock.withLock {
            postLaunchEvaluationTask = nil
            let captured = pendingLaunchDetermination
            pendingLaunchDetermination = nil
            return captured
        }
        await evaluateGlucoseAlarms(bypassQuietWindow: true)
        if let determination {
            await withCheckedContinuation { continuation in
                evaluationQueue.async { [weak self] in
                    if let self, determination.isSimulated == (self.glucoseStorage.mockPumpConnected == true) {
                        self.evaluateForecast(determination, bypassQuietWindow: true)
                        self.evaluateCarbsRequired(determination, bypassQuietWindow: true)
                    }
                    continuation.resume()
                }
            }
        }
        let bgID: UIBackgroundTaskIdentifier = postLaunchLock.withLock {
            let id = postLaunchBackgroundTaskID
            postLaunchBackgroundTaskID = .invalid
            return id
        }
        if bgID != .invalid {
            await MainActor.run {
                UIApplication.shared.endBackgroundTask(bgID)
            }
        }
    }

    /// Two-stage: async-fetch the latest value (Core Data perform), then hop
    /// onto `evaluationQueue` to mutate `firingAlertIDs` safely.
    private func evaluateGlucoseAlarms(bypassQuietWindow: Bool = false) async {
        let quietWindowActive = !bypassQuietWindow && isInLaunchQuietWindow
        guard effectiveTrioAlertsEnabled else {
            retractReadingDrivenFiringAlarms()
            return
        }
        let readings = await fetchRecentReadings()
        let now = Date()
        guard let input = Self.readingInput(readings, at: now) else { return }
        let snapshot = alertsSnapshot
        let configuration = configurationSnapshot
        if quietWindowActive {
            schedulePostLaunchEvaluationIfNeeded()
            let urgentOnly = snapshot.filter { $0.type == .urgentLow }
            guard !urgentOnly.isEmpty else { return }
            evaluationQueue.async { [weak self] in
                self?.applyReadingBasedEvaluation(
                    observing: [],
                    latestValue: input.level,
                    evaluateRate: false,
                    rateMgDLPer5Minutes: nil,
                    snapshot: urgentOnly,
                    configuration: configuration,
                    now: now
                )
            }
            return
        }
        let observing = await HiroHighRepeatPolicy.observingIDs(
            alarms: snapshot, level: input.level, now: now, simulated: glucoseStorage.mockPumpConnected == true
        )
        let isFallingHighTrend: Bool = {
            guard HiroHighRepeatPolicy.suppressWhileFallingEnabled(),
                  let latest = readings.first, !latest.isManual else { return false }
            let sensor = readings.filter { !$0.isManual && latest.date.timeIntervalSince($0.date) <= Self.rateWindow }
            let contiguous = sensor.prefix { $0.noise < 3 && $0.glucose > 0 }
            return HiroHighRepeatPolicy.isFallingHighTrend(
                readings: contiguous.map { (date: $0.date, glucose: $0.glucose) }
            )
        }()
        evaluationQueue.async { [weak self] in
            self?.applyReadingBasedEvaluation(
                observing: observing,
                isFallingHighTrend: isFallingHighTrend,
                latestValue: input.level,
                evaluateRate: input.evaluateRate,
                rateMgDLPer5Minutes: input.rate,
                snapshot: snapshot,
                configuration: configuration,
                now: now
            )
        }
    }

    private func applyReadingBasedEvaluation(
        observing: Set<UUID>,
        isFallingHighTrend: Bool = false,
        latestValue: Decimal,
        evaluateRate: Bool,
        rateMgDLPer5Minutes: Decimal?,
        snapshot: [GlucoseAlert],
        configuration: GlucoseAlertConfiguration,
        now: Date
    ) {
        dispatchPrecondition(condition: .onQueue(evaluationQueue))
        // Iterate in type priority order so we can suppress lesser low-family
        // alarms when a more severe one is firing (urgent low > low). Without
        // this, glucose=60 with both urgent-low (54) AND low (70) configured
        // would surface two in-app alerts for the same low event. Falling
        // Fast is likewise suppressed while either low alarm is firing, and
        // Rising Fast while High is.
        let sorted = snapshot.sorted { $0.type.priority < $1.type.priority }
        var urgentLowFiring = false
        var lowFiring = false
        var highFiring = false
        for alarm in sorted where alarm.type.isReadingDriven {
            // Skip only a repeat. Do not cancel the original alert or suppress Rising Fast.
            if alarm.type == .high, observing.contains(alarm.id),
               !isAlarmSnoozed(alarm, at: now), isActive(alarm, at: now, configuration: configuration) { continue }
            if alarm.type == .high, isFallingHighTrend,
               alarm.shouldEvaluate, !isAlarmSnoozed(alarm, at: now),
               isActive(alarm, at: now, configuration: configuration),
               Self.breached(type: .high, latestMgDL: latestValue, thresholdMgDL: alarm.thresholdMgDL),
               firingAlertIDs.contains(alarm.id) || HiroHighRepeatPolicy.hasAcceptedExcursion(for: alarm.id, at: now)
            {
                firingAlertIDs.insert(alarm.id)
                highFiring = true
                continue
            }
            if alarm.type.isRateDriven && !evaluateRate { continue }
            if alarm.type == .low, urgentLowFiring {
                retractIfFiring(alarm)
                continue
            }
            if alarm.type == .fallingFast, urgentLowFiring || lowFiring {
                retractIfFiring(alarm)
                continue
            }
            if alarm.type == .risingFast, highFiring {
                retractIfFiring(alarm)
                continue
            }
            evaluateReadingBased(
                alarm,
                latestMgDL: latestValue,
                rateMgDLPer5Minutes: rateMgDLPer5Minutes,
                now: now,
                configuration: configuration
            )
            if alarm.type == .urgentLow, firingAlertIDs.contains(alarm.id) {
                urgentLowFiring = true
            }
            if alarm.type == .low, firingAlertIDs.contains(alarm.id) {
                lowFiring = true
            }
            if alarm.type == .high, firingAlertIDs.contains(alarm.id) {
                highFiring = true
            }
        }
    }

    private func evaluateReadingBased(
        _ alarm: GlucoseAlert,
        latestMgDL: Decimal,
        rateMgDLPer5Minutes: Decimal?,
        now: Date,
        configuration: GlucoseAlertConfiguration
    ) {
        guard alarm.shouldEvaluate, !isAlarmSnoozed(alarm, at: now),
              isActive(alarm, at: now, configuration: configuration)
        else {
            retractIfFiring(alarm)
            return
        }

        if alarm.type == .forecastedLow {
            return // handled via determinationDidUpdate
        }
        if alarm.type.isRateDriven {
            if Self.rateBreached(
                type: alarm.type,
                rateMgDLPer5Minutes: rateMgDLPer5Minutes,
                thresholdMgDLPer5Minutes: alarm.thresholdMgDL,
                latestMgDL: latestMgDL,
                glucoseLimitMgDL: alarm.glucoseLimitMgDL
            ) {
                fireIfNeeded(alarm, valueMgDL: latestMgDL)
            } else if firingAlertIDs.contains(alarm.id),
                      Self.rateShouldRetract(
                          type: alarm.type,
                          rateMgDLPer5Minutes: rateMgDLPer5Minutes,
                          thresholdMgDLPer5Minutes: alarm.thresholdMgDL
                      )
            {
                retractIfFiring(alarm)
            }
            return
        }
        let breached = Self.breached(
            type: alarm.type,
            latestMgDL: latestMgDL,
            thresholdMgDL: alarm.thresholdMgDL
        )

        if breached {
            fireIfNeeded(alarm, valueMgDL: latestMgDL)
        } else {
            if alarm.type == .high,
               Self.shouldRetract(type: .high, latestMgDL: latestMgDL, thresholdMgDL: alarm.thresholdMgDL)
            {
                HiroHighRepeatPolicy.clear(alarm.id)
            }
            if shouldRetract(alarm, latestMgDL: latestMgDL) {
                retractIfFiring(alarm)
            }
        }
    }

    // MARK: - Forecast-based evaluation

    private func evaluateForecast(_ determination: Determination, bypassQuietWindow: Bool = false) {
        if !bypassQuietWindow, isInLaunchQuietWindow {
            schedulePostLaunchEvaluationIfNeeded(determination: determination)
            return
        }
        // No CGM-ownership guard here, unlike the reading path: a CGM app can
        // alarm on the current reading, but it cannot compute Trio's oref
        // forecast, so it can never cover this alarm. Same reasoning as
        // `evaluateCarbsRequired`, and it matches what the settings screen
        // shows the user — only reading-driven types move into the
        // "Handled by CGM App" section.
        let snapshot = alertsSnapshot
        let configuration = configurationSnapshot
        let now = Date()

        // Suppress forecasted-low if any urgent-low or low alarm is already
        // firing — the forecast came true (or worse), no point preempting
        // it with a second alert.
        let lowFamilyFiring = snapshot.contains { alarm in
            (alarm.type == .urgentLow || alarm.type == .low)
                && firingAlertIDs.contains(alarm.id)
        }

        for alarm in snapshot where alarm.type == .forecastedLow {
            if lowFamilyFiring {
                retractIfFiring(alarm)
                continue
            }
            evaluateForecastBased(alarm, determination: determination, now: now, configuration: configuration)
        }
    }

    private func evaluateForecastBased(
        _ alarm: GlucoseAlert,
        determination: Determination,
        now: Date,
        configuration: GlucoseAlertConfiguration
    ) {
        guard alarm.shouldEvaluate, !isAlarmSnoozed(alarm, at: now),
              isActive(alarm, at: now, configuration: configuration),
              let result = ForecastedGlucoseEvaluator.evaluate(determination: determination)
        else {
            retractIfFiring(alarm)
            return
        }

        if result.predictedGlucose <= alarm.thresholdMgDL {
            fireIfNeeded(alarm, valueMgDL: result.predictedGlucose)
        } else if shouldRetract(alarm, latestMgDL: result.predictedGlucose) {
            retractIfFiring(alarm)
        }
    }

    // MARK: - Carbs-required evaluation

    /// Mirrors `evaluateForecast` for the carbs-required alarms. The alarm
    /// threshold (grams, stored in `thresholdMgDL`) is independent from the
    /// tab badge's threshold — surfaces are configured separately so the
    /// user can have a low-threshold badge for awareness and a higher-
    /// threshold alarm for active interruption.
    private func evaluateCarbsRequired(_ determination: Determination, bypassQuietWindow: Bool = false) {
        if !bypassQuietWindow, isInLaunchQuietWindow {
            schedulePostLaunchEvaluationIfNeeded(determination: determination)
            return
        }
        let snapshot = alertsSnapshot
        let configuration = configurationSnapshot
        let now = Date()
        let carbsReq: Decimal? = determination.carbsReq

        for alarm in snapshot where alarm.type == .carbsRequired {
            guard alarm.shouldEvaluate, !isAlarmSnoozed(alarm, at: now),
                  isActive(alarm, at: now, configuration: configuration)
            else {
                retractIfFiring(alarm)
                continue
            }
            if let carbs = carbsReq, carbs >= alarm.thresholdMgDL {
                fireIfNeeded(alarm, valueMgDL: carbs)
            } else {
                retractIfFiring(alarm)
            }
        }
    }

    // MARK: - Issue / retract bookkeeping

    /// Called only from the evaluation queue (forecast + reading paths both
    /// dispatch through `evaluationQueue` before invoking the evaluators),
    /// so `firingAlertIDs` is serialized without an extra `.sync` hop.
    private func fireIfNeeded(_ alarm: GlucoseAlert, valueMgDL: Decimal) {
        dispatchPrecondition(condition: .onQueue(evaluationQueue))
        let id = alertID(for: alarm)
        let now = Date()
        guard HiroAlarmControls.shared.pauseUntil(manager: id.managerIdentifier, identifier: id.alertIdentifier, now: now) == nil else { return }
        // Keep condition state for priority and retraction. Only the alert
        // manager decides when a still-active condition may sound again.
        firingAlertIDs.insert(alarm.id)

        let title = Self.notificationTitle(for: alarm)
        let body = bodyText(for: alarm, valueMgDL: valueMgDL)
        let content = Alert.Content(
            title: title,
            body: body,
            acknowledgeActionButtonLabel: String(localized: "OK")
        )
        let alert = Alert(
            identifier: id,
            foregroundContent: content,
            backgroundContent: content,
            trigger: .immediate,
            interruptionLevel: alarm.focusWindow.applies(isNight: configurationSnapshot.isNight(at: now)) ? .critical : .timeSensitive,
            sound: alarm.playsSound ? .sound(name: alarm.soundFilename) : nil
        )
        trioAlertManager.issueAlert(alert)
    }

    static func notificationTitle(for alarm: GlucoseAlert) -> String {
        return alarm.displayName
    }

    private func retractIfFiring(_ alarm: GlucoseAlert) {
        dispatchPrecondition(condition: .onQueue(evaluationQueue))
        if alarm.type == .high {
            HiroHighRepeatPolicy.clear(alarm.id)
        }
        guard firingAlertIDs.contains(alarm.id) else { return }
        firingAlertIDs.remove(alarm.id)
        trioAlertManager.retractAlert(identifier: alertID(for: alarm))
    }

    private func retractReadingDrivenFiringAlarms() {
        evaluationQueue.async { [weak self] in
            guard let self, !self.firingAlertIDs.isEmpty else { return }
            let toRetract = Self.alarmsToRetractWhenCGMOwnsAlerts(
                firing: self.firingAlertIDs,
                in: self.alertsSnapshot
            )
            for alarm in toRetract {
                self.retractIfFiring(alarm)
            }
        }
    }

    private func shouldRetract(_ alarm: GlucoseAlert, latestMgDL: Decimal) -> Bool {
        dispatchPrecondition(condition: .onQueue(evaluationQueue))
        guard firingAlertIDs.contains(alarm.id) else { return false }
        return Self.shouldRetract(
            type: alarm.type,
            latestMgDL: latestMgDL,
            thresholdMgDL: alarm.thresholdMgDL
        )
    }

    private func alertID(for alarm: GlucoseAlert) -> Alert.Identifier {
        let typeSlug: String
        switch alarm.type {
        case .urgentLow: typeSlug = "urgentLow"
        case .low: typeSlug = "low"
        case .fallingFast: typeSlug = "fallingFast"
        case .forecastedLow: typeSlug = "forecastedLow"
        case .high: typeSlug = "high"
        case .risingFast: typeSlug = "risingFast"
        case .carbsRequired: typeSlug = "carbsRequired"
        }
        return Alert.Identifier(
            managerIdentifier: BaseTrioAlertManager.managerIdentifier,
            alertIdentifier: "glucose.\(typeSlug).\(alarm.id.uuidString)"
        )
    }

    private func bodyText(for alarm: GlucoseAlert, valueMgDL: Decimal) -> String {
        let units = settingsManager.settings.units
        let valueString = valueMgDL.formatted(withUnits: units)
        let limitString = alarm.thresholdMgDL.formatted(withUnits: units)
        switch alarm.type {
        case .low,
             .urgentLow:
            return String(
                format: String(localized: "Glucose %1$@."),
                valueString, limitString
            )
        case .forecastedLow:
            return String(
                format: String(localized: "Your glucose may go below %2$@ in %1$d min."),
                ForecastedGlucoseEvaluator.defaultHorizonMinutes, limitString
            )
        case .high:
            return String(
                format: String(localized: "Glucose %1$@."),
                valueString, limitString
            )
        case .fallingFast:
            return String(
                format: String(localized: "Glucose %@, falling fast."),
                valueString
            )
        case .risingFast:
            return String(
                format: String(localized: "Glucose %@, rising fast."),
                valueString
            )
        case .carbsRequired:
            return String(
                format: String(localized: "To prevent LOW required %d g of carbs"),
                Int(NSDecimalNumber(decimal: valueMgDL).intValue)
            )
        }
    }

    // MARK: - Helpers

    private func isAlarmSnoozed(_ alarm: GlucoseAlert, at date: Date) -> Bool {
        if alarm.type.isCurrentLow, HiroLowGlucoseAlarmPolicy.shared.isPaused(at: date) { return true }
        guard let until = alarm.snoozedUntil else { return false }
        return until > date
    }

    private func isActive(_ alarm: GlucoseAlert, at date: Date, configuration: GlucoseAlertConfiguration) -> Bool {
        switch alarm.activeOption {
        case .always: return true
        case .day: return !configuration.isNight(at: date)
        case .night: return configuration.isNight(at: date)
        }
    }

    /// Readings from the last `readingFreshnessWindow + rateWindow`, newest
    /// first, enough for the latest-reading gate and the fall rate.
    /// Async fetch matching Trio's standard Core Data pattern — never blocks
    /// the caller's thread, never lets a `GlucoseStored` managed object cross
    /// queue boundaries (would otherwise trip
    /// `_PFAssertSafeMultiThreadedAccess_impl`).
    private func fetchRecentReadings() async -> [AlertReading] {
        let cutoff = Date().addingTimeInterval(-(Self.readingFreshnessWindow + Self.rateWindow))
        let predicate = NSPredicate(format: "date >= %@", cutoff as NSDate)
        let context = CoreDataStack.shared.newTaskContext()
        context.name = "GlucoseAlertCoordinator.fetchRecentReadings"
        do {
            let results = try await CoreDataStack.shared.fetchEntitiesAsync(
                ofType: GlucoseStored.self,
                onContext: context,
                predicate: glucoseStorage.activeReadings(matching: predicate),
                key: "date",
                ascending: false
            )
            return await context.perform {
                ((results as? [GlucoseStored]) ?? []).compactMap { reading in
                    guard let date = reading.date else { return nil }
                    return (date: date, glucose: Decimal(reading.glucose), isManual: reading.isManual,
                            noise: reading.noise?.intValue ?? 0)
                }
            }
        } catch {
            warning(.alerts, "Fetching recent glucose for glucose alerts failed", error: error)
            return []
        }
    }
}

extension GlucoseAlertCoordinator: DeterminationObserver {
    func determinationDidUpdate(_ determination: Determination) {
        evaluationQueue.async { [weak self] in
            guard let self, determination.isSimulated == (self.glucoseStorage.mockPumpConnected == true) else { return }
            self.evaluateForecast(determination)
            self.evaluateCarbsRequired(determination)
        }
    }
}

extension GlucoseAlertCoordinator: SnoozeObserver {
    /// Global snooze (Snooze module / lock-screen action). Clear all firing
    /// IDs so the post-snooze evaluation can re-fire fresh if any condition
    /// still breaches.
    func snoozeDidChange(_ untilDate: Date) {
        setSnooze(until: untilDate) { !$0.shortSnoozeOnly }
    }
}

extension GlucoseAlertCoordinator: GlucoseSnoozeObserver {
    /// Per-type snooze from an in-app banner tap / swipe / menu choice.
    /// Stamps `snoozedUntil` on every matching `GlucoseAlert`, retracts every
    /// in-flight alert of that type (so a stacked deck of multiple low
    /// alarms dismisses as one unit), and drops matching entries from
    /// `firingAlertIDs` so the next post-snooze reading evaluates fresh.
    func snoozeGlucoseType(_ type: GlucoseAlertType, until untilDate: Date) {
        setSnooze(until: untilDate) { type.isCurrentLow ? $0.type.isCurrentLow : $0.type == type }
    }

    private func setSnooze(until untilDate: Date, matching: @escaping (GlucoseAlert) -> Bool) {
        DispatchQueue.main.async {
            let store = GlucoseAlertsStore.shared
            var updated = store.alerts
            var matchingAlarms: [GlucoseAlert] = []
            let now = Date()
            for index in updated.indices where matching(updated[index]) {
                updated[index].snoozedUntil = updated[index].snoozeEnd(untilDate, now: now)
                matchingAlarms.append(updated[index])
            }
            guard !matchingAlarms.isEmpty else { return }
            store.alerts = updated
            for alarm in matchingAlarms {
                self.trioAlertManager.retractAlert(identifier: self.alertID(for: alarm))
            }
            let ids = Set(matchingAlarms.map(\.id))
            self.evaluationQueue.async { [weak self] in
                self?.firingAlertIDs.subtract(ids)
            }
        }
    }
}
