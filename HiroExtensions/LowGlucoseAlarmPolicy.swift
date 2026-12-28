import Foundation

/// Owns the shared acknowledgement window, independently of upstream alarm types.
/// Only explicit confirmation writes the deadline; readings never move it.
final class HiroLowGlucoseAlarmPolicy {
    static let shared = HiroLowGlucoseAlarmPolicy()
    static let pauseDuration: TimeInterval = 900
    private let defaults: UserDefaults
    private let key = "hiro.lowGlucoseAlarm.pauseUntil.v1"
    private let lock = NSLock()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    static func isCurrentLowType(_ rawType: String) -> Bool {
        rawType == "low" || rawType == "urgentLow"
    }

    static func isCurrentLow(managerIdentifier: String, alertIdentifier: String) -> Bool {
        let parts = alertIdentifier.split(separator: ".", omittingEmptySubsequences: false)
        return managerIdentifier == "Trio" && parts.count == 3 && parts[0] == "glucose"
            && isCurrentLowType(String(parts[1])) && !parts[2].isEmpty
    }

    static func acceptsStop(occurrence: String?, current: UUID?) -> Bool {
        guard let occurrence, let id = UUID(uuidString: occurrence), let current else { return false }
        return id == current
    }

    static func acceptsNotificationResponse(managerIdentifier: String, alertIdentifier: String,
                                            explicitAction: Bool, occurrence: String?) -> Bool {
        guard isCurrentLow(managerIdentifier: managerIdentifier, alertIdentifier: alertIdentifier) else { return true }
        return explicitAction && occurrence.flatMap(UUID.init(uuidString:)) != nil
    }

    func pause(until requested: Date, now: Date) {
        let deadline = min(requested, now.addingTimeInterval(Self.pauseDuration))
        guard deadline > now else { return }
        lock.lock()
        defer { lock.unlock() }
        let existing = defaults.object(forKey: key) as? Date ?? .distantPast
        defaults.set(max(existing, deadline), forKey: key)
    }

    func isPaused(at date: Date) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return (defaults.object(forKey: key) as? Date ?? .distantPast) > date
    }
}

/// A device alert may interrupt fallback audio without permanently silencing a low.
struct HiroLowGlucoseAudioRecovery {
    struct Occurrence: Equatable {
        let managerIdentifier: String
        let alertIdentifier: String
        let token: UUID
    }

    private(set) var current: Occurrence?
    private var interruptedLow: Occurrence?

    mutating func willPlay(_ occurrence: Occurrence) {
        if HiroLowGlucoseAlarmPolicy.isCurrentLow(managerIdentifier: occurrence.managerIdentifier,
                                                 alertIdentifier: occurrence.alertIdentifier) {
            interruptedLow = nil
        } else if let current, HiroLowGlucoseAlarmPolicy.isCurrentLow(
            managerIdentifier: current.managerIdentifier, alertIdentifier: current.alertIdentifier
        ) {
            interruptedLow = current
        }
        current = occurrence
    }

    mutating func finished() -> Occurrence? {
        current = nil
        defer { interruptedLow = nil }
        return interruptedLow
    }

    mutating func clearAll() {
        current = nil
        interruptedLow = nil
    }
}
