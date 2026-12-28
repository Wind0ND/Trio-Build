import XCTest
@testable import SibionicsCore

/// Ported from `SiBionicsRC4Tests` in
/// `iglucco/Tests/SiBionicsProtocolTests.swift`.
final class SibionicsRC4Tests: XCTestCase {
    /// `decrypt(encrypt(x)) == x`: RC4 is symmetric.
    func testRC4Symmetry() {
        let data: [UInt8] = [0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08]
        let encrypted = SibionicsKeys.encrypt(data)
        let decrypted = SibionicsKeys.decrypt(encrypted)
        XCTAssertEqual(decrypted, data, "RC4 should be symmetric: decrypt(encrypt(x)) == x")
    }

    /// RC4 with the master key must change non-trivial data without resizing it.
    func testRC4Encrypts() {
        let data: [UInt8] = [0x19, 0x01, 0x00, 0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0xFF]
        let encrypted = SibionicsKeys.encrypt(data)
        XCTAssertNotEqual(encrypted, data, "Encrypted data should differ from plaintext")
        XCTAssertEqual(encrypted.count, data.count, "Encrypted data should be same length")
    }

    /// IETF vector: key "Key", plaintext "Plaintext".
    func testRC4KnownVector() {
        var rc4 = SibionicsRC4(key: Array("Key".utf8))
        let plaintext = Array("Plaintext".utf8)
        let result = rc4.apply(plaintext)
        let expected: [UInt8] = [0xBB, 0xF3, 0x16, 0xE8, 0xD9, 0x40, 0xAF, 0x0A, 0xD3]
        XCTAssertEqual(result, expected, "RC4 should match IETF test vector")
    }

    /// Each instance owns its state; a used instance must not taint a fresh one.
    func testRC4IndependentState() {
        let data: [UInt8] = [0x10, 0x20, 0x30]
        let first = SibionicsKeys.encrypt(data)
        let second = SibionicsKeys.encrypt(data)
        XCTAssertEqual(first, second, "Same input should produce same output (fresh state each call)")

        var used = SibionicsRC4(key: SibionicsKeys.masterKey)
        _ = used.apply(data)
        var fresh = SibionicsRC4(key: SibionicsKeys.masterKey)
        XCTAssertEqual(fresh.apply(data), first, "A fresh instance must start from the initial state")
    }

    func testRC4EmptyInput() {
        var rc4 = SibionicsRC4(key: SibionicsKeys.masterKey)
        XCTAssertTrue(rc4.apply([]).isEmpty, "Encrypting empty data should return empty data")
    }

    func testRC4SingleByte() {
        let data: [UInt8] = [0x42]
        let encrypted = SibionicsKeys.encrypt(data)
        let decrypted = SibionicsKeys.decrypt(encrypted)
        XCTAssertEqual(decrypted, data)
        XCTAssertEqual(encrypted.count, 1)
    }

    func testMasterKeyLength() {
        XCTAssertEqual(SibionicsKeys.masterKey.count, 16, "Master key must be 16 bytes")
    }
}

/// Ported from `SiBionicsKeyDerivationTests` in
/// `iglucco/Tests/SiBionicsProtocolTests.swift`.
final class SibionicsKeyDerivationTests: XCTestCase {
    private func string(_ bytes: [UInt8]) -> String {
        String(bytes.map { Character(Unicode.Scalar($0)) })
    }

    func testEUKeyDerivation() {
        let key = SibionicsKeys.key(for: .eu)
        XCTAssertEqual(key.count, 16, "Session key should be 16 bytes")
        XCTAssertEqual(string(key), "THE544U0TYITE461", "EU session key should be 'THE544U0TYITE461'")
    }

    func testChineseKeyDerivation() {
        let key = SibionicsKeys.key(for: .chinese)
        XCTAssertEqual(string(key), "GKSHGDU0TYA456G4", "Chinese session key should be 'GKSHGDU0TYA456G4'")
    }

    func testHematonixKeyDerivation() {
        let key = SibionicsKeys.key(for: .hematonix)
        XCTAssertEqual(string(key), "LQSS54U0RURUA99J", "Hematonix session key should be 'LQSS54U0RURUA99J'")
    }

    func testSiBionics2KeyDerivation() {
        let key = SibionicsKeys.key(for: .sibionics2)
        XCTAssertEqual(string(key), "GKSHGDU0TYA456G4", "SiBionics 2 session key should match Chinese")
    }

    func testGS3iOSKeyDerivation() {
        let key = SibionicsKeys.key(for: .gs3)
        XCTAssertEqual(string(key), "THE544U0TYITE461", "GS3 session key should match EU")
    }

    func testAllVariantsDerive() {
        for variant in SibionicsVariant.allCases {
            let key = SibionicsKeys.key(for: variant)
            XCTAssertEqual(key.count, 16, "\(variant.appID) session key should be 16 bytes")
        }
    }

    func testKeyGroups() {
        let euKey = SibionicsKeys.key(for: .eu)
        let chineseKey = SibionicsKeys.key(for: .chinese)
        let hematonixKey = SibionicsKeys.key(for: .hematonix)
        let sibionics2Key = SibionicsKeys.key(for: .sibionics2)
        let gs3Key = SibionicsKeys.key(for: .gs3)

        XCTAssertEqual(euKey, gs3Key)
        XCTAssertEqual(chineseKey, sibionics2Key)

        XCTAssertNotEqual(euKey, chineseKey)
        XCTAssertNotEqual(euKey, hematonixKey)
        XCTAssertNotEqual(chineseKey, hematonixKey)
    }
}

/// Ported from `SiBionicsPacketBuilderTests` in
/// `iglucco/Tests/SiBionicsProtocolTests.swift`.
final class SibionicsPacketBuilderTests: XCTestCase {
    func testAuthPacketSize() {
        let mac: [UInt8] = [0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0xFF]
        let key = SibionicsKeys.key(for: .eu)
        let packet = SibionicsHandshake.auth(address: mac, sessionKey: key)
        XCTAssertEqual(packet.count, 26, "Auth packet should be 26 bytes")
    }

    func testAuthPacketStructure() {
        let mac: [UInt8] = [0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0xFF]
        let key = SibionicsKeys.key(for: .eu)
        let encrypted = SibionicsHandshake.auth(address: mac, sessionKey: key)
        let plaintext = SibionicsKeys.decrypt(encrypted)

        XCTAssertEqual(plaintext[0], 0x19, "Auth length byte should be 0x19 (25)")
        XCTAssertEqual(plaintext[1], 0x01, "Auth command byte should be 0x01")
        XCTAssertEqual(plaintext[2], 0x00, "Auth flag byte should be 0x00")

        // MAC is reversed in the packet.
        XCTAssertEqual(plaintext[3], 0xFF)
        XCTAssertEqual(plaintext[4], 0xEE)
        XCTAssertEqual(plaintext[5], 0xDD)
        XCTAssertEqual(plaintext[6], 0xCC)
        XCTAssertEqual(plaintext[7], 0xBB)
        XCTAssertEqual(plaintext[8], 0xAA)

        XCTAssertEqual(Array(plaintext[9 ..< 25]), key, "Auth packet should contain session key at bytes 9-24")
        XCTAssertTrue(SibionicsKeys.verifyChecksum(plaintext), "Auth packet checksum should be valid")
    }

    func testActivationPacketSize() {
        let packet = SibionicsHandshake.activation(unixSeconds: 1_700_000_000)
        XCTAssertEqual(packet.count, 11, "Activation packet should be 11 bytes")
    }

    func testActivationPacketStructure() {
        let timestamp: UInt32 = 1_700_000_000
        let encrypted = SibionicsHandshake.activation(unixSeconds: timestamp)
        let plaintext = SibionicsKeys.decrypt(encrypted)

        XCTAssertEqual(plaintext[0], 0x0A, "Activation length byte should be 0x0A (10)")
        XCTAssertEqual(plaintext[1], 0x07, "Activation command should be 0x07")

        let ts = Self.littleEndian32(plaintext, 2)
        XCTAssertEqual(ts, timestamp, "Timestamp should match")

        let code = Self.littleEndian32(plaintext, 6)
        XCTAssertEqual(code, 1234, "Activation code should be 1234")

        XCTAssertTrue(SibionicsKeys.verifyChecksum(plaintext))
    }

    func testTimeSyncPacketSize() {
        let packet = SibionicsHandshake.timeSync(unixSeconds: 1_700_000_000)
        XCTAssertEqual(packet.count, 7, "Time sync packet should be 7 bytes")
    }

    func testTimeSyncPacketStructure() {
        let timestamp: UInt32 = 1_700_000_000
        let encrypted = SibionicsHandshake.timeSync(unixSeconds: timestamp)
        let plaintext = SibionicsKeys.decrypt(encrypted)

        XCTAssertEqual(plaintext[0], 0x06, "Time sync length should be 0x06 (6)")
        XCTAssertEqual(plaintext[1], 0x03, "Time sync command should be 0x03")
        XCTAssertEqual(Self.littleEndian32(plaintext, 2), timestamp)
        XCTAssertTrue(SibionicsKeys.verifyChecksum(plaintext))
    }

    func testDataRequestPacketSize() {
        let packet = SibionicsHandshake.dataRequest(lastIndex: 100)
        XCTAssertEqual(packet.count, 7, "Data request packet should be 7 bytes")
    }

    func testDataRequestPacketStructure() {
        let lastIndex: UInt16 = 0x1234
        let encrypted = SibionicsHandshake.dataRequest(lastIndex: Int(lastIndex))
        let plaintext = SibionicsKeys.decrypt(encrypted)

        XCTAssertEqual(plaintext[0], 0x06, "Data request length should be 0x06")
        XCTAssertEqual(plaintext[1], 0x08, "Data request command should be 0x08")
        XCTAssertEqual(UInt16(plaintext[2]) | (UInt16(plaintext[3]) << 8), lastIndex, "Last index should match")
        XCTAssertEqual(plaintext[4], 0x00, "Second param should be 0")
        XCTAssertEqual(plaintext[5], 0x00)
        XCTAssertTrue(SibionicsKeys.verifyChecksum(plaintext))
    }

    /// Kotlin's `buildDataRequestPacket` accepts index 0
    /// (`lastIndex.coerceIn(0, 0xFFFF)`), so a zero index must reach the wire
    /// unchanged: `06 08 00 00 00 00 F2` before RC4.
    func testDataRequestAcceptsZeroIndex() {
        let encrypted = SibionicsHandshake.dataRequest(lastIndex: 0)
        XCTAssertEqual(encrypted, [0x21, 0xFF, 0x6F, 0xD9, 0x08, 0x73, 0xAA])

        let plaintext = SibionicsKeys.decrypt(encrypted)
        XCTAssertEqual(plaintext, [0x06, 0x08, 0x00, 0x00, 0x00, 0x00, 0xF2])
        XCTAssertTrue(SibionicsKeys.verifyChecksum(plaintext))
    }

    /// Kotlin clamps the upper bound only; `0x1_0000` becomes `0xFFFF`.
    func testDataRequestClampsIndexAboveUInt16Max() {
        let plaintext = SibionicsKeys.decrypt(SibionicsHandshake.dataRequest(lastIndex: 0x1_0000))
        XCTAssertEqual(plaintext, [0x06, 0x08, 0xFF, 0xFF, 0x00, 0x00, 0xF4])
        XCTAssertTrue(SibionicsKeys.verifyChecksum(plaintext))
    }

    /// Kotlin's `buildChineseDataRequest` raises index 0 to 1, producing the
    /// same `AA 55 07 01 00 … F9` frame Task 7 pins at the framing level.
    func testChineseDataRequestIndexZeroClampsToOne() {
        var expected: [UInt8] = [0xAA, 0x55, 0x07, 0x01, 0x00]
        expected.append(contentsOf: [UInt8](repeating: 0, count: 14))
        expected.append(0xF9)
        XCTAssertEqual(SibionicsHandshake.chineseDataRequest(lastIndex: 0, address: nil), expected)
    }

    /// The six-byte address is reversed into `p[5..10]`, and the checksum closes.
    func testChineseDataRequestWithMAC() {
        let mac: [UInt8] = [0x11, 0x22, 0x33, 0x44, 0x55, 0x66]
        let packet = SibionicsHandshake.chineseDataRequest(lastIndex: 0x1234, address: mac)

        XCTAssertEqual(packet.count, 20, "Chinese data request must be exactly 20 bytes")
        XCTAssertEqual(Array(packet[0 ..< 3]), [0xAA, 0x55, 0x07])
        XCTAssertEqual(Array(packet[3 ..< 5]), [0x34, 0x12], "Index u16 LE")
        XCTAssertEqual(Array(packet[5 ..< 11]), [0x66, 0x55, 0x44, 0x33, 0x22, 0x11], "Reversed MAC")
        XCTAssertEqual(Array(packet[11 ..< 19]), [UInt8](repeating: 0, count: 8), "Zero padding")
        XCTAssertEqual(packet[19], 0x4F)
        XCTAssertEqual(packet.reduce(UInt8(0)) { $0 &+ $1 }, 0, "Checksum must close the frame")
    }

    /// Kotlin's `coerceIn` clamps the upper bound to `0xFFFF`.
    func testChineseDataRequestClampsAboveUInt16Max() {
        let packet = SibionicsHandshake.chineseDataRequest(lastIndex: 0x1_0000, address: nil)
        XCTAssertEqual(Array(packet[3 ..< 5]), [0xFF, 0xFF])
        XCTAssertEqual(packet[19], 0xFC)
        XCTAssertEqual(packet.reduce(UInt8(0)) { $0 &+ $1 }, 0, "Checksum must close the frame")
    }

    func testResetPacketSize() {
        let packet = SibionicsHandshake.reset()
        XCTAssertEqual(packet.count, 4, "Reset packet should be 4 bytes")
    }

    /// The V120 reset is written as-is to FF32: no RC4 layer, unlike the rest
    /// of the handshake. Verified against a real capture.
    func testResetPacketMatchesVerifiedCapture() {
        XCTAssertEqual(SibionicsHandshake.reset(), [0x24, 0xE7, 0x6F, 0x34])
    }

    private static func littleEndian32(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
        UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
    }
}
