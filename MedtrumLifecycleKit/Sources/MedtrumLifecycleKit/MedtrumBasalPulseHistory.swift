import Foundation

/// Display provenance only; never changes a dose or pump command.
public final class MedtrumBasalPulseHistory: @unchecked Sendable {
    public static let shared = MedtrumBasalPulseHistory()
    public static let eventMarker = "hiro.basalPulse.v1"
    public init(defaults: UserDefaults = .standard) {}
    public func observe(rawState: [String: Any]) {}
    public func contains(_ decisionID: UUID?) -> Bool { false }
}
