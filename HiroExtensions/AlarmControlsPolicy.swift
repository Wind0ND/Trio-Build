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
    static let suppressWhileFallingKey = "hiro.highRepeat.suppressWhileFalling"
    static let defaultMatch = 15
    static let defaultObservation = 30
    static let matchRange = 5 ... 30
    static let observationRange = 15 ... 60
    static let fallingWindow: TimeInterval = 15 * 60
    static let fallingMinimumSpan: TimeInterval = 10 * 60
    static let fallingMinimumDropMgDL: Decimal = 3
    static let fallingRecentMinimumDropMgDL: Decimal = 2
    static let fallingExcursionRetention: TimeInterval = 6 * 3600

    static let dictionaryKey = "hiro.highRepeat.issued.v2"
    private static let lock = NSLock()
    private static let maxWindowRetention: TimeInterval = max(
        TimeInterval((matchRange.upperBound + observationRange.upperBound) * 60),
        fallingExcursionRetention
    )

    static func suppressWhileFallingEnabled(defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: suppressWhileFallingKey) as? Bool != false
    }

    /// Returns true only when contiguous clean sensor readings (newest-first) show a genuine
    /// downward trend over 10–15 min AND are still actively falling (not plateaued or rebounding).
    /// - Both 5-min and 1-min CGM require >= 3 mg/dL (~0.17 mmol/L) drop over 10–15 min AND
    ///   >= 2 mg/dL (~0.11 mmol/L) drop over the latest ~5-min leg so flat/plateau readings always alert.
    /// - 5-min CGM: requires latest reading >= 2 mg/dL below the previous reading.
    /// - 1-min CGM: also requires latest reading strictly lower than ~3 min ago and within 1 mg/dL
    ///   of the recent 10-min trough (tolerating only 1 mg/dL quantization noise while alerting on plateau or rebound).
    static func isFallingHighTrend(readings: [(date: Date, glucose: Decimal)]) -> Bool {
        guard let newest = readings.first else { return false }
        let windowed = readings.filter {
            let age = newest.date.timeIntervalSince($0.date)
            return age >= 0 && age <= fallingWindow
        }
        guard windowed.count >= 3, let oldest = windowed.last else { return false }
        let span = newest.date.timeIntervalSince(oldest.date)
        guard span >= fallingMinimumSpan else { return false }
        guard newest.glucose <= oldest.glucose - fallingMinimumDropMgDL else { return false }

        let recentLeg = windowed.filter { newest.date.timeIntervalSince($0.date) <= 6 * 60 }
        let shortRef = recentLeg.last ?? windowed[1]
        guard shortRef.date < newest.date,
              newest.glucose <= shortRef.glucose - fallingRecentMinimumDropMgDL else { return false }

        let latestInterval = newest.date.timeIntervalSince(windowed[1].date)
        if latestInterval >= 180 {
            // Standard 5-min cadence: latest step must drop >= 2 mg/dL (~0.11 mmol/L);
            // flat, sub-0.1 mmol/L plateau, or any upward tick immediately alerts.
            return newest.glucose <= windowed[1].glucose - fallingRecentMinimumDropMgDL
        }

        // High-frequency (1-min) cadence: require latest reading strictly lower than ~3 min ago
        // (catches flat/plateau immediately) AND no rebound (> 1 mg/dL) above the recent 10-min trough.
        let threeMinLeg = windowed.filter { newest.date.timeIntervalSince($0.date) <= 3.5 * 60 }
        guard let tailRef = threeMinLeg.last,
              tailRef.date < newest.date,
              newest.glucose < tailRef.glucose else { return false }
        let priorRecent = windowed.dropFirst().filter { newest.date.timeIntervalSince($0.date) <= 10 * 60 }
        if let trough = priorRecent.map(\.glucose).min(), newest.glucose > trough + 1 {
            return false
        }
        return true
    }

    static func hasAcceptedExcursion(for id: UUID, at now: Date, defaults: UserDefaults = .standard) -> Bool {
        let issued: Date? = lock.withLock {
            (defaults.dictionary(forKey: dictionaryKey) as? [String: Date])?[id.uuidString]
        }
        guard let issued, issued <= now else { return false }
        return now.timeIntervalSince(issued) <= fallingExcursionRetention
    }

    private static func legacyKey(_ id: UUID) -> String { "hiro.highRepeat.issued." + id.uuidString }

    static func accepted(_ identifier: String, at date: Date, defaults: UserDefaults = .standard) {
        let prefix = "glucose.high."
        guard identifier.hasPrefix(prefix), let id = UUID(uuidString: String(identifier.dropFirst(prefix.count))) else { return }
        let postBolusOn = defaults.object(forKey: enabledKey) as? Bool != false
        let fallingOn = suppressWhileFallingEnabled(defaults: defaults)
        if !postBolusOn && !fallingOn {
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

/// Time-bounded emergency quiet mode (e.g. exams/meetings) that silences all routine and critical
/// alerts without altering upstream global Snooze's daily safety contract. Never permanent: always
/// expires automatically at `untilDate` (capped at `maxDuration`).
final class HiroQuietMode {
    static let shared = HiroQuietMode()
    static let untilDateKey = "hiro.quietMode.untilDate"
    static let changedNotification = Notification.Name("hiro.quietMode.changed")
    static let minDuration: TimeInterval = 15 * 60
    static let maxDuration: TimeInterval = 6 * 3600
    static let presetDurations: [TimeInterval] = [30 * 60, 60 * 60, 2 * 3600, 3 * 3600, 4 * 3600]

    private let defaults: UserDefaults
    private let lock = NSLock()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func untilDate(at now: Date = Date()) -> Date? {
        lock.withLock {
            guard let date = defaults.object(forKey: Self.untilDateKey) as? Date, date > now else {
                return nil
            }
            return date
        }
    }

    func isActive(at now: Date = Date()) -> Bool {
        untilDate(at: now) != nil
    }

    /// Returns true if this alert should be completely silenced (no sound, vibration, banner, or AlarmKit)
    /// during Emergency Quiet Mode. Medtrum protected short-temp hardware safety alarms stay exempt.
    func silences(manager: String, identifier: String, at now: Date = Date()) -> Bool {
        guard isActive(at: now) else { return false }
        if HiroAlarmControls.isProtectedShortTemp(manager: manager, identifier: identifier) {
            return false
        }
        return true
    }

    @discardableResult
    func activate(for duration: TimeInterval, now: Date = Date()) -> Date {
        let clamped = min(max(duration, Self.minDuration), Self.maxDuration)
        let deadline = now.addingTimeInterval(clamped)
        lock.withLock {
            defaults.set(deadline, forKey: Self.untilDateKey)
        }
        Foundation.NotificationCenter.default.post(name: Self.changedNotification, object: nil)
        return deadline
    }

    func deactivate() {
        lock.withLock {
            defaults.removeObject(forKey: Self.untilDateKey)
        }
        Foundation.NotificationCenter.default.post(name: Self.changedNotification, object: nil)
    }
}
