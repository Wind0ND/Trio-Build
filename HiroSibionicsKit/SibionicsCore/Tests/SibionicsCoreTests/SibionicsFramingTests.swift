import XCTest
@testable import SibionicsCore

/// Ported one-for-one from `SiBionicsChecksumTests` in
/// `iglucco/Tests/SiBionicsProtocolTests.swift`, with the checksum carried by
/// the AA55 header instead of the legacy length-prefixed frame.
final class SibionicsFramingTests: XCTestCase {
    /// Two's complement of 0 is 0
    func testEmptySum() {
        XCTAssertEqual(SibionicsFraming.checksum([]), 0)
    }

    /// Single byte: checksum = two's complement of that byte
    func testSingleByte() {
        // 256 - 0x42 = 0xBE
        XCTAssertEqual(SibionicsFraming.checksum([0x42]), 0xBE)
    }

    /// Sum of all bytes + checksum == 0 (mod 256)
    func testChecksumVerification() {
        let data: [UInt8] = [0x19, 0x01, 0x00, 0xAA, 0xBB, 0xCC]
        let checksum = SibionicsFraming.checksum(data)
        var total: UInt8 = 0
        for byte in data { total = total &+ byte }
        total = total &+ checksum
        XCTAssertEqual(total, 0)
    }

    /// Valid frame: header, command and payload verify and parse back.
    func testVerifyChecksumValid() {
        let frame = SibionicsFraming.aa55(command: 0x10, payload: [0x00])
        guard let parsed = SibionicsFraming.parse(frame) else {
            return XCTFail("Expected a valid AA55 frame")
        }
        XCTAssertEqual(parsed.command, 0x10)
        XCTAssertEqual(parsed.payload, [0x00])
    }

    /// Corrupted frame: wrong trailing checksum is rejected.
    func testVerifyChecksumInvalid() {
        var frame = SibionicsFraming.aa55(command: 0x10, payload: [0x00])
        frame[frame.count - 1] = 0xFF
        XCTAssertNil(SibionicsFraming.parse(frame))
    }

    /// Frames shorter than header + command + checksum are rejected.
    func testVerifyChecksumTooShort() {
        XCTAssertNil(SibionicsFraming.parse([]))
        XCTAssertNil(SibionicsFraming.parse([0x01]))
        XCTAssertNil(SibionicsFraming.parse([0xAA, 0x55]))
        XCTAssertNil(SibionicsFraming.parse([0xAA, 0x55, 0x10]))
    }

    /// A frame whose remaining bytes cannot satisfy the trailing checksum, or
    /// that does not start with AA55, is rejected instead of misread.
    func testVerifyChecksumLengthOutOfBounds() {
        // Ported input: three bytes that cannot hold an AA55 frame.
        XCTAssertNil(SibionicsFraming.parse([0xFF, 0x01, 0x02]))

        // AA55 header, command and a payload byte, but the final byte is the
        // command rather than a checksum.
        XCTAssertNil(SibionicsFraming.parse([0xAA, 0x55, 0x09, 0x01]))
    }

    /// The Kotlin `buildChineseResetPacket` constant is the framing identity
    /// vector: AA 55 10 + checksum(AA 55 10) = F1.
    func testAA55ResetFrameMatchesKotlin() {
        XCTAssertEqual(SibionicsFraming.aa55(command: 0x10, payload: []), [0xAA, 0x55, 0x10, 0xF1])
    }

    /// Kotlin `buildChineseDataRequest` clamps the index to at least 1
    /// (`max(lastIndex, 1)`), so `lastIndex: 0` emits `01 00`, not `00 00`.
    /// Sum of `AA + 55 + 07 + 01` is `0x07` modulo 256, so the checksum is
    /// `0x100 - 0x07 = 0xF9`. The remaining 14 payload bytes stay zero.
    func testAA55DataRequestFrameMatchesKotlin() {
        var payload = [UInt8](repeating: 0, count: 16)
        payload[0] = 0x01
        let expected: [UInt8] = [0xAA, 0x55, 0x07] + payload + [0xF9]
        XCTAssertEqual(SibionicsFraming.aa55(command: 0x07, payload: payload), expected)
    }

    /// Parser strips exactly the header, command and checksum.
    func testParseRoundTripsPayload() {
        let payload: [UInt8] = [0x34, 0x12, 0x66, 0x55, 0x44, 0x33, 0x22, 0x11]
        let frame = SibionicsFraming.aa55(command: 0x07, payload: payload)
        XCTAssertEqual(frame.count, payload.count + 4)
        guard let parsed = SibionicsFraming.parse(frame) else {
            return XCTFail("Expected a valid AA55 frame")
        }
        XCTAssertEqual(parsed.command, 0x07)
        XCTAssertEqual(parsed.payload, payload)
    }
}
