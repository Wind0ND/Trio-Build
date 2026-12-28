import XCTest
@testable import SibionicsCore

/// Expectations are ported from `SibionicsSensitivity` in `SibionicsProtocol.kt`.
/// Every code below is synthetic.
final class SibionicsSensitivityTests: XCTestCase {
    private enum Fixture {
        static let shortCode = "ABCDBTTP"
        static let probe117 = "U7EN2CNF41GN67"
        static let probe205 = "U7ENQDMF41GN5V"
        static let corruptProbe = "V7EN2CNF41GN67"
    }

    func testShortCodeTokenDecodes() {
        XCTAssertEqual(SibionicsSensitivity.tryDecode(Fixture.shortCode), 0.95)
        XCTAssertEqual(SibionicsSensitivity.tryDecode("BTTP"), 0.95)
        XCTAssertEqual(SibionicsSensitivity.tryDecode("1270"), 1.27)
        XCTAssertEqual(SibionicsSensitivity.tryDecode("1234"), 1.234)
        XCTAssertNil(SibionicsSensitivity.tryDecode(nil))
        XCTAssertNil(SibionicsSensitivity.tryDecode("AB"))
        XCTAssertNil(SibionicsSensitivity.tryDecode("ABCD"))
        XCTAssertNil(SibionicsSensitivity.tryDecode("0079"))
    }

    func testLeadingPlusTokenMatchesKotlin() {
        // `decodedDigits` builds three characters and hands them to `toIntOrNull`,
        // which accepts a leading `+`: PB0D decodes to "+83" => 83 => 0.83.
        // A digit-only gate rejects it, which is the 91-of-1,679,616 divergence.
        XCTAssertEqual(SibionicsSensitivity.tryDecode("PB0D"), 0.83)
        XCTAssertEqual(SibionicsSensitivity.tryDecode("AS2T"), 0.82)
    }

    func testSensitivityForPrefersProbeCodeOnSibionics2() {
        XCTAssertEqual(
            SibionicsSensitivity.sensitivityFor(
                shortCode: Fixture.shortCode,
                variant: .sibionics2,
                probeCode: Fixture.probe205
            ),
            2.05
        )
        XCTAssertEqual(
            SibionicsSensitivity.sensitivityFor(
                shortCode: Fixture.shortCode,
                variant: .sibionics2,
                probeCode: Fixture.probe117
            ),
            1.17
        )
        // The probe code is a Sibionics 2 input only.
        XCTAssertEqual(
            SibionicsSensitivity.sensitivityFor(
                shortCode: Fixture.shortCode,
                variant: .eu,
                probeCode: Fixture.probe205
            ),
            0.95
        )
        // A corrupt probe code falls through to the short code.
        XCTAssertEqual(
            SibionicsSensitivity.sensitivityFor(
                shortCode: Fixture.shortCode,
                variant: .sibionics2,
                probeCode: Fixture.corruptProbe
            ),
            0.95
        )
    }

    func testSensitivityForFallsBackToVariantShortCode() {
        XCTAssertEqual(SibionicsSensitivity.sensitivityFor(shortCode: nil, variant: .eu), 1.58)
        XCTAssertEqual(SibionicsSensitivity.sensitivityFor(shortCode: "AB", variant: .hematonix), 1.47)
        XCTAssertEqual(SibionicsSensitivity.sensitivityFor(shortCode: nil, variant: .sibionics2), 1.44)
        XCTAssertEqual(SibionicsSensitivity.sensitivityFor(shortCode: nil, variant: .gs3), 1.47)
    }

    func testSensitivityForDefaultsTo1_27() {
        // Every shipped fallback token decodes, and the Chinese fallback (802J)
        // decodes to 1.27 itself, so the literal default is shadowed on this
        // variant table. This pins the deepest reachable step of the Kotlin chain.
        XCTAssertEqual(SibionicsSensitivity.sensitivityFor(shortCode: nil, variant: .chinese), 1.27)
        XCTAssertEqual(SibionicsSensitivity.minSensitivity, 0.8)
        XCTAssertEqual(SibionicsSensitivity.maxSensitivity, 2.5)
        XCTAssertTrue(SibionicsSensitivity.isSupported(0.8))
        XCTAssertTrue(SibionicsSensitivity.isSupported(2.5))
        XCTAssertFalse(SibionicsSensitivity.isSupported(0.79))
        XCTAssertFalse(SibionicsSensitivity.isSupported(2.51))
        XCTAssertFalse(SibionicsSensitivity.isSupported(.infinity))
        XCTAssertFalse(SibionicsSensitivity.isSupported(.nan))
    }

    func testDeriveShortCodeUsesSensitivityPrefixAndPadding() {
        XCTAssertEqual(
            SibionicsSensitivity.deriveShortCode(source: "ABCDBTTPXYZ", fallback: "YMWD016F"),
            "ABCDBTTP"
        )
        XCTAssertEqual(
            SibionicsSensitivity.deriveShortCode(source: "AB12CD34EF", fallback: "YMWD016F"),
            "0AB12CD3"
        )
        XCTAssertEqual(
            SibionicsSensitivity.deriveShortCode(source: "LT4TEST0001", fallback: "YMWD016F"),
            "0001LT4T"
        )
        XCTAssertEqual(
            SibionicsSensitivity.deriveShortCode(source: nil, fallback: "YMWD016F"),
            "YMWD016F"
        )
        // The eight-character prefix decodes only through the leading-plus rule.
        XCTAssertEqual(
            SibionicsSensitivity.deriveShortCode(source: "ZZZZPB0D", fallback: "YMWD016F"),
            "ZZZZPB0D"
        )
    }

    func testQRIdentityShortCodeComesFromSharedDerivation() {
        // R17 moved the decoder out of SibionicsQR; identity must not change for
        // names that already decoded, and must now follow the Kotlin for names
        // whose prefix decodes only through a leading-plus token.
        for raw in ["ZZZZPB0D", "LT4TEST0001", "1234567890"] {
            let identity = SibionicsQR.identity(raw: raw, variant: .eu, bleName: "")
            XCTAssertEqual(
                identity?.shortCode,
                SibionicsSensitivity.deriveShortCode(
                    source: raw,
                    fallback: SibionicsVariant.eu.fallbackShortCode
                ),
                raw
            )
        }

        XCTAssertEqual(SibionicsQR.identity(raw: "ZZZZPB0D", variant: .eu, bleName: "")?.shortCode, "ZZZZPB0D")
        XCTAssertEqual(SibionicsQR.identity(raw: "LT4TEST0001", variant: .eu, bleName: "")?.shortCode, "0001LT4T")
        XCTAssertEqual(SibionicsQR.identity(raw: "1234567890", variant: .eu, bleName: "")?.shortCode, "01234567")
    }
}
