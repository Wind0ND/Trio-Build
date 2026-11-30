#if canImport(SibionicsCore)
import SibionicsCore
#endif
import Foundation

/// Everything the CoreBluetooth wrapper observed, translated from a delegate
/// callback into one value the session can reason about.
///
/// `Error` payloads are opaque: the session only distinguishes "a link dropped"
/// from "the link is up", and carries the error no further than the status it
/// publishes.
public enum SibionicsTransportEvent: Equatable, @unchecked Sendable {
    case connected
    case disconnected(Error?)
    case servicesResolved
    case addressResolved([UInt8])
    case notification(UInt8, Data)
    case writeCompleted(UInt8)
    case centralStateChanged(Bool)

    public static func == (lhs: SibionicsTransportEvent, rhs: SibionicsTransportEvent) -> Bool {
        switch (lhs, rhs) {
        case (.connected, .connected), (.servicesResolved, .servicesResolved):
            return true
        case let (.disconnected(lhsError), .disconnected(rhsError)):
            return lhsError?.localizedDescription == rhsError?.localizedDescription
        case let (.addressResolved(lhsBytes), .addressResolved(rhsBytes)):
            return lhsBytes == rhsBytes
        case let (.notification(lhsTag, lhsData), .notification(rhsTag, rhsData)):
            return lhsTag == rhsTag && lhsData == rhsData
        case let (.writeCompleted(lhsTag), .writeCompleted(rhsTag)):
            return lhsTag == rhsTag
        case let (.centralStateChanged(lhsOn), .centralStateChanged(rhsOn)):
            return lhsOn == rhsOn
        default:
            return false
        }
    }
}

/// The protocol family a sensor has been observed to speak. `unknown` is the
/// probe state; the value comes from setup (Task 17 restores it) or from
/// traffic that proves one family.
public enum SibionicsProtocolMode: Equatable, Sendable {
    case unknown, chinese, v120
}

/// What the session asks the transport to do, in order.
///
/// The session never holds a `CBPeripheral`; every instruction is a value the
/// caller executes serially.
public enum SibionicsSessionAction: Equatable, Sendable {
    case write(UInt8, Data)
    case enableNotify(UInt8)
    case resolveAddress
    case disconnect
    case requestHistory(from: Int)
    case publishStatus(SibionicsSessionStatus)
}

/// A stable reason for a failed sensor session.
///
/// The UI switches on the kind and localises it; the English phrase in
/// ``diagnosticDescription`` is for the log only. A wording change can never
/// reclassify a failure. Every case here is produced by
/// ``SibionicsConnectionSession``; the copy table has no kind the session never
/// emits.
public enum SibionicsFailure: String, Equatable, Sendable {
    case historyTimeout
    case setupTimeout
    case authenticationFailed
}

/// User-facing connection state. `.wrongVariant` and `.addressUnavailable` are
/// terminal until the caller resets the session.
public enum SibionicsSessionStatus: Equatable, Sendable {
    case idle
    case scanning
    case connecting
    case authenticating
    case syncing
    case streaming
    case restoringHistory
    case wrongVariant
    case addressUnavailable
    case failed(SibionicsFailure)
}

/// The transport surface the CGM manager drives.
///
/// `SibionicsCentralTransport` is the production implementation; the protocol
/// exists so the manager can be tested without CoreBluetooth. It is
/// deliberately small: events arrive through ``onEvent``, instructions leave
/// through ``send(_:)``, and the manager owns retry pacing through
/// ``connect(after:)``. ``onEvent`` is stored strongly by the transport, so a
/// manager must capture itself weakly in the handler.
public protocol SibionicsTransporting: AnyObject {
    /// Receives transport events on the transport's own queue.
    var onEvent: (SibionicsTransportEvent) -> Void { get set }

    /// Execute one session action. Actions that need a characteristic which is
    /// not known yet are queued by the transport.
    func send(_ action: SibionicsSessionAction)

    /// Begin one connection attempt after `delay` seconds. The transport does
    /// not retry by itself.
    func connect(after delay: TimeInterval)

    /// Drop the link and stop scanning without reporting a disconnect.
    func stop()
}

/// Transport channel tags.
///
/// The vendor UUIDs are 16-bit (`FF30`/`FF31`/`FF32`); the session speaks in
/// one-byte tags so this file stays free of CoreBluetooth. The values are the
/// low byte of the characteristic UUID: `FF31` is `0x31`, `FF32` is `0x32`.
/// `SibionicsCentralTransport` maps them back to `CBCharacteristic`s.
public enum SibionicsTransportCharacteristic {
    public static let notifyFF31: UInt8 = 0x31
    public static let writeFF32: UInt8 = 0x32
}

/// A timeout the caller can observe instead of a timer the session starts.
///
/// The caller reads `SibionicsConnectionSession.deadline`, waits until `date`
/// on its own clock, and calls `tick()` to let the session act.
public struct SibionicsSessionDeadline: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        /// GATT setup (services or address) did not finish.
        case setup
        /// The Chinese probe got no answer; fall back to V120.
        case chineseProbe
        /// The V120 auth write got no accept; rotate to the next key group.
        case authentication
        /// A post-accept handshake step (activation, time sync, data request)
        /// got no answer; re-send auth, as the Kotlin handshake timeout does.
        case handshakeStep
        /// Auth was accepted but no data frame arrived.
        case noStream
        /// A Chinese data request got no page, or the 60 s poll is due.
        case dataRequest
        /// The V120 streaming poll is due; request the next page.
        case v120DataPoll
        /// The reconnect backoff before the caller may connect again.
        case reconnect
        /// A history replay has stopped making progress without a live reading.
        case restoreHistory
    }

    public let kind: Kind
    public let date: Date

    public init(kind: Kind, date: Date) {
        self.kind = kind
        self.date = date
    }
}

/// Time windows, all measured from the event that arms them.
///
/// Ported from the timeout constants in `SibionicsBleManager.kt`. They are
/// values here, not scheduled work: the session publishes a deadline and the
/// caller owns the clock.
public enum SibionicsSessionTiming {
    /// `CHINESE_PROBE_TIMEOUT_MS` (SibionicsBleManager.kt:90), used by the
    /// Chinese probe (line 3210).
    public static let chineseProbeWindow: TimeInterval = 5
    /// `scheduleAuthTimeout` uses `CHINESE_PROBE_TIMEOUT_MS` (lines 90,
    /// 3191-3194); the auth timeout runnable is at lines 297-299 and the call
    /// at line 1344. There is no separate longer auth window in the declared
    /// source of truth.
    public static let authenticationWindow: TimeInterval = 5
    /// `HANDSHAKE_TIMEOUT_MS` (line 92), armed after activation, time-sync and
    /// data-request writes (lines 1259, 1269, 1285) via
    /// `scheduleHandshakeTimeout` (lines 3196-3198).
    public static let handshakeStepWindow: TimeInterval = 15
    /// The documented wrong-variant evidence: an accepted auth followed by no
    /// data for this long.
    public static let noStreamWindow: TimeInterval = 30
    /// `SETUP_STAGE_TIMEOUT_MS`: services plus address resolution (lines 89,
    /// 3126).
    public static let gattSetupWindow: TimeInterval = 15
    /// `CHINESE_DATA_TIMEOUT_MS` (line 91, scheduled at line 3215).
    public static let chineseDataWindow: TimeInterval = 30
    /// `CHINESE_POLL_INTERVAL_MS` (line 102, scheduled at line 3229).
    public static let chinesePollInterval: TimeInterval = 60
    /// The V120 sensor serves one page per request and pushes nothing on its
    /// own. A quiet stream is polled at the same one-minute cadence as the
    /// Chinese path so the chart keeps receiving minutes.
    public static let v120PollInterval: TimeInterval = 60
    /// `STREAMING_TIMEOUT_MS` (line 101) / `CURRENT_FRESH_MS` (line 103): a
    /// replay with no page and no live reading is over.
    public static let restoreHistoryWindow: TimeInterval = 180
    /// First reconnect delay; doubles from here.
    public static let initialReconnectDelay: TimeInterval = 2
    /// Reconnect delay ceiling. Stays under the one-minute reading cadence.
    public static let maximumReconnectDelay: TimeInterval = 60
}

/// One decoded notification, as far as the transport handshake is concerned.
///
/// This deliberately carries no glucose: a data frame is only "data arrived".
/// Readings are decoded by `SibionicsDecoder` in the caller and fed back through
/// `handleReadings`.
enum SibionicsFrameFamily: Equatable {
    case chinese, v120
}

enum SibionicsIncomingFrame: Equatable {
    case authRequired
    case handshake(UInt8)
    case echo
    case data(SibionicsFrameFamily)
    case unrecognized
}

/// Classifies a raw notification without parsing any glucose entry.
///
/// The V120 marker is a fixed plaintext frame. `AA 55` frames are the Chinese
/// family: `0x07` is a data-request echo and `0x09` is a data page. Anything
/// else is decrypted with the shared master-key RC4 stream and, when its
/// checksum holds, is either a five-byte handshake (`0x01` accept, `0x03` data
/// requested, `0x07` time sync needed, `0x08` streaming ready) or an
/// opcode-`0x08` data frame.
enum SibionicsIncomingFrames {
    static let v120AuthMarker: [UInt8] = [0x23, 0xF7, 0x6F, 0xD9, 0xF4]

    private static let handshakeOpcodes: Set<UInt8> = [0x01, 0x03, 0x07, 0x08]

    static func classify(_ bytes: [UInt8]) -> SibionicsIncomingFrame {
        if bytes == v120AuthMarker { return .authRequired }

        if bytes.count >= 3, bytes[0] == 0xAA, bytes[1] == 0x55 {
            switch bytes[2] {
            case 0x07:
                return .echo
            case 0x09:
                return SibionicsFraming.parse(bytes) == nil
                    ? .unrecognized
                    : .data(.chinese)
            default:
                return .unrecognized
            }
        }

        guard bytes.count >= 2 else { return .unrecognized }

        let plaintext = SibionicsKeys.decrypt(bytes)
        guard SibionicsKeys.verifyChecksum(plaintext) else { return .unrecognized }

        let opcode = plaintext[1]
        if plaintext.count == 5, plaintext[0] == 4, handshakeOpcodes.contains(opcode) {
            return .handshake(opcode)
        }
        return opcode == 0x08 ? .data(.v120) : .unrecognized
    }
}

/// Reconnect pacing: the first retry is quick, then the delay doubles to the
/// ceiling. A session that reaches streaming resets the sequence.
struct SibionicsReconnectBackoff: Equatable {
    let initialDelay: TimeInterval
    let maximumDelay: TimeInterval
    let multiplier: Double
    private(set) var attempt: Int = 0

    init(
        initialDelay: TimeInterval = SibionicsSessionTiming.initialReconnectDelay,
        maximumDelay: TimeInterval = SibionicsSessionTiming.maximumReconnectDelay,
        multiplier: Double = 2
    ) {
        self.initialDelay = initialDelay
        self.maximumDelay = maximumDelay
        self.multiplier = multiplier
    }

    mutating func nextDelay() -> TimeInterval {
        let delay = min(initialDelay * pow(multiplier, Double(attempt)), maximumDelay)
        attempt += 1
        return delay
    }

    mutating func reset() {
        attempt = 0
    }
}
