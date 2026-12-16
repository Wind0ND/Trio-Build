import Foundation

/// This controls only the audible override. Alert evaluation has its own schedule.
enum HiroFocusWindow: String, CaseIterable, Codable {
    case off, day, night, always

    func applies(isNight: Bool) -> Bool {
        switch self {
        case .off: return false
        case .day: return !isNight
        case .night: return isNight
        case .always: return true
        }
    }
}

/// Original extension settings, independent of upstream Codable alert models.
final class HiroAlarmControls {
    enum Family: String, CaseIterable, Codable {
        case urgentLow, low, forecastLow, high, carbs, rapidRise, rapidFall
        case pumpDelivery, pumpState, cgm, loop, algorithm, meal, data, other
    }
    // Persisted in UserDefaults. Keep the original three values stable.
    enum RingMode: Int { case inherit = 0, timed = 1, untilStopped = 2, off = 3 }
    static let defaultRingDuration: TimeInterval = 120
    static let glucoseRepeatInterval = HiroLowGlucoseAlarmPolicy.pauseDuration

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
        case .off: return 0
        case .timed: return seconds.isFinite && (1 ... 3600).contains(seconds) ? seconds : defaultRingDuration
        }
    }
    static let shared = HiroAlarmControls()
    static let bannersKey = "hiro.alarmControls.foregroundBanners"
    private let defaults: UserDefaults
    init(defaults: UserDefaults = .standard) { self.defaults = defaults }
    static func key(_ family: Family, _ field: String) -> String { "hiro.alarmControls." + family.rawValue + "." + field }
    private static let shortTempPrefix = "com.nightscout.medtrumkit.short-temp-cancel"
    static func isProtectedShortTemp(manager: String, identifier: String) -> Bool {
        manager == "Medtrum" && identifier.hasPrefix(shortTempPrefix)
    }

    static func family(manager: String, identifier: String) -> Family {
        let parts = identifier.split(separator: ".")
        if parts.count >= 2, parts[0] == "glucose" {
            switch parts[1] {
            case "urgentLow": return .urgentLow
            case "low": return .low
            case "forecastedLow": return .forecastLow
            case "high": return .high
            case "carbsRequired": return .carbs
            case "rapidRise", "risingFast": return .rapidRise
            case "rapidFall", "fallingFast": return .rapidFall
            default: break
            }
        }
        if manager == "Trio.mealTimeReminder" { return .meal }
        if identifier == "background-keep-alive-stall" { return .data }
        let value = (manager + "." + identifier).lowercased()
        if identifier.hasPrefix(shortTempPrefix) ||
            value.contains("delivery") || value.contains("occlusion") || value.contains("bolus") { return .pumpDelivery }
        if manager == "trio.aps" {
            return value.contains("loop") ? .loop : .algorithm
        }
        if ["aidex", "ottai", "sibionics", "syai", "dexcom", "g6", "g7", "libre", "cgm"].contains(where: { value.contains($0) }) { return .cgm }
        if ["medtrum", "omni", "dana", "minimed", "tandem", "pump", "tidepool"].contains(where: { value.contains($0) }) { return .pumpState }
        return .other
    }
    // Only hiro-owned alarms use family preferences. Native glucose variants
    // retain their own day/night flag, and device events inherit their tier.
    static func focusKey(_ family: Family) -> String { key(family, "overrideFocus") }
    static func eventKey(_ event: String) -> String { "hiro.alarmControls.event." + event + ".overrideFocus" }

    static func defaultFocus(_ family: Family) -> HiroFocusWindow {
        [.rapidRise, .rapidFall, .meal].contains(family) ? .always : .off
    }

    func overridesFocus(_ family: Family, isNight: Bool) -> Bool {
        let window = defaults.string(forKey: Self.focusKey(family)).flatMap(HiroFocusWindow.init(rawValue:))
        return (window ?? Self.defaultFocus(family)).applies(isNight: isNight)
    }

    func focusOverride(event: String, isNight: Bool) -> Bool? {
        defaults.string(forKey: Self.eventKey(event)).flatMap(HiroFocusWindow.init(rawValue:))?.applies(isNight: isNight)
    }

    func useSystemAlarm(_ family: Family, isNight: Bool) -> Bool {
        overridesFocus(family, isNight: isNight) && !isSilent(family)
    }

    var foregroundBanners: Bool { defaults.bool(forKey: Self.bannersKey) }
    private func mode(for family: Family) -> RingMode {
        RingMode(rawValue: defaults.integer(forKey: Self.key(family, "ringMode"))) ?? .inherit
    }

    func isSilent(_ family: Family) -> Bool { mode(for: family) == .off }

    func ringDuration(manager: String, identifier: String) -> TimeInterval? {
        let family = Self.family(manager: manager, identifier: identifier)
        let mode = mode(for: family)
        // Medtrum checks for active system alarms before it can rely on cancellation protection.
        if (mode == .inherit || mode == .off) && Self.isProtectedShortTemp(manager: manager, identifier: identifier) { return nil }
        return Self.duration(mode: mode, seconds: defaults.double(forKey: Self.key(family, "seconds")))
    }

    static func isGlucose(manager: String, identifier: String) -> Bool {
        isGlucose(family(manager: manager, identifier: identifier))
    }

    private static let lock = NSLock()
    private let pausesKey = "hiro.alarmControls.pauses.v1"
    private func scope(_ manager: String, _ identifier: String) -> String { manager + "|" + identifier }
    func pause(manager: String, identifier: String, now: Date, until: Date? = nil,
               preservingStopAfter issuedAt: Date? = nil) {
        guard Self.isGlucose(manager: manager, identifier: identifier) else { return }
        let deadline = until ?? now.addingTimeInterval(Self.glucoseRepeatInterval)
        guard deadline > now else { return }
        Self.lock.lock(); defer { Self.lock.unlock() }
        var pauses = (defaults.dictionary(forKey: pausesKey) as? [String: Date] ?? [:]).filter { $0.value > now.addingTimeInterval(-86_400) }
        let id = scope(manager, identifier)
        if let issuedAt, let existing = pauses[id], existing > issuedAt { return }
        pauses[id] = max(pauses[id] ?? now, deadline)
        defaults.set(pauses, forKey: pausesKey)
    }
    private func stopDeadline(manager: String, identifier: String) -> Date? {
        Self.lock.lock()
        defer { Self.lock.unlock() }
        return (defaults.dictionary(forKey: pausesKey) as? [String: Date])?[scope(manager, identifier)]
    }

    func pauseUntil(manager: String, identifier: String, now: Date) -> Date? {
        guard Self.isGlucose(manager: manager, identifier: identifier),
              let deadline = stopDeadline(manager: manager, identifier: identifier), deadline > now else { return nil }
        return deadline
    }

    /// Read the same deadline once for both the active pause and the elapsed Stop.
    func glucoseDue(manager: String, identifier: String, last: Date?, now: Date) -> Bool {
        if let deadline = stopDeadline(manager: manager, identifier: identifier) {
            if deadline > now { return false }
            if let last, deadline > last { return true }
        }
        guard let last else { return true }
        guard let duration = ringDuration(manager: manager, identifier: identifier) else { return false }
        return now.timeIntervalSince(last) >= duration + Self.glucoseRepeatInterval
    }
}

/// Owned by TrioAlertManager under its occurrence lock. Producers evaluate the
/// condition, and only accepted issues advance this clock. The journal is audit-only.
struct HiroAlertThrottle {
    private struct Key: Hashable {
        let manager: String
        let identifier: String
    }
    private let controls: HiroAlarmControls
    private var lastAccepted: [Key: Date] = [:]

    init(controls: HiroAlarmControls = .shared) { self.controls = controls }

    mutating func admit(manager: String, identifier: String, now: Date) -> Bool {
        let key = Key(manager: manager, identifier: identifier)
        let last = lastAccepted[key]
        if HiroAlarmControls.isGlucose(manager: manager, identifier: identifier) {
            guard controls.glucoseDue(manager: manager, identifier: identifier, last: last, now: now) else { return false }
        } else if let last, now.timeIntervalSince(last) < 5 * 60 {
            return false
        }
        lastAccepted[key] = now
        return true
    }

    mutating func reset(manager: String, identifier: String) {
        lastAccepted.removeValue(forKey: Key(manager: manager, identifier: identifier))
    }
}

/// One window per accepted high alert. The normal throttle and manual snooze still apply.
enum HiroHighRepeatPolicy {
    static let enabledKey = "hiro.highRepeat.enabled"
    static let matchKey = "hiro.highRepeat.matchMinutes"
    static let observeKey = "hiro.highRepeat.observeMinutes"
    static let defaultMatch = 15
    static let defaultObservation = 30
    static let matchRange = 5 ... 30
    static let observationRange = 15 ... 60

    private static func key(_ id: UUID) -> String { "hiro.highRepeat.issued." + id.uuidString }

    static func accepted(_ identifier: String, at date: Date, defaults: UserDefaults = .standard) {
        let prefix = "glucose.high."
        guard identifier.hasPrefix(prefix), let id = UUID(uuidString: String(identifier.dropFirst(prefix.count))) else { return }
        if defaults.object(forKey: enabledKey) as? Bool == false {
            clear(id, defaults: defaults)
        } else {
            defaults.set(date, forKey: key(id))
        }
    }

    static func clear(_ id: UUID, defaults: UserDefaults = .standard) {
        if defaults.object(forKey: key(id)) != nil { defaults.removeObject(forKey: key(id)) }
    }

    struct Window {
        let issued: Date
        let through: Date
        let observation: TimeInterval

        func observing(_ doses: [Date], at now: Date) -> Bool {
            guard let first = doses.filter({ $0 >= issued && $0 <= through && $0 <= now }).min() else { return false }
            return now < first.addingTimeInterval(observation)
        }
    }

    static func window(for id: UUID, at now: Date, defaults: UserDefaults = .standard) -> Window? {
        guard let issued = defaults.object(forKey: key(id)) as? Date,
              issued <= now, defaults.object(forKey: enabledKey) as? Bool != false else { return nil }
        let match = defaults.object(forKey: matchKey) as? Int ?? defaultMatch
        let observe = defaults.object(forKey: observeKey) as? Int ?? defaultObservation
        guard matchRange.contains(match), observationRange.contains(observe) else { return nil }
        let through = issued.addingTimeInterval(Double(match * 60))
        let observation = TimeInterval(observe * 60)
        guard now < through.addingTimeInterval(observation) else { return nil }
        return Window(issued: issued, through: through, observation: observation)
    }
}
