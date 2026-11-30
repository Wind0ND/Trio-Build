import XCTest
@testable import SibionicsCore

/// The sensor type is decided at setup. These tests pin the directions of that
/// rule: the setup record outranks any per-sensor cache, and only an explicit
/// user choice may replace a recorded variant.
final class SibionicsVariantLockTests: XCTestCase {
    func testRecordWinsOverCache() {
        XCTAssertEqual(
            SibionicsVariantLock.lockedVariant(record: .sibionics2, cached: .eu),
            .sibionics2
        )
        XCTAssertEqual(
            SibionicsVariantLock.lockedVariant(record: .gs3, cached: .chinese),
            .gs3
        )
        XCTAssertEqual(
            SibionicsVariantLock.lockedVariant(record: .chinese, cached: .hematonix),
            .chinese
        )
    }

    func testCacheIsUsedWhenRecordMissing() {
        XCTAssertEqual(
            SibionicsVariantLock.lockedVariant(record: nil, cached: .hematonix),
            .hematonix
        )
        XCTAssertEqual(
            SibionicsVariantLock.lockedVariant(record: nil, cached: .sibionics2),
            .sibionics2
        )
        // Kotlin's `?:` chain ends at EU, so no record and no cache is EU.
        XCTAssertEqual(SibionicsVariantLock.lockedVariant(record: nil, cached: nil), .eu)
    }

    func testUserChoiceMayChangeVariant() {
        XCTAssertEqual(
            SibionicsVariantLock.variantForWrite(
                existing: .eu, requested: .sibionics2, isUserChoice: true
            ),
            .sibionics2
        )
        XCTAssertEqual(
            SibionicsVariantLock.variantForWrite(
                existing: .sibionics2, requested: .eu, isUserChoice: true
            ),
            .eu
        )
    }

    func testNonUserWriteInheritsRecordedVariant() {
        XCTAssertEqual(
            SibionicsVariantLock.variantForWrite(
                existing: .sibionics2, requested: .eu, isUserChoice: false
            ),
            .sibionics2
        )
        XCTAssertEqual(
            SibionicsVariantLock.variantForWrite(
                existing: .hematonix, requested: .gs3, isUserChoice: false
            ),
            .hematonix
        )
        // Nothing recorded yet: the requested variant is all there is to write.
        XCTAssertEqual(
            SibionicsVariantLock.variantForWrite(
                existing: nil, requested: .gs3, isUserChoice: false
            ),
            .gs3
        )
    }

    func testFallbackKeyOrderMatchesKotlin() {
        XCTAssertEqual(
            SibionicsVariantLock.defaultKeyOrder,
            [.eu, .hematonix, .sibionics2, .gs3]
        )
    }
}
