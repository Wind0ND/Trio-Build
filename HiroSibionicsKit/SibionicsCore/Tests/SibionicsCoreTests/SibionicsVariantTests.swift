import XCTest
@testable import SibionicsCore

/// Values copied verbatim from `SibionicsConstants.kt` (`Variant` and the
/// lifetime constants). The Kotlin file, not the TrioSensorKit port, is the
/// source of truth for all five variants.
final class SibionicsVariantTests: XCTestCase {
    func testHiroSupportsOnlyDocumentedLegacyModels() {
        XCTAssertEqual(SibionicsVariant.supportedVariants, [.eu, .hematonix, .chinese, .sibionics2])
        XCTAssertFalse(SibionicsVariant.gs3.isSupportedByHiro)
        XCTAssertTrue(SibionicsVariant.sibionics2.isSupportedByHiro)
    }

    func testVariantIDsMatchKotlin() {
        XCTAssertEqual(
            SibionicsVariant.allCases.map(\.rawValue),
            ["eu", "hematonix", "chinese", "sibionics2", "gs3"]
        )
        XCTAssertEqual(
            SibionicsVariant.allCases.map { SibionicsVariant.fromID($0.rawValue) },
            SibionicsVariant.allCases
        )
        XCTAssertEqual([SibionicsVariant.fromID(nil), SibionicsVariant.fromID("unknown")], [.eu, .eu])
    }

    func testRegistrationKeysAreDistinct() {
        let keys = SibionicsVariant.allCases.map(\.registrationKeyHex)
        XCTAssertEqual(Set(keys).count, 5)
        XCTAssertFalse(keys.contains(where: \.isEmpty))
    }

    func testAlgorithmFamilyPerVariant() {
        XCTAssertEqual(
            SibionicsVariant.allCases.filter(\.usesV116A),
            [.eu, .hematonix, .sibionics2]
        )
    }

    func testLifetimes() {
        let day: TimeInterval = 24 * 60 * 60
        let extended: TimeInterval = 572 * 60 * 60 - 19 * 60
        XCTAssertEqual(SibionicsVariant.sibionics2.officialLifetime, 22 * day)
        XCTAssertEqual(SibionicsVariant.sibionics2.expectedLifetime, 23 * day)
        XCTAssertEqual(SibionicsVariant.gs3.expectedLifetime, 14 * day + 36 * 60 * 60)
        XCTAssertEqual(
            [SibionicsVariant.eu, .hematonix, .chinese].map(\.expectedLifetime),
            [extended, extended, extended]
        )
        XCTAssertEqual(SibionicsVariant.eu.officialLifetime, 14 * day)
    }

    func testChineseIsTheOnlyProbeFirstVariant() {
        XCTAssertEqual(SibionicsVariant.allCases.filter(\.prefersChineseProbe), [.chinese])
    }

    func testVariantIsExperimentalUntilHardwareVerified() {
        XCTAssertFalse(SibionicsVariant.allCases.contains(where: \.isHardwareVerified))
    }
}
