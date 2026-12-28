import XCTest
@testable import SibionicsCore

/// Smoke coverage for the machine-translated V115G clip core. This asserts that
/// the generated entry point exists, that the recovered context seeding is wired
/// into the pipeline, and that the versioned snapshot round-trips. Numeric parity
/// against the Kotlin driver is a separate, later test task.
final class GeneratedClipSmokeTests: XCTestCase {
    func testGeneratedClipIsCallable() {
        let clip = SibionicsExactV115GClip()
        XCTAssertFalse(clip.snapshot().isEmpty)

        // `initClipContext` seeds both clipping sensitivities with 1.5 and leaves
        // the unseeded slots at zero; reading them back proves Ptr aliasing works.
        XCTAssertEqual(clip.initialSensitivity, 1.5)
        XCTAssertEqual(clip.activeSensitivity, 1.5)
        XCTAssertEqual(clip.compensationSize, 0)
        XCTAssertEqual(clip.calibrationBaseline, 0)

        let state = clip.update(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        XCTAssertTrue(state.activeSensitivity.isFinite)
        XCTAssertTrue(state.initialSensitivity.isFinite)
        XCTAssertTrue(state.compensationSize.isFinite)
        XCTAssertTrue(state.calibrationBaseline.isFinite)

        XCTAssertEqual(clip.snapshot().count, 0x4e4 + 0x400 + 0x4c + 20)
    }

    func testGeneratedClipSnapshotRoundTrips() {
        let clip = SibionicsExactV115GClip()
        _ = clip.update(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11)
        let snapshot = clip.snapshot()

        let restored = SibionicsExactV115GClip()
        XCTAssertTrue(restored.restore(snapshot))
        XCTAssertEqual(restored.snapshot().bytes, snapshot.bytes)

        XCTAssertEqual(restored.initialSensitivity, clip.initialSensitivity)
        XCTAssertEqual(restored.calibrationBaseline, clip.calibrationBaseline)
    }
}
