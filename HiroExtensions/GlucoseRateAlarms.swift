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
    static func pauseKey(_ direction: Direction) -> String { "hiro.rapidGlucose." + direction.rawValue + ".pauseUntil" }
    static func identifier(_ direction: Direction) -> Alert.Identifier {
        Alert.Identifier(managerIdentifier: "hiro.rate", alertIdentifier: "glucose.rapid" + (direction == .rise ? "Rise" : "Fall") + ".primary")
    }
    static func direction(_ identifier: Alert.Identifier) -> Direction? {
        Direction.allCases.first { self.identifier($0) == identifier }
    }
    static func enabled(_ direction: Direction, defaults: UserDefaults) -> Bool {
        defaults.object(forKey: enabledKey(direction)) == nil || defaults.bool(forKey: enabledKey(direction))
    }
    static func threshold(_ direction: Direction, defaults: UserDefaults) -> Double {
        let stored = defaults.object(forKey: thresholdKey(direction)) as? Double ?? 0.20
        return stored.isFinite && stored >= 0.05 && stored <= 0.50 ? stored : 0.20
    }
    static func pause(_ identifier: Alert.Identifier, now: Date, defaults: UserDefaults = .standard) {
        guard let direction = direction(identifier) else { return }
        let interval = HiroAlarmControls(defaults: defaults).repeatInterval(manager: identifier.managerIdentifier,
            identifier: identifier.alertIdentifier, fallback: 15 * 60)
        defaults.set(now.addingTimeInterval(interval), forKey: pauseKey(direction))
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
    private let issue: (Alert) -> Void
    private let retract: (Alert.Identifier) -> Void
    private var policy = HiroGlucoseRatePolicy()
    private var firing = Set<HiroGlucoseRatePolicy.Direction>()
    private var lastFired: [HiroGlucoseRatePolicy.Direction: Date] = [:]
    private var observer: NSObjectProtocol?

    init(defaults: UserDefaults = .standard, issue: @escaping (Alert) -> Void,
         retract: @escaping (Alert.Identifier) -> Void) {
        self.defaults = defaults; self.issue = issue; self.retract = retract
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
        guard let latest = readings.filter({
            $0.mbg == nil && !$0.isSimulated && ($0.noise ?? 0) < 3 && ($0.glucose ?? $0.sgv ?? 0) > 0
        }).max(by: { $0.dateString < $1.dateString }) else { return }
        let sessionStart = latest.sessionStartDate ?? latest.activationDate
        let sessionOwner = source + "|" + (sessionStart.map { String($0.timeIntervalSince1970) } ?? "unknown")
            + "|" + (latest.transmitterID ?? "unknown")
        // Legacy remote sources may have no manager cadence; use their observed elapsed time.
        let observedInterval = policy.lastProcessedAt.map { latest.dateString.timeIntervalSince($0) } ?? 60
        let cadence = expectedInterval ?? max(45, min(300, observedInterval))
        guard let update = policy.ingest(.init(date: latest.dateString, mgDL: Double(latest.glucose ?? latest.sgv!)),
            source: sessionOwner, now: now, expectedInterval: cadence,
            riseThreshold: HiroRapidGlucosePreferences.threshold(.rise, defaults: defaults) * 18,
            fallThreshold: HiroRapidGlucosePreferences.threshold(.fall, defaults: defaults) * 18,
            riseGlucoseMinimum: HiroRapidGlucosePreferences.glucoseLimitMgDL(.rise, defaults: defaults),
            fallGlucoseMaximum: HiroRapidGlucosePreferences.glucoseLimitMgDL(.fall, defaults: defaults)) else { return }
        let controls = HiroAlarmControls(defaults: defaults)
        for direction in HiroGlucoseRatePolicy.Direction.allCases {
            let identifier = HiroRapidGlucosePreferences.identifier(direction)
            let pauseDeadline = defaults.object(forKey: HiroRapidGlucosePreferences.pauseKey(direction)) as? Date ?? .distantPast
            let paused = pauseDeadline > now || controls.pauseUntil(
                manager: identifier.managerIdentifier, identifier: identifier.alertIdentifier, now: now) != nil
            let active = update.signal?.direction == direction && !paused
                && HiroRapidGlucosePreferences.enabled(direction, defaults: defaults)
            if !active {
                if firing.remove(direction) != nil { retract(identifier) }
                continue
            }
            let stoppedSinceLastFire = lastFired[direction].map { pauseDeadline > $0 && pauseDeadline <= now } ?? false
            guard !firing.contains(direction) || stoppedSinceLastFire || controls.repeatDue(
                manager: identifier.managerIdentifier, identifier: identifier.alertIdentifier, last: lastFired[direction], now: now),
                let signal = update.signal else { continue }
            firing.insert(direction)
            lastFired[direction] = now
            let title = direction == .rise ? String(localized: "Glucose Rising Fast") : String(localized: "Glucose Falling Fast")
            let rate = units == .mmolL ? signal.rateMgDLPerMinute / 18 : signal.rateMgDLPerMinute
            let unit = units == .mmolL ? String(localized: "mmol/L/min") : String(localized: "mg/dL/min")
            let body = String(format: String(localized: "Rate %1$@ %2$@. Glucose %3$@."),
                String(format: "%+.2f", rate), unit, Decimal(signal.sample.mgDL).formatted(withUnits: units))
            let content = Alert.Content(title: title, body: body, acknowledgeActionButtonLabel: String(localized: "OK"))
            let tone = direction == .rise ? GlucoseAlertType.high.defaultSoundFilename : GlucoseAlertType.low.defaultSoundFilename
            issue(Alert(identifier: identifier, foregroundContent: content, backgroundContent: content,
                trigger: .immediate, interruptionLevel: .critical, sound: .sound(name: tone)))
        }
    }
}
