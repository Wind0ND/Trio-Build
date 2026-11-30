import Foundation

/// Activation is a separate, explicitly requested operation. An existing sensor
/// clock always wins, and an attempted write is never repeated on reconnect.
public struct AiDEXActivationSession: Equatable, Sendable {
    public enum Action: Equatable, Sendable {
        case attach(Date)
        case activate(Date)
        case activationRequired
        case awaitingConfirmation
        case reject
    }

    public let activateNewSensor: Bool
    public private(set) var attemptedAt: Date?
    public private(set) var confirmedStart: Date?

    public init(activateNewSensor: Bool = false, attemptedAt: Date? = nil, confirmedStart: Date? = nil) {
        self.activateNewSensor = activateNewSensor
        self.attemptedAt = attemptedAt
        self.confirmedStart = confirmedStart
    }

    public mutating func receiveClock(_ data: Data, now: Date) -> Action {
        if let start = AiDEXNativeProtocol.sessionStart(data), start <= now {
            if let confirmedStart, abs(confirmedStart.timeIntervalSince(start)) > 1 { return .reject }
            if activateNewSensor, confirmedStart == nil, let attemptedAt,
               abs(attemptedAt.timeIntervalSince(start)) > 1 { return .reject }
            confirmedStart = start
            return .attach(start)
        }
        // A missing, malformed, negative or CRC-invalid clock is NOT proof that
        // a sensor is new. Only this exact authenticated positive empty reply is.
        let bytes = [UInt8](data)
        guard bytes.count == 13, AiDEXNativeProtocol.validResponse(data),
              bytes[0] == 0x21, bytes[1] == 1,
              bytes[2..<11].allSatisfy({ $0 == 0 }), confirmedStart == nil else { return .reject }
        if attemptedAt != nil { return .awaitingConfirmation }
        guard activateNewSensor else { return .activationRequired }
        let start = Date(timeIntervalSince1970: floor(now.timeIntervalSince1970))
        guard AiDEXNativeProtocol.activationCommand(startedAt: start) != nil else { return .reject }
        attemptedAt = start
        return .activate(start)
    }
}
