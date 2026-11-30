import XCTest
@testable import SibionicsCore

/// Expectations are computed with the rules in `SibionicsRegistry.kt`:
/// `supportedQrMatch` (GTIN prefix + check digit), `deriveNativeQrName`,
/// `deriveGs1V120CalibrationSerial` and `SibionicsSensitivity.deriveShortCode`.
/// Every serial and code below is synthetic.
final class SibionicsIdentityTests: XCTestCase {
    private enum Fixture {
        static let gtin = "06972831641476"
        static let batch = "LT4TEST0001"
        static let pSerial = "P1234567890ABCD1"
        static let xptCode = "XPTTEST0000001"
        static let probeCode = "ACDEFGHJKLMNPQ"
        static let separators = "\u{1D}"
    }

    private func qr(gtin: String = Fixture.gtin, batch: String = Fixture.batch, serial: String) -> String {
        "\u{1D}01\(gtin)112601011727010110\(batch)\u{1D}21\(serial)"
    }

    func testParsesGS1WithFNC1Separators() {
        let raw = qr(serial: Fixture.pSerial) + Fixture.separators
        let parsed = SibionicsQR.parse(raw)

        XCTAssertEqual(parsed?.gtin, Fixture.gtin)
        XCTAssertEqual(parsed?.batch, Fixture.batch)
        XCTAssertEqual(parsed?.serial, Fixture.pSerial)
        XCTAssertNil(parsed?.probeCode)
    }

    func testRejectsNonSiBionicsGTIN() {
        // Right shape, another product line: 0697283165.
        XCTAssertNil(SibionicsQR.parse(qr(gtin: "06972831651475", serial: Fixture.pSerial)))
        // Right prefix, wrong GTIN check digit: 06972831641477 instead of ...76.
        XCTAssertNil(SibionicsQR.parse(qr(gtin: "06972831641477", serial: Fixture.pSerial)))
        // Control: the unchanged GTIN still parses, so the two rejects are not vacuous.
        XCTAssertEqual(SibionicsQR.parse(qr(serial: Fixture.pSerial))?.gtin, Fixture.gtin)
    }

    func testShortCodeIsLastFourOfSerial() {
        // The plan title predates the Kotlin port. Kotlin derives the eleven-character
        // identity window from the sixteen-character V120 calibration serial, then takes
        // the first eight characters as the short code; the four sensitivity characters
        // read by `SibionicsSensitivity.tryDecode` are that short code's last four.
        let identity = SibionicsQR.identity(
            raw: qr(serial: Fixture.pSerial),
            variant: .sibionics2,
            bleName: ""
        )

        XCTAssertEqual(identity?.serial, "4567890ABCD")
        XCTAssertEqual(identity?.shortCode, "4567890A")
        XCTAssertEqual(identity?.shortCode.suffix(4), "890A")
    }

    func testProbeCodeIsApplicationIdentifier21ForSibionics2() {
        let probeQR = qr(serial: Fixture.probeCode)
        XCTAssertEqual(SibionicsQR.parse(probeQR)?.probeCode, Fixture.probeCode)
        XCTAssertEqual(
            SibionicsQR.identity(raw: probeQR, variant: .sibionics2, bleName: "")?.probeCode,
            Fixture.probeCode
        )

        for variant in [SibionicsVariant.eu, .hematonix, .chinese, .gs3] {
            XCTAssertNil(
                SibionicsQR.identity(raw: probeQR, variant: variant, bleName: "")?.probeCode,
                "\(variant.rawValue) must not carry a Sibionics 2 probe code"
            )
        }

        // A sixteen-character P serial is a calibration serial, not a probe code.
        let pQR = qr(serial: Fixture.pSerial)
        XCTAssertNil(SibionicsQR.parse(pQR)?.probeCode)
        XCTAssertNil(SibionicsQR.identity(raw: pQR, variant: .sibionics2, bleName: "")?.probeCode)
    }

    func testBleNameFormsAndPXPT() {
        let pQR = qr(serial: Fixture.pSerial)
        let pForm = SibionicsQR.identity(
            raw: pQR,
            variant: .sibionics2,
            bleName: "P225000000"
        )
        XCTAssertEqual(pForm?.serial, "4567890ABCD")
        XCTAssertEqual(pForm?.shortCode, "4567890A")

        // A P-form BLE name is retained as an alias: it never re-derives the QR identity.
        XCTAssertEqual(pForm, SibionicsQR.identity(raw: pQR, variant: .sibionics2, bleName: ""))
        // FNC1-stripped and ]D2/lower-case labels are the same sensor.
        XCTAssertEqual(
            SibionicsQR.identity(
                raw: pQR.replacingOccurrences(of: Fixture.separators, with: ""),
                variant: .sibionics2,
                bleName: ""
            ),
            pForm
        )
        XCTAssertEqual(
            SibionicsQR.identity(
                raw: "]d2" + pQR.lowercased(),
                variant: .sibionics2,
                bleName: ""
            ),
            pForm
        )

        // The XPT form is an application identifier (21) probe identifier, not a P serial.
        let xptForm = SibionicsQR.identity(
            raw: qr(serial: Fixture.xptCode),
            variant: .sibionics2,
            bleName: ""
        )
        XCTAssertEqual(xptForm?.serial, "TEST0000001")
        XCTAssertEqual(xptForm?.shortCode, "TEST0000")
        XCTAssertEqual(xptForm?.probeCode, Fixture.xptCode)
    }

    /// The BLE-only pairing path derives its identity from an advertised name.
    /// Pin one plausible advertisement name per family so the view model cannot
    /// silently start reviewing a different serial or short code.
    func testBleNameIdentityPinsOneNamePerFamily() {
        let fixtures: [(variant: SibionicsVariant, name: String, serial: String, shortCode: String)] = [
            (.eu, "7010N9NY80Z", "7010N9NY80Z", "7010N9NY"),
            (.hematonix, "YEZ1450H", "YEZ1450H", "YEZ1450H"),
            (.chinese, "GEPD802J", "GEPD802J", "GEPD802J"),
            (.sibionics2, "P225000000", "P225000000", "0P225000"),
            (.gs3, "GS3BATCH001", "GS3BATCH001", "GS3BATCH"),
        ]

        for fixture in fixtures {
            let identity = SibionicsQR.identity(
                raw: "",
                variant: fixture.variant,
                bleName: fixture.name
            )
            XCTAssertEqual(identity?.serial, fixture.serial, fixture.variant.rawValue)
            XCTAssertEqual(identity?.shortCode, fixture.shortCode, fixture.variant.rawValue)
            XCTAssertEqual(identity?.variant, fixture.variant)
            XCTAssertEqual(identity?.batch, "")
            // A name is all the advertisement carries: the label's probe code
            // cannot be reconstructed from it.
            XCTAssertNil(identity?.probeCode, fixture.variant.rawValue)
        }

        // Without a name there is no identity at all, which is what the
        // discovery screen reports instead of pairing a nameless advertiser.
        for variant in SibionicsVariant.allCases {
            XCTAssertNil(SibionicsQR.identity(raw: "", variant: variant, bleName: ""))
            XCTAssertNil(SibionicsQR.identity(raw: "", variant: variant, bleName: "  \u{1D} "))
        }
    }

    func testShortCodeDecodeCheckMatchesTheSensitivityFallback() {
        XCTAssertTrue(SibionicsSensitivity.decodes("ABCD1234"))
        XCTAssertTrue(SibionicsSensitivity.decodes("1234"))
        XCTAssertTrue(SibionicsSensitivity.decodes("56781234"))
        XCTAssertFalse(SibionicsSensitivity.decodes("0001LT4T"))
        XCTAssertFalse(SibionicsSensitivity.decodes("7010N9NY"))
        XCTAssertFalse(SibionicsSensitivity.decodes(nil))
    }

    func testLeadingFNC1IsTrimmedBeforeTheIdentityWindow() {
        // Java's String.trim() — used by the Kotlin source — strips the leading FNC1.
        // The window indices are absolute, so keeping that byte shifts every character.
        let euQR = qr(gtin: "06972831641957", batch: "AZASZ9XUK", serial: "OG8N9NY80Z")
        let identity = SibionicsQR.identity(raw: euQR, variant: .eu, bleName: "")
        XCTAssertEqual(identity?.serial, "7010N9NY80Z")
        XCTAssertEqual(identity?.shortCode, "7010N9NY")
    }

    func testRejectsForeignLabelWithShortBatch() {
        // A foreign GS1 label whose AI (10) lot is 7 characters cannot match the Sibionics
        // shape. It must be rejected as a label, not mined for AI (21) as a manual serial.
        let foreign = "\u{1D}0100012345600012\u{1D}10ABC1234\u{1D}21SERIAL123456"
        XCTAssertNil(SibionicsQR.parse(foreign))
        XCTAssertNil(SibionicsQR.identity(raw: foreign, variant: .eu, bleName: ""))

        // The same label with the separators stripped, and under a `]d2` symbology prefix
        // whose payload still opens with FNC1: both reach the header gate.
        for raw in [foreign.replacingOccurrences(of: Fixture.separators, with: ""), "]d2" + foreign.lowercased()] {
            XCTAssertNil(SibionicsQR.parse(raw))
            XCTAssertNil(SibionicsQR.identity(raw: raw, variant: .eu, bleName: ""))
        }
    }

    func testRejectsGTINOnlyLabel() {
        // No AI (21) at all: the cleaned payload still opens with AI (01), so it is a label,
        // and the GTIN must never be adopted as the serial by the legacy parser.
        let label = "(01)06972831641476(10)LT4TEST0001"
        XCTAssertNil(SibionicsQR.parse(label))
        XCTAssertNil(SibionicsQR.identity(raw: label, variant: .eu, bleName: ""))

        let framed = "\u{1D}01\(Fixture.gtin)10\(Fixture.batch)\u{1D}"
        XCTAssertNil(SibionicsQR.parse(framed))
        XCTAssertNil(SibionicsQR.identity(raw: framed, variant: .eu, bleName: ""))
    }

    /// The serial alone can only be turned into a scanned identity where the
    /// scanner derives that identity from the serial alone. The test proves the
    /// invariant, not a hoped-for one: whenever the typed path returns an
    /// identity, it is the identity a scan of the same serial produces, for every
    /// batch length and separator layout the label may have.
    func testTypedSerialNeverDiffersFromTheScan() {
        let serials = [
            "ABCDEFGHIJ", "ABCDEFGHIJK", "ABCDEFGHIJKL", "ABCDEFGHIJKLM",
            "ABCDEFGHIJKLMN", "ABCDEFGHIJKLMNO", "ABCDEFGHIJKLMNOP",
            "P1234567890ABCD1", "P1234567890ABCD12", "P1234567890123456789",
            "TEST0000000001",
        ]
        let batches = [
            "B0000000", "B00000000", "B000000000", "B0000000000",
            Fixture.batch, "B00000000000", "B000000000000", "B0000000000000",
        ]

        for variant in SibionicsVariant.allCases {
            for serial in serials {
                guard let typed = SibionicsQR.identity(fromSerial: serial, variant: variant)
                else { continue }
                for batch in batches {
                    for separator in ["", Fixture.separators] {
                        let raw = "\u{1D}01\(Fixture.gtin)112601011727010110\(batch)"
                            + "\u{1D}21\(serial)\(separator)"
                        let scanned = SibionicsQR.identity(raw: raw, variant: variant, bleName: "")
                        XCTAssertEqual(typed.serial, scanned?.serial, "\(variant) \(serial) \(batch)")
                        XCTAssertEqual(typed.shortCode, scanned?.shortCode, "\(variant) \(serial) \(batch)")
                        XCTAssertEqual(
                            SibionicsSensitivity.sensitivityFor(shortCode: typed.shortCode, variant: variant),
                            SibionicsSensitivity.sensitivityFor(shortCode: scanned?.shortCode, variant: variant)
                        )
                    }
                }
            }
        }
    }

    /// A 16-character P-form SIBIONICS2 serial is the shortest serial whose window
    /// the scanner derives from the serial itself, so it is the one typed shape
    /// that round-trips. Its 16 characters are the calibration serial, not the
    /// eleven-character window: the typed entry must return the window.
    func testShortSerialRoundTripsThroughTypedEntry() {
        let typed = SibionicsQR.identity(fromSerial: Fixture.pSerial, variant: .sibionics2)
        let scanned = SibionicsQR.identity(
            raw: qr(batch: Fixture.batch, serial: Fixture.pSerial),
            variant: .sibionics2,
            bleName: ""
        )

        XCTAssertEqual(typed?.serial, "4567890ABCD")
        XCTAssertEqual(typed?.shortCode, "4567890A")
        XCTAssertEqual(typed?.serial, scanned?.serial)
        XCTAssertEqual(typed?.shortCode, scanned?.shortCode)
        XCTAssertEqual(
            SibionicsSensitivity.sensitivityFor(shortCode: typed?.shortCode, variant: .sibionics2),
            SibionicsSensitivity.sensitivityFor(shortCode: scanned?.shortCode, variant: .sibionics2)
        )
    }

    /// A GS1 label's window is assembled from the whole element string, so a bare
    /// serial cannot reproduce it: every serial length changes the result for at
    /// least one batch length, and for the long payloads it differs by a character
    /// from the serial's own tail. The typed path must refuse rather than pair a
    /// sensor at a different short code and sensitivity.
    func testLongPayloadSerialIsRefusedWithScanHint() {
        for variant in [SibionicsVariant.eu, .hematonix, .chinese, .gs3] {
            XCTAssertNil(
                SibionicsQR.identity(fromSerial: Fixture.pSerial, variant: variant),
                "\(variant) must ask for the label, not guess the window"
            )
            XCTAssertNil(
                SibionicsQR.identity(fromSerial: "P1234567890ABCD12", variant: variant),
                "a 17-character serial is not derivable either"
            )
        }

        // SIBIONICS2 outside the structured P-form is the generic payload window
        // too, so it is refused as well.
        XCTAssertNil(SibionicsQR.identity(fromSerial: "XPTTEST0000001", variant: .sibionics2))
        XCTAssertNil(SibionicsQR.identity(fromSerial: "P225000000", variant: .sibionics2))

        // The evidence for the refusal: with the canonical eleven-character batch
        // the scan window and the serial's own tail happen to agree, and with a
        // twelve-character batch they do not. A typed value cannot know which.
        let twelveCharacterBatch = "B00000000000"
        let canonical = SibionicsQR.identity(
            raw: qr(serial: Fixture.pSerial),
            variant: .eu,
            bleName: ""
        )
        let longBatch = SibionicsQR.identity(
            raw: qr(batch: twelveCharacterBatch, serial: Fixture.pSerial),
            variant: .eu,
            bleName: ""
        )
        XCTAssertEqual(canonical?.serial, "567890ABCD1")
        XCTAssertNotEqual(
            longBatch?.serial,
            canonical?.serial,
            "the same serial on another label layout is another identity"
        )
    }

    func testLegacyPlainSerialSegmentIsAccepted() {
        let plain = "TEST0000000001"
        let parsed = SibionicsQR.parse(plain)
        XCTAssertEqual(parsed?.serial, plain)
        XCTAssertEqual(parsed?.gtin, "")
        XCTAssertEqual(parsed?.batch, "")
        XCTAssertNil(parsed?.probeCode)

        // A batch-looking lone segment is not a serial: `10LT4…` is AI (10), not a name.
        XCTAssertNil(SibionicsQR.parse("10LT4TEST0001"))

        let identity = SibionicsQR.identity(raw: plain, variant: .eu, bleName: "")
        XCTAssertEqual(identity?.serial, plain)
        XCTAssertEqual(identity?.shortCode, "TEST0000")
        XCTAssertNil(identity?.probeCode)

        // An LT batch name typed as a serial keeps the Kotlin short-code branch:
        // the name's last four characters lead the eight-character code.
        XCTAssertEqual(
            SibionicsQR.identity(raw: "LT4TEST0001", variant: .eu, bleName: "")?.shortCode,
            "0001LT4T"
        )
    }
}
