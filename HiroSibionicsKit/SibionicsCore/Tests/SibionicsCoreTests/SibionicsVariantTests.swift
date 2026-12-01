import XCTest
@testable import SibionicsCore

/// Values copied verbatim from `SibionicsConstants.kt` (`Variant` and the
/// lifetime constants). The Kotlin file, not the TrioSensorKit port, is the
/// source of truth for all five variants.
final class SibionicsVariantTests: XCTestCase {
    func testGS1WearDeadlineWakesAtSelectedBoundaryOnly() {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let day: TimeInterval = 24 * 3600
        for enabled in [false, true] {
            let lifetime = SibionicsGS1WearExtension.lifetime(for: .chinese, enabled: enabled)
            let deadline = start.addingTimeInterval(lifetime)
            XCTAssertEqual(SibionicsGS1WearExtension.nextWearDeadline(variant: .chinese, start: start,
                enabled: enabled, now: deadline.addingTimeInterval(-1)), deadline)
            XCTAssertNil(SibionicsGS1WearExtension.nextWearDeadline(variant: .chinese, start: start,
                enabled: enabled, now: deadline))
        }
        XCTAssertEqual(SibionicsGS1WearExtension.nextWearDeadline(variant: .eu, start: start,
            enabled: true, now: start.addingTimeInterval(15 * day)), start.addingTimeInterval(23 * day + 19 * 3600 + 41 * 60))
        XCTAssertNil(SibionicsGS1WearExtension.nextWearDeadline(variant: .eu, start: start,
            enabled: false, now: start.addingTimeInterval(15 * day)))
        XCTAssertNil(SibionicsGS1WearExtension.nextWearDeadline(variant: .eu, start: nil, enabled: true, now: start))
        XCTAssertNil(SibionicsGS1WearExtension.nextWearDeadline(variant: .sibionics2, start: start, enabled: true, now: start))
    }

    func testGS1WearPreferenceDefaultsOffAndSurvivesReload() throws {
        let suite = "gs1-wear-tests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertFalse(SibionicsGS1WearExtension.isEnabled(in: defaults))
        defaults.set(true, forKey: SibionicsGS1WearExtension.enabledKey)
        XCTAssertTrue(SibionicsGS1WearExtension.isEnabled(in: try XCTUnwrap(UserDefaults(suiteName: suite))))
        defaults.set(false, forKey: SibionicsGS1WearExtension.enabledKey)
        XCTAssertFalse(SibionicsGS1WearExtension.isEnabled(in: defaults))
    }

    func testGS1ExtensionUsesBoundedSoftwareWindowOnly() {
        let day: TimeInterval = 24 * 60 * 60
        for variant in [SibionicsVariant.eu, .hematonix, .chinese] {
            XCTAssertTrue(SibionicsGS1WearExtension.applies(to: variant))
            XCTAssertEqual(SibionicsGS1WearExtension.lifetime(for: variant, enabled: false), 14 * day)
            XCTAssertEqual(SibionicsGS1WearExtension.lifetime(for: variant, enabled: true), 23 * day + 19 * 3600 + 41 * 60)
        }
        for variant in [SibionicsVariant.sibionics2, .gs3] {
            XCTAssertFalse(SibionicsGS1WearExtension.applies(to: variant))
            for enabled in [false, true] {
                XCTAssertEqual(SibionicsGS1WearExtension.lifetime(for: variant, enabled: enabled), variant.expectedLifetime)
            }
        }
    }

    func testGS1PublicationRequiresOptInAndFreshReadingWithinSelectedWear() {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let day: TimeInterval = 24 * 60 * 60
        func allows(age: TimeInterval, enabled: Bool, readingAge: TimeInterval = 0) -> Bool {
            let now = start.addingTimeInterval(age)
            return SibionicsGS1WearExtension.permitsPublication(
                variant: .chinese, start: start, enabled: enabled,
                eventTime: now.addingTimeInterval(-readingAge), now: now, maximumAge: 15 * 60
            )
        }
        XCTAssertTrue(allows(age: 14 * day - 1, enabled: false))
        XCTAssertFalse(allows(age: 14 * day, enabled: false))
        XCTAssertFalse(allows(age: 15 * day, enabled: false))
        XCTAssertTrue(allows(age: 15 * day, enabled: true))
        let cap: TimeInterval = 23 * day + 19 * 3600 + 41 * 60
        XCTAssertTrue(allows(age: cap - 1, enabled: true))
        XCTAssertFalse(allows(age: cap, enabled: true))
        XCTAssertFalse(allows(age: 24 * day, enabled: true))
        XCTAssertTrue(allows(age: 15 * day, enabled: true, readingAge: 15 * 60))
        XCTAssertFalse(allows(age: 15 * day, enabled: true, readingAge: 15 * 60 + 1))
        XCTAssertFalse(allows(age: 15 * day, enabled: true, readingAge: -1))
    }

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
