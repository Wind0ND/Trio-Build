import Foundation

/// One decoded sensor sample.
///
/// `rawMmol` and `temperatureC` are the wire values divided by ten, as in
/// `V120Entry` / `ChineseEntry` in `SibionicsProtocol.kt`. `impedance` is the
/// raw sensor-current field with no scaling (Kotlin passes
/// `entry.rawImpedance.toFloat()` straight to the algorithm); it is present for
/// both data layouts because both carry it. A frame that carries no reading at
/// all (a handshake response) produces an event, never a `SibionicsReading`, so
/// this value is never invented. `isCadence` mirrors the five-sample correction
/// refresh in `SibionicsExactV115GCore.kt` (`index % 5 == 0`).
public struct SibionicsReading: Equatable, Sendable {
    public let index: Int
    public let rawMmol: Float
    public let temperatureC: Float
    public let impedance: Float
    public let eventTime: Date
    public let isCadence: Bool

    public init(
        index: Int,
        rawMmol: Float,
        temperatureC: Float,
        impedance: Float,
        eventTime: Date,
        isCadence: Bool
    ) {
        self.index = index
        self.rawMmol = rawMmol
        self.temperatureC = temperatureC
        self.impedance = impedance
        self.eventTime = eventTime
        self.isCadence = isCadence
    }
}

/// A decoded plaintext frame. There is deliberately no partial-reading case: a
/// frame that fails framing, checksum or length, or that carries an unhandled
/// command, is `.corrupted`.
public enum SibionicsEvent: Equatable {
    case authAccepted, timeSyncNeeded, dataRequested, streamingReady
    case glucoseData([SibionicsReading]), corrupted
}

/// Decodes plaintext `AA 55` frames into events.
///
/// The real `AA 55` wire family emits only `0x07` (data-request echo), `0x09`
/// (data response) and `0x10` (reset); V120 traffic is RC4-encrypted and
/// length-prefixed. The `0x01`/`0x03`/`0x07`/`0x08` handshake branches and the
/// `0x08` V120 entry branch therefore decode an `AA 55`-wrapped test envelope:
/// unit-test inputs that preserve the V120 plaintext bodies so the entry layout
/// can be pinned without crypto. They are not wire-verified `AA 55` traffic.
/// The real V120 entry point (RC4 decrypt, then the `[length, opcode]` prefix)
/// belongs to the transport and decoder tasks.
///
/// Within that envelope, opcode `0x08` doubles as the V120 glucose opcode, so a
/// two-byte payload (the V120 handshake body) means `streamingReady` and a
/// seven-byte-or-longer payload means glucose data, matching the baseline's
/// "5-byte frame vs. longer frame" test.
public enum SibionicsPackets {
    private enum Command {
        static let authAccepted: UInt8 = 0x01
        static let dataRequested: UInt8 = 0x03
        static let timeSyncNeeded: UInt8 = 0x07
        static let streamingReady: UInt8 = 0x08
        static let chineseData: UInt8 = 0x09
    }

    private static let handshakePayloadSize = 2
    private static let v120HeaderSize = 7
    private static let v120EntrySize = 8
    private static let chineseHeaderSize = 1
    private static let chineseEntrySize = 14
    /// One index is one minute of sensor history. Shared with the session
    /// policy so the wire layout and the session arithmetic cannot drift.
    private static let readingInterval = SibionicsSessionPolicy.readingInterval
    private static let cadenceInterval = 5

    public static func decode(_ bytes: [UInt8]) -> SibionicsEvent {
        decode(bytes, now: Date())
    }

    /// Chinese entries carry a relative time, so decoding needs a receipt
    /// instant. Kept internal so tests can pin it; the public API uses `now`.
    static func decode(_ bytes: [UInt8], now: Date) -> SibionicsEvent {
        guard let frame = SibionicsFraming.parse(bytes) else { return .corrupted }

        switch frame.command {
        case Command.authAccepted:
            return handshake(frame.payload, .authAccepted)
        case Command.dataRequested:
            return handshake(frame.payload, .dataRequested)
        case Command.timeSyncNeeded:
            return handshake(frame.payload, .timeSyncNeeded)
        case Command.streamingReady:
            if frame.payload.count == handshakePayloadSize { return .streamingReady }
            guard let readings = v120Readings(frame.payload) else { return .corrupted }
            return .glucoseData(readings)
        case Command.chineseData:
            guard let readings = chineseReadings(frame.payload, now: now) else { return .corrupted }
            return .glucoseData(readings)
        default:
            return .corrupted
        }
    }

    private static func handshake(_ payload: [UInt8], _ event: SibionicsEvent) -> SibionicsEvent {
        payload.count == handshakePayloadSize ? event : .corrupted
    }

    /// Payload: `[count, baseIndex u16 LE, baseEventTime u32 LE]` then
    /// `count` entries of `[temp u16 LE, impedance u16 LE, glucose u16 LE,
    /// flags, 0]`. Ported from `parseV120Data` in `SibionicsProtocol.kt` and
    /// `SiBionicsPacketParser.parseDataPacket`.
    private static func v120Readings(_ payload: [UInt8]) -> [SibionicsReading]? {
        guard payload.count >= v120HeaderSize else { return nil }

        let count = Int(payload[0])
        guard payload.count >= v120HeaderSize + count * v120EntrySize else { return nil }

        let baseIndex = Int(littleEndian16(payload, 1))
        let baseEventTime = TimeInterval(littleEndian32(payload, 3))

        return (0 ..< count).map { i in
            let offset = v120HeaderSize + i * v120EntrySize
            let index = baseIndex + i
            return SibionicsReading(
                index: index,
                rawMmol: Float(littleEndian16(payload, offset + 4)) / 10,
                temperatureC: Float(littleEndian16(payload, offset)) / 10,
                impedance: Float(littleEndian16(payload, offset + 2)),
                eventTime: Date(
                    timeIntervalSince1970: baseEventTime + TimeInterval(i) * readingInterval
                ),
                isCadence: index % cadenceInterval == 0
            )
        }
    }

    /// Payload: `[count]` then `count` entries of 14 big-endian bytes
    /// `[index, temp, impedance, glucose, status, numUnreceived, addtime]`.
    /// Ported from `parseChinese` in `SibionicsProtocol.kt`; the positive
    /// `addtime` clamp is the Kotlin tie-breaker
    /// (`offsetSeconds.coerceAtMost(0)`).
    private static func chineseReadings(_ payload: [UInt8], now: Date) -> [SibionicsReading]? {
        guard payload.count >= chineseHeaderSize else { return nil }

        let count = Int(payload[0])
        guard payload.count >= chineseHeaderSize + count * chineseEntrySize else { return nil }

        return (0 ..< count).map { i in
            let offset = chineseHeaderSize + i * chineseEntrySize
            let index = Int(bigEndian16(payload, offset))
            let addTime = Int(bigEndian16(payload, offset + 12))
            let numUnreceived = Int(bigEndian16(payload, offset + 10))
            let offsetSeconds = min(0, addTime - numUnreceived * 60)
            return SibionicsReading(
                index: index,
                rawMmol: Float(bigEndian16(payload, offset + 6)) / 10,
                temperatureC: Float(bigEndian16(payload, offset + 2)) / 10,
                impedance: Float(bigEndian16(payload, offset + 4)),
                eventTime: now.addingTimeInterval(TimeInterval(offsetSeconds)),
                isCadence: index % cadenceInterval == 0
            )
        }
    }

    private static func littleEndian16(_ bytes: [UInt8], _ offset: Int) -> UInt16 {
        UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
    }

    private static func littleEndian32(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
        UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
    }

    private static func bigEndian16(_ bytes: [UInt8], _ offset: Int) -> UInt16 {
        (UInt16(bytes[offset]) << 8) | UInt16(bytes[offset + 1])
    }
}
