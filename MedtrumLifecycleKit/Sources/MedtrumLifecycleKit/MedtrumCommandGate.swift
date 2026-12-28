import Foundation

/// Serial command slot. Validation belongs after waiting, before any command is transmitted.
public final class MedtrumCommandGate: @unchecked Sendable {
    private let lock = NSLock()
    public init() {}

    public func perform<T>(isValid: () -> Bool, operation: () -> T) -> T? {
        lock.withLock {
            guard isValid() else { return nil }
            return operation()
        }
    }
}
