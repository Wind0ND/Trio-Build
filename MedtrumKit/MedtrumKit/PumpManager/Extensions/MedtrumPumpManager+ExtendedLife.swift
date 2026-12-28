import Foundation
import MedtrumLifecycleKit

public struct MedtrumAutomaticBolusContext: Equatable {
    public let sessionID: Data?
    public let sessionStartedAt: Date?
    public let allowsAutomaticBolus: Bool
    public let restrictionReason: String
}

extension MedtrumPumpState {
    func automaticBolusRestriction(at now: Date) -> MedtrumExtendedLifePolicy.Restriction {
        let monoNow: TimeInterval? = abs(now.timeIntervalSinceNow) < 5 ? MedtrumClock.bootTime() : nil
        return extendedLifePolicy.restriction(
            extended: expiryMode == .extended && model == "MD8301",
            activeSession: !patchSessionEnded && pumpState.isDelivering,
            sessionID: patchId, activatedAt: patchActivatedAt, now: now,
            monotonicNow: monoNow
        )
    }

    public func canShowExtendedBasalOnlyStatus(at now: Date = Date()) -> Bool {
        isExtendedBasalOnly(at: now) && basalState != .suspended && !basalDeliveryUncertain &&
            !awaitingBasalReply && reservoir >= 1 && (0 ... 720).contains(now.timeIntervalSince(lastSync))
    }

    public func isExtendedBasalOnly(at now: Date = Date()) -> Bool {
        automaticBolusRestriction(at: now) == .extendedAgeLimit
    }
}

extension MedtrumPumpManager {
    /// Closed Loop uses protected pulses from hour 120 until hour 128.
    public func isExtendedPulseWindow(at now: Date = Date()) -> Bool {
        // Persist the confirmed cutoff so restart and clock rollback cannot reopen the window.
        guard automaticBolusContext(at: now).restrictionReason == "basal_only" else { return false }
        let monoNow: TimeInterval? = abs(now.timeIntervalSinceNow) < 5 ? MedtrumClock.bootTime() : nil
        return deliveryLock.withLock {
            guard state.expiryMode == .extended, state.model == "MD8301", !state.patchId.isEmpty,
                  !state.patchActivationIsProvisional, !state.patchSessionEnded, state.pumpState.isDelivering,
                  let activated = state.patchActivatedAt else { return false }
            return state.extendedLifePolicy.isWithinPulseWindow(
                sessionID: state.patchId,
                activatedAt: activated,
                now: now,
                monotonicNow: monoNow
            )
        }
    }

    public func automaticBolusContext(at now: Date = Date()) -> MedtrumAutomaticBolusContext {
        let monoNow: TimeInterval? = abs(now.timeIntervalSinceNow) < 5 ? MedtrumClock.bootTime() : nil
        return deliveryLock.withLock {
            let previousPolicy = state.extendedLifePolicy
            let restriction = state.extendedLifePolicy.evaluate(
                extended: state.expiryMode == .extended && state.model == "MD8301",
                activeSession: !state.patchSessionEnded && state.pumpState.isDelivering,
                sessionID: state.patchId, activatedAt: state.patchActivatedAt, now: now,
                monotonicNow: monoNow
            )
            if previousPolicy != state.extendedLifePolicy {
                // The host persists on its own queue and reads rawState there. Never wait for
                // that queue while a delivery lock (including a caller's recursive lock) is held.
                DispatchQueue.global(qos: .utility).async { [weak self] in
                    try? self?.persistPendingDelivery?()
                }
                notifyStateDidChange()
            }
            return MedtrumAutomaticBolusContext(
                sessionID: state.patchSessionEnded ? nil : state.patchId,
                sessionStartedAt: state.patchSessionEnded ? nil : state.patchActivatedAt,
                allowsAutomaticBolus: restriction == .none,
                restrictionReason: restriction.rawValue
            )
        }
    }
}
