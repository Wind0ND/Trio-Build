import XCTest
@testable import SibionicsCore

/// Ported from `SiBionicsPacketParserTests` in
/// `iglucco/Tests/SiBionicsProtocolTests.swift`. The legacy plaintext layouts
/// are unchanged; the length-prefixed frame is replaced by the AA55 frame, so
/// the checksum byte follows the payload instead of sitting at `plaintext[0]`.
final class SibionicsPacketTests: XCTestCase {
    /// Ported from `makeHandshakePacket`: 5-byte plaintext
    /// `[0x04, responseType, 0x00, 0x00, checksum]`, i.e. a two-byte payload.
    private func makeHandshakeFrame(responseType: UInt8) -> [UInt8] {
        SibionicsFraming.aa55(command: responseType, payload: [0x00, 0x00])
    }

    /// Ported from `makeGlucosePacket`: 7-byte header payload
    /// `[count, baseIndex u16 LE, baseEventTime u32 LE]` followed by 8-byte
    /// little-endian entries `[temp u16, impedance u16, glucose u16, flags, 0]`.
    private func makeGlucoseFrame(
        entryCount: Int,
        baseIndex: UInt16 = 100,
        baseEventTime: UInt32 = 1_700_000_000,
        entries: [(temp: UInt16, impedance: UInt16, glucose: UInt16, flags: UInt8)] = []
    ) -> [UInt8] {
        var payload = [UInt8](repeating: 0, count: 7 + entryCount * 8)
        payload[0] = UInt8(entryCount)
        payload[1] = UInt8(baseIndex & 0xFF)
        payload[2] = UInt8((baseIndex >> 8) & 0xFF)
        payload[3] = UInt8(baseEventTime & 0xFF)
        payload[4] = UInt8((baseEventTime >> 8) & 0xFF)
        payload[5] = UInt8((baseEventTime >> 16) & 0xFF)
        payload[6] = UInt8((baseEventTime >> 24) & 0xFF)

        for (i, entry) in entries.prefix(entryCount).enumerated() {
            let offset = 7 + i * 8
            payload[offset] = UInt8(entry.temp & 0xFF)
            payload[offset + 1] = UInt8((entry.temp >> 8) & 0xFF)
            payload[offset + 2] = UInt8(entry.impedance & 0xFF)
            payload[offset + 3] = UInt8((entry.impedance >> 8) & 0xFF)
            payload[offset + 4] = UInt8(entry.glucose & 0xFF)
            payload[offset + 5] = UInt8((entry.glucose >> 8) & 0xFF)
            payload[offset + 6] = entry.flags
            payload[offset + 7] = 0x00
        }

        return SibionicsFraming.aa55(command: 0x08, payload: payload)
    }

    func testParseAuthAccepted() {
        XCTAssertEqual(SibionicsPackets.decode(makeHandshakeFrame(responseType: 0x01)), .authAccepted)
    }

    func testParseTimeSyncNeeded() {
        XCTAssertEqual(SibionicsPackets.decode(makeHandshakeFrame(responseType: 0x07)), .timeSyncNeeded)
    }

    func testParseDataRequested() {
        XCTAssertEqual(SibionicsPackets.decode(makeHandshakeFrame(responseType: 0x03)), .dataRequested)
    }

    func testParseStreamingReady() {
        XCTAssertEqual(SibionicsPackets.decode(makeHandshakeFrame(responseType: 0x08)), .streamingReady)
    }

    func testParseGlucoseDataSingle() {
        let frame = makeGlucoseFrame(
            entryCount: 1,
            baseIndex: 100,
            baseEventTime: 1_700_000_000,
            entries: [(temp: 360, impedance: 500, glucose: 72, flags: 0x20)]
        )
        guard case .glucoseData(let readings) = SibionicsPackets.decode(frame) else {
            return XCTFail("Expected .glucoseData")
        }
        XCTAssertEqual(readings.count, 1)
        let reading = readings[0]
        XCTAssertEqual(reading.index, 100)
        XCTAssertEqual(reading.rawMmol, 7.2, accuracy: 0.001)
        XCTAssertEqual(reading.temperatureC, 36.0, accuracy: 0.01)
        XCTAssertEqual(reading.impedance, 500)
        XCTAssertEqual(reading.eventTime, Date(timeIntervalSince1970: 1_700_000_000))
        XCTAssertTrue(reading.isCadence) // 100 % 5 == 0
    }

    func testParseGlucoseDataMultiple() {
        let frame = makeGlucoseFrame(
            entryCount: 3,
            baseIndex: 200,
            baseEventTime: 1_700_000_000,
            entries: [
                (temp: 360, impedance: 500, glucose: 70, flags: 0x18),
                (temp: 361, impedance: 501, glucose: 72, flags: 0x20),
                (temp: 362, impedance: 502, glucose: 75, flags: 0x28),
            ]
        )
        guard case .glucoseData(let readings) = SibionicsPackets.decode(frame) else {
            return XCTFail("Expected .glucoseData")
        }
        XCTAssertEqual(readings.count, 3)
        XCTAssertEqual(readings.map(\.index), [200, 201, 202])
        XCTAssertEqual(readings.map(\.rawMmol), [7.0, 7.2, 7.5])
        XCTAssertEqual(readings.map(\.temperatureC), [36.0, 36.1, 36.2])
        XCTAssertEqual(readings.map(\.impedance), [500, 501, 502])
        XCTAssertEqual(readings.map(\.isCadence), [true, false, false])

        let dt1 = readings[1].eventTime.timeIntervalSince(readings[0].eventTime)
        let dt2 = readings[2].eventTime.timeIntervalSince(readings[1].eventTime)
        XCTAssertEqual(dt1, 60.0, accuracy: 0.01)
        XCTAssertEqual(dt2, 60.0, accuracy: 0.01)
    }

    func testParseGlucoseDataEmpty() {
        let frame = makeGlucoseFrame(entryCount: 0)
        guard case .glucoseData(let readings) = SibionicsPackets.decode(frame) else {
            return XCTFail("Expected .glucoseData")
        }
        XCTAssertTrue(readings.isEmpty)
    }

    func testParseCorruptedPacket() {
        var frame = makeGlucoseFrame(
            entryCount: 1,
            entries: [(temp: 360, impedance: 500, glucose: 72, flags: 0x20)]
        )
        frame[0] ^= 0xFF
        XCTAssertEqual(SibionicsPackets.decode(frame), .corrupted)

        var payloadCorrupted = makeGlucoseFrame(
            entryCount: 1,
            entries: [(temp: 360, impedance: 500, glucose: 72, flags: 0x20)]
        )
        payloadCorrupted[8] ^= 0x01
        XCTAssertEqual(SibionicsPackets.decode(payloadCorrupted), .corrupted)

        var checksumCorrupted = makeGlucoseFrame(entryCount: 0)
        checksumCorrupted[checksumCorrupted.count - 1] ^= 0xFF
        XCTAssertEqual(SibionicsPackets.decode(checksumCorrupted), .corrupted)
    }

    /// A frame that claims more entries than it carries is a length failure,
    /// never a partial reading.
    func testParseTruncatedGlucosePacketIsCorrupted() {
        var frame = makeGlucoseFrame(
            entryCount: 2,
            entries: [
                (temp: 360, impedance: 500, glucose: 70, flags: 0x18),
                (temp: 361, impedance: 501, glucose: 72, flags: 0x20),
            ]
        )
        // Drop the second entry (frame bytes 18..<26) and rebuild the trailing
        // checksum.
        frame.removeSubrange(18..<26)
        frame[frame.count - 1] = SibionicsFraming.checksum(Array(frame[0 ..< frame.count - 1]))
        XCTAssertEqual(SibionicsPackets.decode(frame), .corrupted)
    }

    /// The AA55 family's real data response is opcode 0x09 with 14-byte
    /// big-endian entries (`SibionicsProtocol.kt`, `parseChinese`).
    func testChineseDataUsesBigEndian14ByteLayout() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var payload = [UInt8](repeating: 0, count: 1 + 2 * 14)
        payload[0] = 0x02

        func write(_ value: UInt16, at offset: Int) {
            payload[offset] = UInt8(value >> 8)
            payload[offset + 1] = UInt8(value & 0xFF)
        }

        write(256, at: 1)
        write(370, at: 3)
        write(1000, at: 5)
        write(100, at: 7)
        write(1, at: 9)
        write(5, at: 11)
        write(120, at: 13)

        write(257, at: 15)
        write(360, at: 17)
        write(500, at: 19)
        write(72, at: 21)
        write(0, at: 23)
        write(0, at: 25)
        write(0, at: 27)

        let frame = SibionicsFraming.aa55(command: 0x09, payload: payload)
        guard case .glucoseData(let readings) = SibionicsPackets.decode(frame, now: now) else {
            return XCTFail("Expected .glucoseData")
        }
        XCTAssertEqual(readings.count, 2)
        XCTAssertEqual(readings[0].index, 256)
        XCTAssertEqual(readings[0].rawMmol, 10.0, accuracy: 0.001)
        XCTAssertEqual(readings[0].temperatureC, 37.0, accuracy: 0.01)
        XCTAssertEqual(readings[0].impedance, 1000)
        XCTAssertEqual(readings[0].eventTime, now.addingTimeInterval(-180))
        XCTAssertFalse(readings[0].isCadence)

        XCTAssertEqual(readings[1].index, 257)
        XCTAssertEqual(readings[1].rawMmol, 7.2, accuracy: 0.001)
        XCTAssertEqual(readings[1].eventTime, now)
    }

    /// No case exists for an unrecognised frame, so it must decay to
    /// `.corrupted` rather than to a handshake event or a reading.
    func testUnrecognisedFrameIsCorrupted() {
        XCTAssertEqual(SibionicsPackets.decode([]), .corrupted)
        XCTAssertEqual(SibionicsPackets.decode([0x01, 0x02, 0x03, 0x04]), .corrupted)
        XCTAssertEqual(
            SibionicsPackets.decode(SibionicsFraming.aa55(command: 0x42, payload: [])),
            .corrupted
        )
        // An AA55 echo of our own data request (`AA 55 07` + 16-byte payload)
        // is not a handshake response and must not become `.timeSyncNeeded`.
        XCTAssertEqual(
            SibionicsPackets.decode(
                SibionicsFraming.aa55(command: 0x07, payload: [UInt8](repeating: 0, count: 16))
            ),
            .corrupted
        )
    }
}
