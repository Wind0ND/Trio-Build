import Foundation

/// Only for diagnostic output. Never use this decision to skip a device or storage operation.
public struct NormalLogCoalescer: Sendable {
    public enum Stream: Hashable, Sendable {
        case pumpPersistence, cgmPersistence, pumpStatus, medtrumNormalState
    }

    public init() {}

    /// nil suppresses a repeat; a count emits the original record and summarizes skipped repeats.
    public mutating func record(_ stream: Stream, message: String, at uptime: TimeInterval) -> Int? { 0 }

    public mutating func reset(_ stream: Stream) {}

    public static func appStream(isDebug: Bool, category: String, message: String, file: String) -> Stream? { nil }

    public static func isRoutineMedtrumState(managerIdentifier: String, message: String) -> Bool { false }
}
