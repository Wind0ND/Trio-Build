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
    static func family(manager: String, identifier: String) -> Family { .other }
    var foregroundBanners: Bool { true }
    func ringDuration(manager: String, identifier: String, fallback: TimeInterval?) -> TimeInterval? { fallback }
    func repeatInterval(manager: String, identifier: String, fallback: TimeInterval) -> TimeInterval { fallback }
    func customRepeat(manager: String, identifier: String) -> TimeInterval? { nil }
    func pause(manager: String, identifier: String, now: Date, until: Date? = nil) {}
    func pauseUntil(manager: String, identifier: String, now: Date) -> Date? { nil }
    func repeatDue(manager: String, identifier: String, last: Date?, now: Date) -> Bool { false }
}
