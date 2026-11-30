import Foundation
import os

/// The kit's one diagnostic channel.
///
/// Every line goes to `os.Logger` under the `HiroSibionicsKit` subsystem and into a
/// bounded in-memory ring that the settings screen can export (Task 21). The
/// ring is bounded because it exists for a support report, not for analytics;
/// nothing here is persisted or uploaded.
///
/// Sensor serials, BLE addresses and queue identifiers must never be passed to
/// this type. Callers log a hashed identifier when they need to correlate
/// lines.
public enum SibionicsLogger {
    /// The `os.Logger` subsystem shared by every kit component.
    public static let subsystem = "HiroSibionicsKit"

    /// The category of the CGM manager's lines.
    public static let category = "cgm"

    /// How many lines the ring keeps. A full wear at one line per page is far
    /// below this; the bound is here so a pathological reconnect loop cannot
    /// grow memory without limit.
    public static let capacity = 500

    private static let logger = Logger(subsystem: subsystem, category: category)
    private static let lock = NSLock()
    private static var entries: [(date: Date, message: String)] = []
    private static let timestampFormatter = ISO8601DateFormatter()

    /// Record a debug line.
    public static func debug(_ message: String) {
        record(message, level: .debug)
    }

    /// Record an informational line.
    public static func info(_ message: String) {
        record(message, level: .info)
    }

    /// Record a recoverable problem.
    public static func warning(_ message: String) {
        record(message, level: .error)
    }

    /// Record a failure.
    public static func error(_ message: String) {
        record(message, level: .error)
    }

    /// The most recent `limit` lines, oldest first, each prefixed with its
    /// timestamp. A non-positive limit returns no lines.
    public static func recentLines(limit: Int) -> [String] {
        guard limit > 0 else { return [] }
        lock.lock()
        let selected = entries.suffix(limit)
        lock.unlock()
        return selected.map { "\(timestampFormatter.string(from: $0.date)) \($0.message)" }
    }

    /// Forget every buffered line. The `os.Logger` stream is untouched.
    public static func clear() {
        lock.lock()
        entries.removeAll()
        lock.unlock()
    }

    /// A short, stable hash for correlating a line with one sensor without
    /// putting the serial in a log string.
    public static func identifier(_ raw: String) -> String {
        let normalized = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return String(normalized.unicodeScalars.reduce(UInt64(0xCBF2_9CE4_8422_2325)) { hash, scalar in
            (hash ^ UInt64(scalar.value)) &* 0x0000_0100_0000_01B3
        } % 0xFFFF_FFFF, radix: 16)
    }

    private static func record(_ message: String, level: OSLogType) {
        logger.log(level: level, "\(message, privacy: .public)")

        lock.lock()
        entries.append((Date(), message))
        if entries.count > capacity {
            entries.removeFirst(entries.count - capacity)
        }
        lock.unlock()
    }
}
