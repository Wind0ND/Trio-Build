import Foundation

/// Activation is a separate, explicitly requested operation. An existing sensor
/// clock always wins, and an attempted write is never repeated on reconnect.
public struct AiDEXActivationSession: Equatable, Sendable {
    public static func canUseStandardLifetime(activateNewSensor: Bool, hasClock: Bool,
                                             hasActivationAttempt: Bool, preparationMayHaveWritten: Bool,
                                             stage: AiDEXLifetimeExperimentStatus.Stage) -> Bool {
        activateNewSensor && !hasClock && !hasActivationAttempt && !preparationMayHaveWritten &&
            [.unsupported, .failed, .interrupted].contains(stage)
    }
    public enum Action: Equatable, Sendable {
        case attach(Date)
        case activate(Date)
        case prepareLifetime
        case activationRequired
        case awaitingConfirmation
        case reject
    }

    public let activateNewSensor: Bool
    public private(set) var attemptedAt: Date?
    public private(set) var confirmedStart: Date?
    public let lifetimeExtraDays: Int
    private var lifetimePreparationStarted: Bool
    private var lifetimePrepared = false

    public init(activateNewSensor: Bool = false, attemptedAt: Date? = nil, confirmedStart: Date? = nil,
                lifetimeExtraDays: Int = 0, lifetimePreparationStarted: Bool = false) {
        self.activateNewSensor = activateNewSensor
        self.attemptedAt = attemptedAt
        self.confirmedStart = confirmedStart
        self.lifetimeExtraDays = min(29, max(0, lifetimeExtraDays))
        self.lifetimePreparationStarted = lifetimePreparationStarted
    }

    private static func isEmptyClock(_ data: Data) -> Bool {
        let bytes = [UInt8](data)
        return bytes.count == 13 && AiDEXNativeProtocol.validResponse(data) &&
            bytes[0] == 0x21 && bytes[1] == 1 && bytes[2..<11].allSatisfy({ $0 == 0 })
    }

    /// A fresh sensor has no session history to preserve. Its full parameter
    /// readback and authenticated clock must still match before activation.
    public mutating func confirmLifetimePreparation(plan: AiDEXLifetimeWritePlan, readback: Data,
                                                    clock: Data, allAcknowledged: Bool) -> Bool {
        guard activateNewSensor, lifetimePreparationStarted, !lifetimePrepared,
              attemptedAt == nil, confirmedStart == nil, lifetimeExtraDays > 0,
              let originalDays = AiDEXLifetimeWritePlan.days(in: plan.original),
              plan.targetDays == min(30, originalDays + lifetimeExtraDays),
              allAcknowledged, readback == plan.candidate, Self.isEmptyClock(clock) else { return false }
        lifetimePrepared = true
        return true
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
        guard Self.isEmptyClock(data), confirmedStart == nil else { return .reject }
        if attemptedAt != nil { return .awaitingConfirmation }
        guard activateNewSensor else { return .activationRequired }
        if lifetimePreparationStarted && !lifetimePrepared { return .reject }
        if lifetimeExtraDays > 0 && !lifetimePrepared {
            lifetimePreparationStarted = true
            return .prepareLifetime
        }
        let start = Date(timeIntervalSince1970: floor(now.timeIntervalSince1970))
        guard AiDEXNativeProtocol.activationCommand(startedAt: start) != nil else { return .reject }
        attemptedAt = start
        return .activate(start)
    }
}
