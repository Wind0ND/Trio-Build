import Foundation

struct KeepAliveInterruptionState {
    private var active = false
    private var awaitingResume = false
    var blocked: Bool { active || awaitingResume }
    mutating func began() { active = true; awaitingResume = false }
    mutating func ended(shouldResume: Bool, otherAudio: Bool) { active = false; awaitingResume = !shouldResume && otherAudio }
    // Returning to the foreground permits recovery if iOS omitted the end notification.
    mutating func foreground(otherAudio: Bool) { active = false; awaitingResume = otherAudio }
    mutating func wake(otherAudio: Bool) { if !active && !otherAudio { awaitingResume = false } }
}

struct KeepAliveReminderPolicy {
    static func fireDate(deadline: Date, snoozeUntil: Date?) -> Date {
        // A five-minute grid with about one minute of transport/storage latency can
        // reach the six-minute boundary just before the next accepted sample commits.
        // Only notification delivery gets this tolerance; freshness and recovery do not.
        max(deadline.addingTimeInterval(5), snoozeUntil ?? deadline)
    }
    static func acknowledgementAfterSample(_ acknowledged: Date?, sample: Date?, now: Date) -> Date? {
        guard let acknowledged, acknowledged <= now,
              let sample, sample <= now, now.timeIntervalSince(sample) < KeepAlivePolicy.stallInterval else { return acknowledged }
        return nil
    }
    static func canApply(planned: Date, current: Date, now: Date) -> Bool {
        planned == current || (planned <= now && current <= now)
    }
    static func shouldNotify(deadline: Date, now: Date, acknowledged: Date?) -> Bool {
        !(deadline <= now && acknowledged.map { $0 <= now } == true)
    }
}

public enum KeepAliveMode: String, CaseIterable, Identifiable {
    case off, smart, always, periodic

    public var id: String { rawValue }
}

struct KeepAlivePolicy {
    static let stallInterval: TimeInterval = 6 * 60
    // Bound malformed clocks to the longest supported startup (e.g. SiBionics).
    private static let maximumWarmup: TimeInterval = 2 * 60 * 60

    struct Configuration {
        let mode: KeepAliveMode
        let cycleInterval: TimeInterval
        let audioInterval: TimeInterval

        init(mode: String?, cycleMinutes: Int = 30, audioMinutes: Int = 5) {
            self.mode = mode.flatMap(KeepAliveMode.init(rawValue:)) ?? .smart
            let cycle = min(240, max(5, cycleMinutes))
            cycleInterval = TimeInterval(cycle) * 60
            audioInterval = TimeInterval(min(cycle - 1, max(1, audioMinutes))) * 60
        }
    }

    private(set) var latestSample: Date?
    private var warmup: DateInterval?
    private var monitoringSince: Date?
    private var lastRefresh: Date?
    private var backgroundUptime: TimeInterval?

    // Before the first accepted sample there is no sample snapshot to restore.
    // Keep only the source-bound clock, never an invented reading or a delivery receipt.
    struct MonitoringClock: Codable, Equatable {
        let sourceID: String
        let started: Date
        let warmup: DateInterval?
    }

    func monitoringClock(sourceID: String?) -> MonitoringClock? {
        guard let sourceID, let monitoringSince, latestSample == nil || warmup != nil else { return nil }
        return MonitoringClock(sourceID: sourceID, started: monitoringSince, warmup: warmup)
    }

    mutating func restoreMonitoring(_ clock: MonitoringClock?, sourceID: String?, now: Date) {
        guard monitoringSince == nil, let clock, clock.sourceID == sourceID, clock.started <= now else { return }
        monitoringSince = clock.started
        // Active warmup must still be confirmed by the driver. On normal expiry
        // the driver no longer reports warmup; keep the original six-minute deadline.
        if let window = clock.warmup, window.duration > 0, window.duration <= Self.maximumWarmup,
           window.end <= now, window.end >= clock.started {
            warmup = window
        }
    }

    mutating func beginMonitoring(at date: Date) {
        if monitoringSince == nil { monitoringSince = date }
    }

    mutating func endMonitoring() {
        latestSample = nil
        warmup = nil
        monitoringSince = nil
        backgroundUptime = nil
        lastRefresh = nil
    }

    @discardableResult
    mutating func accept(_ timestamp: Date, now: Date) -> Bool {
        guard timestamp <= now else { return false }
        if let previous = latestSample, previous <= now, timestamp <= previous { return false }
        latestSample = timestamp
        return true
    }

    func deadline(interval: TimeInterval) -> Date? {
        (latestSample ?? monitoringSince)?.addingTimeInterval(interval)
    }

    /// Only defer the interruption alert. Recovery still observes the real sample clock.
    mutating func observeWarmup(_ window: DateInterval?, now: Date) {
        if let window, window.start <= now, now < window.end,
           window.duration <= Self.maximumWarmup, latestSample.map({ $0 < window.start }) ?? true {
            warmup = window
        } else if let warmup, now < warmup.end || latestSample.map({ $0 >= warmup.start }) == true {
            // A fault, early exit or accepted reading overrides an earlier prediction.
            self.warmup = nil
        }
        // On normal expiry retain the fixed end for the first reading's six-minute window.
    }

    var interruptionDeadline: Date? {
        if let warmup { return warmup.end.addingTimeInterval(Self.stallInterval) }
        return deadline(interval: Self.stallInterval)
    }

    func interruptionDue(at now: Date) -> Bool {
        interruptionDeadline.map { $0 <= now } ?? false
    }

    func isStale(now: Date, interval: TimeInterval) -> Bool {
        deadline(interval: interval).map { $0 <= now } ?? false
    }

    mutating func backgroundChanged(_ value: Bool, uptime: TimeInterval) {
        backgroundUptime = value ? uptime : nil
    }

    // Periodic timing uses monotonic uptime in the host. The date fallback is useful for a pure policy caller.
    func periodicPhase(configuration: Configuration, now: Date, uptime: TimeInterval? = nil) -> TimeInterval {
        let elapsed: TimeInterval
        if let uptime, let start = backgroundUptime { elapsed = max(0, uptime - start) }
        else { elapsed = max(0, now.timeIntervalSince(monitoringSince ?? now)) }
        return elapsed.truncatingRemainder(dividingBy: configuration.cycleInterval)
    }

    func wantsAudio(configuration: Configuration, now: Date, background: Bool, blocked: Bool,
                    uptime: TimeInterval? = nil) -> Bool {
        guard background, !blocked else { return false }
        switch configuration.mode {
        case .off: return false
        case .always: return true
        case .smart: return isStale(now: now, interval: Self.stallInterval)
        case .periodic: return periodicPhase(configuration: configuration, now: now, uptime: uptime) < configuration.audioInterval
        }
    }

    mutating func reserveRefresh(now: Date) -> Bool {
        if let lastRefresh, now >= lastRefresh, now.timeIntervalSince(lastRefresh) < 60 { return false }
        lastRefresh = now
        return true
    }

}
