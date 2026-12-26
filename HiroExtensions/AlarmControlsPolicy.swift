import Foundation

/// Controls only the audible Focus/Silence override. Alert evaluation keeps its own schedule.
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

/// Extension timing, Focus-override, and Stop cooldown policies, independent of upstream Codable alert models.
final class HiroAlarmControls {
    enum Family: String, CaseIterable, Codable {
        case urgentLow, low, forecastLow, high, carbs, rapidRise, rapidFall
        case pumpDelivery, pumpState, cgm, loop, algorithm, meal, data, other
    }

    // Persisted in UserDefaults. Keep raw values stable.
    enum RingMode: Int { case inherit = 0, timed = 1, untilStopped = 2, off = 3 }
    static let defaultRingDuration: TimeInterval = 120
    static let defaultRingModeKey = "hiro.alarmControls.defaultRingMode"
    static let defaultRingSecondsKey = "hiro.alarmControls.defaultRingSeconds"
    static let glucoseRepeatInterval = HiroLowGlucoseAlarmPolicy.pauseDuration

    static let originalGlucoseFamilies: [Family] = [.urgentLow, .low, .forecastLow, .high, .carbs]
    static let rapidGlucoseFamilies: [Family] = [.rapidRise, .rapidFall]
    static let deviceFamilies: [Family] = [.pumpDelivery, .pumpState, .cgm]
    static let backgroundFamilies: [Family] = [.loop, .algorithm, .data]

    static func isGlucose(_ family: Family) -> Bool {
        originalGlucoseFamilies.contains(family) || rapidGlucoseFamilies.contains(family)
    }

    static func globalDefaultDuration(defaults: UserDefaults = .standard) -> TimeInterval? {
        let rawMode = defaults.object(forKey: defaultRingModeKey) as? Int ?? RingMode.timed.rawValue
        if rawMode == RingMode.untilStopped.rawValue {
            return nil
        }
        let stored = defaults.object(forKey: defaultRingSecondsKey) as? Double ?? defaultRingDuration
        return stored.isFinite && (1 ... 3600).contains(stored) ? stored : defaultRingDuration
    }

    static func duration(mode: RingMode, seconds: TimeInterval, defaults: UserDefaults = .standard) -> TimeInterval? {
        switch mode {
        case .inherit: return globalDefaultDuration(defaults: defaults)
        case .untilStopped: return nil
        case .off: return 0
        case .timed: return seconds.isFinite && (1 ... 3600).contains(seconds) ? seconds : globalDefaultDuration(defaults: defaults)
        }
    }

    static let shared = HiroAlarmControls()
    static let bannersKey = "hiro.alarmControls.foregroundBanners"
    static let alarmKitEnabledKey = "hiro.alarmControls.alarmKitEnabled"

    private let defaults: UserDefaults
    private let lock = NSLock()
    private let pausesKey = "hiro.alarmControls.pauses.v1"

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    static func key(_ family: Family, _ field: String) -> String { "hiro.alarmControls." + family.rawValue + "." + field }
    private static let shortTempPrefix = "com.nightscout.medtrumkit.short-temp-cancel"
    static func isProtectedShortTemp(manager: String, identifier: String) -> Bool {
        manager == "Medtrum" && identifier.hasPrefix(shortTempPrefix)
    }

    private static let cgmManagerTokens = [
        "aidex", "ottai", "sibionics", "syai", "dexcom", "g6", "g7", "libre", "cgm", "nightscout"
    ]
    private static let pumpManagerTokens = [
        "medtrum", "omni", "dana", "minimed", "tandem", "tidepool", "pump"
    ]
    private static let deliveryIdentifiers: Set<String> = [
        "occlusion", "deliveryuncertain", "bolusfailed", "manualbolusactive", "manualtempbasalactive", "suspendtimeexpired"
    ]
    private static let pumpStateIdentifiers: Set<String> = [
        "reservoirlow", "reservoirempty", "batterylow", "batteryempty", "hardwarefault",
        "deviceexpirationreminder", "deviceexpired", "podshutdownimminent", "commstransient"
    ]
    private static let pumpDeliveryTokens = [
        "delivery", "occlusion", "occlussion", "bolus", "suspend", "maxbasal", "minbasal", "basalcompare", "basalmax"
    ]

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
        if isProtectedShortTemp(manager: manager, identifier: identifier) { return .pumpDelivery }

        let lowerID = identifier.lowercased()
        if manager == "trio.aps" {
            if identifier.hasPrefix("loop.") || identifier == "notLooping" { return .loop }
            if deliveryIdentifiers.contains(lowerID) { return .pumpDelivery }
            if pumpStateIdentifiers.contains(lowerID) { return .pumpState }
            if identifier == "sensorFailure" { return .cgm }
            return .algorithm
        }

        let lowerManager = manager.lowercased()
        if cgmManagerTokens.contains(where: { lowerManager.contains($0) }) { return .cgm }
        if pumpManagerTokens.contains(where: { lowerManager.contains($0) }) {
            return pumpDeliveryTokens.contains(where: { lowerID.contains($0) }) ? .pumpDelivery : .pumpState
        }
        if deliveryIdentifiers.contains(lowerID) { return .pumpDelivery }
        return .other
    }

    // Only extension-owned alarms use family Focus preferences; catalog events carry individual settings.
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

    /// Opt-in flag for routing routine glucose, device, and data alerts to iOS 26+ AlarmKit.
    /// Defaults to `false` so routine alarms pierce Silent/Focus via Critical Notifications + background audio
    /// without displacing Trio's Dynamic Island Live Activity.
    var alarmKitEnabledForAlerts: Bool { defaults.bool(forKey: Self.alarmKitEnabledKey) }

    /// Single gate deciding whether an alert may occupy the AlarmKit system alarm channel:
    /// - Medtrum protected short-temp cancellation ALWAYS uses AlarmKit (Build 39 hardware safety contract).
    /// - Meal-time reminders remain eligible (explicit user timer, zero background churn).
    /// - Loop watchdog alerts NEVER use AlarmKit (eliminates 1,000+ daily chronod reschedule IPCs).
    /// - All other alerts follow `alarmKitEnabledForAlerts` (default off).
    func allowsAlarmKit(manager: String, identifier: String) -> Bool {
        if Self.isProtectedShortTemp(manager: manager, identifier: identifier) {
            return true
        }
        switch Self.family(manager: manager, identifier: identifier) {
        case .meal:
            return true
        case .loop:
            return false
        default:
            return alarmKitEnabledForAlerts
        }
    }

    private func mode(for family: Family) -> RingMode {
        RingMode(rawValue: defaults.integer(forKey: Self.key(family, "ringMode"))) ?? .inherit
    }

    func isSilent(_ family: Family) -> Bool { mode(for: family) == .off }

    func ringDuration(manager: String, identifier: String) -> TimeInterval? {
        let family = Self.family(manager: manager, identifier: identifier)
        let mode = mode(for: family)
        // Medtrum checks for active system alarms before it can rely on cancellation protection.
        if (mode == .inherit || mode == .off) && Self.isProtectedShortTemp(manager: manager, identifier: identifier) { return nil }
        let seconds = defaults.object(forKey: Self.key(family, "seconds")) as? Double ?? Self.defaultRingDuration
        return Self.duration(mode: mode, seconds: seconds, defaults: defaults)
    }

    static func isGlucose(manager: String, identifier: String) -> Bool {
        isGlucose(family(manager: manager, identifier: identifier))
    }

    private func scope(_ manager: String, _ identifier: String) -> String { manager + "|" + identifier }

    func pause(manager: String, identifier: String, now: Date, until: Date? = nil,
               preservingStopAfter issuedAt: Date? = nil) {
        guard Self.isGlucose(manager: manager, identifier: identifier) else { return }
        let deadline = until ?? now.addingTimeInterval(Self.glucoseRepeatInterval)
        guard deadline > now else { return }
        lock.withLock {
            var pauses = (defaults.dictionary(forKey: pausesKey) as? [String: Date] ?? [:])
                .filter { $0.value > now.addingTimeInterval(-86_400) }
            let id = scope(manager, identifier)
            if let issuedAt, let existing = pauses[id], existing > issuedAt { return }
            pauses[id] = max(pauses[id] ?? now, deadline)
            defaults.set(pauses, forKey: pausesKey)
        }
    }

    private func stopDeadline(manager: String, identifier: String) -> Date? {
        lock.withLock { () -> Date? in
            (defaults.dictionary(forKey: pausesKey) as? [String: Date])?[scope(manager, identifier)]
        }
    }

    func pauseUntil(manager: String, identifier: String, now: Date) -> Date? {
        guard Self.isGlucose(manager: manager, identifier: identifier),
              let deadline = stopDeadline(manager: manager, identifier: identifier),
              deadline > now else { return nil }
        return deadline
    }

    /// Single authoritative pause gate unifying the shared current-low cooldown and per-identifier Stop cooldown.
    func isGlucosePaused(
        manager: String,
        identifier: String,
        at now: Date,
        lowPolicy: HiroLowGlucoseAlarmPolicy = .shared
    ) -> Bool {
        if HiroLowGlucoseAlarmPolicy.isCurrentLow(managerIdentifier: manager, alertIdentifier: identifier),
           lowPolicy.isPaused(at: now) {
            return true
        }
        return pauseUntil(manager: manager, identifier: identifier, now: now) != nil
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

/// Owned by TrioAlertManager under its state lock. Producers evaluate the
/// condition, and only accepted issues advance this clock.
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

/// One bounded observation map per accepted high alert. Normal throttle and manual snooze still apply.
enum HiroHighRepeatPolicy {
    static let enabledKey = "hiro.highRepeat.enabled"
    static let matchKey = "hiro.highRepeat.matchMinutes"
    static let observeKey = "hiro.highRepeat.observeMinutes"
    static let defaultMatch = 15
    static let defaultObservation = 30
    static let matchRange = 5 ... 30
    static let observationRange = 15 ... 60

    static let dictionaryKey = "hiro.highRepeat.issued.v2"
    private static let lock = NSLock()
    private static let maxWindowRetention: TimeInterval = TimeInterval((matchRange.upperBound + observationRange.upperBound) * 60)

    private static func legacyKey(_ id: UUID) -> String { "hiro.highRepeat.issued." + id.uuidString }

    static func accepted(_ identifier: String, at date: Date, defaults: UserDefaults = .standard) {
        let prefix = "glucose.high."
        guard identifier.hasPrefix(prefix), let id = UUID(uuidString: String(identifier.dropFirst(prefix.count))) else { return }
        if defaults.object(forKey: enabledKey) as? Bool == false {
            clear(id, defaults: defaults)
            return
        }
        lock.withLock {
            var stored = loadPrunedLocked(at: date, defaults: defaults)
            stored[id.uuidString] = date
            defaults.set(stored, forKey: dictionaryKey)
            defaults.removeObject(forKey: legacyKey(id))
        }
    }

    static func clear(_ id: UUID, defaults: UserDefaults = .standard) {
        lock.withLock {
            var stored = defaults.dictionary(forKey: dictionaryKey) as? [String: Date] ?? [:]
            if stored.removeValue(forKey: id.uuidString) != nil {
                if stored.isEmpty {
                    defaults.removeObject(forKey: dictionaryKey)
                } else {
                    defaults.set(stored, forKey: dictionaryKey)
                }
            }
            if defaults.object(forKey: legacyKey(id)) != nil {
                defaults.removeObject(forKey: legacyKey(id))
            }
        }
    }

    static func earliestEligibleDoseDate(for issued: Date) -> Date {
        // Tolerate whole-minute DatePicker truncation within the same calendar minute
        // and up to 30 seconds of pump hardware RTC lag, while still excluding pre-alert minutes.
        let minuteFloor = Date(timeIntervalSince1970: floor(issued.timeIntervalSince1970 / 60) * 60)
        return min(minuteFloor, issued.addingTimeInterval(-30))
    }

    struct Window {
        let issued: Date
        let through: Date
        let observation: TimeInterval

        var lowerBound: Date { HiroHighRepeatPolicy.earliestEligibleDoseDate(for: issued) }

        func observing(_ doses: [Date], at now: Date) -> Bool {
            let earliest = lowerBound
            guard let first = doses.filter({ $0 >= earliest && $0 <= through && $0 <= now }).min() else { return false }
            return now < first.addingTimeInterval(observation)
        }
    }

    static func window(for id: UUID, at now: Date, defaults: UserDefaults = .standard) -> Window? {
        guard defaults.object(forKey: enabledKey) as? Bool != false else { return nil }
        let issued: Date? = lock.withLock { () -> Date? in
            if let map = defaults.dictionary(forKey: dictionaryKey) as? [String: Date],
               let stored = map[id.uuidString] {
                return stored
            }
            // Migrate any pre-v2 per-UUID key on first read.
            if let legacy = defaults.object(forKey: legacyKey(id)) as? Date {
                var stored = loadPrunedLocked(at: now, defaults: defaults)
                stored[id.uuidString] = legacy
                defaults.set(stored, forKey: dictionaryKey)
                defaults.removeObject(forKey: legacyKey(id))
                return legacy
            }
            return nil
        }
        guard let issued, issued <= now else { return nil }
        let match = defaults.object(forKey: matchKey) as? Int ?? defaultMatch
        let observe = defaults.object(forKey: observeKey) as? Int ?? defaultObservation
        guard matchRange.contains(match), observationRange.contains(observe) else { return nil }
        let through = issued.addingTimeInterval(Double(match * 60))
        let observation = TimeInterval(observe * 60)
        guard now < through.addingTimeInterval(observation) else { return nil }
        return Window(issued: issued, through: through, observation: observation)
    }

    private static func loadPrunedLocked(at now: Date, defaults: UserDefaults) -> [String: Date] {
        let cutoff = now.addingTimeInterval(-maxWindowRetention)
        return (defaults.dictionary(forKey: dictionaryKey) as? [String: Date] ?? [:])
            .filter { $0.value >= cutoff }
    }
}
