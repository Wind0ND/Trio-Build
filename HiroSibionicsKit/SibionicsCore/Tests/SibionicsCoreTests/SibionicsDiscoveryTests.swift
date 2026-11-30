import XCTest
@testable import SibionicsCore

/// Expectations are computed with `SibionicsBleManager.kt` (`matchDeviceName`,
/// `matchesBleNameAlias`, `matchesQrShortName`), `SibionicsConstants.kt`
/// (`normalizeBleName`, `normalizeBleAddress`, `matchesId`,
/// `stripManagedPrefix`, `canonicalSensorId`,
/// `isSibionics2TransmitterName`) and `SibionicsRegistry.kt` (`deriveBleName`).
///
/// Every serial, code and address below is synthetic.
final class SibionicsDiscoveryTests: XCTestCase {
    private func identity(
        serial: String,
        variant: SibionicsVariant = .eu
    ) -> SibionicsIdentity {
        SibionicsIdentity(
            serial: serial,
            batch: "",
            shortCode: String(serial.prefix(8)),
            probeCode: nil,
            variant: variant
        )
    }

    func testNearbySelectionNeverMatchesAnotherPeripheral() {
        let chosen = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
        let other = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!
        XCTAssertTrue(SibionicsDiscovery.matchesSelectedPeripheral(chosen, selected: chosen))
        XCTAssertFalse(SibionicsDiscovery.matchesSelectedPeripheral(other, selected: chosen))
        XCTAssertTrue(SibionicsDiscovery.matchesSelectedPeripheral(other, selected: nil))
    }

    func testNamedNearbySibionics2DoesNotClaimAnotherTransmitter() {
        let selected = identity(serial: "P123TEST0001", variant: .sibionics2)
        XCTAssertTrue(SibionicsDiscovery.matches(advertisedName: "P123TEST0001", address: nil,
                                                identity: selected, knownAddress: nil))
        XCTAssertFalse(SibionicsDiscovery.matches(advertisedName: "P456TEST0002", address: nil,
                                                 identity: selected, knownAddress: nil))
    }

    // MARK: - Normalisation

    func testNameNormalisesToUppercaseAlphanumerics() {
        XCTAssertEqual(SibionicsDiscovery.normalizeName(" p1-23_45 "), "P12345")
        XCTAssertEqual(SibionicsDiscovery.normalizeName("ab:cd/ef"), "ABCDEF")
        XCTAssertEqual(SibionicsDiscovery.normalizeName("miXed-42"), "MIXED42")
        XCTAssertEqual(SibionicsDiscovery.normalizeName(nil), "")
        XCTAssertEqual(SibionicsDiscovery.normalizeName("   "), "")
    }

    func testAddressNormalisesToColonSeparatedUppercase() {
        XCTAssertEqual(
            SibionicsDiscovery.normalizeAddress("02:11:22:33:44:55"),
            "02:11:22:33:44:55"
        )
        XCTAssertEqual(
            SibionicsDiscovery.normalizeAddress("02-11-22-33-44-55"),
            "02:11:22:33:44:55"
        )
        XCTAssertEqual(
            SibionicsDiscovery.normalizeAddress(" 021122334455 "),
            "02:11:22:33:44:55"
        )
        XCTAssertEqual(
            SibionicsDiscovery.normalizeAddress("aa:bb:cc:dd:ee:ff"),
            "AA:BB:CC:DD:EE:FF"
        )
    }

    func testAddressRejectsAnythingButSixBytes() {
        XCTAssertNil(SibionicsDiscovery.normalizeAddress(nil))
        XCTAssertNil(SibionicsDiscovery.normalizeAddress(""))
        XCTAssertNil(SibionicsDiscovery.normalizeAddress("02:11:22:33:44"))
        XCTAssertNil(SibionicsDiscovery.normalizeAddress("02:11:22:33:44:55:66"))
        XCTAssertNil(SibionicsDiscovery.normalizeAddress("02112233445"))
        XCTAssertNil(SibionicsDiscovery.normalizeAddress("02112233445566"))
        XCTAssertNil(SibionicsDiscovery.normalizeAddress("GG:11:22:33:44:55"))
        XCTAssertNil(SibionicsDiscovery.normalizeAddress("0:11:22:33:44:55"))
    }

    // MARK: - Sibionics 2 transmitter names

    func testTransmitterNameThresholds() {
        // P + three digits, total length 8...16.
        XCTAssertTrue(SibionicsDiscovery.isSibionics2TransmitterName("P1234567"))
        XCTAssertTrue(SibionicsDiscovery.isSibionics2TransmitterName("P123456789"))
        XCTAssertTrue(SibionicsDiscovery.isSibionics2TransmitterName("P123456789012345"))
        XCTAssertTrue(SibionicsDiscovery.isSibionics2TransmitterName("p1234567"))
        XCTAssertFalse(SibionicsDiscovery.isSibionics2TransmitterName("P123456"))
        XCTAssertFalse(SibionicsDiscovery.isSibionics2TransmitterName("P1234567890123456"))
        XCTAssertFalse(SibionicsDiscovery.isSibionics2TransmitterName("Q123456789"))
        XCTAssertFalse(SibionicsDiscovery.isSibionics2TransmitterName("P12A456789"))
        XCTAssertFalse(SibionicsDiscovery.isSibionics2TransmitterName("P123"))
        XCTAssertFalse(SibionicsDiscovery.isSibionics2TransmitterName(nil))
    }

    // MARK: - Derived BLE name

    func testDeriveBleNameAcceptsAnEightToSixteenCharacterToken() {
        XCTAssertEqual(SibionicsDiscovery.deriveBleName("ABCD1234"), "ABCD1234")
        XCTAssertEqual(SibionicsDiscovery.deriveBleName("abcdefgh"), "ABCDEFGH")
        XCTAssertEqual(
            SibionicsDiscovery.deriveBleName("ABCDEFGHIJKLMNOP"),
            "ABCDEFGHIJKLMNOP"
        )
        XCTAssertNil(SibionicsDiscovery.deriveBleName("ABCDEFG"))
        XCTAssertNil(SibionicsDiscovery.deriveBleName("ABCDEFGHIJKLMNOPQ"))
        XCTAssertNil(SibionicsDiscovery.deriveBleName(nil))
        XCTAssertNil(SibionicsDiscovery.deriveBleName(""))
    }

    func testDeriveBleNameReadsTheAI10BatchAfterTheGtinMagic() {
        // GTIN magic 0697283164, AI 10 with a nine-character batch.
        XCTAssertEqual(
            SibionicsDiscovery.deriveBleName("069728316410BATCH0001"),
            "BATCH0001"
        )
        // The batch ends at the next AI 21.
        XCTAssertEqual(
            SibionicsDiscovery.deriveBleName("069728316410BATCH000121PROBE000001"),
            "BATCH0001"
        )
        // A seven-character batch is below the threshold.
        XCTAssertNil(
            SibionicsDiscovery.deriveBleName("069728316410SHORT0721TOOLONGSERIALVALUE")
        )
    }

    // MARK: - Identifier matching

    func testMatchesIDComparesCanonicalTokens() {
        XCTAssertTrue(SibionicsDiscovery.matchesID(
            "SIBI:P1234567890ABCD1",
            "P1234567890ABCD1"
        ))
        XCTAssertTrue(SibionicsDiscovery.matchesID(
            "sibi:p1234567890abcd1",
            "P1234567890ABCD1"
        ))
        XCTAssertTrue(SibionicsDiscovery.matchesID(
            "P1234567890ABCD1",
            "P1234567890ABCD1"
        ))
        XCTAssertFalse(SibionicsDiscovery.matchesID(
            "SIBI:P1234567890ABCD1",
            "SIBI:P1234567890ABCD2"
        ))
        XCTAssertFalse(SibionicsDiscovery.matchesID(nil, "P1234567890ABCD1"))
        XCTAssertFalse(SibionicsDiscovery.matchesID("", "P1234567890ABCD1"))
        XCTAssertFalse(SibionicsDiscovery.matchesID(nil, nil))
    }

    func testMatchesIDAcceptsASharedSixCharacterTailInEitherDirection() {
        // The right token ends with the left token's last six characters.
        XCTAssertTrue(SibionicsDiscovery.matchesID(
            "SIBI:P1234567890ABCD1",
            "SIBI:ZZZZZZ0ABCD1"
        ))
        // And the other way round.
        XCTAssertTrue(SibionicsDiscovery.matchesID(
            "SIBI:ABCDEF",
            "SIBI:ZZZABCDEF"
        ))
        // Five characters is below the threshold.
        XCTAssertFalse(SibionicsDiscovery.matchesID(
            "SIBI:XYZ12",
            "SIBI:QQXYZ12"
        ))
    }

    func testStripManagedPrefixKeepsTheRawToken() {
        XCTAssertEqual(
            SibionicsDiscovery.stripManagedPrefix("sibi:p1234567890abcd1"),
            "P1234567890ABCD1"
        )
        XCTAssertEqual(
            SibionicsDiscovery.stripManagedPrefix("P1234567890ABCD1"),
            "P1234567890ABCD1"
        )
        // A token that is only the prefix falls back to the normalized name.
        XCTAssertEqual(SibionicsDiscovery.stripManagedPrefix("SIBI:"), "SIBI")
    }

    // MARK: - Address priority

    func testAddressMatchWinsEvenWithAForeignName() {
        let sensor = identity(serial: "WATCH000001", variant: .sibionics2)
        XCTAssertTrue(SibionicsDiscovery.matches(
            advertisedName: "P666000999",
            address: "02:11:22:33:44:55",
            identity: sensor,
            knownAddress: "02-11-22-33-44-55"
        ))
        XCTAssertFalse(SibionicsDiscovery.matches(
            advertisedName: nil,
            address: "02:11:22:33:44:56",
            identity: sensor,
            knownAddress: "02:11:22:33:44:55"
        ))
        // A name-less advertiser without a known address cannot be identified.
        XCTAssertFalse(SibionicsDiscovery.matches(
            advertisedName: nil,
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
    }

    // MARK: - SiBionics 2 requires an actual BLE binding

    func testUnboundSibionics2LabelNeverClaimsArbitraryTransmitter() {
        let sensor = identity(serial: "WATCH000001", variant: .sibionics2)
        for name in ["P123456789", "P1234567", "P123456789012345", "P999888777"] {
            XCTAssertFalse(SibionicsDiscovery.matches(advertisedName: name, address: nil,
                                                     identity: sensor, knownAddress: nil))
        }
    }

    func testRuntimeConnectionGateRequiresLabelBindingAndHonorsExplicitUUID() {
        let sensor = identity(serial: "WATCH000001", variant: .sibionics2)
        let chosen = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
        let other = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!
        let matchesLabel = SibionicsDiscovery.matches(advertisedName: "P123456789", address: nil,
                                                     identity: sensor, knownAddress: nil)
        XCTAssertFalse(SibionicsDiscovery.acceptsPeripheral(chosen, selected: nil, identityMatches: matchesLabel))
        XCTAssertTrue(SibionicsDiscovery.acceptsPeripheral(chosen, selected: chosen, identityMatches: matchesLabel))
        XCTAssertFalse(SibionicsDiscovery.acceptsPeripheral(other, selected: chosen, identityMatches: true))
    }

    func testSibionics2ExactNameOrKnownAddressCanMatchWithoutWildcard() {
        let transmitter = identity(serial: "P123456789", variant: .sibionics2)
        XCTAssertTrue(SibionicsDiscovery.matches(advertisedName: "P123456789", address: nil,
                                                identity: transmitter, knownAddress: nil))
        XCTAssertFalse(SibionicsDiscovery.matches(advertisedName: "P999456789", address: nil,
                                                 identity: transmitter, knownAddress: nil))
        let label = identity(serial: "WATCH000001", variant: .sibionics2)
        XCTAssertTrue(SibionicsDiscovery.matches(advertisedName: nil, address: "02:11:22:33:44:55",
                                                identity: label, knownAddress: "02:11:22:33:44:55"))
    }

    // MARK: - Alias and derived names

    func testAdvertisedNameEqualOrSharingASixCharacterTailMatches() {
        let sensor = identity(serial: "TEST0000001")
        XCTAssertTrue(SibionicsDiscovery.matches(
            advertisedName: "test0000001",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
        // Both sides are at least six characters and share the tail.
        XCTAssertTrue(SibionicsDiscovery.matches(
            advertisedName: "ZZZ000001",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
        XCTAssertTrue(SibionicsDiscovery.matches(
            advertisedName: "ZZ000001",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
        XCTAssertFalse(SibionicsDiscovery.matches(
            advertisedName: "TEST0000002",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
    }

    func testDerivedAI10BatchMatchesTheAdvertisedName() {
        let sensor = identity(serial: "069728316410BATCH0001")
        XCTAssertTrue(SibionicsDiscovery.matches(
            advertisedName: "batch0001",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
        XCTAssertTrue(SibionicsDiscovery.matches(
            advertisedName: "XYZBATCH0001",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
        XCTAssertFalse(SibionicsDiscovery.matches(
            advertisedName: "ZZZZZZZZ",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
    }

    // MARK: - QR short name

    func testQrShortNameRequiresEightCharactersAndTheFirstFour() {
        let sensor = identity(serial: "QRTEST00001")
        // Eight advertised characters ending with the QR name's first four.
        XCTAssertTrue(SibionicsDiscovery.matches(
            advertisedName: "ZZZZQRTE",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
        // Seven advertised characters are below the threshold.
        XCTAssertFalse(SibionicsDiscovery.matches(
            advertisedName: "ZZZQRTE",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
        // A different suffix does not match.
        XCTAssertFalse(SibionicsDiscovery.matches(
            advertisedName: "ZZZZNOPE",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
    }

    func testQrShortNameAlsoNeedsAnEightCharacterIdentity() {
        let sensor = identity(serial: "QRTE0001")
        XCTAssertTrue(SibionicsDiscovery.matches(
            advertisedName: "ZZZZQRTE",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
        let shortIdentity = identity(serial: "QRT0001")
        // The QR identity name itself is only seven characters.
        XCTAssertFalse(SibionicsDiscovery.matches(
            advertisedName: "ZZZZQRT0",
            address: nil,
            identity: shortIdentity,
            knownAddress: nil
        ))
    }

    // MARK: - Fallback

    func testFallbackAcceptsAContainedOrEqualName() {
        let sensor = identity(serial: "ABCDEFGHIJK")
        // Five characters: too short for the alias and QR rules, contained by
        // the display name.
        XCTAssertTrue(SibionicsDiscovery.matches(
            advertisedName: "CDEFG",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
        // Equality alone, for a display name shorter than six characters.
        let short = identity(serial: "AB12")
        XCTAssertTrue(SibionicsDiscovery.matches(
            advertisedName: "ab12",
            address: nil,
            identity: short,
            knownAddress: nil
        ))
    }

    func testFallbackAcceptsASharedSixCharacterTail() {
        let sensor = identity(serial: "MNO123456")
        XCTAssertTrue(SibionicsDiscovery.matches(
            advertisedName: "ZZZ123456",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
        XCTAssertFalse(SibionicsDiscovery.matches(
            advertisedName: "ZZZ654321",
            address: nil,
            identity: sensor,
            knownAddress: nil
        ))
    }

    // MARK: - Negative

    func testForeignAdvertiserOnTheSameServiceIsRejected() {
        let sensor = identity(
            serial: "P123TEST0001",
            variant: .sibionics2
        )
        XCTAssertFalse(SibionicsDiscovery.matches(
            advertisedName: "P666000999",
            address: nil,
            identity: sensor,
            knownAddress: "02:11:22:33:44:55"
        ))
        XCTAssertFalse(SibionicsDiscovery.matches(
            advertisedName: "ZZZ999888",
            address: nil,
            identity: sensor,
            knownAddress: "02:11:22:33:44:55"
        ))
        XCTAssertFalse(SibionicsDiscovery.matches(
            advertisedName: nil,
            address: nil,
            identity: sensor,
            knownAddress: "02:11:22:33:44:55"
        ))
        // Control: an actual explicitly known P-series transmitter name is accepted.
        // A QR calibration window alone is not a BLE transmitter identity.
        XCTAssertTrue(SibionicsDiscovery.matches(
            advertisedName: "P123TEST0001",
            address: nil,
            identity: sensor,
            knownAddress: "02:11:22:33:44:55"
        ))
    }
}
