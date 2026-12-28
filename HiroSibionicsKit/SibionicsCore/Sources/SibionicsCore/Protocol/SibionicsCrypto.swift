import Foundation

/// Standard RC4 stream cipher, ported from `rc4` in `SibionicsProtocol.kt` and
/// `SiBionicsRC4` in `SiBionicsProtocol.swift`.
///
/// Each value owns its permutation and indices, so two instances with the same
/// key are independent. `apply` advances only the receiving instance; a fresh
/// instance always starts at the beginning of the keystream.
public struct SibionicsRC4 {
    private var state: [UInt8]
    private var i: UInt8 = 0
    private var j: UInt8 = 0

    /// Key Scheduling Algorithm.
    public init(key: [UInt8]) {
        precondition(!key.isEmpty, "RC4 requires a non-empty key")

        var state: [UInt8] = Array(0 ... 255)
        var j: UInt8 = 0
        for i in 0 ..< 256 {
            j = j &+ state[i] &+ key[i % key.count]
            state.swapAt(i, Int(j))
        }
        self.state = state
    }

    /// Pseudo-Random Generation Algorithm: XOR the input with the keystream.
    /// RC4 is symmetric, so encrypting and decrypting are the same operation.
    public mutating func apply(_ input: [UInt8]) -> [UInt8] {
        var output = [UInt8](repeating: 0, count: input.count)
        for offset in input.indices {
            i = i &+ 1
            j = j &+ state[Int(i)]
            state.swapAt(Int(i), Int(j))
            output[offset] = input[offset] ^ state[Int(state[Int(i)] &+ state[Int(j)])]
        }
        return output
    }
}

/// Master-key crypto and per-variant session identity keys, ported from
/// `SibionicsProtocol.kt`.
///
/// Keys come only from the variant table (`SibionicsVariant.registrationKeyHex`);
/// there is no universal key and no fallback to another variant here. Choosing a
/// fallback is the transport's job.
public enum SibionicsKeys {
    /// The hardcoded 16-byte RC4 master key from `libdata-handle-lib.so`.
    public static let masterKey: [UInt8] = [
        0x01, 0x38, 0x0B, 0x9A, 0x00, 0x5B, 0x02, 0x5D,
        0xCD, 0x9E, 0xC3, 0x99, 0x09, 0x37, 0xAA, 0xE8,
    ]

    /// RC4-encrypt with the master key, starting from a fresh state.
    public static func encrypt(_ data: [UInt8]) -> [UInt8] {
        var rc4 = SibionicsRC4(key: masterKey)
        return rc4.apply(data)
    }

    /// RC4-decrypt with the master key. Identical to `encrypt`; RC4 is symmetric.
    public static func decrypt(_ data: [UInt8]) -> [UInt8] {
        encrypt(data)
    }

    /// Two's complement of the byte sum, truncated to one byte.
    public static func checksum(_ data: [UInt8]) -> UInt8 {
        var sum: UInt8 = 0
        for byte in data { sum = sum &+ byte }
        return (~sum) &+ 1
    }

    /// Verify a length-prefixed V120 plaintext: the checksum byte at
    /// `plaintext[plaintext[0]]` makes the covered sum zero modulo 256.
    public static func verifyChecksum(_ plaintext: [UInt8]) -> Bool {
        guard plaintext.count >= 2 else { return false }
        let length = Int(plaintext[0])
        guard length < plaintext.count else { return false }

        var sum: UInt8 = 0
        for i in 0 ... length { sum = sum &+ plaintext[i] }
        return sum == 0
    }

    /// Derive the 16-byte session identity key for a variant, ported from
    /// `deriveSessionKey` in `SibionicsProtocol.kt`: hex nibbles are packed into
    /// bytes, RC4-decrypted with the master key, and bytes 6..<22 are returned
    /// after the embedded app ID at byte 22 onwards validates.
    public static func key(for variant: SibionicsVariant) -> [UInt8] {
        let hex = Array(variant.registrationKeyHex.utf8)
        precondition(hex.count >= 44 && hex.count % 2 == 0, "Malformed registration key for \(variant.rawValue)")

        var packed = [UInt8](repeating: 0, count: hex.count / 2)
        for i in packed.indices {
            packed[i] = (nibble(hex[i * 2]) << 4) | nibble(hex[i * 2 + 1])
        }

        let decrypted = decrypt(packed)
        precondition(decrypted.count >= 22, "Registration key too short for \(variant.rawValue)")

        let printable = decrypted[22...].prefix { (0x20 ... 0x7E).contains($0) }
        let appName = String(printable.map { Character(Unicode.Scalar($0)) })
        precondition(appName.hasPrefix(variant.appID), "Registration key does not match \(variant.appID)")

        return Array(decrypted[6 ..< 22])
    }

    private static func nibble(_ byte: UInt8) -> UInt8 {
        switch byte {
        case 0x30 ... 0x39: return byte - 0x30
        case 0x41 ... 0x46: return byte - 0x41 + 10
        case 0x61 ... 0x66: return byte - 0x61 + 10
        default: return 0
        }
    }
}

/// V120 handshake packet builders, ported from the builders in
/// `SibionicsProtocol.kt` / `SiBionicsProtocol.swift`.
///
/// Every builder returns an RC4 ciphertext whose plaintext is
/// `[length, opcode, payload..., checksum]`, except `reset()` and
/// `chineseDataRequest`, which return plaintext. The plaintext `length` byte is
/// the index of the checksum byte. `reset()` is the direct FF32 command and
/// `chineseDataRequest` is a plaintext `AA 55 07` frame; neither is RC4-wrapped.
public enum SibionicsHandshake {
    private static let authLength: UInt8 = 0x19
    private static let activationLength: UInt8 = 0x0A
    private static let timeSyncLength: UInt8 = 0x06
    private static let dataRequestLength: UInt8 = 0x06

    private static let activationCode: UInt32 = 1234

    /// Auth: `[0x19, 0x01, flag, reversed MAC, 16-byte session key, checksum]`.
    /// An address that is not six bytes is replaced by six zero bytes, as in
    /// Kotlin's `macAddress.takeIf { it?.size == 6 } ?: ByteArray(6)`.
    public static func auth(address: [UInt8], sessionKey: [UInt8]) -> [UInt8] {
        precondition(sessionKey.count == 16, "Auth session key must be 16 bytes")

        let mac = address.count == 6 ? address : [UInt8](repeating: 0, count: 6)
        var packet = [UInt8](repeating: 0, count: 26)
        packet[0] = authLength
        packet[1] = 0x01
        packet[2] = 0x00
        for i in 0 ..< 6 { packet[3 + i] = mac[5 - i] }
        for i in 0 ..< 16 { packet[9 + i] = sessionKey[i] }
        packet[25] = SibionicsKeys.checksum(Array(packet[0 ..< 25]))

        return SibionicsKeys.encrypt(packet)
    }

    /// Activation: `[0x0A, 0x07, unix seconds u32 LE, 1234 u32 LE, checksum]`.
    public static func activation(
        unixSeconds: UInt32 = UInt32(Date().timeIntervalSince1970)
    ) -> [UInt8] {
        var packet = [UInt8](repeating: 0, count: 11)
        packet[0] = activationLength
        packet[1] = 0x07
        writeUInt32LittleEndian(unixSeconds, into: &packet, at: 2)
        writeUInt32LittleEndian(activationCode, into: &packet, at: 6)
        packet[10] = SibionicsKeys.checksum(Array(packet[0 ..< 10]))

        return SibionicsKeys.encrypt(packet)
    }

    /// Time sync: `[0x06, 0x03, unix seconds u32 LE, checksum]`.
    public static func timeSync(
        unixSeconds: UInt32 = UInt32(Date().timeIntervalSince1970)
    ) -> [UInt8] {
        var packet = [UInt8](repeating: 0, count: 7)
        packet[0] = timeSyncLength
        packet[1] = 0x03
        writeUInt32LittleEndian(unixSeconds, into: &packet, at: 2)
        packet[6] = SibionicsKeys.checksum(Array(packet[0 ..< 6]))

        return SibionicsKeys.encrypt(packet)
    }

    /// Data request: `[0x06, 0x08, index u16 LE, 0, 0, checksum]`.
    ///
    /// The index is clamped into `0 ... 0xFFFF`, exactly like Kotlin's
    /// `buildDataRequestPacket` (`lastIndex.coerceIn(0, 0xFFFF)`). Index 0 is
    /// legal on V120; only the Chinese `buildChineseDataRequest` raises it to 1.
    public static func dataRequest(lastIndex: Int) -> [UInt8] {
        let index = min(max(lastIndex, 0), 0xFFFF)

        var packet = [UInt8](repeating: 0, count: 7)
        packet[0] = dataRequestLength
        packet[1] = 0x08
        packet[2] = UInt8(index & 0xFF)
        packet[3] = UInt8((index >> 8) & 0xFF)
        packet[6] = SibionicsKeys.checksum(Array(packet[0 ..< 6]))

        return SibionicsKeys.encrypt(packet)
    }

    /// Chinese data request: `[AA 55 07, index u16 LE, reversed MAC(6),
    /// 8 zero bytes, checksum]`, 20 bytes, plaintext (the Chinese family has no
    /// RC4 layer). Ported from Kotlin's `buildChineseDataRequest`.
    ///
    /// Unlike the V120 builder, this one raises the index to at least 1
    /// (`max(lastIndex, 1).coerceIn(1, 0xFFFF)`); the upper bound is still
    /// `0xFFFF`. A nil or non-6-byte address becomes six zero bytes.
    public static func chineseDataRequest(lastIndex: Int, address: [UInt8]?) -> [UInt8] {
        let mac = address.flatMap { $0.count == 6 ? $0 : nil }
            ?? [UInt8](repeating: 0, count: 6)
        let index = min(max(lastIndex, 1), 0xFFFF)

        var packet = [UInt8](repeating: 0, count: 20)
        packet[0] = 0xAA
        packet[1] = 0x55
        packet[2] = 0x07
        packet[3] = UInt8(index & 0xFF)
        packet[4] = UInt8((index >> 8) & 0xFF)
        for i in 0 ..< 6 { packet[5 + i] = mac[5 - i] }
        packet[19] = SibionicsKeys.checksum(Array(packet[0 ..< 19]))

        return packet
    }

    /// V120 reset, written as-is to FF32 (no RC4 layer). Matches the verified
    /// `buildGs1ResetPacket()` capture.
    public static func reset() -> [UInt8] {
        [0x24, 0xE7, 0x6F, 0x34]
    }

    private static func writeUInt32LittleEndian(
        _ value: UInt32,
        into bytes: inout [UInt8],
        at offset: Int
    ) {
        bytes[offset] = UInt8(truncatingIfNeeded: value)
        bytes[offset + 1] = UInt8(truncatingIfNeeded: value >> 8)
        bytes[offset + 2] = UInt8(truncatingIfNeeded: value >> 16)
        bytes[offset + 3] = UInt8(truncatingIfNeeded: value >> 24)
    }
}
