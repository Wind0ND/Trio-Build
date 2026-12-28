import Foundation

public enum AiDEXActivationLifetimePreference {
    public static let enabledKey = "aidexActivationLifetimeEnabled"
    public static let daysKey = "aidexActivationExtraDays"

    /// Sampled only for an explicitly requested new activation. Changing these
    /// defaults does not send commands to an attached sensor.
    public static func extraDays(in defaults: UserDefaults = .standard) -> Int {
        guard defaults.bool(forKey: enabledKey) else { return 0 }
        return min(29, max(0, defaults.object(forKey: daysKey) as? Int ?? 1))
    }
}
