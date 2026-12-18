import Darwin
import Foundation

/// Monotonic clocks for safety-critical timing.
public enum HiroClock {
    /// Continuous monotonic clock that advances during iOS sleep and resets only on reboot.
    public static func bootTime() -> TimeInterval {
        Double(clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)) / 1_000_000_000.0
    }

    /// Active CPU uptime excluding sleep.
    public static func uptime() -> TimeInterval {
        Double(clock_gettime_nsec_np(CLOCK_UPTIME_RAW)) / 1_000_000_000.0
    }
}
