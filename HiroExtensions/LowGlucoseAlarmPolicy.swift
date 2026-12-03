import Foundation

// Unreleased RED scaffold. Mirrors the absence of a shared low-alarm policy.
final class HiroLowGlucoseAlarmPolicy {
    static let shared = HiroLowGlucoseAlarmPolicy()
    static let pauseDuration: TimeInterval = 900

    init(defaults: UserDefaults = .standard) {}

    static func isCurrentLowType(_ rawType: String) -> Bool { false }

    static func isCurrentLow(managerIdentifier: String, alertIdentifier: String) -> Bool { false }

    static func acceptsStop(occurrence: String?, current: UUID?) -> Bool { true }

    func pause(until requested: Date, now: Date) {}

    func isPaused(at date: Date) -> Bool { false }
}
