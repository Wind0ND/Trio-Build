import Foundation

/// One value per minute from the vendor stock conversion pipeline.
///
/// The wrapper follows the Kotlin driver's five-sample correction cadence and
/// carries the correction delta onto the minutes in between. It deliberately
/// diverges in two places: it returns `nil` before the first usable correction
/// (Kotlin emits the rounded raw sample), and it returns `nil` and clears the
/// carried delta when a refresh candidate is non-finite (Kotlin clears the
/// delta and emits the rounded raw sample). Both exist because a raw 29 mmol/L
/// sample is about 522 mg/dL, which must never reach Trio's loop; the manager
/// treats `nil` as "no sample" (R36). An invalid raw value or a non-finite
/// temperature also produces `nil`.
///
/// The output is mg/dL, converted with the Kotlin constant `18.0`. Nothing here
/// clamps, rounds or floors: plausibility limits and display rounding belong to
/// the manager.
public final class SibionicsStockPipeline {
    /// The sensor type as chosen at setup. Used only to pick the core family.
    public let family: SibionicsVariant

    private static let mgdlPerMmol: Float = 18.0
    private static let snapshotMagic: Int32 = 0x5342_5031  // "SBP1"
    private static let legacySnapshotVersion: Int32 = 1
    private static let snapshotVersion: Int32 = 2
    private static let crcLength = 4
    private static let minCandidateMmol: Float = 1
    private static let maxCandidateMmol: Float = 50
    private static let maxDeltaMmol: Float = 40
    private static let maxSensorIDBytes = 1_024
    private static let maxCoreSnapshotBytes: Int32 = 64 * 1_024
    /// How many recent display minutes can resolve a reference timestamp.
    /// Two hours covers the delay between a fingerstick and entering it while
    /// keeping the buffer small enough to carry across a journal rebuild.
    private static let displayHistoryLimit = 120

    private let sensorID: String
    private let sensitivity: Float
    private var core: any SibionicsStockCore
    private var deltaMmol: Float = .nan
    /// The reference set the published value is corrected with. Empty is the
    /// default and leaves every existing byte of output untouched.
    public private(set) var calibration: SibionicsCalibration
    /// The uncorrected display minutes, oldest first, for resolving a new
    /// reference to the sensor value of its own minute.
    private var displayHistory: [(date: Date, mgdl: Float)] = []
    /// The last processed minute and its diagnostics. Nil before the first
    /// usable value.
    public private(set) var latestObservation: SibionicsPipelineObservation?

    public init(
        sensorID: String,
        variant: SibionicsVariant,
        sensitivity: Float,
        calibration: SibionicsCalibration = .none
    ) {
        self.sensorID = sensorID
        self.family = variant
        self.sensitivity = sensitivity
        self.calibration = calibration
        self.core = Self.makeCore(variant: variant, sensitivity: sensitivity)
    }

    /// Deterministic seam for tests that need to script core candidates.
    init(
        sensorID: String,
        variant: SibionicsVariant,
        sensitivity: Float,
        core: any SibionicsStockCore,
        calibration: SibionicsCalibration = .none
    ) {
        self.sensorID = sensorID
        self.family = variant
        self.sensitivity = sensitivity
        self.calibration = calibration
        self.core = core
    }

    /// Replace the reference set. The pacing state is untouched: the correction
    /// is a pure function of the display value and the minute, so a new anchor
    /// applies from the next processed reading (or from a journal rebuild, when
    /// the caller wants the stored series to agree).
    public func setCalibration(_ calibration: SibionicsCalibration) {
        self.calibration = calibration
    }

    /// The sensor's own display value for the minute nearest `date`, or nil when
    /// no processed minute is within `window`. This is what a new reference is
    /// recorded against: JugglucoNG matches an anchor to the nearest display
    /// sample within ten minutes for the same reason.
    public func displayMgdl(nearest date: Date, within window: TimeInterval = 10 * 60) -> Float? {
        var best: (mgdl: Float, distance: TimeInterval)?
        for entry in displayHistory {
            let distance = abs(entry.date.timeIntervalSince(date))
            guard distance <= window else { continue }
            if best == nil || distance < best!.distance {
                best = (entry.mgdl, distance)
            }
        }
        return best?.mgdl
    }

    /// Feeds one one-minute sample and returns mg/dL, or `nil` for no value.
    public func process(_ reading: SibionicsReading) -> Float? {
        guard reading.rawMmol.isFinite, reading.rawMmol > 0 else { return nil }
        guard reading.temperatureC.isFinite else { return nil }

        let candidate = core.process(
            reading.rawMmol,
            reading.temperatureC,
            Int32(clamping: reading.index)
        )

        if let candidate, !candidate.isFinite {
            deltaMmol = .nan
            return nil
        }

        let displayMmol: Float
        if let candidate, Self.isUsableCandidate(candidate) {
            deltaMmol = candidate - reading.rawMmol
            displayMmol = candidate
        } else if Self.isUsableDelta(deltaMmol) {
            displayMmol = reading.rawMmol + deltaMmol
        } else {
            return nil
        }

        guard displayMmol.isFinite, displayMmol > 0 else { return nil }
        let displayMgdl = displayMmol * Self.mgdlPerMmol
        // The reference set corrects the stock display value, the stage
        // JugglucoNG's `SibionicsAlgorithm.process` feeds to
        // `applyIntegratedCalibration`. With no anchors this is the identity and
        // the arithmetic below is skipped entirely.
        let correctedMgdl = calibration.corrected(
            displayMgdl: displayMgdl,
            at: reading.eventTime
        )

        displayHistory.append((reading.eventTime, displayMgdl))
        if displayHistory.count > Self.displayHistoryLimit {
            displayHistory.removeFirst(displayHistory.count - Self.displayHistoryLimit)
        }

        let sensor = core.latestSensorObservation
        latestObservation = SibionicsPipelineObservation(
            date: reading.eventTime,
            displayMgdl: displayMgdl,
            correctedMgdl: correctedMgdl,
            referenceOffsetMgdl: correctedMgdl - displayMgdl,
            calibratedMmol: sensor?.calibratedMmol,
            chemicalMmol: sensor?.chemicalMmol,
            sensorStateCompensationMmol: sensor?.sensorStateCompensationMmol,
            activeSensitivity: sensor?.activeSensitivity,
            factorySensitivity: sensor?.factorySensitivity
        )
        return correctedMgdl
    }

    /// Captures the wrapper's delta and the active core's own state.
    public func snapshot() -> Data {
        let bytes = ByteArrayOutputStream()
        let output = DataOutputStream(bytes)
        output.writeInt(Self.snapshotMagic)
        output.writeInt(Self.snapshotVersion)
        output.writeInt(Self.familyCode(for: family))
        output.writeFloat(deltaMmol)

        let identifier = Array(sensorID.utf8)
        output.writeInt(Int32(identifier.count))
        output.write(ByteBuffer(identifier))

        let coreState = core.snapshot()
        output.writeInt(coreState.count)
        output.write(coreState)
        let payload = bytes.toByteArray().bytes
        let checksum = Self.crc32(payload)
        output.writeInt(Int32(bitPattern: checksum))
        return Data(bytes.toByteArray().bytes)
    }

    /// Restores a snapshot without touching current state when it is foreign,
    /// truncated, corrupted, or belongs to another sensor or algorithm family.
    public func restore(_ data: Data) -> Bool {
        let rawBytes = Array(data)
        let buffer = ByteBuffer(rawBytes)
        let input = DataInputStream(ByteArrayInputStream(buffer))

        guard input.readInt() == Self.snapshotMagic else { return false }
        let version = input.readInt()
        guard version == Self.snapshotVersion || version == Self.legacySnapshotVersion else { return false }
        if version == Self.snapshotVersion {
            guard rawBytes.count > Self.crcLength else { return false }
            let payloadCount = rawBytes.count - Self.crcLength
            let expectedCRC = Self.crc32(rawBytes[0 ..< payloadCount])
            let storedCRC = (UInt32(rawBytes[payloadCount]) << 24)
                | (UInt32(rawBytes[payloadCount + 1]) << 16)
                | (UInt32(rawBytes[payloadCount + 2]) << 8)
                | UInt32(rawBytes[payloadCount + 3])
            guard expectedCRC == storedCRC else { return false }
        }
        guard input.readInt() == Self.familyCode(for: family) else { return false }

        let savedDelta = input.readFloat()
        guard savedDelta.isNaN || Self.isUsableDelta(savedDelta) else { return false }

        let identifierLength = input.readInt()
        guard identifierLength >= 0, identifierLength <= Int32(Self.maxSensorIDBytes) else {
            return false
        }
        let identifier = ByteBuffer(count: identifierLength)
        input.readFully(identifier)
        guard String(bytes: identifier.bytes, encoding: .utf8) == sensorID else { return false }

        let coreLength = input.readInt()
        guard coreLength > 0, coreLength <= Self.maxCoreSnapshotBytes else { return false }
        let coreState = ByteBuffer(count: coreLength)
        input.readFully(coreState)
        if version == Self.snapshotVersion {
            _ = input.readInt() // consume verified CRC-32 trailer
        }
        guard input.available() == 0 else { return false }

        let restoredCore = Self.makeCore(variant: family, sensitivity: sensitivity)
        guard restoredCore.restore(coreState) else { return false }

        core = restoredCore
        deltaMmol = savedDelta
        latestObservation = nil
        displayHistory.removeAll()
        return true
    }

    private static func crc32<Bytes: Sequence>(_ bytes: Bytes) -> UInt32 where Bytes.Element == UInt8 {
        var crc: UInt32 = 0xFFFF_FFFF
        for byte in bytes {
            crc = crcTable[Int((crc ^ UInt32(byte)) & 0xFF)] ^ (crc >> 8)
        }
        return crc ^ 0xFFFF_FFFF
    }

    private static let crcTable: [UInt32] = (0 ..< 256).map { value in
        var crc = UInt32(value)
        for _ in 0 ..< 8 {
            crc = (crc & 1) != 0 ? 0xEDB8_8320 ^ (crc >> 1) : crc >> 1
        }
        return crc
    }

    /// The Kotlin driver only accepts a refresh candidate inside this range;
    /// outside it the carried correction is used instead.
    private static func isUsableCandidate(_ candidate: Float) -> Bool {
        candidate.isFinite
            && candidate > minCandidateMmol
            && candidate <= maxCandidateMmol
    }

    private static func isUsableDelta(_ delta: Float) -> Bool {
        delta.isFinite && abs(delta) < maxDeltaMmol
    }

    private static func familyCode(for variant: SibionicsVariant) -> Int32 {
        variant.usesV116A ? 116 : 115
    }

    private static func makeCore(
        variant: SibionicsVariant,
        sensitivity: Float
    ) -> any SibionicsStockCore {
        if variant.usesV116A {
            return SibionicsExactV116ACore(sensitivity)
        }
        return SibionicsExactV115GCore(sensitivity)
    }
}

/// The last processed minute as the wrapper saw it: the vendor's own sensor
/// state next to the value the manager published.
///
/// This is diagnostics, not a second signal path. The published value is the
/// display value plus ``referenceOffsetMgdl``; the vendor observation is the
/// pre-deconvolution calibrated signal and is never substituted for it.
public struct SibionicsPipelineObservation: Equatable, Sendable {
    public let date: Date
    /// Vendor display value before references, mg/dL and mmol/L.
    public let displayMgdl: Float
    /// What the manager published for this minute.
    public let correctedMgdl: Float
    /// `correctedMgdl - displayMgdl`; zero when no reference covers the minute.
    public let referenceOffsetMgdl: Float
    /// Vendor sensor-state observation before display filtering and
    /// deconvolution. Nil until the core has produced stage state.
    public let calibratedMmol: Float?
    public let chemicalMmol: Float?
    public let sensorStateCompensationMmol: Float?
    /// The vendor's current running sensitivity estimate.
    public let activeSensitivity: Float?
    /// The sensitivity the core was configured with, after the vendor's own
    /// quantisation. This is what the settings editor seeds.
    public let factorySensitivity: Float?
}

/// The two generated cores expose the same stock surface; this seam lets the
/// wrapper swap a restored core without duplicating the cadence logic.
protocol SibionicsStockCore: AnyObject {
    var latestSensorObservation: SibionicsSensorObservation? { get }
    func process(_ rawMmol: Float, _ temperatureC: Float, _ index: Int32) -> Float?
    func snapshot() -> ByteBuffer
    func restore(_ snapshot: ByteBuffer?) -> Bool
}

extension SibionicsExactV115GCore: SibionicsStockCore {}

extension SibionicsExactV116ACore: SibionicsStockCore {}
