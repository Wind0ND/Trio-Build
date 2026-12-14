import Foundation
import LoopKit

/// Private extension settings; neither the upstream alarm model nor its Codable schema changes.
enum HiroRapidGlucosePreferences {
    typealias Direction = HiroGlucoseRatePolicy.Direction
    static let changed = Notification.Name("hiro.rapidGlucose.preferences")
    static func enabledKey(_ direction: Direction) -> String { "hiro.rapidGlucose." + direction.rawValue + ".enabled" }
    static func thresholdKey(_ direction: Direction) -> String { "hiro.rapidGlucose." + direction.rawValue + ".threshold" }
    static func glucoseLimitKey(_ direction: Direction) -> String { "hiro.rapidGlucose." + direction.rawValue + ".glucoseLimit" }
    static func glucoseLimitMgDL(_ direction: Direction, defaults: UserDefaults) -> Double? {
        let mmolL = defaults.double(forKey: glucoseLimitKey(direction))
        return mmolL > 0 && (mmolL * 18).isFinite ? mmolL * 18 : nil
    }
    // Honor an in-flight pre-migration pause. New stops use HiroAlarmControls exclusively.
    static func legacyPauseKey(_ direction: Direction) -> String { "hiro.rapidGlucose." + direction.rawValue + ".pauseUntil" }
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
    private let lock = NSRecursiveLock()
    private let defaults: UserDefaults
    private let controls: HiroAlarmControls
    private let issue: (Alert) -> Void
    private let retract: (Alert.Identifier) -> Void
    private var policy = HiroGlucoseRatePolicy()
    private var firing = Set<HiroGlucoseRatePolicy.Direction>()
    private var observer: NSObjectProtocol?

    init(defaults: UserDefaults = .standard, issue: @escaping (Alert) -> Void,
         retract: @escaping (Alert.Identifier) -> Void) {
        self.defaults = defaults
        controls = HiroAlarmControls(defaults: defaults)
        self.issue = issue
        self.retract = retract
        observer = Foundation.NotificationCenter.default.addObserver(forName: HiroRapidGlucosePreferences.changed,
            object: nil, queue: nil) { [weak self] _ in self?.reset() }
    }
    deinit { if let observer { Foundation.NotificationCenter.default.removeObserver(observer) } }

    func reset() {
        lock.lock(); defer { lock.unlock() }
        policy.reset()
        for direction in firing { retract(HiroRapidGlucosePreferences.identifier(direction)) }
        firing.removeAll()
    }

    func consume(_ readings: [BloodGlucose], source: String, units: GlucoseUnits,
                 expectedInterval: TimeInterval?, now: Date = Date()) {
        lock.lock(); defer { lock.unlock() }
        // A fault at the head of a batch must not replay an older backfill point.
        guard let latest = readings.lazy.filter({ $0.mbg == nil && !$0.isSimulated })
            .max(by: { $0.dateString < $1.dateString }),
            (latest.noise ?? 0) < 3, let glucose = latest.glucose ?? latest.sgv, glucose > 0 else { return }
        let sessionStart = latest.sessionStartDate ?? latest.activationDate
        let sessionOwner = source + "|" + (sessionStart.map { String($0.timeIntervalSince1970) } ?? "unknown")
            + "|" + (latest.transmitterID ?? "unknown")
        // Legacy remote sources may have no manager cadence; use their observed elapsed time.
        let observedInterval = policy.lastProcessedAt.map { latest.dateString.timeIntervalSince($0) } ?? 60
        let cadence = expectedInterval ?? max(45, min(300, observedInterval))
        guard let update = policy.ingest(.init(date: latest.dateString, mgDL: Double(glucose)),
            source: sessionOwner, now: now, expectedInterval: cadence,
            riseThreshold: HiroRapidGlucosePreferences.threshold(.rise, defaults: defaults) * 18,
            fallThreshold: HiroRapidGlucosePreferences.threshold(.fall, defaults: defaults) * 18,
            riseGlucoseMinimum: HiroRapidGlucosePreferences.glucoseLimitMgDL(.rise, defaults: defaults),
            fallGlucoseMaximum: HiroRapidGlucosePreferences.glucoseLimitMgDL(.fall, defaults: defaults)) else { return }
        for direction in HiroGlucoseRatePolicy.Direction.allCases {
            let identifier = HiroRapidGlucosePreferences.identifier(direction)
            let pauseDeadline = defaults.object(forKey: HiroRapidGlucosePreferences.legacyPauseKey(direction)) as? Date ?? .distantPast
            let paused = pauseDeadline > now || controls.pauseUntil(
                manager: identifier.managerIdentifier, identifier: identifier.alertIdentifier, now: now) != nil
            guard let signal = update.signal, signal.direction == direction, !paused,
                  HiroRapidGlucosePreferences.enabled(direction, defaults: defaults) else {
                if firing.remove(direction) != nil { retract(identifier) }
                continue
            }
            // Keep retraction ownership only. Admission and repeat timing are atomic in the manager.
            firing.insert(direction)
            let title = direction == .rise ? String(localized: "Glucose Rising Fast") : String(localized: "Glucose Falling Fast")
            let rate = units == .mmolL ? signal.rateMgDLPerMinute / 18 : signal.rateMgDLPerMinute
            let unit = units == .mmolL ? String(localized: "mmol/L/min") : String(localized: "mg/dL/min")
            let body = String(format: String(localized: "Rate %1$@ %2$@. Glucose %3$@."),
                String(format: "%+.2f", rate), unit, Decimal(signal.sample.mgDL).formatted(withUnits: units))
            let content = Alert.Content(title: title, body: body, acknowledgeActionButtonLabel: String(localized: "OK"))
            let tone = direction == .rise ? GlucoseAlertType.high.defaultSoundFilename : GlucoseAlertType.low.defaultSoundFilename
            let isNight = GlucoseAlertsStore.shared.configuration.isNight(at: now)
            let overridesFocus = controls.overridesFocus(direction == .rise ? .rapidRise : .rapidFall, isNight: isNight)
            issue(Alert(identifier: identifier, foregroundContent: content, backgroundContent: content,
                trigger: .immediate, interruptionLevel: overridesFocus ? .critical : .timeSensitive, sound: .sound(name: tone)))
        }
    }
}
