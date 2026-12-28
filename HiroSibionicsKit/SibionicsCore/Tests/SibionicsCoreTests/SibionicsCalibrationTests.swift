import Foundation
import XCTest
@testable import SibionicsCore

/// The reference-correction math against vectors produced by running the real
/// JugglucoNG implementation, not a re-derivation of it.
///
/// `SibionicsAdaptiveAlgorithm.kt` was compiled unchanged and driven with the
/// anchors below; each `expectedMgdl` is
/// `applyIntegratedCalibration(display / 18, t, anchors) * 18`. All references
/// are synthetic. Times are fixed so the vectors do not depend on the clock.
final class SibionicsCalibrationTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private var day: TimeInterval { 86_400 }

    private struct Vector {
        let name: String
        let displayMgdl: Float
        let expectedMgdl: Float
        let anchors: [SibionicsCalibrationAnchor]
    }

    private func anchor(_ sensor: Float, _ reference: Float, _ offsetDays: Double) -> SibionicsCalibrationAnchor {
        SibionicsCalibrationAnchor(
            date: now.addingTimeInterval(-offsetDays * day),
            referenceMgdl: reference,
            sensorMgdl: sensor
        )
    }

    private var vectors: [Vector] {
        [
            Vector(
                name: "no anchors",
                displayMgdl: 147.6,
                expectedMgdl: 147.6,
                anchors: []
            ),
            Vector(
                name: "one fresh anchor",
                displayMgdl: 147.6,
                expectedMgdl: 131.36401,
                anchors: [anchor(147.6, 127.8, 0)]
            ),
            Vector(
                name: "one anchor one day old",
                displayMgdl: 147.6,
                expectedMgdl: 134.3071,
                anchors: [anchor(147.6, 127.8, 1)]
            ),
            Vector(
                name: "one anchor thirty days old",
                displayMgdl: 147.6,
                expectedMgdl: 147.55978,
                anchors: [anchor(147.6, 127.8, 30)]
            ),
            Vector(
                name: "two anchors, same direction",
                displayMgdl: 147.6,
                expectedMgdl: 137.89464,
                anchors: [anchor(147.6, 127.8, 1), anchor(108.0, 100.8, 2)]
            ),
            Vector(
                name: "two anchors, spread",
                displayMgdl: 147.6,
                expectedMgdl: 141.99164,
                anchors: [anchor(90.0, 79.2, 1), anchor(180.0, 171.0, 2)]
            ),
            Vector(
                name: "three anchors",
                displayMgdl: 147.6,
                expectedMgdl: 141.57025,
                anchors: [
                    anchor(90.0, 79.2, 3),
                    anchor(126.0, 117.0, 2),
                    anchor(180.0, 171.0, 1),
                ]
            ),
            Vector(
                name: "anchors older than the wear",
                displayMgdl: 147.6,
                expectedMgdl: 147.58304,
                anchors: [anchor(90.0, 79.2, 40), anchor(180.0, 171.0, 30)]
            ),
            Vector(
                name: "correction clamped at three mmol/L",
                displayMgdl: 147.6,
                expectedMgdl: 191.88002,
                anchors: [anchor(147.6, 360.0, 0)]
            ),
            Vector(
                name: "low display value",
                displayMgdl: 72.0,
                expectedMgdl: 94.14,
                anchors: [anchor(72.0, 99.0, 0)]
            ),
            Vector(
                name: "anchor in the future is ignored",
                displayMgdl: 147.6,
                expectedMgdl: 147.6,
                anchors: [anchor(147.6, 127.8, -2.0 / 1_440.0)]
            ),
            Vector(
                name: "reference above the display value",
                displayMgdl: 147.6,
                expectedMgdl: 178.268,
                anchors: [anchor(147.6, 185.0, 0)]
            ),
        ]
    }

    func testMatchesKotlinIntegratedCalibrationVectors() {
        for vector in vectors {
            let calibration = SibionicsCalibration(anchors: vector.anchors)
            let actual = calibration.corrected(displayMgdl: vector.displayMgdl, at: now)
            XCTAssertEqual(
                actual,
                vector.expectedMgdl,
                accuracy: 2e-4,
                "\(vector.name): expected the Kotlin value"
            )
        }
    }

    /// The four cases the port was asked to prove, named so a failure says
    /// which one broke.
    func testNoAnchorsKeepTheKotlinOutput() throws {
        try assertVector("no anchors")
    }

    func testOneAnchorMatchesKotlin() throws {
        try assertVector("one fresh anchor")
        try assertVector("one anchor one day old")
    }

    func testTwoAnchorsBlendMatchesKotlin() throws {
        try assertVector("two anchors, same direction")
        try assertVector("two anchors, spread")
        try assertVector("three anchors")
    }

    func testAnchorOlderThanTheWearMatchesKotlin() throws {
        try assertVector("anchors older than the wear")
        try assertVector("one anchor thirty days old")
    }

    private func assertVector(_ name: String) throws {
        let vector = try XCTUnwrap(vectors.first { $0.name == name })
        let calibration = SibionicsCalibration(anchors: vector.anchors)
        XCTAssertEqual(
            calibration.corrected(displayMgdl: vector.displayMgdl, at: now),
            vector.expectedMgdl,
            accuracy: 2e-4,
            name
        )
    }

    func testCorrectionIsCorrectedMinusDisplay() {
        for vector in vectors {
            let calibration = SibionicsCalibration(anchors: vector.anchors)
            let correction = calibration.correction(
                displayMgdl: vector.displayMgdl,
                at: now
            )
            let corrected = calibration.corrected(
                displayMgdl: vector.displayMgdl,
                at: now
            )
            XCTAssertEqual(corrected, vector.displayMgdl + correction, accuracy: 1e-4)
        }
    }

    func testEmptyCalibrationIsByteIdentical() {
        let calibration = SibionicsCalibration.none
        XCTAssertTrue(calibration.isEmpty)
        XCTAssertNil(calibration.newestAnchor)
        XCTAssertNil(calibration.baselineMgdl)
        XCTAssertNil(calibration.baselineOffsetMgdl)

        for value: Float in [39, 72, 147.6, 300.4, 500] {
            let corrected = calibration.corrected(displayMgdl: value, at: now)
            XCTAssertEqual(corrected.bitPattern, value.bitPattern)
            XCTAssertEqual(calibration.correction(displayMgdl: value, at: now), 0)
        }
    }

    func testNonFiniteDisplayIsReturnedUnchanged() {
        let calibration = SibionicsCalibration(anchors: [anchor(147.6, 127.8, 0)])
        for value: Float in [.nan, .infinity, -.infinity, 0, -1] {
            let corrected = calibration.corrected(displayMgdl: value, at: now)
            XCTAssertEqual(corrected.bitPattern, value.bitPattern)
        }
    }

    func testBaselineDescribesTheNewestAnchor() throws {
        let calibration = SibionicsCalibration(anchors: [
            anchor(147.6, 127.8, 2),
            anchor(120.0, 100.2, 1),
        ])
        XCTAssertEqual(try XCTUnwrap(calibration.baselineMgdl), 120.0)
        // Kotlin: applyIntegratedCalibration(120/18, t, anchors) * 18, at "now"
        // and at the newest anchor's own minute.
        let offset = try XCTUnwrap(calibration.baselineOffsetMgdl)
        XCTAssertEqual(offset, -11.832147, accuracy: 2e-4)
        XCTAssertEqual(
            calibration.corrected(displayMgdl: 120.0, at: now),
            110.312645,
            accuracy: 2e-4
        )
        XCTAssertEqual(
            calibration.corrected(displayMgdl: 120.0, at: now.addingTimeInterval(-day)),
            108.16785,
            accuracy: 2e-4
        )
    }

    func testOutOfRangeAnchorsAreIgnored() {
        let calibration = SibionicsCalibration(anchors: [
            SibionicsCalibrationAnchor(
                date: now,
                referenceMgdl: 800,
                sensorMgdl: 147.6
            ),
            SibionicsCalibrationAnchor(
                date: now,
                referenceMgdl: 127.8,
                sensorMgdl: 700
            ),
        ])
        XCTAssertEqual(calibration.corrected(displayMgdl: 147.6, at: now), 147.6)
    }

    func testCalibrationRoundTripsThroughJSON() throws {
        let calibration = SibionicsCalibration(anchors: [
            anchor(147.6, 127.8, 1),
            anchor(147.6, 121.8, 2),
        ])
        let data = try JSONEncoder().encode(calibration)
        let decoded = try JSONDecoder().decode(SibionicsCalibration.self, from: data)
        XCTAssertEqual(decoded, calibration)
    }

    // MARK: - Pipeline

    private static let startupTrace: [(index: Int, raw: Float, temp: Float)] = [
        (1, 5.6, 24.8), (2, 5.5, 24.7), (3, 6.9, 24.5), (4, 7.7, 24.4),
        (5, 7.9, 24.4), (6, 8.0, 24.3), (7, 8.6, 24.2), (8, 8.9, 24.1),
        (9, 8.9, 24.0), (10, 8.9, 24.0),
    ]

    func testPipelineAppliesAnchorsToTheDisplayValue() throws {
        func reading(_ index: Int, _ raw: Float, _ temp: Float) -> SibionicsReading {
            SibionicsReading(
                index: index,
                rawMmol: raw,
                temperatureC: temp,
                impedance: 0,
                eventTime: now.addingTimeInterval(Double(index) * 60),
                isCadence: index % 5 == 0
            )
        }

        let plain = SibionicsStockPipeline(
            sensorID: "calibration-plain",
            variant: .eu,
            sensitivity: 1.44
        )
        let calibrated = SibionicsStockPipeline(
            sensorID: "calibration-anchored",
            variant: .eu,
            sensitivity: 1.44
        )
        calibrated.setCalibration(SibionicsCalibration.none)

        var plainValues: [Float] = []
        for row in Self.startupTrace {
            if let value = plain.process(reading(row.index, row.raw, row.temp)) {
                plainValues.append(value)
            }
        }
        let display = try XCTUnwrap(plainValues.last)
        let lastDate = now.addingTimeInterval(Double(Self.startupTrace.count) * 60)
        XCTAssertEqual(display, 11.5 * 18.0, accuracy: 0.01)

        let anchor = SibionicsCalibrationAnchor(
            date: lastDate,
            referenceMgdl: 190,
            sensorMgdl: display
        )
        calibrated.setCalibration(SibionicsCalibration(anchors: [anchor]))

        var calibratedValues: [Float] = []
        for row in Self.startupTrace {
            if let value = calibrated.process(reading(row.index, row.raw, row.temp)) {
                calibratedValues.append(value)
            }
        }
        let expected = SibionicsCalibration(anchors: [anchor])
            .corrected(displayMgdl: display, at: lastDate)
        XCTAssertEqual(try XCTUnwrap(calibratedValues.last), expected)
        XCTAssertLessThan(try XCTUnwrap(calibratedValues.last), display)
        XCTAssertEqual(
            try XCTUnwrap(calibrated.latestObservation).referenceOffsetMgdl,
            expected - display,
            accuracy: 1e-4
        )
    }

    func testPipelineWithoutAnchorsKeepsTheExistingOutput() throws {
        func run(_ variant: SibionicsVariant, _ sensitivity: Float) -> [Float] {
            let pipeline = SibionicsStockPipeline(
                sensorID: "calibration-identical",
                variant: variant,
                sensitivity: sensitivity
            )
            return Self.startupTrace.compactMap { row in
                pipeline.process(
                    SibionicsReading(
                        index: row.index,
                        rawMmol: row.raw,
                        temperatureC: row.temp,
                        impedance: 0,
                        eventTime: now.addingTimeInterval(Double(row.index) * 60),
                        isCadence: row.index % 5 == 0
                    )
                )
            }
        }

        // The same trace with the default (empty) calibration must be exactly
        // what the pipeline produced before the reference layer existed.
        let v116 = run(.eu, 1.44)
        XCTAssertEqual(try XCTUnwrap(v116.last), 11.5 * 18.0, accuracy: 0.01)
        let v115 = run(.chinese, 1.44)
        XCTAssertEqual(try XCTUnwrap(v115.last), 10.3 * 18.0, accuracy: 0.01)
    }

    func testDisplayValueNearestResolvesAReferenceMinute() throws {
        let pipeline = SibionicsStockPipeline(
            sensorID: "calibration-nearest",
            variant: .eu,
            sensitivity: 1.44
        )
        var last: Float?
        for row in Self.startupTrace {
            last = pipeline.process(
                SibionicsReading(
                    index: row.index,
                    rawMmol: row.raw,
                    temperatureC: row.temp,
                    impedance: 0,
                    eventTime: now.addingTimeInterval(Double(row.index) * 60),
                    isCadence: row.index % 5 == 0
                )
            )
        }
        let tenth = now.addingTimeInterval(10 * 60)
        XCTAssertEqual(
            try XCTUnwrap(pipeline.displayMgdl(nearest: tenth.addingTimeInterval(90))),
            last
        )
        XCTAssertNil(pipeline.displayMgdl(nearest: tenth.addingTimeInterval(3600)))
    }
}
