import Foundation

/// Original extension settings, independent of upstream Codable alert models.
final class HiroAlarmControls {
    enum Family: String, CaseIterable, Codable {
        case urgentLow, low, forecastLow, high, carbs, rapidRise, rapidFall
        case pumpDelivery, pumpState, cgm, loop, algorithm, meal, data, other
    }
    enum RingMode: Int { case inherit, timed, untilStopped }
    static let shared = HiroAlarmControls()
    static let bannersKey = "hiro.alarmControls.foregroundBanners"
    static let changed = Notification.Name("hiro.alarmControls.changed")
    let defaults: UserDefaults
    init(defaults: UserDefaults = .standard) { self.defaults = defaults }
    static func key(_ family: Family, _ field: String) -> String { "hiro.alarmControls." + family.rawValue + "." + field }
    static func family(manager: String, identifier: String) -> Family {
        let parts = identifier.split(separator: ".")
        if parts.count >= 2, parts[0] == "glucose" {
            switch parts[1] {
            case "urgentLow": return .urgentLow
            case "low": return .low
            case "forecastedLow": return .forecastLow
            case "high": return .high
            case "carbsRequired": return .carbs
            case "rapidRise": return .rapidRise
            case "rapidFall": return .rapidFall
            default: break
            }
        }
        if manager == "Trio.mealTimeReminder" { return .meal }
        if identifier == "background-keep-alive-stall" { return .data }
        let value = (manager + "." + identifier).lowercased()
        if identifier.hasPrefix("com.nightscout.medtrumkit.short-temp-cancel") ||
            value.contains("delivery") || value.contains("occlusion") || value.contains("bolus") { return .pumpDelivery }
        if manager == "trio.aps" {
            return value.contains("loop") ? .loop : .algorithm
        }
        if ["aidex", "ottai", "sibionics", "syai", "dexcom", "g7", "libre", "cgm"].contains(where: { value.contains($0) }) { return .cgm }
        if ["medtrum", "omni", "dana", "minimed", "pump", "tidepool"].contains(where: { value.contains($0) }) { return .pumpState }
        return .other
    }
    var foregroundBanners: Bool { defaults.bool(forKey: Self.bannersKey) }
    func ringDuration(manager: String, identifier: String, fallback: TimeInterval?) -> TimeInterval? {
        let family = Self.family(manager: manager, identifier: identifier)
        switch RingMode(rawValue: defaults.integer(forKey: Self.key(family, "ringMode"))) ?? .inherit {
        case .inherit: return fallback
        case .untilStopped: return nil
        case .timed:
            let seconds = defaults.double(forKey: Self.key(family, "seconds"))
            return seconds.isFinite && (1 ... 3600).contains(seconds) ? seconds : 6
        }
    }
    func repeatInterval(manager: String, identifier: String, fallback: TimeInterval) -> TimeInterval {
        customRepeat(manager: manager, identifier: identifier) ?? fallback
    }
    func customRepeat(manager: String, identifier: String) -> TimeInterval? {
        let minutes = defaults.double(forKey: Self.key(Self.family(manager: manager, identifier: identifier), "repeatMinutes"))
        return minutes.isFinite && (1 ... 360).contains(minutes) ? minutes * 60 : nil
    }
    /// Low and urgent-low retain one shared stop window, including across restarts.
    var sharedLowPauseLimit: TimeInterval {
        max(900, max(customRepeat(manager: "Trio", identifier: "glucose.low.primary") ?? 0,
                     customRepeat(manager: "Trio", identifier: "glucose.urgentLow.primary") ?? 0))
    }
    private let lock = NSLock()
    private let pausesKey = "hiro.alarmControls.pauses.v1"
    private func scope(_ manager: String, _ identifier: String) -> String { manager + "|" + identifier }
    func pause(manager: String, identifier: String, now: Date, until: Date? = nil) {
        guard let interval = customRepeat(manager: manager, identifier: identifier) else { return }
        let deadline = until ?? now.addingTimeInterval(interval)
        guard deadline > now else { return }
        lock.lock(); defer { lock.unlock() }
        var pauses = (defaults.dictionary(forKey: pausesKey) as? [String: Date] ?? [:]).filter { $0.value > now.addingTimeInterval(-86_400) }
        let id = scope(manager, identifier)
        pauses[id] = max(pauses[id] ?? now, deadline)
        defaults.set(pauses, forKey: pausesKey)
    }
    func pauseUntil(manager: String, identifier: String, now: Date) -> Date? {
        lock.lock(); defer { lock.unlock() }
        let deadline = (defaults.dictionary(forKey: pausesKey) as? [String: Date])?[scope(manager, identifier)]
        return deadline.map { $0 > now ? $0 : nil } ?? nil
    }
    /// Called only by a producer that has freshly re-evaluated the original condition.
    func repeatDue(manager: String, identifier: String, last: Date?, now: Date) -> Bool {
        guard let interval = customRepeat(manager: manager, identifier: identifier), let last,
              pauseUntil(manager: manager, identifier: identifier, now: now) == nil else { return false }
        // An actual manual/timed stop is authoritative, including an early Stop of a long ring.
        lock.lock()
        let deadline = (defaults.dictionary(forKey: pausesKey) as? [String: Date])?[scope(manager, identifier)]
        lock.unlock()
        if let deadline, deadline > last { return now >= deadline }
        let family = Self.family(manager: manager, identifier: identifier)
        let mode = RingMode(rawValue: defaults.integer(forKey: Self.key(family, "ringMode"))) ?? .inherit
        if mode == .untilStopped { return false }
        if mode == .inherit, (manager == "Trio" && (family == .low || family == .urgentLow)) ||
            (manager == "Medtrum" && identifier.hasPrefix("com.nightscout.medtrumkit.short-temp-cancel")) { return false }
        let duration = mode == .timed ? ringDuration(manager: manager, identifier: identifier, fallback: 6) ?? 6 : 0
        return now.timeIntervalSince(last) >= duration + interval
    }
}
