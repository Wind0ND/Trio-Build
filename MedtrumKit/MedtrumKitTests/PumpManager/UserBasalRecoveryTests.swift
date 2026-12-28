@testable import MedtrumKit
import LoopKit
import XCTest
import MedtrumLifecycleKit

final class UserBasalRecoveryTests: XCTestCase {
    func fixture() -> (MedtrumPumpManager, MedtrumBasalSyncContext, SynchronizePacketResponse) {
        let state = MedtrumPumpState(nil)
        state.patchId = UInt64(865).toData(length: 4)
        state.pumpSN = Data([0x39,0xb3,0x69,0x26])
        state.patchActivatedAt = Date().addingTimeInterval(-3600)
        state.patchSessionEnded = false; state.pumpState = .active; state.basalState = .active
        state.pendingTempBasal = UnfinalizedDose(decisionId: nil, tempRate: 1.1, duration: 1800, insulinType: nil,
            automatic: true, startDate: Date().addingTimeInterval(-1800))
        state.basalDeliveryUncertain = true
        let manager = MedtrumPumpManager(state: state, bluetooth: nil)
        let query = manager.captureBasalSyncContext()
        manager.userBasalRecoveryOwner = query.generation; manager.basalRecoveryInProgress = true
        var response = SynchronizePacketResponse(state: .active, activeAlarms: [])
        response.startTime = state.patchActivatedAt
        response.storage = StorageData(sequence: 909, patchId: 865)
        response.basal = BasalData(type: .STANDARD, sequence: 909, patchId: 865,
            startTime: Date().addingTimeInterval(-60), rate: 1, delivery: 0)
        return (manager, query, response)
    }
    func testExplicitChoicePersistsOriginalRequestWithoutClaimingVerifiedHistory() throws {
        let (manager, query, response) = fixture()
        var disk: MedtrumPumpState?
        manager.persistBasalRecovery = { transaction in
            try transaction { candidate in
                XCTAssertTrue(manager.state.basalDeliveryUncertain)
                disk = MedtrumPumpState(rawValue: candidate)
            }
        }
        try manager.commitUserBasalRecovery(query: query, status: response, observedAt: Date())
        XCTAssertFalse(manager.state.basalDeliveryUncertain)
        XCTAssertNil(manager.state.pendingTempBasal)
        let audit = try XCTUnwrap(disk?.userBasalRecoveryAudit.last)
        XCTAssertEqual(audit["historyVerified"] as? Bool, false)
        XCTAssertNotNil(audit["pending"])
        XCTAssertEqual(audit["action"] as? String, "user_resumed_current_loop")
        XCTAssertTrue(manager.hasUserAcknowledgedBasalHistory)
    }
    func testDiskFailureKeepsProtectionAndOriginalRequest() {
        let (manager, query, response) = fixture()
        manager.persistBasalRecovery = { transaction in try transaction { _ in throw CocoaError(.fileWriteUnknown) } }
        XCTAssertThrowsError(try manager.commitUserBasalRecovery(query: query, status: response, observedAt: Date()))
        XCTAssertTrue(manager.state.basalDeliveryUncertain)
        XCTAssertNotNil(manager.state.pendingTempBasal)
    }
    func testIndependentUncertaintyAndChangedSessionRejectOverride() {
        for changedSession in [false, true] {
            let (manager, query, response) = fixture()
            manager.persistBasalRecovery = { transaction in try transaction { _ in XCTFail("Must not save") } }
            if changedSession { manager.state.patchId = UInt64(866).toData(length: 4) }
            else { manager.state.bolusDeliveryUncertain = true }
            XCTAssertThrowsError(try manager.commitUserBasalRecovery(query: query, status: response, observedAt: Date()))
            XCTAssertTrue(manager.state.basalDeliveryUncertain)
        }
    }
    func testChoiceTokenChangesWithIncidentAndKeepingProtectionDoesNotConsumeIt() {
        let (manager, _, _) = fixture()
        let token = manager.basalRecoveryDecisionToken
        XCTAssertNotNil(token)
        XCTAssertEqual(manager.basalRecoveryDecisionToken, token)
        manager.state.pendingTempBasal = UnfinalizedDose(decisionId: nil, tempRate: 2, duration: 1800, insulinType: nil, automatic: true)
        XCTAssertNotEqual(manager.basalRecoveryDecisionToken, token)
    }

    func testUnconfirmedOrStaleCurrentStatusCannotClearProtection() {
        for stale in [false, true] {
            let (manager, query, response) = fixture()
            var status = response
            if !stale {
                status.basal = BasalData(type: .ABSOLUTE_TEMP, sequence: 909, patchId: 865,
                    startTime: Date().addingTimeInterval(-60), rate: 1, delivery: 0)
            }
            manager.persistBasalRecovery = { transaction in try transaction { _ in XCTFail("Must not save") } }
            let observedAt = Date().addingTimeInterval(stale ? -300 : 0)
            XCTAssertThrowsError(try manager.commitUserBasalRecovery(query: query, status: status, observedAt: observedAt))
            XCTAssertTrue(manager.state.basalDeliveryUncertain)
        }
    }

    func testHistoricalMappingRequiresVerifiedPreRequestSampleAndSurvivesRestart() throws {
        let (manager, _, response) = fixture()
        let request = try XCTUnwrap(manager.state.pendingTempBasal)
        let sample = request.startDate.addingTimeInterval(-1)
        manager.verifiedBasalBaseline = MedtrumBasalRecoveryBaseline(segment: try XCTUnwrap(response.basal),
            sessionID: manager.state.patchId, sessionStartedAt: try XCTUnwrap(manager.state.patchActivatedAt), observedAt: sample)
        // Default/restored pumpTime fields cannot establish historical clock provenance.
        XCTAssertNil(try XCTUnwrap(manager.captureBasalRecoveryCheckpoint(for: request)).clockMapping)
        manager.verifiedClockMapping = MedtrumFrozenClockMapping(sessionID: manager.state.patchId,
            activation: try XCTUnwrap(manager.state.patchActivatedAt), sampledAt: sample, offset: -3)
        let checkpoint = try XCTUnwrap(manager.captureBasalRecoveryCheckpoint(for: request))
        let restored = try JSONDecoder().decode(MedtrumBasalRecoveryCheckpoint.self,
            from: JSONEncoder().encode(checkpoint))
        XCTAssertEqual(restored.clockMapping?.offset, -3)
        XCTAssertEqual(restored.clockMapping?.sampledAt, sample)
        manager.verifiedClockMapping = MedtrumFrozenClockMapping(sessionID: manager.state.patchId,
            activation: try XCTUnwrap(manager.state.patchActivatedAt), sampledAt: request.startDate.addingTimeInterval(1), offset: 0)
        XCTAssertNil(try XCTUnwrap(manager.captureBasalRecoveryCheckpoint(for: request)).clockMapping)
    }

    func testExplicitBolusRecoveryClearsUncertaintyAndAudits() throws {
        let (manager, _, response) = fixture()
        manager.state.basalDeliveryUncertain = false
        manager.state.pendingTempBasal = nil
        manager.state.bolusDeliveryUncertain = true
        let dose = UnfinalizedDose(decisionId: UUID(), units: 0.25, duration: 10,
            activationType: .automatic, insulinType: nil)
        manager.state.bolusDose = dose
        let query = manager.captureBasalSyncContext()
        manager.userBasalRecoveryOwner = query.generation
        manager.basalRecoveryInProgress = true

        var status = response
        status.bolus = BolusData(type: 0, completed: true, delivered: 0.15)

        // Reject active in-progress bolus
        var activeStatus = response
        activeStatus.bolus = BolusData(type: 0, completed: false, delivered: 0.05)
        manager.persistBasalRecovery = { transaction in try transaction { _ in XCTFail("Must not save") } }
        XCTAssertThrowsError(try manager.commitUserBolusRecovery(query: query, status: activeStatus, observedAt: Date()))
        XCTAssertTrue(manager.state.bolusDeliveryUncertain)

        // Reject stale observation
        XCTAssertThrowsError(try manager.commitUserBolusRecovery(query: query, status: status, observedAt: Date().addingTimeInterval(-300)))
        XCTAssertTrue(manager.state.bolusDeliveryUncertain)

        // Disk failure preserves protection
        manager.persistBasalRecovery = { transaction in try transaction { _ in throw CocoaError(.fileWriteUnknown) } }
        XCTAssertThrowsError(try manager.commitUserBolusRecovery(query: query, status: status, observedAt: Date()))
        XCTAssertTrue(manager.state.bolusDeliveryUncertain)
        XCTAssertTrue(manager.state.bolusDose === dose)

        // Changed session rejects override
        let savedPatch = manager.state.patchId
        manager.state.patchId = UInt64(866).toData(length: 4)
        manager.persistBasalRecovery = { transaction in try transaction { _ in XCTFail("Must not save") } }
        XCTAssertThrowsError(try manager.commitUserBolusRecovery(query: query, status: status, observedAt: Date()))
        manager.state.patchId = savedPatch

        // Success clears uncertainty atomically and records audit
        var disk: MedtrumPumpState?
        manager.persistBasalRecovery = { transaction in
            try transaction { candidate in
                XCTAssertTrue(manager.state.bolusDeliveryUncertain)
                disk = MedtrumPumpState(rawValue: candidate)
            }
        }
        try manager.commitUserBolusRecovery(query: query, status: status, observedAt: Date())
        XCTAssertFalse(manager.state.bolusDeliveryUncertain)
        XCTAssertNil(manager.state.bolusDose)
        XCTAssertFalse(MedtrumPumpState(rawValue: manager.rawState).bolusDeliveryUncertain)
        XCTAssertNil(disk?.bolusDose)
        XCTAssertEqual(disk?.bolusDeliveryUncertain, false)
        let audit = try XCTUnwrap(disk?.userBasalRecoveryAudit.last)
        XCTAssertEqual(audit["action"] as? String, "user_resumed_unverified_bolus")
        XCTAssertEqual(audit["historyVerified"] as? Bool, false)
        XCTAssertNotNil(audit["bolus"])
        XCTAssertTrue(manager.hasUserAcknowledgedBolusHistory)
    }

    func testBolusRecoveryTokenTracksDoseAndPersistsWhenKeepingProtection() {
        let (manager, _, _) = fixture()
        manager.state.basalDeliveryUncertain = false
        manager.state.pendingTempBasal = nil
        manager.state.bolusDeliveryUncertain = true
        manager.state.bolusDose = UnfinalizedDose(decisionId: nil, units: 0.25, duration: 10,
            activationType: .automatic, insulinType: nil)
        let token = manager.bolusRecoveryDecisionToken
        XCTAssertNotNil(token)
        XCTAssertEqual(manager.bolusRecoveryDecisionToken, token)
        manager.state.bolusDose = UnfinalizedDose(decisionId: nil, units: 0.5, duration: 20,
            activationType: .automatic, insulinType: nil)
        XCTAssertNotEqual(manager.bolusRecoveryDecisionToken, token)
    }

    func testEmergencyClearAbnormalStatesOfflineClearsAllLocksAndAudits() throws {
        let (manager, _, _) = fixture()
        manager.state.bolusDeliveryUncertain = true
        manager.state.awaitingBolusReply = true
        manager.state.awaitingBasalReply = true
        manager.state.bolusDose = UnfinalizedDose(decisionId: UUID(), units: 0.3, duration: 15,
            activationType: .automatic, insulinType: nil)
        let short = try XCTUnwrap(MedtrumShortTempBasal(sessionID: manager.state.patchId,
            sessionStartedAt: manager.state.patchActivatedAt!, commandID: UUID(),
            rate: 1.5, minutes: 1, requestedAt: Date().addingTimeInterval(-300), automatic: true))
        manager.state.shortTempBasal = short
        manager.state.unresolvedShortTempBasals = [short]
        manager.submittingDelivery = true

        var disk: MedtrumPumpState?
        manager.persistBasalRecovery = { transaction in
            try transaction { candidate in
                disk = MedtrumPumpState(rawValue: candidate)
            }
        }

        let done = expectation(description: "emergency reset offline")
        var resetResult: Result<MedtrumPumpManager.MedtrumEmergencyResetSummary, Error>?
        manager.emergencyClearAbnormalStates { result in
            resetResult = result
            done.fulfill()
        }
        waitForExpectations(timeout: 3)

        let summary = try XCTUnwrap(resetResult?.get())
        XCTAssertTrue(summary.clearedBolusUncertainty)
        XCTAssertTrue(summary.clearedBasalUncertainty)
        XCTAssertTrue(summary.clearedShortTempBasals)
        XCTAssertFalse(summary.rebasedPatchActivation)
        XCTAssertFalse(summary.syncedFromPump)

        XCTAssertFalse(manager.state.bolusDeliveryUncertain)
        XCTAssertFalse(manager.state.basalDeliveryUncertain)
        XCTAssertFalse(manager.state.awaitingBolusReply)
        XCTAssertFalse(manager.state.awaitingBasalReply)
        XCTAssertNil(manager.state.bolusDose)
        XCTAssertNil(manager.state.pendingTempBasal)
        XCTAssertNil(manager.state.shortTempBasal)
        XCTAssertTrue(manager.state.unresolvedShortTempBasals.isEmpty)
        XCTAssertFalse(manager.basalRecoveryInProgress)
        XCTAssertFalse(manager.submittingDelivery)

        let persisted = try XCTUnwrap(disk)
        XCTAssertFalse(persisted.bolusDeliveryUncertain)
        XCTAssertFalse(persisted.basalDeliveryUncertain)
        XCTAssertNil(persisted.bolusDose)
        XCTAssertNil(persisted.pendingTempBasal)
        let audit = try XCTUnwrap(persisted.userBasalRecoveryAudit.last)
        XCTAssertEqual(audit["action"] as? String, "user_emergency_state_reset")
        XCTAssertEqual(audit["historyVerified"] as? Bool, false)
    }

    func testEmergencyClearAbnormalStatesRebasesDriftedPatchActivation() throws {
        let (manager, _, baseResponse) = fixture()
        let driftedActivation = try XCTUnwrap(manager.state.patchActivatedAt).addingTimeInterval(-5)
        var response = baseResponse
        response.startTime = driftedActivation

        var disk: MedtrumPumpState?
        manager.persistBasalRecovery = { transaction in
            try transaction { candidate in
                disk = MedtrumPumpState(rawValue: candidate)
            }
        }

        let summary = try manager.commitEmergencyClearAbnormalStates(syncResponse: response, observedAt: Date())
        XCTAssertTrue(summary.rebasedPatchActivation)
        XCTAssertTrue(summary.syncedFromPump)
        XCTAssertTrue(summary.clearedBasalUncertainty)
        XCTAssertEqual(manager.state.patchActivatedAt, driftedActivation)
        XCTAssertEqual(disk?.patchActivatedAt, driftedActivation)
        let audit = try XCTUnwrap(disk?.userBasalRecoveryAudit.last)
        XCTAssertEqual(audit["action"] as? String, "user_emergency_state_reset")
        XCTAssertEqual(audit["rebasedActivation"] as? Bool, true)
    }
}
