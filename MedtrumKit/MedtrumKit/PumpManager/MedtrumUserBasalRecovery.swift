import CryptoKit
import Foundation
import LoopKit

public enum MedtrumUserBasalRecoveryError: LocalizedError {
    case changed, unavailable
    public var errorDescription: String? {
        String(localized: "Pump state changed or could not be confirmed. Protection remains active. Refresh and try again.",
            bundle: Bundle(for: MedtrumPumpManager.self))
    }
}

extension MedtrumPumpManager {
    public var basalRecoveryNeedsAttention: Bool { deliveryLock.withLock { state.basalDeliveryUncertain } }
    public var hasUserAcknowledgedBasalHistory: Bool {
        deliveryLock.withLock { state.userBasalRecoveryAudit.contains { $0["action"] as? String == "user_resumed_current_loop" } }
    }
    public var basalRecoveryPendingSummary: String? {
        deliveryLock.withLock {
            guard let request = state.pendingTempBasal else { return nil }
            let date = request.startDate.formatted(date: .abbreviated, time: .standard)
            return String(format: String(localized: "Original request: %@, %.2f U/h, %.0f min", bundle: Bundle(for: Self.self)),
                date, request.value, request.estimatedEndDate.timeIntervalSince(request.startDate) / 60)
        }
    }

    private var userRecoveryEligible: Bool {
        state.basalDeliveryUncertain && state.pendingTempBasal?.automatic == true &&
            !state.awaitingBasalReply && !state.awaitingBolusReply && !state.bolusDeliveryUncertain &&
            state.bolusDose == nil && state.shortTempBasal == nil && state.unresolvedShortTempBasals.isEmpty &&
            !state.patchSessionEnded && state.patchActivatedAt != nil && !state.patchId.isEmpty && !submittingDelivery
    }

    public var basalRecoveryDecisionToken: String? {
        deliveryLock.withLock {
            guard userRecoveryEligible, let request = state.pendingTempBasal else { return nil }
            let value = "\(state.pumpSN.hexEncodedString()):\(state.patchId.hexEncodedString()):\(state.patchActivatedAt!):\(request.decisionId?.uuidString ?? "none"):\(request.startDate.timeIntervalSinceReferenceDate):\(request.estimatedEndDate.timeIntervalSinceReferenceDate):\(request.value)"
            return SHA256.hash(data: Data(value.utf8)).map { String(format: "%02x", $0) }.joined()
        }
    }

    /// Explicit user choice, never called by automatic reconciliation. Captured UI token must still match.
    public func userResumeUnverifiedBasal(expectedToken: String, completion: @escaping (Error?) -> Void) {
        let query: MedtrumBasalSyncContext? = deliveryLock.withLock {
            guard userRecoveryEligible, !basalRecoveryInProgress, basalRecoveryDecisionToken == expectedToken else { return nil }
            deliveryGeneration = UUID()
            let query = captureBasalSyncContext()
            basalRecoveryInProgress = true
            userBasalRecoveryOwner = query.generation
            var audit: [String: Any] = ["id": query.generation.uuidString, "date": Date(),
                "action": "user_requested_resume", "historyVerified": false, "patchID": state.patchId,
                "activation": state.patchActivatedAt!]
            audit["pending"] = state.pendingTempBasal?.rawValue
            audit["checkpoint"] = state.basalRecoveryCheckpoint.flatMap { try? JSONEncoder().encode($0) }
            state.userBasalRecoveryAudit.append(audit)
            return query
        }
        guard let query else { completion(MedtrumUserBasalRecoveryError.changed); return }
        do { try checkpointDelivery() }
        catch { finishUserRecovery(query: query, error: error, completion: completion); return }
        ensureConnectedAndActive { error in
            if let error { self.finishUserRecovery(query: query, error: error, completion: completion); return }
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    var (status, observedAt) = try self.userRecoveryRead(query: query)
                    if status.basal?.type.isTempBasal() == true {
                        // The confirmation explicitly permits ending the currently running temp first.
                        _ = self.bluetooth.write(CancelTempBasalPacket(), validation: {
                            self.deliveryLock.withLock { query.matches(self) && self.userRecoveryEligible &&
                                self.userBasalRecoveryOwner == query.generation }
                        })
                        // A lost cancellation reply is not retried; only a fresh STANDARD status can proceed.
                        (status, observedAt) = try self.userRecoveryRead(query: query)
                    }
                    try self.commitUserBasalRecovery(query: query, status: status, observedAt: observedAt)
                    self.finishUserRecovery(query: query, error: nil, completion: completion)
                } catch { self.finishUserRecovery(query: query, error: error, completion: completion) }
            }
        }
    }

    private func userRecoveryRead(query: MedtrumBasalSyncContext) throws -> (SynchronizePacketResponse, Date) {
        guard deliveryLock.withLock({ query.matches(self) && userRecoveryEligible && userBasalRecoveryOwner == query.generation }),
              let bluetooth else { throw MedtrumUserBasalRecoveryError.changed }
        let started = Date()
        guard case let .success(data) = bluetooth.write(SynchronizePacket()), let response = data as? SynchronizePacketResponse,
              deliveryLock.withLock({ query.matches(self) && StateSyncer.basalRecoverySessionIsCurrent(response, state: state) })
        else { throw MedtrumUserBasalRecoveryError.unavailable }
        return (response, started)
    }

    /// Same host-queue -> driver-lock transaction as verified recovery, but an explicitly different audit outcome.
    func commitUserBasalRecovery(query: MedtrumBasalSyncContext, status: SynchronizePacketResponse, observedAt: Date) throws {
        guard let persistBasalRecovery else { throw CocoaError(.fileWriteUnknown) }
        try persistBasalRecovery { save in
            try self.deliveryLock.withLock {
                let age = Date().timeIntervalSince(observedAt)
                guard query.matches(self), self.userRecoveryEligible, query.canRecover,
                      self.userBasalRecoveryOwner == query.generation,
                      StateSyncer.basalRecoverySessionIsCurrent(status, state: self.state),
                      let basal = status.basal, basal.type == .STANDARD, age >= 0,
                      age <= Self.loopSyncFreshnessInterval, let activation = self.state.patchActivatedAt else {
                    throw MedtrumUserBasalRecoveryError.changed
                }
                let dose = UnfinalizedDose(basalRate: basal.rate, insulinType: self.state.insulinType, startDate: observedAt)
                var audit = self.state.userBasalRecoveryAudit
                var entry: [String: Any] = ["id": query.generation.uuidString, "date": Date(),
                    "action": "user_resumed_current_loop", "historyVerified": false,
                    "patchID": self.state.patchId, "activation": activation, "observedAt": observedAt]
                entry["pending"] = self.state.pendingTempBasal?.rawValue
                entry["currentNativeBasal"] = try JSONEncoder().encode(basal)
                audit.append(entry)
                var candidate = self.state.rawValue
                candidate["userBasalRecoveryAudit"] = audit
                candidate.removeValue(forKey: "pendingTempBasal")
                candidate.removeValue(forKey: "basalRecoveryCheckpoint")
                candidate.removeValue(forKey: "lastConfirmedBasalSegment")
                candidate["basalDeliveryUncertain"] = false
                candidate["awaitingBasalReply"] = false
                candidate["basalDose"] = dose.rawValue
                candidate["basalState"] = BasalState.active.rawValue
                candidate["pumpState"] = status.state.rawValue
                candidate["lastSync"] = observedAt
                try save(candidate)
                self.state.userBasalRecoveryAudit = audit
                self.state.pendingTempBasal = nil
                self.state.basalRecoveryCheckpoint = nil
                self.state.basalDeliveryUncertain = false
                self.state.awaitingBasalReply = false
                self.state.lastConfirmedBasalSegment = nil
                self.state.basalDose = dose
                self.state.basalState = .active
                self.state.pumpState = status.state
                self.state.lastSync = observedAt
                self.verifiedBasalBaseline = MedtrumBasalRecoveryBaseline(segment: basal, sessionID: self.state.patchId,
                    sessionStartedAt: activation, observedAt: observedAt)
                self.verifiedPumpObservation = MedtrumVerifiedPumpObservation(sessionID: self.state.patchId,
                    sessionStart: activation, date: observedAt)
                self.deliveryGeneration = UUID()
            }
        }
        historyRecoveryDiagnostic("user_override", index: 0)
    }

    private func finishUserRecovery(query: MedtrumBasalSyncContext, error: Error?, completion: @escaping (Error?) -> Void) {
        deliveryLock.withLock {
            if userBasalRecoveryOwner == query.generation {
                userBasalRecoveryOwner = nil
                basalRecoveryInProgress = false
                notifyStateDidChange()
            }
        }
        completion(error)
    }

    public var bolusRecoveryNeedsAttention: Bool {
        deliveryLock.withLock { state.bolusDeliveryUncertain }
    }

    public var hasUserAcknowledgedBolusHistory: Bool {
        deliveryLock.withLock {
            state.userBasalRecoveryAudit.contains { $0["action"] as? String == "user_resumed_unverified_bolus" }
        }
    }

    public var bolusRecoveryPendingSummary: String? {
        deliveryLock.withLock {
            guard state.bolusDeliveryUncertain else { return nil }
            guard let dose = state.bolusDose else {
                return String(localized: "Pending bolus status is unverified.", bundle: Bundle(for: Self.self))
            }
            let date = dose.startDate.formatted(date: .abbreviated, time: .standard)
            return String(
                format: String(localized: "Original bolus: %@, %.2f U (confirmed %.2f U)", bundle: Bundle(for: Self.self)),
                date, dose.value, dose.deliveredUnits
            )
        }
    }

    private var userBolusRecoveryEligible: Bool {
        state.bolusDeliveryUncertain && !state.awaitingBolusReply && !state.awaitingBasalReply &&
            !state.patchSessionEnded && state.patchActivatedAt != nil && !state.patchId.isEmpty && !submittingDelivery
    }

    public var bolusRecoveryDecisionToken: String? {
        deliveryLock.withLock {
            guard userBolusRecoveryEligible, let activation = state.patchActivatedAt else { return nil }
            let dosePart: String
            if let dose = state.bolusDose {
                dosePart = "\(dose.decisionId?.uuidString ?? "none"):\(dose.startDate.timeIntervalSinceReferenceDate):\(dose.value):\(dose.deliveredUnits)"
            } else {
                dosePart = "none"
            }
            let value = "bolus:\(state.pumpSN.hexEncodedString()):\(state.patchId.hexEncodedString()):\(activation):\(dosePart)"
            return SHA256.hash(data: Data(value.utf8)).map { String(format: "%02x", $0) }.joined()
        }
    }

    /// Explicit user choice, never called by automatic reconciliation. Captured UI token must still match.
    public func userResumeUnverifiedBolus(expectedToken: String, completion: @escaping (Error?) -> Void) {
        let query: MedtrumBasalSyncContext? = deliveryLock.withLock {
            guard userBolusRecoveryEligible, !basalRecoveryInProgress, bolusRecoveryDecisionToken == expectedToken else { return nil }
            deliveryGeneration = UUID()
            let query = captureBasalSyncContext()
            basalRecoveryInProgress = true
            userBasalRecoveryOwner = query.generation
            var audit: [String: Any] = ["id": query.generation.uuidString, "date": Date(),
                "action": "user_requested_bolus_resume", "historyVerified": false, "patchID": state.patchId,
                "activation": state.patchActivatedAt!]
            audit["bolus"] = state.bolusDose?.rawValue
            state.userBasalRecoveryAudit.append(audit)
            return query
        }
        guard let query else { completion(MedtrumUserBasalRecoveryError.changed); return }
        do { try checkpointDelivery() }
        catch { finishUserRecovery(query: query, error: error, completion: completion); return }
        ensureConnectedAndActive { error in
            if let error { self.finishUserRecovery(query: query, error: error, completion: completion); return }
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    var (status, observedAt) = try self.userBolusRecoveryRead(query: query)
                    if status.bolus?.completed == false {
                        _ = self.bluetooth.write(CancelBolusPacket(), validation: {
                            self.deliveryLock.withLock { query.matches(self) && self.userBolusRecoveryEligible &&
                                self.userBasalRecoveryOwner == query.generation }
                        })
                        (status, observedAt) = try self.userBolusRecoveryRead(query: query)
                    }
                    try self.commitUserBolusRecovery(query: query, status: status, observedAt: observedAt)
                    self.finishUserRecovery(query: query, error: nil, completion: completion)
                } catch { self.finishUserRecovery(query: query, error: error, completion: completion) }
            }
        }
    }

    private func userBolusRecoveryRead(query: MedtrumBasalSyncContext) throws -> (SynchronizePacketResponse, Date) {
        guard deliveryLock.withLock({ query.matches(self) && userBolusRecoveryEligible && userBasalRecoveryOwner == query.generation }),
              let bluetooth else { throw MedtrumUserBasalRecoveryError.changed }
        let started = Date()
        guard case let .success(data) = bluetooth.write(SynchronizePacket()), let response = data as? SynchronizePacketResponse,
              deliveryLock.withLock({ query.matches(self) && StateSyncer.basalRecoverySessionIsCurrent(response, state: state, requiresDelivery: false) })
        else { throw MedtrumUserBasalRecoveryError.unavailable }
        return (response, started)
    }

    func commitUserBolusRecovery(query: MedtrumBasalSyncContext, status: SynchronizePacketResponse, observedAt: Date) throws {
        guard let persistBasalRecovery else { throw CocoaError(.fileWriteUnknown) }
        var finalizedBolusEvent: NewPumpEvent?
        try persistBasalRecovery { save in
            try self.deliveryLock.withLock {
                let age = Date().timeIntervalSince(observedAt)
                guard query.matches(self), self.userBolusRecoveryEligible,
                      self.userBasalRecoveryOwner == query.generation,
                      StateSyncer.basalRecoverySessionIsCurrent(status, state: self.state, requiresDelivery: false),
                      status.bolus?.completed != false,
                      age >= 0, age <= Self.loopSyncFreshnessInterval,
                      let activation = self.state.patchActivatedAt else {
                    throw MedtrumUserBasalRecoveryError.changed
                }
                var audit = self.state.userBasalRecoveryAudit
                var entry: [String: Any] = ["id": query.generation.uuidString, "date": Date(),
                    "action": "user_resumed_unverified_bolus", "historyVerified": false,
                    "patchID": self.state.patchId, "activation": activation, "observedAt": observedAt]
                entry["bolus"] = self.state.bolusDose?.rawValue
                entry["currentNativeBolus"] = try status.bolus.map { try JSONEncoder().encode($0) }
                audit.append(entry)
                var candidate = self.state.rawValue
                candidate["userBasalRecoveryAudit"] = audit
                candidate.removeValue(forKey: "bolusDose")
                candidate["bolusDeliveryUncertain"] = false
                candidate["awaitingBolusReply"] = false
                candidate["pumpState"] = status.state.rawValue
                candidate["lastSync"] = observedAt
                try save(candidate)
                if let dose = self.state.bolusDose, dose.deliveredUnits > 0 {
                    finalizedBolusEvent = NewPumpEvent.bolus(dose: dose.toDoseEntry(isMutable: false, useEstimatedEndDate: true))
                }
                self.state.userBasalRecoveryAudit = audit
                self.state.bolusDose = nil
                self.state.bolusDeliveryUncertain = false
                self.state.awaitingBolusReply = false
                self.state.cancelingBolusSince = nil
                self.state.pumpState = status.state
                self.state.lastSync = observedAt
                if status.state.isDelivering {
                    self.verifiedPumpObservation = MedtrumVerifiedPumpObservation(sessionID: self.state.patchId,
                        sessionStart: activation, date: observedAt)
                    if !self.state.basalDeliveryUncertain, let basal = status.basal, basal.type == .STANDARD {
                        self.verifiedBasalBaseline = MedtrumBasalRecoveryBaseline(segment: basal, sessionID: self.state.patchId,
                            sessionStartedAt: activation, observedAt: observedAt)
                    }
                }
                self.deliveryGeneration = UUID()
            }
        }
        emitPumpEvents(finalizedBolusEvent.map { [$0] } ?? [], replacePendingEvents: true)
        historyRecoveryDiagnostic("user_bolus_override", index: 0)
    }

    public var abnormalPumpStateSummary: [String] {
        deliveryLock.withLock {
            var items: [String] = []
            if state.bolusDeliveryUncertain {
                items.append(String(localized: "大剂量输注状态不确定", bundle: Bundle(for: Self.self)))
            }
            if state.awaitingBolusReply {
                items.append(String(localized: "正在等待大剂量回执", bundle: Bundle(for: Self.self)))
            }
            if state.basalDeliveryUncertain {
                items.append(String(localized: "基础率输注状态不确定", bundle: Bundle(for: Self.self)))
            }
            if state.awaitingBasalReply {
                items.append(String(localized: "正在等待基础率回执", bundle: Bundle(for: Self.self)))
            }
            if state.shortTempBasal != nil || !state.unresolvedShortTempBasals.isEmpty {
                items.append(String(localized: "存在未结算的短时临时基础率", bundle: Bundle(for: Self.self)))
            }
            return items
        }
    }

    public struct MedtrumEmergencyResetSummary: Equatable, Sendable {
        public let clearedBolusUncertainty: Bool
        public let clearedBasalUncertainty: Bool
        public let clearedShortTempBasals: Bool
        public let rebasedPatchActivation: Bool
        public let syncedFromPump: Bool

        public init(
            clearedBolusUncertainty: Bool,
            clearedBasalUncertainty: Bool,
            clearedShortTempBasals: Bool,
            rebasedPatchActivation: Bool,
            syncedFromPump: Bool
        ) {
            self.clearedBolusUncertainty = clearedBolusUncertainty
            self.clearedBasalUncertainty = clearedBasalUncertainty
            self.clearedShortTempBasals = clearedShortTempBasals
            self.rebasedPatchActivation = rebasedPatchActivation
            self.syncedFromPump = syncedFromPump
        }
    }

    /// Supreme user-initiated software override that clears stuck delivery uncertainty flags,
    /// pending dose locks, and stale short temp basals, and optionally rebases a drifted patch
    /// activation timestamp from a bounded best-effort live sync. Never sends any dosing or
    /// cancellation command to the pump, and never runs automatically.
    public func emergencyClearAbnormalStates(
        completion: @escaping (Result<MedtrumEmergencyResetSummary, Error>) -> Void
    ) {
        let syncOnce: (@escaping (SynchronizePacketResponse?, Date?) -> Void) -> Void = { finish in
            let lock = NSLock()
            var finished = false
            let completeOnce: (SynchronizePacketResponse?, Date?) -> Void = { response, observedAt in
                lock.lock()
                guard !finished else {
                    lock.unlock()
                    return
                }
                finished = true
                lock.unlock()
                finish(response, observedAt)
            }

            let hasBluetooth = self.bluetooth != nil
            guard hasBluetooth else {
                completeOnce(nil, nil)
                return
            }

            let timeoutWork = DispatchWorkItem {
                completeOnce(nil, nil)
            }
            DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 6.0, execute: timeoutWork)

            self.ensureConnectedAndActive { error in
                if error != nil {
                    timeoutWork.cancel()
                    completeOnce(nil, nil)
                    return
                }
                DispatchQueue.global(qos: .userInitiated).async {
                    let started = Date()
                    var response: SynchronizePacketResponse?
                    if case let .success(data) = self.bluetooth?.write(SynchronizePacket()),
                       let sync = data as? SynchronizePacketResponse
                    {
                        response = sync
                    }
                    timeoutWork.cancel()
                    completeOnce(response, response != nil ? started : nil)
                }
            }
        }

        syncOnce { syncResponse, observedAt in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    let summary = try self.commitEmergencyClearAbnormalStates(
                        syncResponse: syncResponse,
                        observedAt: observedAt
                    )
                    completion(.success(summary))
                } catch {
                    completion(.failure(error))
                }
            }
        }
    }

    func commitEmergencyClearAbnormalStates(
        syncResponse: SynchronizePacketResponse?,
        observedAt: Date?
    ) throws -> MedtrumEmergencyResetSummary {
        var summary: MedtrumEmergencyResetSummary?
        let apply: (_ save: (PumpManager.RawStateValue) throws -> Void) throws -> Void = { save in
            try self.deliveryLock.withLock {
                let clearedBolus = self.state.bolusDeliveryUncertain
                    || self.state.awaitingBolusReply
                    || self.state.bolusDose != nil
                    || self.state.cancelingBolusSince != nil
                let clearedBasal = self.state.basalDeliveryUncertain
                    || self.state.awaitingBasalReply
                    || self.state.pendingTempBasal != nil
                    || self.state.basalRecoveryCheckpoint != nil
                    || self.state.lastConfirmedBasalSegment != nil
                let clearedShort = self.state.shortTempBasal != nil
                    || !self.state.unresolvedShortTempBasals.isEmpty

                let patchMatch: Bool = {
                    guard let syncResponse else { return false }
                    if let storagePatch = syncResponse.storage?.patchId {
                        return UInt64(storagePatch).toData(length: 4) == self.state.patchId
                    }
                    return !self.state.patchId.isEmpty
                }()
                let canRebase = patchMatch
                    && syncResponse?.startTime != nil
                    && syncResponse?.startTime != self.state.patchActivatedAt
                let newActivation = canRebase ? syncResponse?.startTime : nil
                let syncedAt = (syncResponse != nil ? observedAt : nil)

                var audit = self.state.userBasalRecoveryAudit
                var entry: [String: Any] = [
                    "id": UUID().uuidString,
                    "date": Date(),
                    "action": "user_emergency_state_reset",
                    "historyVerified": false,
                    "patchID": self.state.patchId,
                    "clearedBolus": clearedBolus,
                    "clearedBasal": clearedBasal,
                    "clearedShortTemp": clearedShort,
                    "rebasedActivation": canRebase,
                    "syncedFromPump": syncResponse != nil
                ]
                if let activation = self.state.patchActivatedAt {
                    entry["previousActivation"] = activation
                }
                if let newActivation {
                    entry["newActivation"] = newActivation
                }
                if let bolus = self.state.bolusDose {
                    entry["bolus"] = bolus.rawValue
                }
                if let pending = self.state.pendingTempBasal {
                    entry["pending"] = pending.rawValue
                }
                audit.append(entry)

                var candidate = self.state.rawValue
                candidate["userBasalRecoveryAudit"] = audit
                candidate.removeValue(forKey: "bolusDose")
                candidate.removeValue(forKey: "pendingTempBasal")
                candidate.removeValue(forKey: "basalRecoveryCheckpoint")
                candidate.removeValue(forKey: "lastConfirmedBasalSegment")
                candidate.removeValue(forKey: "shortTempBasal")
                candidate.removeValue(forKey: "unresolvedShortTempBasals")
                candidate["bolusDeliveryUncertain"] = false
                candidate["awaitingBolusReply"] = false
                candidate["basalDeliveryUncertain"] = false
                candidate["awaitingBasalReply"] = false
                if let newActivation {
                    candidate["patchActivatedAt"] = newActivation
                }
                if let syncResponse {
                    candidate["pumpState"] = syncResponse.state.rawValue
                }
                if let syncedAt {
                    candidate["lastSync"] = syncedAt
                }
                try save(candidate)

                self.state.userBasalRecoveryAudit = audit
                self.state.bolusDose = nil
                self.state.bolusDeliveryUncertain = false
                self.state.awaitingBolusReply = false
                self.state.cancelingBolusSince = nil
                self.state.pendingTempBasal = nil
                self.state.basalRecoveryCheckpoint = nil
                self.state.lastConfirmedBasalSegment = nil
                self.state.basalDeliveryUncertain = false
                self.state.awaitingBasalReply = false
                self.state.shortTempBasal = nil
                self.state.unresolvedShortTempBasals = []
                self.submittingDelivery = false
                self.basalRecoveryInProgress = false
                self.userBasalRecoveryOwner = nil
                if let newActivation {
                    self.state.patchActivatedAt = newActivation
                }
                if let syncResponse {
                    self.state.pumpState = syncResponse.state
                }
                if let syncedAt {
                    self.state.lastSync = syncedAt
                }
                self.deliveryGeneration = UUID()
                summary = MedtrumEmergencyResetSummary(
                    clearedBolusUncertainty: clearedBolus,
                    clearedBasalUncertainty: clearedBasal,
                    clearedShortTempBasals: clearedShort,
                    rebasedPatchActivation: canRebase,
                    syncedFromPump: syncResponse != nil
                )
            }
        }

        if let persistBasalRecovery {
            try persistBasalRecovery { save in
                try apply(save)
            }
        } else {
            try apply { _ in }
            try? checkpointDelivery()
        }

        emitPumpEvents([], replacePendingEvents: true)
        historyRecoveryDiagnostic("user_emergency_reset", index: 0)
        deliveryLock.withLock {
            notifyStateDidChange()
        }
        return summary ?? MedtrumEmergencyResetSummary(
            clearedBolusUncertainty: false,
            clearedBasalUncertainty: false,
            clearedShortTempBasals: false,
            rebasedPatchActivation: false,
            syncedFromPump: syncResponse != nil
        )
    }
}
