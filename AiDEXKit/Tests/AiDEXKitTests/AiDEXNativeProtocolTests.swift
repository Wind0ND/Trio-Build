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
        func response(status: UInt8 = 0) -> Data {
            var body = Data([0x11,status,90,0,0,0,0,123,0x80,0,0,0,0,0,0,0,0,0])
            let crc = AiDEXNativeProtocol.crc16(body)
            body.append(UInt8(crc & 255)); body.append(UInt8(crc >> 8))
            return body
        }
        let reading = try XCTUnwrap(AiDEXNativeProtocol.connectedBroadcast(response()))
        XCTAssertEqual(reading.elapsedMinutes, 90)
        XCTAssertEqual(reading.glucoseMgdL, 123)
        XCTAssertNil(AiDEXNativeProtocol.connectedBroadcast(response(status: 1)))
        var corrupt = response(); corrupt[7] ^= 1
        XCTAssertNil(AiDEXNativeProtocol.connectedBroadcast(corrupt))
        for opcode: UInt8 in [0x20,0x25,0x30,0xF0,0xF1,0xF2,0xF3] {
            XCTAssertNil(AiDEXNativeProtocol.command(opcode))
        }
    }
}
