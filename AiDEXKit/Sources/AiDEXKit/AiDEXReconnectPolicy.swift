import Foundation

/// Connection loss is retryable; an explicit credential rejection needs user action.
public struct AiDEXReconnectPolicy: Equatable, Sendable {
    public private(set) var requiresManualRetry = false
    private var attempts = 0
    public init() {}
    public mutating func connectionFailed() -> TimeInterval? {
        requiresManualRetry = true
        return nil
    }
    public mutating func credentialsRejected() { requiresManualRetry = true }
    public mutating func reset() { requiresManualRetry = false; attempts = 0 }
}
