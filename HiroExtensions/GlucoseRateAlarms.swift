import Foundation
import LoopKit

/// Extension settings for minute-level rapid glucose change alarms.
enum HiroRapidGlucosePreferences {
    typealias Direction = HiroGlucoseRatePolicy.Direction
    static let changed = Notification.Name("hiro.rapidGlucose.preferences")
    static func enabledKey(_ direction: Direction) -> String { "hiro.rapidGlucose." + direction.rawValue + ".enabled" }
    static func thresholdKey(_ direction: Direction) -> String { "hiro.rapidGlucose." + direction.rawValue + ".threshold" }
    static func glucoseLimitKey(_ direction: Direction) -> String { "hiro.rapidGlucose." + direction.rawValue + ".glucoseLimit" }

    static let glucoseLimitRangeMmolL: ClosedRange<Double> = 2.0 ... 25.0

    static func glucoseLimitMgDL(_ direction: Direction, defaults: UserDefaults) -> Double? {
        let mmolL = defaults.double(forKey: glucoseLimitKey(direction))
        guard mmolL.isFinite, glucoseLimitRangeMmolL.contains(mmolL), (mmolL * 18).isFinite else { return nil }
        return mmolL * 18
    }

    static func identifier(_ direction: Direction) -> Alert.Identifier {
        Alert.Identifier(managerIdentifier: "hiro.rate", alertIdentifier: "glucose.rapid" + (direction == .rise ? "Rise" : "Fall") + ".primary")
    }

    static func enabled(_ direction: Direction, defaults: UserDefaults) -> Bool {
        defaults.object(forKey: enabledKey(direction)) == nil || defaults.bool(forKey: enabledKey(direction))
    }

    static func threshold(_ direction: Direction, defaults: UserDefaults) -> Double {
        let stored = defaults.object(forKey: thresholdKey(direction)) as? Double ?? 0.20
        return stored.isFinite && stored >= 0.05 && stored <= 0.50 ? stored : 0.20
    }
}

/// Only the newest live callback contributes a point; a returned backfill batch cannot manufacture a trend.
final class HiroRapidGlucoseAlarms {
    static let shared = HiroRapidGlucoseAlarms(issue: {
        TrioApp.resolver.resolve(TrioAlertManager.self)?.issueAlert($0)
    }, retract: {
        TrioApp.resolver.resolve(TrioAlertManager.self)?.retractAlert(identifier: $0)
    })

    private let lock = NSLock()
    private let defaults: UserDefaults
    private let controls: HiroAlarmControls
    private let issue: (Alert) -> Void
    private let retract: (Alert.Identifier) -> Void
    private var policy = HiroGlucoseRatePolicy()
    private var firing = Set<HiroGlucoseRatePolicy.Direction>()
    private var observer: NSObjectProtocol?

    init(
        defaults: UserDefaults = .standard,
        issue: @escaping (Alert) -> Void,
        retract: @escaping (Alert.Identifier) -> Void
    ) {
        self.defaults = defaults
        controls = HiroAlarmControls(defaults: defaults)
        self.issue = issue
        self.retract = retract
        observer = Foundation.NotificationCenter.default.addObserver(
            forName: HiroRapidGlucosePreferences.changed,
            object: nil,
            queue: nil
        ) { [weak self] _ in
            self?.reset()
        }
    }

    deinit {
        if let observer {
            Foundation.NotificationCenter.default.removeObserver(observer)
        }
    }

    func reset() {
        let toRetract: [Alert.Identifier] = lock.withLock {
            policy.reset()
            let ids = firing.map { HiroRapidGlucosePreferences.identifier($0) }
            firing.removeAll()
            return ids
        }
        toRetract.forEach(retract)
    }

    func consume(
        _ readings: [BloodGlucose],
        source: String,
        units: GlucoseUnits,
        expectedInterval: TimeInterval?,
        now: Date = Date()
    ) {
        // Compute actions under the state lock, then dispatch alerts outside the lock.
        let actions: (retractions: [Alert.Identifier], alerts: [Alert]) = lock.withLock {
            guard let latest = readings.lazy.filter({ $0.mbg == nil && !$0.isSimulated })
                .max(by: { $0.dateString < $1.dateString }),
                (latest.noise ?? 0) < 3,
                let glucose = latest.glucose ?? latest.sgv,
                glucose > 0 else {
                return ([], [])
            }

            let sessionStart = latest.sessionStartDate ?? latest.activationDate
            let sessionOwner = source + "|" + (sessionStart.map { String($0.timeIntervalSince1970) } ?? "unknown")
                + "|" + (latest.transmitterID ?? "unknown")
            // Legacy remote sources may have no manager cadence; bootstrap at 300s so 5-min cloud transit delays are accepted,
            // then adapt to observed elapsed intervals on subsequent samples.
            let observedInterval = policy.lastProcessedAt.map { latest.dateString.timeIntervalSince($0) } ?? 300
            let cadence = expectedInterval ?? max(45, min(300, observedInterval))
            let riseMinimum = HiroRapidGlucosePreferences.glucoseLimitMgDL(.rise, defaults: defaults)
            let fallMaximum = HiroRapidGlucosePreferences.glucoseLimitMgDL(.fall, defaults: defaults)
            let latestMgDL = Double(glucose)
            guard let update = policy.ingest(
                .init(date: latest.dateString, mgDL: latestMgDL),
                source: sessionOwner,
                now: now,
                expectedInterval: cadence,
                riseThreshold: HiroRapidGlucosePreferences.threshold(.rise, defaults: defaults) * 18,
                fallThreshold: HiroRapidGlucosePreferences.threshold(.fall, defaults: defaults) * 18,
                riseGlucoseMinimum: riseMinimum,
                fallGlucoseMaximum: fallMaximum
            ) else {
                return ([], [])
            }

            var retractions: [Alert.Identifier] = []
            var alerts: [Alert] = []
            let isNight = GlucoseAlertsStore.shared.configuration.isNight(at: now)

            for direction in HiroGlucoseRatePolicy.Direction.allCases {
                let identifier = HiroRapidGlucosePreferences.identifier(direction)
                let paused = controls.isGlucosePaused(
                    manager: identifier.managerIdentifier,
                    identifier: identifier.alertIdentifier,
                    at: now
                )
                let isEnabled = HiroRapidGlucosePreferences.enabled(direction, defaults: defaults)
                guard let signal = update.signal,
                      signal.direction == direction,
                      !paused,
                      isEnabled else {
                    if firing.contains(direction), update.isCollecting, !paused, isEnabled {
                        let withinLimit: Bool = direction == .rise
                            ? (riseMinimum.map { latestMgDL > $0 } ?? true)
                            : (fallMaximum.map { latestMgDL < $0 } ?? true)
                        let trendReversed: Bool = {
                            guard let delta = update.latestDeltaMgDL else { return false }
                            return direction == .rise ? delta <= 0 : delta >= 0
                        }()
                        if withinLimit && !trendReversed {
                            // Keep an actively ringing rapid alarm alive across a brief BLE gap
                            // while new post-gap readings continue in the hazardous range.
                            continue
                        }
                    }
                    if firing.remove(direction) != nil {
                        retractions.append(identifier)
                    }
                    continue
                }

                // Keep retraction ownership only. Admission and repeat timing are atomic in the manager.
                firing.insert(direction)
                let title = direction == .rise ? String(localized: "Glucose Rising Fast") : String(localized: "Glucose Falling Fast")
                let rate = units == .mmolL ? signal.rateMgDLPerMinute / 18 : signal.rateMgDLPerMinute
                let unit = units == .mmolL ? String(localized: "mmol/L/min") : String(localized: "mg/dL/min")
                let body = String(
                    format: String(localized: "Rate %1$@ %2$@. Glucose %3$@."),
                    String(format: "%+.2f", rate),
                    unit,
                    Decimal(signal.sample.mgDL).formatted(withUnits: units)
                )
                let content = Alert.Content(title: title, body: body, acknowledgeActionButtonLabel: String(localized: "OK"))
                let tone = direction == .rise ? GlucoseAlertType.high.defaultSoundFilename : GlucoseAlertType.low.defaultSoundFilename
                let overridesFocus = controls.overridesFocus(direction == .rise ? .rapidRise : .rapidFall, isNight: isNight)
                alerts.append(Alert(
                    identifier: identifier,
                    foregroundContent: content,
                    backgroundContent: content,
                    trigger: .immediate,
                    interruptionLevel: overridesFocus ? .critical : .timeSensitive,
                    sound: .sound(name: tone)
                ))
            }
            return (retractions, alerts)
        }

        actions.retractions.forEach(retract)
        actions.alerts.forEach(issue)
    }
}
