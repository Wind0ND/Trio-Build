import Foundation

/// Original extension settings, independent of upstream Codable alert models.
final class HiroAlarmControls {
    enum Family: String, CaseIterable, Codable {
        case urgentLow, low, forecastLow, high, carbs, rapidRise, rapidFall
        case pumpDelivery, pumpState, cgm, loop, algorithm, meal, data, other
    }
    enum RingMode: Int { case inherit, timed, untilStopped }
    static let defaultRingDuration: TimeInterval = 120
    static let glucoseRepeatInterval: TimeInterval = 15 * 60

    static let originalGlucoseFamilies: [Family] = [.urgentLow, .low, .forecastLow, .high, .carbs]
    static let rapidGlucoseFamilies: [Family] = [.rapidRise, .rapidFall]
    static let deviceFamilies: [Family] = [.pumpDelivery, .pumpState, .cgm]
    static let backgroundFamilies: [Family] = [.loop, .algorithm, .data]

    static func isGlucose(_ family: Family) -> Bool {
        originalGlucoseFamilies.contains(family) || rapidGlucoseFamilies.contains(family)
    }

    static func duration(mode: RingMode, seconds: TimeInterval) -> TimeInterval? {
        switch mode {
        case .inherit: return defaultRingDuration
        case .untilStopped: return nil
        case .timed: return seconds.isFinite && (1 ... 3600).contains(seconds) ? seconds : defaultRingDuration
        }
    }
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
    func ringDuration(manager: String, identifier: String) -> TimeInterval? {
        let family = Self.family(manager: manager, identifier: identifier)
        let mode = RingMode(rawValue: defaults.integer(forKey: Self.key(family, "ringMode"))) ?? .inherit
        return Self.duration(mode: mode, seconds: defaults.double(forKey: Self.key(family, "seconds")))
    }
    func repeatInterval(manager: String, identifier: String, fallback: TimeInterval) -> TimeInterval {
        customRepeat(manager: manager, identifier: identifier) ?? fallback
    }
    func customRepeat(manager: String, identifier: String) -> TimeInterval? {
        Self.isGlucose(Self.family(manager: manager, identifier: identifier)) ? Self.glucoseRepeatInterval : nil
    }
    var sharedLowPauseLimit: TimeInterval { Self.glucoseRepeatInterval }
    private static let lock = NSLock()
    private let pausesKey = "hiro.alarmControls.pauses.v1"
    private func scope(_ manager: String, _ identifier: String) -> String { manager + "|" + identifier }
    func pause(manager: String, identifier: String, now: Date, until: Date? = nil) {
        guard let interval = customRepeat(manager: manager, identifier: identifier) else { return }
        let deadline = until ?? now.addingTimeInterval(interval)
        guard deadline > now else { return }
        if manager == "Trio", [.low, .urgentLow].contains(Self.family(manager: manager, identifier: identifier)) {
            let low = defaults === UserDefaults.standard ? HiroLowGlucoseAlarmPolicy.shared : HiroLowGlucoseAlarmPolicy(defaults: defaults)
            low.pause(until: deadline, now: now, limit: sharedLowPauseLimit)
        }
        Self.lock.lock(); defer { Self.lock.unlock() }
        var pauses = (defaults.dictionary(forKey: pausesKey) as? [String: Date] ?? [:]).filter { $0.value > now.addingTimeInterval(-86_400) }
        let id = scope(manager, identifier)
        pauses[id] = max(pauses[id] ?? now, deadline)
        defaults.set(pauses, forKey: pausesKey)
    }
    func pauseUntil(manager: String, identifier: String, now: Date) -> Date? {
        guard customRepeat(manager: manager, identifier: identifier) != nil else { return nil }
        Self.lock.lock(); defer { Self.lock.unlock() }
        let deadline = (defaults.dictionary(forKey: pausesKey) as? [String: Date])?[scope(manager, identifier)]
        return deadline.map { $0 > now ? $0 : nil } ?? nil
    }
    /// Called only by a producer that has freshly re-evaluated the original condition.
    func repeatDue(manager: String, identifier: String, last: Date?, now: Date) -> Bool {
        guard let interval = customRepeat(manager: manager, identifier: identifier), let last,
              pauseUntil(manager: manager, identifier: identifier, now: now) == nil else { return false }
        // An actual manual/timed stop is authoritative, including an early Stop of a long ring.
        Self.lock.lock()
        let deadline = (defaults.dictionary(forKey: pausesKey) as? [String: Date])?[scope(manager, identifier)]
        Self.lock.unlock()
        if let deadline, deadline > last { return now >= deadline }
        guard let duration = ringDuration(manager: manager, identifier: identifier) else { return false }
        return now.timeIntervalSince(last) >= duration + interval
    }
}
