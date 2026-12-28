import Foundation
#if canImport(Darwin)
import Darwin
#endif

enum KeepAliveClock {
    /// Monotonic time that advances continuously while the device sleeps (for background window & retry math).
    static func continuousSeconds() -> TimeInterval {
#if canImport(Darwin)
        return TimeInterval(clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)) / 1_000_000_000
#else
        return ProcessInfo.processInfo.systemUptime
#endif
    }

    /// Monotonic CPU active time excluding deep device sleep (for active audio runtime accounting).
    static func activeSeconds() -> TimeInterval {
#if canImport(Darwin)
        return TimeInterval(clock_gettime_nsec_np(CLOCK_UPTIME_RAW)) / 1_000_000_000
#else
        return ProcessInfo.processInfo.systemUptime
#endif
    }
}

private let freshnessStorageLock = NSLock()

struct SourceFreshness: Codable {
    private(set) var sourceID: String?
    private(set) var date: Date?
    mutating func select(_ id: String?) {
        guard sourceID != id else { return }
        sourceID = id; date = nil
    }
    @discardableResult mutating func accept(_ date: Date, sourceID: String, now: Date) -> Bool {
        guard self.sourceID == sourceID, date <= now,
              self.date.map({ $0 > now || date > $0 }) ?? true else { return false }
        self.date = date; return true
    }
    func latest(now: Date) -> Date? { date.flatMap { $0 <= now ? $0 : nil } }
}

struct PeriodicAudioWindows {
    private var lastClosed = -1
    private var starts = Set<Int>()
    mutating func observe(elapsed: TimeInterval, cycle: TimeInterval, on: TimeInterval, started: Bool) -> Int {
        let elapsed = max(0, elapsed)
        let index = Int(elapsed / cycle)
        if started, elapsed.truncatingRemainder(dividingBy: cycle) < on { starts.insert(index) }
        let closed = elapsed < on ? -1 : Int((elapsed - on) / cycle)
        guard closed > lastClosed else { return 0 }
        let missing = closed - lastClosed - starts.filter { $0 > lastClosed && $0 <= closed }.count
        lastClosed = closed
        starts = starts.filter { $0 > closed }
        return missing
    }
}

/// Opaque source epoch survives relaunch; replacing a manager or changing selection starts a new epoch.
public final class KeepAliveSourceIdentity: @unchecked Sendable {
    public static func isReplacement(current: AnyObject?, proposed: AnyObject?) -> Bool {
        guard let proposed else { return false }
        return current !== proposed
    }
    private let defaults: UserDefaults
    private var value = ""
    public init(defaults: UserDefaults = .standard) { self.defaults = defaults }
    public var id: String { freshnessStorageLock.lock(); defer { freshnessStorageLock.unlock() }; return value }
    public func select(_ selection: String, replacing: Bool, legacySelection: String? = nil) {
        freshnessStorageLock.lock(); defer { freshnessStorageLock.unlock() }
        if !replacing, let previous = defaults.string(forKey: "hiro.freshness.selection"),
           previous == selection || previous == legacySelection,
           let existing = defaults.string(forKey: "hiro.freshness.source") {
            if previous != selection { defaults.set(selection, forKey: "hiro.freshness.selection") }
            value = existing
            return
        }
        value = UUID().uuidString
        defaults.set(selection, forKey: "hiro.freshness.selection")
        defaults.set(value, forKey: "hiro.freshness.source")
    }
}

enum AcceptedCGMSnapshotStore {
    static let key = "hiro.freshness.accepted"
    static func load(defaults: UserDefaults = .standard) -> SourceFreshness {
        freshnessStorageLock.lock(); defer { freshnessStorageLock.unlock() }
        return defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(SourceFreshness.self, from: $0) } ?? .init()
    }
    static func record(_ date: Date, sourceID: String, defaults: UserDefaults = .standard) {
        freshnessStorageLock.lock(); defer { freshnessStorageLock.unlock() }
        guard defaults.string(forKey: "hiro.freshness.source") == sourceID else { return }
        var state = defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(SourceFreshness.self, from: $0) } ?? .init()
        state.select(sourceID)
        guard state.accept(date, sourceID: sourceID, now: Date()), let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: key)
    }
}
