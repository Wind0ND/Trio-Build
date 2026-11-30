import Foundation

// Hand-written, not generated.
// Source: Common/src/main/java/tk/glucodata/drivers/sibionics/SibionicsAdaptiveAlgorithm.kt
// (`SibionicsCalibrationAnchor` and `applyIntegratedCalibration`, plus its
// private weighted-affine helpers and constants).
//
// The Kotlin side works in mmol/L because every one of its constants is a
// physiological quantity in mmol/L. This port keeps that arithmetic exactly and
// only converts at the boundary: the app, its fingersticks and the journal all
// speak mg/dL, so the value type stores mg/dL and converts with the same 18.0
// the rest of the kit uses.

/// One reference reading folded into the published value.
///
/// - `date`: when the reference was taken.
/// - `referenceMgdl`: the reference itself (fingerstick or the vendor app).
/// - `sensorMgdl`: the value the vendor pipeline displayed at that minute,
///   **before** any reference was applied. JugglucoNG stores this alongside the
///   reference precisely because the correction is a mapping from the sensor's
///   own scale, not from the corrected value.
public struct SibionicsCalibrationAnchor: Codable, Equatable, Sendable {
    public let date: Date
    public let referenceMgdl: Float
    public let sensorMgdl: Float

    public init(date: Date, referenceMgdl: Float, sensorMgdl: Float) {
        self.date = date
        self.referenceMgdl = referenceMgdl
        self.sensorMgdl = sensorMgdl
    }
}

/// The reference set the stock value is corrected with.
///
/// This is a faithful port of `SibionicsAlgorithmContext.applyIntegratedCalibration`
/// from JugglucoNG, which is the stage the Kotlin driver applies to the stock
/// **display** value (`SibionicsAlgorithm.process`:
/// `applyIntegratedCalibration(stock, …)`, then `STOCK` publishes
/// `nativeRound(measurement)`). In the vendor app that value is what a
/// fingerstick is compared against, so a reference is stored with the display
/// number of its own minute.
///
/// With no anchors the type is a no-op and callers must take the unchanged
/// path: ``corrected(displayMgdl:at:)`` returns its input and the pipeline does
/// not even convert units.
///
/// Everything here is pure: same anchors, same input, same output, with no
/// clock of its own and no state. A journal replay therefore reproduces exactly
/// what the live path published.
public struct SibionicsCalibration: Codable, Equatable, Sendable {
    public static let none = SibionicsCalibration(anchors: [])

    /// Anchors in the order they were recorded. The math is order-insensitive
    /// up to float rounding; keeping insertion order keeps a replay identical.
    public let anchors: [SibionicsCalibrationAnchor]

    public init(anchors: [SibionicsCalibrationAnchor]) {
        self.anchors = anchors
    }

    public var isEmpty: Bool { anchors.isEmpty }

    /// The newest reference, or nil when there are none.
    public var newestAnchor: SibionicsCalibrationAnchor? {
        anchors.max { $0.date < $1.date }
    }

    /// The sensor display value the newest reference was taken against: the
    /// baseline every later minute is corrected from.
    public var baselineMgdl: Float? { newestAnchor?.sensorMgdl }

    /// The correction the calibration applies at the newest reference. The
    /// settings screen shows it, and it is the only number that describes the
    /// active reference set without exposing the whole fit.
    public var baselineOffsetMgdl: Float? {
        guard let newest = newestAnchor else { return nil }
        return correction(displayMgdl: newest.sensorMgdl, at: newest.date)
    }

    /// The published value for one display minute.
    ///
    /// Returns `displayMgdl` unchanged when no anchor is usable, so the
    /// no-reference path costs one comparison and cannot drift.
    public func corrected(displayMgdl: Float, at date: Date) -> Float {
        guard !anchors.isEmpty else { return displayMgdl }
        guard displayMgdl.isFinite, displayMgdl > 0 else { return displayMgdl }
        return displayMgdl + correction(displayMgdl: displayMgdl, at: date)
    }

    /// `corrected - display`, the value the manager logs and the UI shows.
    public func correction(displayMgdl: Float, at date: Date) -> Float {
        guard !anchors.isEmpty, displayMgdl.isFinite, displayMgdl > 0 else { return 0 }
        let stock = displayMgdl / Self.mgdlPerMmol
        let eventMs = Int64((date.timeIntervalSince1970 * 1000).rounded())
        return (Self.integrated(stock: stock, eventMs: eventMs, anchors: anchors) - stock)
            * Self.mgdlPerMmol
    }

    // MARK: - Kotlin port

    static let mgdlPerMmol: Float = 18.0
    static let singleAnchorConfidence: Float = 0.82
    static let minCalibrationGain: Float = 0.78
    static let maxCalibrationGain: Float = 1.22
    static let maxCalibrationOffset: Float = 3.0
    static let calibrationHalfLifeMs: Double = 5.0 * 24.0 * 60.0 * 60.0 * 1000.0
    static let anchorFutureToleranceMs: Int64 = 60_000

    /// `applyIntegratedCalibration`, in mmol/L.
    ///
    /// Kept as a static function of its inputs so a test can drive it with the
    /// exact Kotlin vectors, and so the pipeline's use of it is obviously free
    /// of hidden state.
    static func integrated(
        stock: Float,
        eventMs: Int64,
        anchors: [SibionicsCalibrationAnchor]
    ) -> Float {
        let valid = anchors.filter { anchor in
            let sensor = anchor.sensorMgdl / mgdlPerMmol
            let reference = anchor.referenceMgdl / mgdlPerMmol
            let timestampMs = Int64((anchor.date.timeIntervalSince1970 * 1000).rounded())
            return sensor.isFinite && sensor >= 1 && sensor <= 35
                && reference.isFinite && reference >= 1 && reference <= 35
                && (eventMs <= 0 || timestampMs <= eventMs + anchorFutureToleranceMs)
        }
        guard !valid.isEmpty else { return stock }

        let pairs = valid.map { anchor in
            (
                sensor: anchor.sensorMgdl / mgdlPerMmol,
                reference: anchor.referenceMgdl / mgdlPerMmol,
                timestampMs: Int64((anchor.date.timeIntervalSince1970 * 1000).rounded())
            )
        }

        let newestTimestamp = pairs.map(\.timestampMs).max() ?? 0
        let ageMs = eventMs > newestTimestamp ? eventMs - newestTimestamp : 0
        let ageConfidence = Float(exp(-Double(ageMs) / calibrationHalfLifeMs))

        if pairs.count == 1 {
            let correction = clamp(
                pairs[0].reference - pairs[0].sensor,
                -maxCalibrationOffset,
                maxCalibrationOffset
            )
            return stock + correction * singleAnchorConfidence * ageConfidence
        }

        var weights = pairs.map { pair -> Float in
            let age = max(0, newestTimestamp - pair.timestampMs)
            return max(Float(exp(-Double(age) / calibrationHalfLifeMs)), 0.05)
        }
        var gain: Float = 1
        var bias = weightedOffset(pairs, weights)
        for _ in 0 ..< 3 {
            let fit = weightedAffine(pairs, weights)
            gain = fit.gain
            bias = fit.bias
            let residuals = pairs.map { pair in
                pair.reference - (gain * pair.sensor + bias)
            }
            let center = median(residuals)
            let scale = max(0.18, median(residuals.map { abs($0 - center) }))
            weights = weights.indices.map { index in
                let residual = abs(residuals[index] - center)
                let huber = min(1, 1.5 * scale / max(residual, 0.001))
                return weights[index] * huber
            }
        }

        let mapped = gain * stock + bias
        let spread = (pairs.map(\.sensor).max() ?? 0) - (pairs.map(\.sensor).min() ?? 0)
        let countConfidence = min(0.55 + Float(pairs.count) * 0.08, 0.95)
        let spreadConfidence = clamp(0.65 + spread / 8, 0.65, 1)
        let confidence = countConfidence * spreadConfidence * ageConfidence
        let maxCorrection = max(0.8, min(3, stock * 0.30))
        let correction = clamp(mapped - stock, -maxCorrection, maxCorrection)
        return stock + correction * confidence
    }

    private static func weightedAffine(
        _ pairs: [(sensor: Float, reference: Float, timestampMs: Int64)],
        _ weights: [Float]
    ) -> (gain: Float, bias: Float) {
        let sumWeight = max(weights.reduce(0, +), 0.001)
        var meanX = 0.0
        var meanY = 0.0
        for index in pairs.indices {
            meanX += Double(weights[index]) * Double(pairs[index].sensor)
            meanY += Double(weights[index]) * Double(pairs[index].reference)
        }
        meanX /= Double(sumWeight)
        meanY /= Double(sumWeight)

        var covariance = 0.0
        var variance = 0.0
        for index in pairs.indices {
            let dx = Double(pairs[index].sensor) - meanX
            covariance += Double(weights[index]) * dx
                * (Double(pairs[index].reference) - meanY)
            variance += Double(weights[index]) * dx * dx
        }

        let spread = (pairs.map(\.sensor).max() ?? 0) - (pairs.map(\.sensor).min() ?? 0)
        let gain = (spread < 1.2 || variance < 0.25)
            ? Float(1)
            : clamp(Float(covariance / variance), minCalibrationGain, maxCalibrationGain)
        let bias = clamp(
            Float(meanY - Double(gain) * meanX),
            -maxCalibrationOffset,
            maxCalibrationOffset
        )
        return (gain, bias)
    }

    private static func weightedOffset(
        _ pairs: [(sensor: Float, reference: Float, timestampMs: Int64)],
        _ weights: [Float]
    ) -> Float {
        let sumWeight = max(weights.reduce(0, +), 0.001)
        var sum = 0.0
        for index in pairs.indices {
            sum += Double(weights[index]) * Double(pairs[index].reference - pairs[index].sensor)
        }
        return clamp(
            Float(sum / Double(sumWeight)),
            -maxCalibrationOffset,
            maxCalibrationOffset
        )
    }

    private static func median(_ values: [Float]) -> Float {
        guard !values.isEmpty else { return 0 }
        let sorted = values.sorted()
        let middle = sorted.count / 2
        if sorted.count.isMultiple(of: 2) {
            return (sorted[middle - 1] + sorted[middle]) / 2
        }
        return sorted[middle]
    }

    private static func clamp(_ value: Float, _ lower: Float, _ upper: Float) -> Float {
        min(max(value, lower), upper)
    }
}
