import Foundation

/// Connection loss is retryable; an explicit credential rejection needs user action.
public struct AiDEXReconnectPolicy: Equatable, Sendable {
    public private(set) var requiresManualRetry = false
    private var attempts = 0
    public init() {}
    public mutating func connectionFailed() -> TimeInterval? {
        guard !requiresManualRetry else { return nil }
        let delays: [TimeInterval] = [2, 5, 15, 30, 60]
        let delay = delays[min(attempts, delays.count - 1)]
        attempts = min(attempts + 1, delays.count)
        return delay
    }
    public mutating func credentialsRejected() { requiresManualRetry = true }
    public mutating func reset() { requiresManualRetry = false; attempts = 0 }
}
