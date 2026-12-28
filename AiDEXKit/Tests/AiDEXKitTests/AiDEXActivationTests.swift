import Foundation
import XCTest
@testable import AiDEXKit

final class AiDEXActivationTests: XCTestCase {
    // Synthetic wire fixtures. CRC is calculated independently of the driver.
    private func reply(_ body: [UInt8]) -> Data {
        var crc: UInt16 = 0xFFFF
        for byte in body {
            crc ^= UInt16(byte) << 8
            for _ in 0..<8 { crc = crc & 0x8000 == 0 ? crc &<< 1 : (crc &<< 1) ^ 0x1021 }
        }
        return Data(body + [UInt8(crc & 255), UInt8(crc >> 8)])
    }

    private let now = Date(timeIntervalSince1970: 1_796_112_000) // 2026-12-01 08:00 UTC
    private var emptyClock: Data { reply([0x21, 1] + Array(repeating: 0, count: 9)) }
    private var activeClock: Data { reply([0x21, 1, 0xEA, 0x07, 12, 1, 8, 0, 0, 0, 0]) }

    func testActiveSensorAttachesWithoutActivationEvenWhenNewSensorWasSelected() {
        var session = AiDEXActivationSession(activateNewSensor: true)
        XCTAssertEqual(session.receiveClock(activeClock, now: now), .attach(now))
        XCTAssertNil(session.attemptedAt)
        XCTAssertEqual(session.receiveClock(emptyClock, now: now), .reject)
    }

    func testOrdinaryAttachRequiresExplicitActivationAndMalformedClockNeverActivates() {
        var session = AiDEXActivationSession()
        XCTAssertEqual(session.receiveClock(emptyClock, now: now), .activationRequired)
        var requested = AiDEXActivationSession(activateNewSensor: true)
        // Explicit status 0 (unstarted) with valid CRC is accepted as empty clock.
        XCTAssertEqual(requested.receiveClock(reply([0x21, 0] + Array(repeating: 0, count: 9)), now: now), .activate(now))
        var badRequested = AiDEXActivationSession(activateNewSensor: true)
        XCTAssertEqual(badRequested.receiveClock(Data(repeating: 0, count: 13), now: now), .reject)
        var partial = Array(repeating: UInt8(0), count: 9); partial[2] = 12
        XCTAssertEqual(badRequested.receiveClock(reply([0x21, 1] + partial), now: now), .reject)
        XCTAssertNil(badRequested.attemptedAt)
    }

    func testOrdinaryAttachUsesTheActualClockAfterAnEarlierUnconfirmedAttempt() {
        var session = AiDEXActivationSession(attemptedAt: now - 60)
        XCTAssertEqual(session.receiveClock(activeClock, now: now), .attach(now))
        XCTAssertEqual(session.receiveClock(emptyClock, now: now), .reject)
    }

    func testOneActivationAttemptSurvivesReconnectAndRequiresExactReadback() throws {
        var session = AiDEXActivationSession(activateNewSensor: true)
        XCTAssertEqual(session.receiveClock(emptyClock, now: now + 0.8), .activate(now))
        XCTAssertEqual(session.attemptedAt, now)
        XCTAssertEqual(session.receiveClock(emptyClock, now: now + 2), .awaitingConfirmation)
        var restored = AiDEXActivationSession(activateNewSensor: true, attemptedAt: session.attemptedAt)
        XCTAssertEqual(restored.receiveClock(emptyClock, now: now + 3), .awaitingConfirmation)
        XCTAssertEqual(restored.receiveClock(activeClock, now: now + 4), .attach(now))
        XCTAssertEqual(restored.confirmedStart, now)
        var withinTolerance = AiDEXActivationSession(activateNewSensor: true, attemptedAt: now - 30)
        XCTAssertEqual(withinTolerance.receiveClock(activeClock, now: now + 4), .attach(now))
        var wrong = AiDEXActivationSession(activateNewSensor: true, attemptedAt: now - 120)
        XCTAssertEqual(wrong.receiveClock(activeClock, now: now + 4), .reject)
        XCTAssertNil(wrong.confirmedStart)
        var retrySession = AiDEXActivationSession(activateNewSensor: true, attemptedAt: now - 10)
        XCTAssertEqual(retrySession.receiveClock(emptyClock, now: now + 2), .awaitingConfirmation)
        retrySession.allowRetryAfterUnconfirmedEmptyClock()
        XCTAssertEqual(retrySession.receiveClock(emptyClock, now: now + 2), .activate(now + 2))
        let command = try XCTUnwrap(AiDEXNativeProtocol.activationCommand(startedAt: now))
        XCTAssertEqual(Array(command.prefix(10)), [0x20, 0xEA, 0x07, 12, 1, 8, 0, 0, 0, 0])
        XCTAssertEqual(command, reply([0x20, 0xEA, 0x07, 12, 1, 8, 0, 0, 0, 0]))
        // A general command request must never grant activation/reset/write access.
        for opcode: UInt8 in [0x20, 0x30, 0xF0, 0xF3] { XCTAssertNil(AiDEXNativeProtocol.command(opcode)) }
    }

    func testActivationAckMustBeAuthenticatedPositiveAndForActivation() {
        XCTAssertTrue(AiDEXNativeProtocol.activationAccepted(reply([0x20, 1])))
        XCTAssertTrue(AiDEXNativeProtocol.activationAccepted(Data([0x20, 1])))
        XCTAssertFalse(AiDEXNativeProtocol.activationAccepted(reply([0x20, 0])))
        XCTAssertFalse(AiDEXNativeProtocol.activationAccepted(Data([0x20, 0])))
        XCTAssertFalse(AiDEXNativeProtocol.activationAccepted(reply([0x21, 1])))
        var corrupt = reply([0x20, 1]); corrupt[2] ^= 1
        XCTAssertFalse(AiDEXNativeProtocol.activationAccepted(corrupt))
    }

    func testDiscoveryUsesAdvertisementThenConnectedNameAndRejectsUnusableNames() {
        let id = UUID()
        let advertised = AiDEXDiscoveredSensor(id: id, advertisedName: "X-TEST000001", peripheralName: "X-TEST000002", rssi: -47)
        XCTAssertEqual(advertised?.serial, "TEST000001")
        XCTAssertEqual(advertised?.id, id)
        XCTAssertEqual(AiDEXDiscoveredSensor(id: UUID(), advertisedName: nil, peripheralName: "AiDEX X-TEST000002", rssi: nil)?.serial,
                       "TEST000002")
        XCTAssertEqual(AiDEXDiscoveredSensor(id: UUID(), advertisedName: "AiDEXX-TEST000003", peripheralName: nil, rssi: nil)?.serial,
                       "TEST000003")
        XCTAssertEqual(AiDEXDiscoveredSensor(id: UUID(), advertisedName: "LinX-TEST000004", peripheralName: nil, rssi: nil)?.serial,
                       "TEST000004")
        XCTAssertNil(AiDEXDiscoveredSensor(id: UUID(), advertisedName: "Other device", peripheralName: nil, rssi: -40))
        XCTAssertNil(AiDEXDiscoveredSensor(id: UUID(), advertisedName: "X-NOTVALID", peripheralName: nil, rssi: -40))
        XCTAssertNil(AiDEXDiscoveredSensor(id: UUID(), advertisedName: nil, peripheralName: nil, rssi: nil))
    }
}
