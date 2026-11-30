import Foundation
import XCTest
@testable import HiroLoggingKit

final class NormalLogCoalescerTests: XCTestCase {
    func testRepeatedSuccessIsSummarizedAtFiveMinutes() {
        var policy = NormalLogCoalescer()
        XCTAssertEqual(policy.record(.pumpPersistence, message: "saved", at: 0), 0)
        for second in 1 ..< 300 {
            XCTAssertNil(policy.record(.pumpPersistence, message: "saved", at: Double(second)))
        }
        XCTAssertEqual(policy.record(.pumpPersistence, message: "saved", at: 300), 299)
        XCTAssertNil(policy.record(.pumpPersistence, message: "saved", at: 301))
    }

    func testChangesResetAndIndependentStreamsEmitImmediately() {
        var policy = NormalLogCoalescer()
        XCTAssertEqual(policy.record(.pumpStatus, message: "idle", at: 10), 0)
        XCTAssertNil(policy.record(.pumpStatus, message: "idle", at: 11))
        XCTAssertEqual(policy.record(.pumpStatus, message: "bolusing", at: 12), 1)
        XCTAssertEqual(policy.record(.cgmPersistence, message: "saved", at: 12), 0)
        policy.reset(.pumpStatus)
        XCTAssertEqual(policy.record(.pumpStatus, message: "bolusing", at: 13), 0)
        XCTAssertEqual(policy.record(.pumpStatus, message: "bolusing", at: 1), 0)
    }

    func testOnlyKnownDebugSuccessSitesAreEligible() {
        XCTAssertEqual(NormalLogCoalescer.appStream(isDebug: true, category: "Storage", message: "Saved persisted value 'PumpManagerState'", file: "PersistedProperty.swift"), .pumpPersistence)
        XCTAssertEqual(NormalLogCoalescer.appStream(isDebug: true, category: "Storage", message: "Saved persisted value 'CGMManagerState'", file: "PersistedProperty.swift"), .cgmPersistence)
        XCTAssertEqual(NormalLogCoalescer.appStream(isDebug: true, category: "Pump", message: "Pump status: bolusing false, suspended false, battery n/a", file: "DeviceDataManager.swift"), .pumpStatus)
        for debug in [true, false] {
            XCTAssertNil(NormalLogCoalescer.appStream(isDebug: debug, category: "Storage", message: "Saving persisted value 'PumpManagerState' failed", file: "PersistedProperty.swift"))
            XCTAssertNil(NormalLogCoalescer.appStream(isDebug: debug, category: "Alerts", message: "Pump status: fault", file: "DeviceDataManager.swift"))
        }
        XCTAssertNil(NormalLogCoalescer.appStream(isDebug: false, category: "Storage", message: "Saved persisted value 'PumpManagerState'", file: "PersistedProperty.swift"))
        XCTAssertNil(NormalLogCoalescer.appStream(isDebug: true, category: "Storage", message: "Saved persisted value 'DoseCheckpoint'", file: "PersistedProperty.swift"))
    }

    func testOnlyEmptyNormalPacketsAreEligibleAndJSONOrderDoesNotMatter() {
        let prefix = "[INFO] PeripheralManager.swift - parseStateUpdate(_:duringReconnect:fullSync:)#256: State update: "
        for json in [#"{"state":32,"activeAlarms":[],"invalidPayload":false,"truncated":false}"#,
                     #"{"truncated":false,"activeAlarms":[],"state":32,"invalidPayload":false}"#] {
            XCTAssertTrue(NormalLogCoalescer.isRoutineMedtrumState(managerIdentifier: "Medtrum", message: prefix + json))
        }
        for json in [#"{"state":102,"activeAlarms":[],"invalidPayload":false,"truncated":false}"#,
                     #"{"state":32,"activeAlarms":[2],"invalidPayload":false,"truncated":false}"#,
                     #"{"state":32,"activeAlarms":[],"invalidPayload":true,"truncated":false}"#,
                     #"{"state":32,"activeAlarms":[],"invalidPayload":false,"truncated":true}"#,
                     #"{"state":32,"activeAlarms":[],"invalidPayload":false,"truncated":false,"basal":{"rate":1}}"#,
                     #"{"state":32,"activeAlarms":[],"invalidPayload":false,"truncated":false,"storage":{"patchId":123}}"#,
                     #"{"state":32}"#, "not JSON"] {
            XCTAssertFalse(NormalLogCoalescer.isRoutineMedtrumState(managerIdentifier: "Medtrum", message: prefix + json))
        }
        XCTAssertFalse(NormalLogCoalescer.isRoutineMedtrumState(managerIdentifier: "OtherPump", message: prefix + #"{"state":32,"activeAlarms":[],"invalidPayload":false,"truncated":false}"#))
        XCTAssertFalse(NormalLogCoalescer.isRoutineMedtrumState(managerIdentifier: "Medtrum", message: prefix.replacingOccurrences(of: "[INFO]", with: "[ERROR]") + #"{"state":32,"activeAlarms":[],"invalidPayload":false,"truncated":false}"#))
    }
}
