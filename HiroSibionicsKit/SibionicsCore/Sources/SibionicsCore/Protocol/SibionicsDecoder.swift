import Foundation

/// Decodes a whole sensor notification into readings.
///
/// This is the real V120 entry point: the sensor's notification is an RC4
/// ciphertext whose plaintext is `[length, opcode, payload..., checksum]`, with
/// `length` the index of the checksum byte. The Chinese family instead sends
/// plaintext `AA 55 09` frames. In both cases the entry layout is parsed by
/// `SibionicsPackets`; this type only owns the transport-facing prefix, the
/// length agreement and history ordering.
///
/// There is deliberately no clinical plausibility gate here. A 16-bit wire
/// field can carry any raw value, and rejecting or clamping an implausible
/// glucose at decode time would silently alter sensor data. Plausibility
/// belongs downstream: the stock pipeline reports no value for non-finite
/// input, and the manager drops out-of-range samples before they reach the
/// loop. Do not add a clamp in this file.
public enum SibionicsDecoder {
    /// Decode every reading in one notification.
    ///
    /// V120 traffic is decrypted with the master-key RC4 stream
    /// (`SibionicsKeys.decrypt`). That key is shared by all variants; the
    /// per-variant registration key is only the auth identity derived for the
    /// auth packet and is not part of the notification cipher. A `.chinese`
    /// variant is first parsed as a plaintext AA55 frame, and falls back to the
    /// V120 ciphertext path when the sensor is answering on the V120 protocol.
    ///
    /// Returns `nil` when the frame is rejected: a bad length prefix, a
    /// declared length that does not equal `payload.count - 1`, a bad
    /// checksum, a raw count that outruns the payload, or a valid frame that
    /// carries no glucose page (a handshake). A rejected frame is never
    /// partially decoded.
    ///
    /// Returns an empty array for a legitimately empty page (a count-0 data
    /// frame), so callers can tell "malformed" from "nothing new".
    ///
    /// `history` describes what the caller requested, not a different format.
    /// A history page returns all of its samples ordered by ascending index and
    /// keeps the frame's own event times; nothing is promoted to a "current"
    /// reading, so a page behind the live frontier stays history. A live frame
    /// keeps wire order (already ascending for V120 pages).
    public static func readings(
        from payload: [UInt8],
        variant: SibionicsVariant,
        history: Bool,
        now: Date = Date()
    ) -> [SibionicsReading]? {
        let decoded: [SibionicsReading]
        if variant == .chinese, let chinese = chineseReadings(payload, now: now) {
            decoded = chinese
        } else if let v120 = v120Readings(payload, now: now) {
            decoded = v120
        } else {
            return nil
        }

        return history ? decoded.sorted { $0.index < $1.index } : decoded
    }

    private static func chineseReadings(_ payload: [UInt8], now: Date) -> [SibionicsReading]? {
        guard case .glucoseData(let readings) = SibionicsPackets.decode(payload, now: now) else {
            return nil
        }
        return readings
    }

    /// Decrypt, require the V120 glucose opcode, enforce the declared length,
    /// strip `[length, opcode]` and hand the payload to `SibionicsPackets`
    /// through its AA55 entry point.
    private static func v120Readings(_ encrypted: [UInt8], now: Date) -> [SibionicsReading]? {
        let plaintext = SibionicsKeys.decrypt(encrypted)
        guard plaintext.count > 9,
              Int(plaintext[0]) == plaintext.count - 1,
              SibionicsKeys.verifyChecksum(plaintext)
        else { return nil }

        let opcode = plaintext[1]
        guard opcode == 0x08 else { return nil }

        let payload = Array(plaintext[2 ..< (plaintext.count - 1)])
        let envelope = SibionicsFraming.aa55(command: opcode, payload: payload)

        guard case .glucoseData(let readings) = SibionicsPackets.decode(envelope, now: now) else {
            return nil
        }
        return readings
    }
}
