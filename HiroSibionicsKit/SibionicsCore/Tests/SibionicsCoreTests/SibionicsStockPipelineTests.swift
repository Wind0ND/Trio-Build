import Foundation
import XCTest
@testable import SibionicsCore

/// Golden-vector and behaviour coverage for the stock pipeline wrapper.
///
/// The vectors are derived from the committed Kotlin test resources named in the
/// task brief. Only the scrubbed `(index, raw, temp) -> mg/dL` triples are kept;
/// the source traces are not copied into this repository.
///
/// V116A uses the `exact_mmol` column and matches the ported core exactly.
/// V115G uses the `vendor_mmol` column: the V115G core reproduces that column on
/// all 3,152 values, while `exact_mmol` disagrees on 2,769 of them (for example
/// index 30: core/vendor 16.8 mmol/L, `exact_mmol` 13.4). The Kotlin reference
/// test reads the same `vendor_mmol` field. See the task report for the full
/// discrepancy.
///
/// Every row is fed to the pipeline so the cores see a contiguous one-minute
/// trace. Expected values on refresh minutes come from the source column; the
/// minutes in between use `raw + lastDelta`, the driver's carried correction.
final class SibionicsStockPipelineTests: XCTestCase {
    private struct GoldenVector: Decodable {
        let index: Int
        let raw: Float
        let temp: Float
        let expectedMgdl: Double?
    }

    /// Consecutive one-minute samples from the V115G replay, including the
    /// minutes between correction refreshes. Values are the scrubbed raw
    /// temperature trace only.
    private static let v115gCadenceTrace: [(index: Int, raw: Float, temp: Float)] = [
        (25, 29.0, 27.4), (26, 29.3, 30.5), (27, 12.3, 31.9), (28, 8.6, 32.9),
        (29, 8.0, 33.4), (30, 7.8, 33.7), (31, 7.7, 33.9), (32, 7.6, 34.2),
        (33, 7.7, 34.2), (34, 7.5, 34.2), (35, 7.3, 34.3), (36, 7.2, 34.4),
        (37, 7.2, 34.4), (38, 7.0, 34.5), (39, 6.9, 34.6), (40, 6.9, 34.5),
    ]

    /// The V116A startup trace's first ten samples, including the minutes
    /// between correction refreshes.
    private static let v116aStartupTrace: [(index: Int, raw: Float, temp: Float)] = [
        (1, 5.6, 24.8), (2, 5.5, 24.7), (3, 6.9, 24.5), (4, 7.7, 24.4),
        (5, 7.9, 24.4), (6, 8.0, 24.3), (7, 8.6, 24.2), (8, 8.9, 24.1),
        (9, 8.9, 24.0), (10, 8.9, 24.0),
    ]

    // MARK: - Golden vectors

    func testV115GMatchesGoldenVectors() throws {
        let vectors: [GoldenVector] = try loadFixture("v115g_replay")
        let pipeline = SibionicsStockPipeline(
            sensorID: "golden-115",
            variant: .chinese,
            sensitivity: 1.40
        )

        XCTAssertEqual(vectors.count, 15_765)
        for vector in vectors {
            let actual = pipeline.process(reading(vector))
            if let expected = vector.expectedMgdl {
                let value = try XCTUnwrap(actual, "missing V115G value at index \(vector.index)")
                XCTAssertEqual(
                    Double(value).rounded(),
                    expected.rounded(),
                    "V115G index \(vector.index)"
                )
            } else {
                XCTAssertNil(actual, "V115G index \(vector.index) is a no-value row")
            }
        }
    }

    func testV116AMatchesGoldenVectors() throws {
        let vectors: [GoldenVector] = try loadFixture("v116a_startup")
        let pipeline = SibionicsStockPipeline(
            sensorID: "golden-116a",
            variant: .eu,
            sensitivity: 1.44
        )

        XCTAssertEqual(vectors.count, 130)
        for vector in vectors {
            let actual = pipeline.process(reading(vector))
            if let expected = vector.expectedMgdl {
                let value = try XCTUnwrap(actual, "missing V116A value at index \(vector.index)")
                XCTAssertEqual(
                    Double(value).rounded(),
                    expected.rounded(),
                    "V116A index \(vector.index)"
                )
            } else {
                XCTAssertNil(actual, "V116A index \(vector.index) is a no-value row")
            }
        }
    }

    func testIntermediatesWithinTolerance() throws {
        let v115 = try loadFixture("v115g_replay")
        let v116 = try loadFixture("v116a_startup")

        let pipeline115 = SibionicsStockPipeline(
            sensorID: "tolerance-115",
            variant: .chinese,
            sensitivity: 1.40
        )
        var compared = 0
        for vector in v115 {
            let actual = pipeline115.process(reading(vector))
            guard let expected = vector.expectedMgdl else { continue }
            compared += 1
            XCTAssertEqual(
                Double(try XCTUnwrap(actual)),
                expected,
                accuracy: abs(expected) * 1e-6,
                "V115G intermediate at index \(vector.index)"
            )
        }

        let pipeline116 = SibionicsStockPipeline(
            sensorID: "tolerance-116a",
            variant: .eu,
            sensitivity: 1.44
        )
        for vector in v116 {
            let actual = pipeline116.process(reading(vector))
            guard let expected = vector.expectedMgdl else { continue }
            compared += 1
            XCTAssertEqual(
                Double(try XCTUnwrap(actual)),
                expected,
                accuracy: abs(expected) * 1e-6,
                "V116A intermediate at index \(vector.index)"
            )
        }

        XCTAssertEqual(compared, 15_886)

        // The conversion is not rounded or clamped to a whole mg/dL.
        let display = SibionicsStockPipeline(
            sensorID: "tolerance-display",
            variant: .chinese,
            sensitivity: 1.40
        )
        for row in Self.v115gCadenceTrace.prefix(5) {
            _ = display.process(reading(index: row.index, raw: row.raw, temp: row.temp))
        }
        let value = try XCTUnwrap(display.process(reading(index: 30, raw: 7.8, temp: 33.7)))
        XCTAssertEqual(Double(value), 302.4, accuracy: 0.01)
        XCTAssertNotEqual(value, value.rounded(), "the wrapper must not round to mg/dL")
    }

    // MARK: - Cadence and delta carry

    func testCarriesDeltaBetweenCorrectionRefreshes() throws {
        let pipeline = SibionicsStockPipeline(
            sensorID: "delta-carry",
            variant: .chinese,
            sensitivity: 1.40
        )

        for row in Self.v115gCadenceTrace.prefix(5) {
            XCTAssertNil(
                pipeline.process(reading(index: row.index, raw: row.raw, temp: row.temp)),
                "index \(row.index) precedes the first correction refresh"
            )
        }

        let first = try XCTUnwrap(
            pipeline.process(reading(index: 30, raw: 7.8, temp: 33.7))
        )
        XCTAssertEqual(Double(first), 16.8 * 18.0, accuracy: 0.01)

        // Kotlin's committed driver test asserts 16.7 at index 31 and 16.6 at
        // index 32: the correction delta is carried to the minutes in between.
        let second = try XCTUnwrap(
            pipeline.process(reading(index: 31, raw: 7.7, temp: 33.9))
        )
        XCTAssertEqual(Double(second), 16.7 * 18.0, accuracy: 0.01)

        let third = try XCTUnwrap(
            pipeline.process(reading(index: 32, raw: 7.6, temp: 34.2))
        )
        XCTAssertEqual(Double(third), 16.6 * 18.0, accuracy: 0.01)

        // The core is a one-minute filter; it needs the intervening minutes too.
        _ = pipeline.process(reading(index: 33, raw: 7.7, temp: 34.2))
        _ = pipeline.process(reading(index: 34, raw: 7.5, temp: 34.2))

        // The refresh at index 35 replaces the carried delta.
        XCTAssertEqual(
            Double(try XCTUnwrap(pipeline.process(reading(index: 35, raw: 7.3, temp: 34.3)))),
            6.1 * 18.0,
            accuracy: 0.01
        )
        XCTAssertEqual(
            Double(try XCTUnwrap(pipeline.process(reading(index: 36, raw: 7.2, temp: 34.4)))),
            6.0 * 18.0,
            accuracy: 0.01
        )
    }

    // MARK: - Non-finite candidate

    func testNonFiniteCandidateYieldsNilAndClearsDelta() throws {
        let pipeline = SibionicsStockPipeline(
            sensorID: "non-finite",
            variant: .chinese,
            sensitivity: 1.40,
            core: ScriptedCore([10.0, nil, .nan, nil])
        )

        XCTAssertEqual(
            Double(try XCTUnwrap(pipeline.process(reading(index: 5, raw: 8, temp: 33)))),
            10.0 * 18.0,
            accuracy: 0.01
        )
        XCTAssertEqual(
            Double(try XCTUnwrap(pipeline.process(reading(index: 6, raw: 8, temp: 33)))),
            10.0 * 18.0,
            accuracy: 0.01
        )

        XCTAssertNil(pipeline.process(reading(index: 10, raw: 8, temp: 33)))
        XCTAssertNil(
            pipeline.process(reading(index: 11, raw: 8, temp: 33)),
            "a NaN candidate must clear the carried delta"
        )
    }

    func testRecoveryAfterNonFiniteCandidateUsesFreshDelta() throws {
        let pipeline = SibionicsStockPipeline(
            sensorID: "non-finite-recovery",
            variant: .chinese,
            sensitivity: 1.40,
            core: ScriptedCore([10.0, .infinity, 12.0, nil])
        )

        _ = try XCTUnwrap(pipeline.process(reading(index: 5, raw: 8, temp: 33)))
        XCTAssertNil(pipeline.process(reading(index: 10, raw: 8, temp: 33)))
        XCTAssertEqual(
            Double(try XCTUnwrap(pipeline.process(reading(index: 15, raw: 7, temp: 33)))),
            12.0 * 18.0,
            accuracy: 0.01,
            "recovery must use the new candidate, not the stale delta"
        )
        XCTAssertEqual(
            Double(try XCTUnwrap(pipeline.process(reading(index: 16, raw: 7, temp: 33)))),
            12.0 * 18.0,
            accuracy: 0.01,
            "the minute after recovery must carry the fresh 5.0 delta, not the stale 2.0"
        )
    }

    // MARK: - Family selection

    func testV116ASelectsTheV116ACore() throws {
        let v116Variants: [SibionicsVariant] = [.eu, .hematonix, .sibionics2]
        for variant in v116Variants {
            let pipeline = SibionicsStockPipeline(
                sensorID: "family-\(variant.rawValue)",
                variant: variant,
                sensitivity: 1.44
            )
            XCTAssertEqual(pipeline.family, variant)

            var output: Float?
            for row in Self.v116aStartupTrace {
                output = pipeline.process(reading(index: row.index, raw: row.raw, temp: row.temp))
            }
            XCTAssertEqual(
                Double(try XCTUnwrap(output)),
                11.5 * 18.0,
                accuracy: 0.01,
                "\(variant.rawValue) must run the V116A core"
            )
        }

        let v115Variants: [SibionicsVariant] = [.chinese, .gs3]
        for variant in v115Variants {
            let pipeline = SibionicsStockPipeline(
                sensorID: "family-\(variant.rawValue)",
                variant: variant,
                sensitivity: 1.44
            )
            XCTAssertEqual(pipeline.family, variant)

            var output: Float?
            for row in Self.v116aStartupTrace {
                output = pipeline.process(reading(index: row.index, raw: row.raw, temp: row.temp))
            }
            XCTAssertEqual(
                Double(try XCTUnwrap(output)),
                10.3 * 18.0,
                accuracy: 0.01,
                "\(variant.rawValue) must run the V115G core"
            )
        }
    }

    // MARK: - Sensitivity

    func testDifferentSensitivitiesProduceDifferentValuesFromTheSameInput() {
        let low = SibionicsStockPipeline(
            sensorID: "sensitivity-low",
            variant: .eu,
            sensitivity: 1.00
        )
        let high = SibionicsStockPipeline(
            sensorID: "sensitivity-high",
            variant: .eu,
            sensitivity: 2.00
        )

        var lowOutputs: [Float] = []
        var highOutputs: [Float] = []
        for row in Self.v116aStartupTrace {
            let reading = reading(index: row.index, raw: row.raw, temp: row.temp)
            if let value = low.process(reading) { lowOutputs.append(value) }
            if let value = high.process(reading) { highOutputs.append(value) }
        }

        XCTAssertFalse(lowOutputs.isEmpty)
        XCTAssertEqual(lowOutputs.count, highOutputs.count)
        XCTAssertNotEqual(
            lowOutputs,
            highOutputs,
            "the same input sequence must not convert identically at two sensitivities"
        )
    }

    // MARK: - Invalid input

    func testNaNInputYieldsNil() {
        let pipeline = SibionicsStockPipeline(
            sensorID: "invalid-input",
            variant: .eu,
            sensitivity: 1.44
        )

        for bad in [Float.nan, .infinity, -.infinity, 0, -1] {
            XCTAssertNil(
                pipeline.process(reading(index: 1, raw: bad, temp: 24.8)),
                "raw \(bad) must produce no value"
            )
        }

        for row in Self.v116aStartupTrace {
            _ = pipeline.process(reading(index: row.index, raw: row.raw, temp: row.temp))
        }
        XCTAssertNil(
            pipeline.process(reading(index: 11, raw: 8.8, temp: .nan)),
            "a non-finite temperature must produce no value"
        )
        XCTAssertNotNil(
            pipeline.process(reading(index: 12, raw: 8.9, temp: 24.0)),
            "an invalid sample must not poison the next valid one"
        )
    }

    // MARK: - Snapshot

    func testSnapshotRoundTripResumesIdentically() throws {
        let split = 8
        let uninterrupted = SibionicsStockPipeline(
            sensorID: "snapshot",
            variant: .chinese,
            sensitivity: 1.40
        )
        for row in Self.v115gCadenceTrace.prefix(split) {
            _ = uninterrupted.process(reading(index: row.index, raw: row.raw, temp: row.temp))
        }
        let snapshot = uninterrupted.snapshot()

        let restored = SibionicsStockPipeline(
            sensorID: "snapshot",
            variant: .chinese,
            sensitivity: 1.40
        )
        XCTAssertTrue(restored.restore(snapshot))

        for row in Self.v115gCadenceTrace.dropFirst(split) {
            let expected = uninterrupted.process(
                reading(index: row.index, raw: row.raw, temp: row.temp)
            )
            let actual = restored.process(
                reading(index: row.index, raw: row.raw, temp: row.temp)
            )
            XCTAssertEqual(actual, expected, "output after restore at index \(row.index)")
        }
        XCTAssertEqual(restored.snapshot(), uninterrupted.snapshot())
    }

    func testRestoreRejectsForeignSnapshot() {
        let pipeline = SibionicsStockPipeline(
            sensorID: "restore-target",
            variant: .chinese,
            sensitivity: 1.40
        )
        for row in Self.v115gCadenceTrace.prefix(6) {
            _ = pipeline.process(reading(index: row.index, raw: row.raw, temp: row.temp))
        }
        let before = pipeline.snapshot()

        XCTAssertFalse(pipeline.restore(Data()))
        XCTAssertFalse(pipeline.restore(Data("SBP1".utf8)))
        XCTAssertFalse(pipeline.restore(Data("not a pipeline snapshot".utf8)))
        XCTAssertEqual(pipeline.snapshot(), before)

        let v116 = SibionicsStockPipeline(
            sensorID: "restore-target",
            variant: .eu,
            sensitivity: 1.44
        )
        for row in Self.v116aStartupTrace {
            _ = v116.process(reading(index: row.index, raw: row.raw, temp: row.temp))
        }
        XCTAssertFalse(pipeline.restore(v116.snapshot()))
        XCTAssertEqual(pipeline.snapshot(), before)

        XCTAssertFalse(pipeline.restore(before.dropLast()))
        XCTAssertEqual(pipeline.snapshot(), before)

        let otherSensor = SibionicsStockPipeline(
            sensorID: "a-different-sensor",
            variant: .chinese,
            sensitivity: 1.40
        )
        let otherBefore = otherSensor.snapshot()
        XCTAssertFalse(otherSensor.restore(before))
        XCTAssertEqual(otherSensor.snapshot(), otherBefore)
    }

    // MARK: - Helpers

    /// Scripts core candidates so the wrapper's non-finite handling can be
    /// exercised deterministically; the real cores are covered by the golden
    /// vectors.
    private final class ScriptedCore: SibionicsStockCore {
        private let outputs: [Float?]
        private var cursor = 0

        var latestSensorObservation: SibionicsSensorObservation? { nil }

        init(_ outputs: [Float?]) {
            self.outputs = outputs
        }

        func process(_ rawMmol: Float, _ temperatureC: Float, _ index: Int32) -> Float? {
            guard cursor < outputs.count else { return nil }
            defer { cursor += 1 }
            return outputs[cursor]
        }

        func snapshot() -> ByteBuffer {
            ByteBuffer([])
        }

        func restore(_ snapshot: ByteBuffer?) -> Bool {
            false
        }
    }

    private func loadFixture(_ name: String) throws -> [GoldenVector] {
        let url = try XCTUnwrap(
            Bundle.module.url(
                forResource: name,
                withExtension: "json",
                subdirectory: "Fixtures"
            ),
            "missing fixture \(name).json"
        )
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([GoldenVector].self, from: data)
    }

    private func reading(_ vector: GoldenVector) -> SibionicsReading {
        reading(index: vector.index, raw: vector.raw, temp: vector.temp)
    }

    private func reading(index: Int, raw: Float, temp: Float) -> SibionicsReading {
        SibionicsReading(
            index: index,
            rawMmol: raw,
            temperatureC: temp,
            impedance: 0,
            eventTime: Date(timeIntervalSince1970: Double(index) * 60),
            isCadence: index % 5 == 0
        )
    }
}
