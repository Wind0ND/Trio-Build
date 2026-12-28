import Foundation
import XCTest
@testable import AiDEXKit

final class AiDEXNativeProtocolTests: XCTestCase {
    // Constructed protocol fixture, no real sensor identifier or glucose capture.
    private func frame(opcode: UInt8 = 0xA1, minute: UInt16 = 90, packed: UInt16 = 0x807B) -> Data {
        var bytes = Data([opcode, 0, 0, 0, UInt8(minute & 255), UInt8(minute >> 8),
                          UInt8(packed & 255), UInt8(packed >> 8), 0, 0, 0, 0, 0, 0, 0])
        // Independent bitwise reference for fixture checksum, not the production function.
        var crc: UInt16 = 0xFFFF
        for byte in bytes {
            crc ^= UInt16(byte) << 8
            for _ in 0..<8 { crc = crc & 0x8000 == 0 ? crc &<< 1 : (crc &<< 1) ^ 0x1021 }
        }
        bytes.append(UInt8(crc & 255)); bytes.append(UInt8(crc >> 8))
        return bytes
    }

    func testKnownChecksums() {
        XCTAssertEqual(AiDEXNativeProtocol.crc16(Data("123456789".utf8)), 0x29B1)
        XCTAssertEqual(AiDEXNativeProtocol.crc8(Data("123456789".utf8)), 0xA1)
    }

    func testNativeFrameUsesExactMinuteAndFactoryGlucose() throws {
        let value = try XCTUnwrap(AiDEXNativeProtocol.decodeGlucose(frame()))
        XCTAssertEqual(value.elapsedMinutes, 90)
        XCTAssertEqual(value.glucoseMgdL, 123)
        XCTAssertEqual(AiDEXNativeProtocol.decodeGlucose(frame(opcode: 0xD2))?.glucoseMgdL, 61.5)
    }

    func testUnknownLayoutsCorruptionAndSentinelsAreRejected() {
        XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(frame(opcode: 0xFE)))
        XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(frame(packed: 0xFFFF)))
        XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(frame(minute: 21_600)))
        XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(frame(packed: 0x8000)))
        var corrupt = frame(); corrupt[6] ^= 1
        XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(corrupt))
        for count in [0, 5, 16, 18] { XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(Data(repeating: 0, count: count))) }
    }

    func testTimelineRetainsDeviceTimeAndDuplicateWatermarkAcrossRestore() throws {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        var timeline = AiDEXDirectTimeline(startedAt: start)
        let reading = AiDEXNativeReading(elapsedMinutes: 90, glucoseMgdL: 123)
        XCTAssertEqual(timeline.accept(reading, receivedAt: start + 5_410), start + 5_400)
        let data = try JSONEncoder().encode(timeline)
        var restored = try JSONDecoder().decode(AiDEXDirectTimeline.self, from: data)
        XCTAssertNil(restored.accept(reading, receivedAt: start + 5_460))
        XCTAssertEqual(restored.lastAcceptedMinute, 90)
        XCTAssertNil(restored.accept(.init(elapsedMinutes: 89, glucoseMgdL: 123), receivedAt: start + 5_460))
        XCTAssertEqual(restored.accept(.init(elapsedMinutes: 91, glucoseMgdL: 124), receivedAt: start + 5_470), start + 5_460)
    }

    func testStaleFutureAndExpiredFramesNeverAdvanceWatermark() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        var timeline = AiDEXDirectTimeline(startedAt: start)
        XCTAssertNil(timeline.accept(.init(elapsedMinutes: 90, glucoseMgdL: 123), receivedAt: start + 6_000))
        XCTAssertNil(timeline.accept(.init(elapsedMinutes: 110, glucoseMgdL: 123), receivedAt: start + 5_400))
        XCTAssertNil(timeline.accept(.init(elapsedMinutes: 21_600, glucoseMgdL: 123), receivedAt: start + 1_296_000))
        XCTAssertNil(timeline.accept(.init(elapsedMinutes: 21_599, glucoseMgdL: 123), receivedAt: start + 1_296_060))
        XCTAssertNil(timeline.lastAcceptedMinute)
    }

    func testConnectedBroadcastHasExactLayoutAndResponseIntegrity() throws {
        func response(status: UInt8 = 1) -> Data {
            var body = Data([0x11,status,90,0,0,0,0,123,0x80,0,0,0,0,0,0,0,0,0])
            let crc = AiDEXNativeProtocol.crc16(body)
            body.append(UInt8(crc & 255)); body.append(UInt8(crc >> 8))
            return body
        }
        let reading = try XCTUnwrap(AiDEXNativeProtocol.connectedBroadcast(response()))
        XCTAssertEqual(reading.elapsedMinutes, 90)
        XCTAssertEqual(reading.glucoseMgdL, 123)
        XCTAssertNil(AiDEXNativeProtocol.connectedBroadcast(response(status: 0)))
        var corrupt = response(); corrupt[7] ^= 1
        XCTAssertNil(AiDEXNativeProtocol.connectedBroadcast(corrupt))
        for opcode: UInt8 in [0x20,0x25,0x30,0xF0,0xF1,0xF2,0xF3] {
            XCTAssertNil(AiDEXNativeProtocol.command(opcode))
        }
    }

    private func reply(_ body: [UInt8]) -> Data {
        var data = Data(body)
        var crc: UInt16 = 0xFFFF
        for byte in body {
            crc ^= UInt16(byte) << 8
            for _ in 0..<8 { crc = crc & 0x8000 == 0 ? crc &<< 1 : (crc &<< 1) ^ 0x1021 }
        }
        data.append(UInt8(crc & 255)); data.append(UInt8(crc >> 8))
        return data
    }

    func testNormalVendorRealtimeFrameAndNonReadingStates() throws {
        let reading = try XCTUnwrap(AiDEXNativeProtocol.decodeGlucose(frame(opcode: 0x01)))
        XCTAssertEqual(reading.elapsedMinutes, 90)
        XCTAssertEqual(reading.glucoseMgdL, 123)
        XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(frame(opcode: 0x03))) // sensor ended
        XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(frame(opcode: 0x04))) // heartbeat
        XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(frame(opcode: 0x01, packed: 0x847B))) // warmup
        XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(frame(opcode: 0x01, packed: 0x007B))) // invalid bit
        var body = Array(frame(opcode: 0x01).prefix(15))
        body[2] = 1
        XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(reply(body))) // sensor status
        body[2] = 0; body[1] = 1
        XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(reply(body))) // unknown subtype
        var corrupt = frame(opcode: 0x01); corrupt[7] ^= 1
        XCTAssertNil(AiDEXNativeProtocol.decodeGlucose(corrupt))
    }

    func testVendorStartTimeReplyUsesPositiveAckAndVerifiedClock() throws {
        let clock: [UInt8] = [0xEA,0x07,12,1,8,0,0,32,0] // synthetic UTC+8
        let expected = try XCTUnwrap(AiDEXNativeProtocol.sessionStart(Data(clock)))
        XCTAssertEqual(AiDEXNativeProtocol.sessionStart(reply([0x21,1] + clock)), expected)
        XCTAssertNil(AiDEXNativeProtocol.sessionStart(reply([0x21,0] + clock)))
        XCTAssertNil(AiDEXNativeProtocol.sessionStart(reply([0x11,1] + clock)))
        var invalid = clock; invalid[3] = 32
        XCTAssertNil(AiDEXNativeProtocol.sessionStart(reply([0x21,1] + invalid)))
        var corrupt = reply([0x21,1] + clock); corrupt[6] ^= 1
        XCTAssertNil(AiDEXNativeProtocol.sessionStart(corrupt))
        XCTAssertNil(AiDEXNativeProtocol.sessionStart(Data(reply([0x21,1] + clock).dropLast())))
    }

    func testCompactConnectedReplyPreservesStatusValidityAndExactLayout() throws {
        let payload: [UInt8] = [90,0,0,0,0,123,0x80,0,0,0]
        let value = try XCTUnwrap(AiDEXNativeProtocol.connectedBroadcast(reply([0x11,1] + payload)))
        XCTAssertEqual(value.elapsedMinutes, 90)
        XCTAssertEqual(value.glucoseMgdL, 123)
        XCTAssertNil(AiDEXNativeProtocol.connectedBroadcast(reply([0x11,0] + payload)))
        XCTAssertNil(AiDEXNativeProtocol.connectedBroadcast(reply([0x11,2] + payload)))
        XCTAssertNil(AiDEXNativeProtocol.connectedBroadcast(reply([0x11,1] + Array(payload.dropLast()))))
        var invalid = payload; invalid[2] = 1
        XCTAssertNil(AiDEXNativeProtocol.connectedBroadcast(reply([0x11,1] + invalid)))
        invalid = payload; invalid[6] = 0
        XCTAssertNil(AiDEXNativeProtocol.connectedBroadcast(reply([0x11,1] + invalid)))
        var corrupt = reply([0x11,1] + payload); corrupt[7] ^= 1
        XCTAssertNil(AiDEXNativeProtocol.connectedBroadcast(corrupt))
    }

    func testNegativeClockDriftToleranceAndExtendedLifetimeMinutes() throws {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        var timeline = AiDEXDirectTimeline(
            startedAt: start,
            maximumActiveMinutes: AiDEXProtocol.activeMinutes(forReportedDays: 20)
        )
        XCTAssertEqual(timeline.maximumActiveMinutes, 28_800)
        XCTAssertEqual(AiDEXProtocol.activeMinutes(forReportedDays: nil), 21_600)
        XCTAssertEqual(AiDEXProtocol.activeMinutes(forReportedDays: 30), 43_200)

        // Clock 90s ahead of phone receives reading clamped to receivedAt.
        let slightlyAhead = start.addingTimeInterval(90 * 60 - 90)
        XCTAssertEqual(
            timeline.accept(.init(elapsedMinutes: 90, glucoseMgdL: 120), receivedAt: slightlyAhead),
            slightlyAhead
        )
        // Clock 180s ahead exceeds the 120s negative drift allowance.
        let tooFarAhead = start.addingTimeInterval(91 * 60 - 180)
        XCTAssertNil(timeline.accept(.init(elapsedMinutes: 91, glucoseMgdL: 120), receivedAt: tooFarAhead))

        // Extended hardware lifetime accepts minute 22_000 (> 15d default) when configured for 20d.
        let day16Time = start.addingTimeInterval(TimeInterval(22_000 * 60 + 10))
        XCTAssertEqual(
            timeline.accept(.init(elapsedMinutes: 22_000, glucoseMgdL: 130), receivedAt: day16Time),
            start.addingTimeInterval(TimeInterval(22_000 * 60))
        )

        // Backward-compatible Codable defaults missing maximumActiveMinutes to 21_600.
        let legacyJSON = Data(#"{"startedAt":1800000000,"lastAcceptedMinute":5}"#.utf8)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        let decoded = try decoder.decode(AiDEXDirectTimeline.self, from: legacyJSON)
        XCTAssertEqual(decoded.maximumActiveMinutes, 21_600)
    }
}
