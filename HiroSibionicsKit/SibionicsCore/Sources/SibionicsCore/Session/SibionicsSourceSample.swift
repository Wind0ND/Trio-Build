import Foundation

/// One raw one-minute sample exactly as the sensor reported it.
///
/// The vendor pipeline is a stateful filter over `(current, temperature,
/// impedance)`; the rendered glucose value alone cannot reproduce it. These
/// samples are therefore the durable input to every local rebuild, and they are
/// immutable: a sensor re-delivering an index it already sent carries no new
/// information, comparison is value equality.
///
/// `timestamp` is stored at millisecond resolution by ``SibionicsSampleJournal``,
/// because that is the on-disk field width. A `Date` with sub-millisecond
/// precision survives in memory but not across a reload; callers that build
/// dates from sensor milliseconds (as the driver does) round-trip exactly.
///
/// `Codable` is for state snapshots and tests, not for the journal file: the
/// journal uses a fixed binary record so a corrupted tail is recoverable
/// without a decoder that throws. `variant` is the sensor type as locked at
/// setup; it is recorded per sample so a journal remains interpretable if the
/// recorded type is ever corrected.
public struct SibionicsSourceSample: Codable, Equatable, Sendable {
    public let index: Int
    public let timestamp: Date
    public let rawMmol: Float
    public let temperatureC: Float
    public let impedance: Float
    public let variant: SibionicsVariant

    public init(
        index: Int,
        timestamp: Date,
        rawMmol: Float,
        temperatureC: Float,
        impedance: Float,
        variant: SibionicsVariant
    ) {
        self.index = index
        self.timestamp = timestamp
        self.rawMmol = rawMmol
        self.temperatureC = temperatureC
        self.impedance = impedance
        self.variant = variant
    }
}
