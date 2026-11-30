import XCTest
@testable import SibionicsCore

/// Behavioural smoke coverage for the two hand-written vendor cores.
///
/// The expected numbers are the Kotlin reference implementation's own output for
/// this scrubbed 40-sample trace (`SibionicsExactV115GCore.process` /
/// `SibionicsExactV116ACore.process`, sensitivity 1.27). They exercise the
/// correction refresh, the temperature filter, deconvolution and rounding, so a
/// mistranslated `Float` truncation or wrapping operator shows up here.
final class GeneratedCoreSmokeTests: XCTestCase {
    private static let raws: [Float] = [
        12.0, 12.4, 11.8, 12.2, 12.6, 13.0, 12.7, 12.1, 11.5, 11.9,
        12.3, 12.8, 13.4, 13.1, 12.5, 12.0, 11.6, 11.2, 10.8, 11.0,
        11.4, 11.9, 12.5, 13.1, 13.7, 14.2, 14.0, 13.6, 13.0, 12.4,
        12.0, 11.7, 11.5, 11.8, 12.2, 12.6, 13.0, 13.4, 13.8, 14.1,
    ]

    private static let temperatures: [Float] = [
        32.0, 32.2, 32.4, 32.6, 32.8, 33.0, 33.2, 33.4, 33.6, 33.8,
        34.0, 33.8, 33.6, 33.4, 33.2, 33.0, 32.8, 32.6, 32.4, 32.2,
        32.0, 31.8, 31.6, 31.4, 31.2, 31.0, 31.2, 31.4, 31.6, 31.8,
        32.0, 32.2, 32.4, 32.6, 32.8, 33.0, 33.2, 33.4, 33.6, 33.8,
    ]

    func testV115GCoreMatchesKotlinReferenceValues() {
        let core = SibionicsExactV115GCore(1.27)
        let outputs = Self.raws.indices.map { offset in
            core.process(Self.raws[offset], Self.temperatures[offset], Int32(offset + 1))
        }

        for index in 1..<5 {
            XCTAssertNil(outputs[index - 1], "V115G publishes only on the five-sample stage (index \(index))")
        }
        let expected: [Float] = [14.1, 9.5, 9.5, 7.8, 9.9, 10.3, 8.9, 9.9]
        for (offset, value) in expected.enumerated() {
            let index = (offset + 1) * 5
            XCTAssertEqual(outputs[index - 1], value, "V115G index \(index)")
        }
        // Index 21 is between stages: nil, not a stale five-minute hold.
        XCTAssertNil(outputs[20])

        guard let observation = core.latestSensorObservation else {
            return XCTFail("V115G should publish a sensor observation after the first stage")
        }
        XCTAssertEqual(observation.family, 115)
        XCTAssertEqual(observation.factorySensitivity, 1.5)
        XCTAssertEqual(observation.activeSensitivity, 1.5)
        XCTAssertTrue(observation.isUsable)
    }

    func testV116ACoreMatchesKotlinReferenceValues() {
        let core = SibionicsExactV116ACore(1.27)
        let outputs = Self.raws.indices.map { offset in
            core.process(Self.raws[offset], Self.temperatures[offset], Int32(offset + 1))
        }

        let expected: [Float] = [13.8, 12.3, 12.1, 9.9, 12.5, 13.0, 11.3, 12.5]
        for (offset, value) in expected.enumerated() {
            let index = (offset + 1) * 5
            XCTAssertEqual(outputs[index - 1], value, "V116A index \(index)")
        }
        XCTAssertNil(outputs[20])

        guard let observation = core.latestSensorObservation else {
            return XCTFail("V116A should publish a sensor observation after the first stage")
        }
        XCTAssertEqual(observation.family, 116)
        XCTAssertTrue(observation.isUsable)
    }

    func testV115GSnapshotResumesIdentically() {
        let core = SibionicsExactV115GCore(1.27)
        for offset in 0..<20 {
            _ = core.process(Self.raws[offset], Self.temperatures[offset], Int32(offset + 1))
        }
        let snapshot = core.snapshot()
        XCTAssertEqual(snapshot.count, 2869)

        let tail = (20..<40).map { offset in
            core.process(Self.raws[offset], Self.temperatures[offset], Int32(offset + 1))
        }

        let restored = SibionicsExactV115GCore(1.27)
        XCTAssertTrue(restored.restore(snapshot))
        let resumed = (20..<40).map { offset in
            restored.process(Self.raws[offset], Self.temperatures[offset], Int32(offset + 1))
        }
        XCTAssertEqual(resumed, tail)
        XCTAssertEqual(restored.snapshot().bytes, core.snapshot().bytes)
    }

    func testV116ASnapshotResumesIdentically() {
        let core = SibionicsExactV116ACore(1.27)
        for offset in 0..<20 {
            _ = core.process(Self.raws[offset], Self.temperatures[offset], Int32(offset + 1))
        }
        let snapshot = core.snapshot()
        XCTAssertEqual(snapshot.count, 2504)

        let tail = (20..<40).map { offset in
            core.process(Self.raws[offset], Self.temperatures[offset], Int32(offset + 1))
        }

        let restored = SibionicsExactV116ACore(1.27)
        XCTAssertTrue(restored.restore(snapshot))
        let resumed = (20..<40).map { offset in
            restored.process(Self.raws[offset], Self.temperatures[offset], Int32(offset + 1))
        }
        XCTAssertEqual(resumed, tail)
        XCTAssertEqual(restored.snapshot().bytes, core.snapshot().bytes)
    }

    func testSnapshotRejectsWrongIdentity() {
        let core = SibionicsExactV115GCore(1.27)
        _ = core.process(12.0, 32.0, 5)
        let snapshot = core.snapshot()

        let other = SibionicsExactV115GCore(1.4)
        XCTAssertFalse(other.restore(snapshot))
        XCTAssertFalse(other.restore(nil))
    }

    func testSnapshotPrefixMatchesJavaDataOutputStreamLayout() {
        // Java DataOutputStream writes big-endian: magic "SIB3", version 3,
        // decodedSensitivity 1.27 (0x3FA28F5C), then the initial operating
        // sensitivity 1.27 * 0.92 = 1.1684 (0x3F958E22).
        let core = SibionicsExactV115GCore(1.27)
        let prefix = Array(core.snapshot().bytes.prefix(16))
        XCTAssertEqual(
            prefix,
            [
                0x53, 0x49, 0x42, 0x33,
                0x00, 0x00, 0x00, 0x03,
                0x3F, 0xA2, 0x8F, 0x5C,
                0x3F, 0x95, 0x8E, 0x22,
            ]
        )
    }

    func testV115GCoreRejectsATruncatedSnapshotWithoutTrapping() {
        let core = SibionicsExactV115GCore(1.27)
        for offset in 0..<20 {
            _ = core.process(Self.raws[offset], Self.temperatures[offset], Int32(offset + 1))
        }
        let snapshot = core.snapshot()

        // Valid magic/version/sensitivity, then no body at all: every field read
        // underflows and the clip-size guard returns false.
        let headerOnly = ByteBuffer(Array(snapshot.bytes.prefix(16)))
        XCTAssertFalse(SibionicsExactV115GCore(1.27).restore(headerOnly))

        // A complete header and clip-size, then a short clip body: readFully must
        // underflow into the available() sentinel, not index past the array.
        let shortBody = ByteBuffer(Array(snapshot.bytes.dropLast(10)))
        XCTAssertFalse(SibionicsExactV115GCore(1.27).restore(shortBody))
    }
}
