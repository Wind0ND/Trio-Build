import Foundation

public struct AiDEXNativeReading: Equatable, Sendable {
    public let elapsedMinutes: Int
    public let glucoseMgdL: Double

    public init(elapsedMinutes: Int, glucoseMgdL: Double) {
        self.elapsedMinutes = elapsedMinutes
        self.glucoseMgdL = glucoseMgdL
    }
}

public enum AiDEXNativeProtocol {
    public static func decodeGlucose(_ plaintext: Data) -> AiDEXNativeReading? { nil }
    public static func crc16(_ bytes: Data) -> UInt16 { 0 }
    public static func crc8(_ bytes: Data) -> UInt8 { 0 }
}

public struct AiDEXDirectTimeline: Equatable, Codable, Sendable {
    public let startedAt: Date
    public private(set) var lastAcceptedMinute: Int?

    public init(startedAt: Date, lastAcceptedMinute: Int? = nil) {
        self.startedAt = startedAt
        self.lastAcceptedMinute = lastAcceptedMinute
    }

    public mutating func accept(_ reading: AiDEXNativeReading, receivedAt: Date) -> Date? { nil }
}
