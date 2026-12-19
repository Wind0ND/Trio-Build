import Foundation
import XCTest
@testable import AiDEXKit

final class AiDEXLifetimeTests: XCTestCase {
    private func reply(_ body: [UInt8]) -> Data {
        var crc: UInt16 = 0xFFFF
        for byte in body {
            crc ^= UInt16(byte) << 8
            for _ in 0..<8 { crc = crc & 0x8000 == 0 ? crc &<< 1 : (crc &<< 1) ^ 0x1021 }
        }
        return Data(body + [UInt8(crc & 255), UInt8(crc >> 8)])
    }
    private var original: Data {
        // Known GX01S DP version1.5.0.0 and 15-day field; other bytes synthetic.
        Data([1, 5, 0, 0, 0x80, 0xC6, 0x13, 0] + Array(repeating: 0x55, count: 160))
    }
    private func metadata(model: String = "GX-01S", ack: UInt8 = 1) -> Data {
        reply([0x10, ack, 0, 0x80, 1, 7, 1, 3, 15, 0] + Array(model.utf8) + [0, 0])
    }

    func testFullReadRejectsMissingDuplicateWrongIndexLeadAndTotalAndOnlyCompletesAt168() throws {
        var reader = AiDEXLifetimeParameterReader()
        XCTAssertNil(reader.completeData)
        XCTAssertTrue(reader.append(reply([0x31, 1, 84, 1] + Array(original.prefix(160)))))
        XCTAssertEqual(reader.nextStartIndex, 81)
        XCTAssertNil(reader.completeData)
        XCTAssertFalse(reader.append(reply([0x31, 1, 84, 1] + Array(original.prefix(160)))))
        XCTAssertFalse(reader.append(reply([0x31, 0, 84, 81] + Array(original.suffix(8)))))
        XCTAssertFalse(reader.append(reply([0x31, 1, 83, 81] + Array(original.suffix(8)))))
        XCTAssertFalse(reader.append(reply([0x31, 1, 84, 82] + Array(original.suffix(8)))))
        XCTAssertFalse(reader.append(reply([0x31, 1, 84, 81] + Array(original.suffix(7)))))
        XCTAssertTrue(reader.append(reply([0x31, 1, 84, 81] + Array(original.suffix(8)))))
        XCTAssertEqual(reader.completeData, original)
        XCTAssertFalse(reader.append(reply([0x31, 1, 84, 81] + Array(original.suffix(8)))))
        var corrupt = reply([0x31, 1, 84, 1] + Array(original)); corrupt[9] ^= 1
        var fresh = AiDEXLifetimeParameterReader()
        XCTAssertFalse(fresh.append(corrupt))
        XCTAssertFalse(fresh.append(reply([0x31, 1, 42, 1] + Array(original.prefix(84)))))
        XCTAssertFalse(fresh.append(reply([0x30, 1, 84, 1] + Array(original))))
    }

    func testCandidateChangesOnlyLifetimeFieldAndRejectsUnknownFormatModelAndTarget() throws {
        let info = try XCTUnwrap(AiDEXLifetimeDeviceInfo(response: metadata()))
        XCTAssertEqual(info.model, "GX-01S")
        XCTAssertEqual(info.firmware, "1.7")
        XCTAssertEqual(info.reportedDays, 15)
        let plan = try XCTUnwrap(AiDEXLifetimeWritePlan(original: original, deviceInfo: info, targetDays: 16, maximumWriteLength: 185))
        XCTAssertEqual(Array(plan.candidate[4..<8]), [0, 0x18, 0x15, 0]) // 1,382,400 seconds
        XCTAssertEqual(Data(plan.candidate.prefix(4)), Data(original.prefix(4)))
        XCTAssertEqual(Data(plan.candidate.dropFirst(8)), Data(original.dropFirst(8)))
        XCTAssertEqual(plan.chunks.count, 2) // reference cap160 even when MTU is larger
        XCTAssertEqual(plan.chunks[0], reply([0x30, 84, 1] + Array(plan.candidate.prefix(160))))
        XCTAssertEqual(plan.chunks[1], reply([0x30, 84, 81] + Array(plan.candidate.suffix(8))))
        let small = try XCTUnwrap(AiDEXLifetimeWritePlan(original: original, deviceInfo: info, targetDays: 16, maximumWriteLength: 20))
        XCTAssertTrue(small.chunks.allSatisfy { $0.count <= 20 })
        XCTAssertEqual(Data(small.chunks.flatMap { $0.dropFirst(3).dropLast(2) }), plan.candidate)
        for days in [0, 14, 15, 31] { XCTAssertNil(AiDEXLifetimeWritePlan(original: original, deviceInfo: info, targetDays: days, maximumWriteLength: 185)) }
        XCTAssertNil(AiDEXLifetimeWritePlan(original: original, deviceInfo: info, targetDays: 16, maximumWriteLength: 6))
        XCTAssertNil(AiDEXLifetimeWritePlan(original: Data(original.prefix(84)), deviceInfo: info, targetDays: 16, maximumWriteLength: 185))
        var newerMinor = original; newerMinor[1] = 7; newerMinor[2] = 0
        XCTAssertNotNil(AiDEXLifetimeWritePlan(original: newerMinor, deviceInfo: info, targetDays: 16, maximumWriteLength: 185))
        var unknown = original; unknown[0] = 99
        XCTAssertNil(AiDEXLifetimeWritePlan(original: unknown, deviceInfo: info, targetDays: 16, maximumWriteLength: 185))
        let other = try XCTUnwrap(AiDEXLifetimeDeviceInfo(response: metadata(model: "GX-02S")))
        XCTAssertNil(AiDEXLifetimeWritePlan(original: original, deviceInfo: other, targetDays: 16, maximumWriteLength: 185))
        XCTAssertNil(AiDEXLifetimeDeviceInfo(response: metadata(ack: 0)))
    }

    func testWritesAdvanceOnlyOnPositivePendingAckAndReadbackNeedsExactTableAndSameClock() throws {
        let info = try XCTUnwrap(AiDEXLifetimeDeviceInfo(response: metadata()))
        let plan = try XCTUnwrap(AiDEXLifetimeWritePlan(original: original, deviceInfo: info, targetDays: 16, maximumWriteLength: 185))
        var transfer = AiDEXLifetimeWriteTransfer(plan: plan)
        XCTAssertFalse(transfer.acknowledge(reply([0x30, 1]))) // no pending command yet
        XCTAssertEqual(transfer.takeNextCommand(), plan.chunks.first)
        XCTAssertNil(transfer.takeNextCommand()) // cannot send ahead of ACK
        XCTAssertFalse(transfer.acknowledge(reply([0x30, 0])))
        XCTAssertFalse(transfer.acknowledge(reply([0x31, 1])))
        var corrupt = reply([0x30, 1]); corrupt[2] ^= 1
        XCTAssertFalse(transfer.acknowledge(corrupt))
        XCTAssertTrue(transfer.acknowledge(reply([0x30, 1])))
        XCTAssertFalse(transfer.acknowledge(reply([0x30, 1]))) // duplicate before next send
        XCTAssertEqual(transfer.takeNextCommand(), plan.chunks.last)
        XCTAssertTrue(transfer.acknowledge(Data([0x30, 1]))) // 2-byte no-CRC ACK accepted
        XCTAssertTrue(transfer.allAcknowledged)
        XCTAssertNil(transfer.takeNextCommand())
        let start = Date(timeIntervalSince1970: 1_796_112_000)
        XCTAssertTrue(plan.verifies(readback: plan.candidate, originalStart: start, confirmedStart: start))
        var changed = plan.candidate; changed[100] ^= 1
        XCTAssertFalse(plan.verifies(readback: changed, originalStart: start, confirmedStart: start))
        XCTAssertFalse(plan.verifies(readback: plan.candidate, originalStart: start, confirmedStart: start + 60))
        XCTAssertFalse(plan.verifies(readback: plan.candidate, originalStart: start, confirmedStart: nil))
    }

    func testHistoryMustKeepOriginalRangeAndNonregressingNewestCounter() {
        let before = reply([0x22, 1, 1, 0, 2, 0, 90, 0])
        XCTAssertTrue(AiDEXLifetimeWritePlan.historyPreserved(before: before, after: reply([0x22, 1, 1, 0, 2, 0, 91, 0])))
        XCTAssertFalse(AiDEXLifetimeWritePlan.historyPreserved(before: before, after: reply([0x22, 1, 1, 0, 2, 0, 1, 0])))
        XCTAssertFalse(AiDEXLifetimeWritePlan.historyPreserved(before: before, after: reply([0x22, 1, 0, 0, 0, 0, 91, 0])))
        XCTAssertFalse(AiDEXLifetimeWritePlan.historyPreserved(before: before, after: reply([0x22, 0, 1, 0, 2, 0, 91, 0])))
    }
}
