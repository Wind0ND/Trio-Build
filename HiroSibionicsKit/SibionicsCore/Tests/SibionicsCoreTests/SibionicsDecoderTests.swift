import XCTest
@testable import SibionicsCore

/// Decoder entry-point tests: the encrypted V120 path (`[length, opcode, ...]`
/// after RC4) and the plaintext Chinese AA55 path both terminate in
/// `SibionicsPackets`, so these tests pin the entry point and the history
/// contract, not the entry byte layouts again (Task 7 owns those).
final class SibionicsDecoderTests: XCTestCase {
    /// First V120 data notification from the 2026-06-08 capture
    /// (`iglucco/Tests/SiBionicsProtocolTests.swift`,
    /// `SiBionicsV120LiveDetectionTests`). RC4 under the master key decrypts to
    /// `8B 08 10 01 00 58 90 16 6A ...`: length 139, opcode 0x08, 16 entries,
    /// base index 1, base event time 1779863640.
    private static let capturedV120Hex =
        "AC FF 7F D8 08 2B C8 CA D7 AA 87 85 04 8A 06 8C 82 98 E5 C5 29 BA 61 B6 7E 26 FB 23 C7 84 A7 EC 65 E9 01 A9 F4 EC 62 35 88 8D E9 51 BC D2 A7 59 7D 6F 48 EA F0 40 A8 9F C4 05 EA 03 90 62 51 AA F7 23 DB BE 59 43 8F B8 80 9A BD AE 35 53 C8 3D 43 E8 03 22 49 32 9C 7D 7A 76 A0 64 1D 20 79 72 56 68 2E 09 73 52 D8 4F 5E 7C AD 3A 08 E5 46 3B A1 7D AD 9D EE BA C2 50 3B 47 50 60 BA 3C A3 5C E0 5E 06 A5 09 97 9D CF 13 21 60 9F"

    private static let baseEventTime: UInt32 = 1_779_863_640

    private func bytes(_ hex: String) -> [UInt8] {
        hex.split(separator: " ").map { UInt8($0, radix: 16)! }
    }

    private func capturedV120() -> [UInt8] {
        bytes(Self.capturedV120Hex)
    }

    /// Plaintext `[length, 0x08, count, baseIndex u16 LE, baseEventTime u32 LE]`
    /// then `count` little-endian 8-byte entries
    /// `[temp u16, impedance u16, glucose u16, flags, 0]`, checksum at `[length]`.
    private func v120Plaintext(
        baseIndex: UInt16,
        baseEventTime: UInt32 = 1_700_000_000,
        entries: [(temp: UInt16, impedance: UInt16, glucose: UInt16, flags: UInt8)]
    ) -> [UInt8] {
        let count = entries.count
        var plaintext = [UInt8](repeating: 0, count: 9 + count * 8 + 1)
        let checksumIndex = plaintext.count - 1
        plaintext[0] = UInt8(checksumIndex)
        plaintext[1] = 0x08
        plaintext[2] = UInt8(count)
        plaintext[3] = UInt8(baseIndex & 0xFF)
        plaintext[4] = UInt8((baseIndex >> 8) & 0xFF)
        plaintext[5] = UInt8(baseEventTime & 0xFF)
        plaintext[6] = UInt8((baseEventTime >> 8) & 0xFF)
        plaintext[7] = UInt8((baseEventTime >> 16) & 0xFF)
        plaintext[8] = UInt8((baseEventTime >> 24) & 0xFF)

        for (i, entry) in entries.enumerated() {
            let offset = 9 + i * 8
            plaintext[offset] = UInt8(entry.temp & 0xFF)
            plaintext[offset + 1] = UInt8((entry.temp >> 8) & 0xFF)
            plaintext[offset + 2] = UInt8(entry.impedance & 0xFF)
            plaintext[offset + 3] = UInt8((entry.impedance >> 8) & 0xFF)
            plaintext[offset + 4] = UInt8(entry.glucose & 0xFF)
            plaintext[offset + 5] = UInt8((entry.glucose >> 8) & 0xFF)
            plaintext[offset + 6] = entry.flags
            plaintext[offset + 7] = 0x00
        }

        plaintext[checksumIndex] = SibionicsKeys.checksum(Array(plaintext[0 ..< checksumIndex]))
        return plaintext
    }

    private func encryptedV120(
        baseIndex: UInt16 = 100,
        baseEventTime: UInt32 = 1_700_000_000,
        entries: [(temp: UInt16, impedance: UInt16, glucose: UInt16, flags: UInt8)]
    ) -> [UInt8] {
        SibionicsKeys.encrypt(
            v120Plaintext(baseIndex: baseIndex, baseEventTime: baseEventTime, entries: entries)
        )
    }

    /// Plaintext `AA 55 09, count` then `count` big-endian 14-byte entries
    /// `[index, temp, impedance, glucose, status, numUnreceived, addtime]`.
    private func chineseFrame(
        entries: [
            (
                index: UInt16, temp: UInt16, impedance: UInt16, glucose: UInt16,
                status: UInt16, numUnreceived: UInt16, addtime: UInt16
            )
        ]
    ) -> [UInt8] {
        var payload: [UInt8] = [UInt8(entries.count)]
        func append(_ value: UInt16) {
            payload.append(UInt8((value >> 8) & 0xFF))
            payload.append(UInt8(value & 0xFF))
        }
        for entry in entries {
            append(entry.index)
            append(entry.temp)
            append(entry.impedance)
            append(entry.glucose)
            append(entry.status)
            append(entry.numUnreceived)
            append(entry.addtime)
        }
        return SibionicsFraming.aa55(command: 0x09, payload: payload)
    }

    // MARK: - Current readings

    /// One captured frame: index, raw mmol, temperature and impedance exactly.
    func testCurrentReadingDecodesIndexRawTemperature() throws {
        let readings = try XCTUnwrap(SibionicsDecoder.readings(
            from: capturedV120(), variant: .sibionics2, history: false
        ))

        XCTAssertEqual(readings.count, 16)
        let first = readings[0]
        XCTAssertEqual(first.index, 1)
        XCTAssertEqual(first.rawMmol, 6.1, accuracy: 0.001)
        XCTAssertEqual(first.temperatureC, 29.9, accuracy: 0.01)
        XCTAssertEqual(first.impedance, 2950)
        XCTAssertEqual(first.eventTime, Date(timeIntervalSince1970: TimeInterval(Self.baseEventTime)))
    }

    /// The public input is the notification ciphertext. Handing the decoder the
    /// length-prefixed plaintext must not produce readings; only the RC4 first
    /// step turns the capture into a parseable frame.
    func testEncryptedV120FrameIsDecryptedBeforeParsing() throws {
        let plaintext = v120Plaintext(
            baseIndex: 42,
            baseEventTime: 1_700_000_100,
            entries: [(temp: 351, impedance: 900, glucose: 88, flags: 0)]
        )
        let encrypted = SibionicsKeys.encrypt(plaintext)

        let decoded = try XCTUnwrap(SibionicsDecoder.readings(
            from: encrypted, variant: .eu, history: false
        ))
        XCTAssertEqual(decoded.count, 1)
        XCTAssertEqual(decoded[0].index, 42)
        XCTAssertEqual(decoded[0].rawMmol, 8.8, accuracy: 0.001)

        XCTAssertNil(
            SibionicsDecoder.readings(from: plaintext, variant: .eu, history: false),
            "plaintext must not be parsed as if it were ciphertext"
        )
    }

    /// V120 entries are little-endian: reading the same bytes big-endian would
    /// swap index 258 for 513, temperature 366 for 47481, glucose 85 for 21760.
    func testV120EntriesUseLittleEndian() throws {
        let frame = encryptedV120(
            baseIndex: 258,
            baseEventTime: 0x1122_3344,
            entries: [(temp: 366, impedance: 700, glucose: 85, flags: 0)]
        )

        let readings = try XCTUnwrap(
            SibionicsDecoder.readings(from: frame, variant: .gs3, history: false)
        )
        XCTAssertEqual(readings.count, 1)
        XCTAssertEqual(readings[0].index, 258)
        XCTAssertEqual(readings[0].temperatureC, 36.6, accuracy: 0.01)
        XCTAssertEqual(readings[0].impedance, 700)
        XCTAssertEqual(readings[0].rawMmol, 8.5, accuracy: 0.001)
        XCTAssertEqual(readings[0].eventTime, Date(timeIntervalSince1970: 0x1122_3344))
    }

    /// Chinese entries are big-endian: little-endian parsing would read index
    /// 258 as 513, temperature 360 as 47616 and glucose 72 as 18432.
    func testChineseEntriesUseBigEndian14ByteLayout() throws {
        let frame = chineseFrame(entries: [
            (
                index: 258, temp: 360, impedance: 500, glucose: 72,
                status: 0, numUnreceived: 0, addtime: 0
            )
        ])

        let readings = try XCTUnwrap(
            SibionicsDecoder.readings(from: frame, variant: .chinese, history: false)
        )
        XCTAssertEqual(readings.count, 1)
        XCTAssertEqual(readings[0].index, 258)
        XCTAssertEqual(readings[0].temperatureC, 36.0, accuracy: 0.01)
        XCTAssertEqual(readings[0].impedance, 500)
        XCTAssertEqual(readings[0].rawMmol, 7.2, accuracy: 0.001)
        XCTAssertFalse(readings[0].isCadence)
    }

    // MARK: - History

    /// A history page is delivered as a page, not as one current sample: every
    /// entry survives, in ascending index order, with the frame's own times.
    func testHistoryPageYieldsAscendingIndexes() throws {
        let baseEventTime: UInt32 = 1_690_000_000
        let frame = encryptedV120(
            baseIndex: 100,
            baseEventTime: baseEventTime,
            entries: [
                (temp: 350, impedance: 600, glucose: 70, flags: 0),
                (temp: 351, impedance: 601, glucose: 71, flags: 0),
                (temp: 352, impedance: 602, glucose: 72, flags: 0),
            ]
        )

        let readings = try XCTUnwrap(
            SibionicsDecoder.readings(from: frame, variant: .eu, history: true)
        )
        XCTAssertEqual(readings.count, 3)
        XCTAssertEqual(readings.map(\.index), [100, 101, 102])
        XCTAssertEqual(readings.map(\.rawMmol), [7.0, 7.1, 7.2])
        XCTAssertEqual(
            readings.map(\.eventTime),
            [0, 60, 120].map {
                Date(timeIntervalSince1970: TimeInterval(baseEventTime) + TimeInterval($0))
            }
        )
    }

    /// Pages are not guaranteed to arrive index-ordered; history decoding
    /// restores ascending order. A live frame keeps its wire order.
    func testHistoryFramesDecodeInAscendingIndexOrder() throws {
        func entry(_ index: UInt16, _ glucose: UInt16) -> (
            index: UInt16, temp: UInt16, impedance: UInt16, glucose: UInt16,
            status: UInt16, numUnreceived: UInt16, addtime: UInt16
        ) {
            (
                index: index, temp: 360, impedance: 500, glucose: glucose,
                status: 0, numUnreceived: 0, addtime: 0
            )
        }
        let frame = chineseFrame(entries: [
            entry(203, 75), entry(202, 73), entry(201, 71),
        ])

        let history = try XCTUnwrap(
            SibionicsDecoder.readings(from: frame, variant: .chinese, history: true)
        )
        XCTAssertEqual(history.map(\.index), [201, 202, 203])
        XCTAssertEqual(history.map(\.rawMmol), [7.1, 7.3, 7.5])

        let live = try XCTUnwrap(
            SibionicsDecoder.readings(from: frame, variant: .chinese, history: false)
        )
        XCTAssertEqual(live.map(\.index), [203, 202, 201], "live frames keep wire order")
    }

    /// Three entries of `iglucco/Tests/sibionics_ground_truth.json` (indexes
    /// 4, 5, 6). The cadence flag is `index % 5 == 0`.
    func testCadenceFlagMatchesGroundTruth() throws {
        let frame = encryptedV120(
            baseIndex: 4,
            entries: [
                (temp: 299, impedance: 1, glucose: 62, flags: 0),
                (temp: 299, impedance: 1, glucose: 62, flags: 0),
                (temp: 300, impedance: 1, glucose: 62, flags: 0),
            ]
        )

        let readings = try XCTUnwrap(
            SibionicsDecoder.readings(from: frame, variant: .sibionics2, history: false)
        )
        XCTAssertEqual(readings.map(\.index), [4, 5, 6])
        XCTAssertEqual(readings.map(\.rawMmol), [6.2, 6.2, 6.2])
        XCTAssertEqual(readings.map(\.temperatureC), [29.9, 29.9, 30.0])
        XCTAssertEqual(readings.map(\.isCadence), [false, true, false])
    }

    // MARK: - Rejection

    /// A declared length before the end of the payload is not "extra bytes":
    /// the whole notification is rejected. Kotlin's `verifyChecksum` would
    /// still accept the trailing byte because it only sums through `[length]`.
    func testDeclaredLengthMismatchIsRejected() {
        var plaintext = v120Plaintext(
            baseIndex: 10,
            entries: [(temp: 350, impedance: 600, glucose: 70, flags: 0)]
        )
        plaintext.append(0xAA)
        let encrypted = SibionicsKeys.encrypt(plaintext)

        XCTAssertNil(
            SibionicsDecoder.readings(from: encrypted, variant: .eu, history: false)
        )
    }

    /// A count-0 data frame is a page with nothing new, not a malformed frame.
    func testEmptyPageReturnsEmptyArray() throws {
        let v120 = try XCTUnwrap(
            SibionicsDecoder.readings(
                from: encryptedV120(baseIndex: 0, entries: []), variant: .eu, history: true
            )
        )
        XCTAssertEqual(v120, [])

        let chinese = try XCTUnwrap(
            SibionicsDecoder.readings(
                from: chineseFrame(entries: []), variant: .chinese, history: false
            )
        )
        XCTAssertEqual(chinese, [])
    }

    /// A frame with a bad prefix, length or count is rejected as `nil`, so the
    /// transport can log it instead of silently reading "no new data".
    func testMalformedFrameReturnsNil() {
        var plaintext = v120Plaintext(
            baseIndex: 10,
            entries: [(temp: 350, impedance: 600, glucose: 70, flags: 0)]
        )
        plaintext[2] = 2
        let checksumIndex = Int(plaintext[0])
        plaintext[checksumIndex] = SibionicsKeys.checksum(
            Array(plaintext[0 ..< checksumIndex])
        )

        XCTAssertNil(
            SibionicsDecoder.readings(
                from: SibionicsKeys.encrypt(plaintext), variant: .eu, history: false
            )
        )

        XCTAssertNil(
            SibionicsDecoder.readings(from: [], variant: .eu, history: false)
        )
    }

    /// Raw lengths that point outside the payload, and raw entry counts that
    /// claim more entries than the payload carries, yield no readings at all.
    func testOutOfRangeRawIsRejected() {
        var tooLong = [UInt8](repeating: 0, count: 18)
        tooLong[0] = 0xF0
        tooLong[1] = 0x08
        XCTAssertNil(
            SibionicsDecoder.readings(
                from: SibionicsKeys.encrypt(tooLong), variant: .eu, history: false
            )
        )

        var countTooLarge = v120Plaintext(
            baseIndex: 10,
            entries: [(temp: 350, impedance: 600, glucose: 70, flags: 0)]
        )
        countTooLarge[2] = 3
        let checksumIndex = Int(countTooLarge[0])
        countTooLarge[checksumIndex] = SibionicsKeys.checksum(
            Array(countTooLarge[0 ..< checksumIndex])
        )
        XCTAssertNil(
            SibionicsDecoder.readings(
                from: SibionicsKeys.encrypt(countTooLarge), variant: .eu, history: false
            )
        )
    }

    /// A decrypted frame carrying the Chinese data opcode (0x09) is not a V120
    /// data frame. Re-framing it as AA55 09 would decode a Chinese-width page
    /// out of a V120 ciphertext; Kotlin and the Swift baseline reject any
    /// opcode other than 0x08 before the re-frame.
    func testDecryptedNonDataOpcodeIsRejected() {
        let chinese = chineseFrame(entries: [
            (
                index: 258, temp: 360, impedance: 500, glucose: 72,
                status: 0, numUnreceived: 0, addtime: 0
            )
        ])
        let body = chinese[2 ..< (chinese.count - 1)]
        var plaintext = [UInt8(body.count + 1)]
        plaintext.append(contentsOf: body)
        plaintext.append(SibionicsKeys.checksum(plaintext))
        XCTAssertEqual(Int(plaintext[0]), plaintext.count - 1)
        XCTAssertTrue(SibionicsKeys.verifyChecksum(plaintext))

        XCTAssertNil(
            SibionicsDecoder.readings(
                from: SibionicsKeys.encrypt(plaintext), variant: .chinese, history: false
            ),
            "a decrypted 0x09 frame must not be decoded with the Chinese width"
        )
        XCTAssertNotNil(
            SibionicsDecoder.readings(from: chinese, variant: .chinese, history: false),
            "the plaintext AA55 09 frame still decodes"
        )
    }

    func testBadChecksumIsRejected() {
        var plaintext = v120Plaintext(
            baseIndex: 10,
            entries: [(temp: 350, impedance: 600, glucose: 70, flags: 0)]
        )
        plaintext[plaintext.count - 1] ^= 0xFF
        XCTAssertNil(
            SibionicsDecoder.readings(
                from: SibionicsKeys.encrypt(plaintext), variant: .eu, history: false
            )
        )
    }
}
