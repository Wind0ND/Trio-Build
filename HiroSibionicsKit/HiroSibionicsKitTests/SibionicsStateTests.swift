import XCTest
@testable import HiroSibionicsKit

/// Persisted state and the legacy `rawState` written by the previous
/// `TrioSensorKit` manager. All serials, MACs and codes here are placeholders.
final class SibionicsStateTests: XCTestCase {
    func testSelectedPeripheralSurvivesStateRoundTrip() throws {
        var state = makeState()
        state.peripheralIdentifier = UUID(uuidString: "00000000-0000-0000-0000-000000000007")!
        let restored = try JSONDecoder().decode(SibionicsState.self, from: JSONEncoder().encode(state))
        XCTAssertEqual(restored.peripheralIdentifier, state.peripheralIdentifier)
    }

    private let serial = "LT4TEST0001"
    private let sessionStart = Date(timeIntervalSince1970: 1_700_000_000)
    private let reminder = Date(timeIntervalSince1970: 1_700_100_000)
    private let postponed = Date(timeIntervalSince1970: 1_700_200_000)

    private func identity(serial: String? = nil) -> SibionicsIdentity {
        SibionicsIdentity(
            serial: serial ?? self.serial,
            batch: "LT12345678",
            shortCode: "ABCD1270",
            probeCode: nil,
            variant: .eu
        )
    }

    private func makeState(
        serial: String? = nil,
        lastResetAt: Date? = nil,
        lastResetResult: String? = nil
    ) -> SibionicsState {
        SibionicsState(
            identity: identity(serial: serial),
            protocolMode: .v120,
            sensitivity: 1.44,
            address: [0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0x0F],
            sessionStart: sessionStart,
            sessionStartVerified: true,
            lastIndex: 1234,
            lastGlucoseMgdl: 112.5,
            lastReadingAt: sessionStart.addingTimeInterval(1234 * 60),
            autoResetDays: 22,
            postponedUntil: postponed,
            lastReminderAt: reminder,
            lastResetAt: lastResetAt,
            lastResetResult: lastResetResult,
            pipeline: SibionicsPipelineSnapshot(
                sensitivity: 1.44,
                data: Data([0x53, 0x42, 0x50, 0x31])
            )
        )
    }

    private func legacyInteger(_ value: Int) -> Data {
        Data(String(Double(value)).utf8)
    }

    /// A `rawState` shaped exactly like the one `SensorCGMManagerState` writes.
    /// The values are scrubbed placeholders.
    private func legacyRawState(
        serial: String? = nil,
        variantOrdinal: Int? = 1,
        protocolValue: Int? = 2,
        lastIndex: Int? = 1234,
        start: Date? = nil,
        startVerified: Bool? = true,
        mac: String? = "AA:BB:CC:DD:EE:0F",
        qrSerial: String? = nil,
        shortCode: String? = "ABCD1270",
        glucose: Double? = 112.5,
        readingDate: Date? = Date(timeIntervalSince1970: 1_700_074_040),
        extraTopLevel: [String: Any] = [:],
        extraDriverKeys: [String: Data] = [:]
    ) -> [String: Any] {
        let serial = serial ?? self.serial
        var driverState: [String: Data] = [:]
        if let variantOrdinal {
            driverState["sibionics_variant_\(serial)"] = legacyInteger(variantOrdinal)
        }
        if let protocolValue {
            driverState["sibionics_protocol_\(serial)"] = legacyInteger(protocolValue)
        }
        if let lastIndex {
            driverState["sibionics_last_index_\(serial)"] = legacyInteger(lastIndex)
        }
        if let mac {
            driverState["sibionics_mac_\(serial)"] = Data(mac.utf8)
        }
        if let qrSerial {
            driverState["sibionics_qr_serial_\(serial)"] = Data(qrSerial.utf8)
        }
        if let shortCode {
            driverState["sibionics_short_code_override_\(serial)"] = Data(shortCode.utf8)
        }
        for (key, value) in extraDriverKeys {
            driverState[key] = value
        }

        var raw: [String: Any] = [
            "sensorSerial": serial,
            "sensorStartDate": start ?? sessionStart,
            "sensorExpectedEndDate": (start ?? sessionStart).addingTimeInterval(14 * 24 * 60 * 60),
            "calibrationPoints": Data("[]".utf8),
            "calibrationAlgorithm": "adaptiveEnsemble",
            "driverState": driverState,
            "uploadReadings": true,
        ]
        if let readingDate {
            raw["latestReadingDate"] = readingDate
        }
        if let startVerified {
            raw["sensorStartDateVerified"] = startVerified
        }
        if let glucose {
            raw["latestGlucoseMgDl"] = glucose
        }
        for (key, value) in extraTopLevel {
            raw[key] = value
        }
        return raw
    }

    // MARK: - Codable and the raw-state bridge

    func testCodableRoundTrip() throws {
        let state = makeState()

        let data = try JSONEncoder().encode(state)
        let decoded = try JSONDecoder().decode(SibionicsState.self, from: data)

        XCTAssertEqual(decoded, state)
        XCTAssertEqual(decoded.identity.serial, state.identity.serial)
        XCTAssertEqual(decoded.protocolMode, .v120)
        XCTAssertEqual(decoded.address, state.address)
        XCTAssertEqual(decoded.pipeline, state.pipeline)
        XCTAssertEqual(decoded.sensitivity, 1.44)
        XCTAssertTrue(decoded.sessionStartVerified)
        XCTAssertEqual(decoded.lastGlucoseMgdl, 112.5)
        XCTAssertEqual(decoded.lastReadingAt, sessionStart.addingTimeInterval(1234 * 60))
    }

    func testStateBridgeRoundTrip() throws {
        let state = makeState()

        let decoded = SibionicsStateDecoder.decode(state.rawState)

        XCTAssertEqual(decoded, state)
    }

    func testCalibrationRoundTripsThroughRawState() throws {
        var state = makeState()
        let date = try XCTUnwrap(state.sessionStart).addingTimeInterval(90 * 60)
        state.calibration = SibionicsCalibration(anchors: [
            SibionicsCalibrationAnchor(
                date: date,
                referenceMgdl: 100.4,
                sensorMgdl: 117.0
            )
        ])

        let decoded = try XCTUnwrap(SibionicsStateDecoder.decode(state.rawState))
        XCTAssertEqual(decoded.calibration, state.calibration)
        XCTAssertEqual(decoded, state)
    }

    func testUnknownKeysAreIgnored() throws {
        let state = makeState()
        var raw = state.rawState
        raw["someOtherManagerKey"] = ["nested": true]

        XCTAssertEqual(SibionicsStateDecoder.decode(raw), state)

        let encoded = try XCTUnwrap(raw[SibionicsState.rawStateKey] as? Data)
        var object = try XCTUnwrap(
            JSONSerialization.jsonObject(with: encoded) as? [String: Any]
        )
        object["fieldFromAFutureVersion"] = "ignored"
        raw[SibionicsState.rawStateKey] = try JSONSerialization.data(withJSONObject: object)

        XCTAssertEqual(SibionicsStateDecoder.decode(raw), state)
    }

    /// The previous release had no reset toggle and stored `22` for every
    /// SIBIONICS2 sensor. That value cannot be a user choice, so a version-1 or
    /// versionless state decodes with the reset disabled; a version-2 state keeps
    /// `22` because only the toggle can write it.
    func testVersionlessStateWithOldResetDefaultMigratesToDisabled() throws {
        let identity = SibionicsIdentity(
            serial: serial,
            batch: "LT12345678",
            shortCode: "ABCD1270",
            probeCode: nil,
            variant: .sibionics2
        )
        let state = SibionicsState(
            identity: identity,
            sensitivity: 1.44,
            autoResetDays: SibionicsResetPolicy.enabledDays
        )
        XCTAssertEqual(state.schemaVersion, SibionicsState.currentSchemaVersion)

        var object = try XCTUnwrap(
            JSONSerialization.jsonObject(with: try JSONEncoder().encode(state)) as? [String: Any]
        )
        object.removeValue(forKey: "schemaVersion")

        func decode(_ object: [String: Any]) throws -> SibionicsState? {
            SibionicsStateDecoder.decode([
                SibionicsState.rawStateKey: try JSONSerialization.data(withJSONObject: object),
            ])
        }

        let versionless = try XCTUnwrap(decode(object))
        XCTAssertEqual(versionless.schemaVersion, SibionicsState.currentSchemaVersion)
        XCTAssertEqual(versionless.autoResetDays, SibionicsResetPolicy.disabledDays)
        XCTAssertFalse(SibionicsResetPolicy.isEnabled(versionless.autoResetDays))

        object["schemaVersion"] = 1
        XCTAssertEqual(try decode(object)?.autoResetDays, SibionicsResetPolicy.disabledDays)

        // A value written by this build is an explicit choice and is kept.
        object["schemaVersion"] = 2
        XCTAssertEqual(
            try decode(object)?.autoResetDays,
            SibionicsResetPolicy.enabledDays
        )
    }

    /// A state written before the reset record existed must decode: both
    /// fields are optional, and the upgrade path cannot carry them.
    func testStateWithoutResetRecordDecodes() throws {
        let state = makeState(
            lastResetAt: sessionStart.addingTimeInterval(60),
            lastResetResult: "sent"
        )
        let data = try JSONEncoder().encode(state)
        var object = try XCTUnwrap(
            JSONSerialization.jsonObject(with: data) as? [String: Any]
        )
        object.removeValue(forKey: "lastResetAt")
        object.removeValue(forKey: "lastResetResult")

        let older = try JSONSerialization.data(withJSONObject: object)
        let decoded = try JSONDecoder().decode(SibionicsState.self, from: older)

        XCTAssertNil(decoded.lastResetAt)
        XCTAssertNil(decoded.lastResetResult)
        XCTAssertEqual(decoded.identity, state.identity)
        XCTAssertEqual(decoded.lastIndex, state.lastIndex)
    }

    /// The first release wrote no schema version and cannot gain one
    /// retroactively. Its state must keep decoding, with the same defaults the
    /// memberwise initializer would have chosen, instead of being deleted.
    func testVersionlessStateDecodesWithDefaults() throws {
        let state = makeState()
        var object = try XCTUnwrap(
            JSONSerialization.jsonObject(with: try JSONEncoder().encode(state)) as? [String: Any]
        )
        object.removeValue(forKey: "schemaVersion")
        object.removeValue(forKey: "journalFile")
        object.removeValue(forKey: "autoResetDays")
        object.removeValue(forKey: "variant")
        object.removeValue(forKey: "sensitivity")

        let data = try JSONSerialization.data(withJSONObject: object)
        let decoded = try XCTUnwrap(
            SibionicsStateDecoder.decode([SibionicsState.rawStateKey: data])
        )

        XCTAssertEqual(decoded.schemaVersion, SibionicsState.currentSchemaVersion)
        XCTAssertEqual(SibionicsState.currentSchemaVersion, 3)
        XCTAssertNil(decoded.liveWatermarkIndex, "a state written before the watermark has none")
        XCTAssertEqual(decoded.identity, state.identity)
        XCTAssertEqual(decoded.variant, state.identity.variant)
        XCTAssertEqual(decoded.journalFile, SibionicsState.journalFile(forSerial: serial))
        XCTAssertEqual(decoded.autoResetDays, SibionicsResetPolicy.defaultDays)
        XCTAssertFalse(SibionicsResetPolicy.isEnabled(decoded.autoResetDays))
        XCTAssertEqual(
            decoded.sensitivity,
            SibionicsSensitivity.sensitivityFor(
                shortCode: state.identity.shortCode,
                variant: state.identity.variant
            )
        )
        XCTAssertEqual(decoded.lastIndex, state.lastIndex)
        XCTAssertEqual(decoded.lastGlucoseMgdl, state.lastGlucoseMgdl)
        XCTAssertEqual(decoded.pipeline, state.pipeline)
    }

    /// The live watermark is the only monotone record of where the wear was
    /// observed; it must survive a relaunch even though the fetch cursor next to
    /// it may have been wound back by a replay.
    func testLiveWatermarkSurvivesRoundTrip() throws {
        var state = makeState()
        state.lastIndex = 4
        state.liveWatermarkIndex = 1234

        let decoded = try XCTUnwrap(
            SibionicsStateDecoder.decode(state.rawState)
        )

        XCTAssertEqual(decoded.lastIndex, 4)
        XCTAssertEqual(decoded.liveWatermarkIndex, 1234)
        XCTAssertEqual(decoded, state)
    }

    /// A state written by a later release must not be decoded into this
    /// build's shape and then overwritten. Rejecting it leaves the stored bytes
    /// untouched.
    func testUnknownFutureSchemaIsRejectedSafely() throws {
        let future = SibionicsState.currentSchemaVersion + 1
        var object = try XCTUnwrap(
            JSONSerialization.jsonObject(with: try JSONEncoder().encode(makeState()))
                as? [String: Any]
        )
        object["schemaVersion"] = future

        let data = try JSONSerialization.data(withJSONObject: object)
        let raw: [String: Any] = [SibionicsState.rawStateKey: data]

        XCTAssertNil(SibionicsStateDecoder.decode(raw))
        XCTAssertNotNil(raw[SibionicsState.rawStateKey], "the rejected bytes are not rewritten")
        XCTAssertNil(SibionicsCGMManager(rawState: raw))

        // A version below the first release is not a shape this build wrote
        // either.
        object["schemaVersion"] = 0
        XCTAssertNil(
            SibionicsStateDecoder.decode([
                SibionicsState.rawStateKey: try JSONSerialization.data(withJSONObject: object),
            ])
        )
    }

    func testCorruptStateReturnsNil() throws {
        XCTAssertNil(SibionicsStateDecoder.decode([:]))
        XCTAssertNil(
            SibionicsStateDecoder.decode(
                [SibionicsState.rawStateKey: Data("not json".utf8)]
            )
        )
        XCTAssertNil(
            SibionicsStateDecoder.decode(
                [SibionicsState.rawStateKey: try JSONEncoder().encode(["identity": "nope"])]
            )
        )

        var object = try XCTUnwrap(
            JSONSerialization.jsonObject(
                with: try JSONEncoder().encode(makeState())
            ) as? [String: Any]
        )
        object["protocolMode"] = "a mode from a future version"
        XCTAssertNil(
            SibionicsStateDecoder.decode(
                [
                    SibionicsState.rawStateKey: try JSONSerialization.data(withJSONObject: object),
                ]
            )
        )

        XCTAssertNil(SibionicsStateDecoder.decodeLegacy([:]))
        XCTAssertNil(SibionicsStateDecoder.decodeLegacy(["sensorSerial": 42]))
        XCTAssertNil(
            SibionicsStateDecoder.decodeLegacy(
                ["sensorSerial": serial, "driverState": "not a dictionary"]
            )
        )
        XCTAssertNil(
            SibionicsStateDecoder.decodeLegacy(
                legacyRawState(extraDriverKeys: ["sibionics_variant_\(serial)": Data("two".utf8)])
            )
        )
    }

    func testCorruptStoredStateDoesNotFallBackToLegacyKeys() throws {
        var raw = legacyRawState()
        raw[SibionicsState.rawStateKey] = Data("not json".utf8)

        XCTAssertNil(SibionicsStateDecoder.decode(raw))
    }

    func testSensitivitySurvivesRoundTrip() throws {
        var state = makeState()
        state.pipeline = nil
        state.sensitivity = 1.63

        let data = try JSONEncoder().encode(state)
        let decoded = try JSONDecoder().decode(SibionicsState.self, from: data)

        XCTAssertEqual(decoded.sensitivity, 1.63)
        XCTAssertEqual(decoded, state)
    }

    // MARK: - Legacy migration

    func testLegacyStateIsMigrated() throws {
        let raw = legacyRawState(qrSerial: serial)

        let state = try XCTUnwrap(SibionicsStateDecoder.decodeLegacy(raw))

        XCTAssertEqual(state.identity.serial, serial)
        XCTAssertEqual(state.identity.shortCode, "ABCD1270")
        XCTAssertEqual(state.identity.variant, .eu)
        XCTAssertEqual(state.variant, .eu)
        XCTAssertEqual(state.protocolMode, .v120)
        XCTAssertEqual(state.sessionStart, sessionStart)
        XCTAssertEqual(state.lastIndex, 1234)
        XCTAssertNil(state.pipeline)
        XCTAssertEqual(state.address, [0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0x0F])
        XCTAssertEqual(state.lastGlucoseMgdl, 112.5)
        XCTAssertEqual(state.lastReadingAt, sessionStart.addingTimeInterval(1234 * 60))
        XCTAssertEqual(state.sensitivity, 1.27)
        XCTAssertTrue(state.sessionStartVerified)
        XCTAssertTrue(state.migratedFromLegacy == true)
    }

    func testVerifiedStartIsMigrated() throws {
        let raw = legacyRawState(startVerified: true)

        let state = try XCTUnwrap(SibionicsStateDecoder.decodeLegacy(raw))

        XCTAssertEqual(state.sessionStart, sessionStart)
        XCTAssertTrue(state.sessionStartVerified)
    }

    func testUnverifiedLegacyStartIsMarkedUnverified() throws {
        let raw = legacyRawState(startVerified: false)

        let state = try XCTUnwrap(SibionicsStateDecoder.decodeLegacy(raw))

        XCTAssertEqual(state.sessionStart, sessionStart)
        XCTAssertFalse(state.sessionStartVerified)
    }

    func testLegacyStartWithoutVerifiedFlagIsUnverified() throws {
        let raw = legacyRawState(startVerified: nil)

        let state = try XCTUnwrap(SibionicsStateDecoder.decodeLegacy(raw))

        XCTAssertEqual(state.sessionStart, sessionStart)
        XCTAssertFalse(state.sessionStartVerified)
    }

    func testFreshStateStartIsUnverifiedByDefault() {
        let state = SibionicsState(identity: identity(), sensitivity: 1.27)

        XCTAssertNil(state.sessionStart)
        XCTAssertFalse(state.sessionStartVerified)
    }

    func testLegacyGlucoseIsMigratedWithItsDate() throws {
        let readingDate = sessionStart.addingTimeInterval(1234 * 60)
        let raw = legacyRawState(glucose: 112.5, readingDate: readingDate)

        let state = try XCTUnwrap(SibionicsStateDecoder.decodeLegacy(raw))

        XCTAssertEqual(state.lastGlucoseMgdl, 112.5)
        XCTAssertEqual(state.lastReadingAt, readingDate)
    }

    func testGlucoseWithoutDateIsDropped() throws {
        let withoutDate = try XCTUnwrap(
            SibionicsStateDecoder.decodeLegacy(
                legacyRawState(glucose: 112.5, readingDate: nil)
            )
        )
        XCTAssertNil(withoutDate.lastGlucoseMgdl)
        XCTAssertNil(withoutDate.lastReadingAt)

        let mismatched = SibionicsState(
            identity: identity(),
            sensitivity: 1.27,
            lastGlucoseMgdl: 112.5
        )
        XCTAssertNil(mismatched.lastGlucoseMgdl)
        XCTAssertNil(mismatched.lastReadingAt)
    }

    func testStoredStateGlucoseWithoutDateIsDropped() throws {
        var state = makeState()
        state.lastReadingAt = nil
        let data = try JSONEncoder().encode(state)

        let decoded = try XCTUnwrap(
            SibionicsStateDecoder.decode([SibionicsState.rawStateKey: data])
        )

        XCTAssertNil(decoded.lastGlucoseMgdl)
        XCTAssertNil(decoded.lastReadingAt)
    }

    func testPipelineSnapshotCarriesItsSensitivity() {
        let data = Data([0x53, 0x42, 0x50, 0x31])
        let state = SibionicsState(
            identity: identity(),
            sensitivity: 1.27,
            pipeline: SibionicsPipelineSnapshot(sensitivity: 1.44, data: data)
        )

        XCTAssertEqual(state.sensitivity, 1.44)
        XCTAssertEqual(state.pipeline, data)
    }

    func testLegacyProtocolAndVariantMapByValue() throws {
        let ordinals: [(ordinal: Int, variant: SibionicsVariant)] = [
            (0, .chinese),
            (1, .eu),
            (2, .hematonix),
            (3, .sibionics2),
            (4, .gs3),
            (5, .gs3),
        ]
        for entry in ordinals {
            let state = SibionicsStateDecoder.decodeLegacy(
                legacyRawState(variantOrdinal: entry.ordinal, protocolValue: 2)
            )
            XCTAssertEqual(
                state?.variant,
                entry.variant,
                "legacy ordinal \(entry.ordinal) must map to \(entry.variant)"
            )
            XCTAssertEqual(state?.identity.variant, entry.variant)
        }

        let protocols: [(value: Int, mode: SibionicsProtocolMode)] = [
            (0, .unknown),
            (1, .chinese),
            (2, .v120),
        ]
        for entry in protocols {
            let state = SibionicsStateDecoder.decodeLegacy(
                legacyRawState(variantOrdinal: 1, protocolValue: entry.value)
            )
            XCTAssertEqual(
                state?.protocolMode,
                entry.mode,
                "legacy protocol \(entry.value) must map to \(entry.mode)"
            )
        }
    }

    func testLegacyProtocolAbsentStartsInUnknownProbeMode() throws {
        let state = try XCTUnwrap(
            SibionicsStateDecoder.decodeLegacy(legacyRawState(protocolValue: nil))
        )

        XCTAssertEqual(state.protocolMode, .unknown)
    }

    func testUnknownLegacyVariantStartsFresh() {
        XCTAssertNil(SibionicsStateDecoder.decodeLegacy(legacyRawState(variantOrdinal: 6)))
        XCTAssertNil(SibionicsStateDecoder.decodeLegacy(legacyRawState(variantOrdinal: -1)))
        XCTAssertNil(SibionicsStateDecoder.decodeLegacy(legacyRawState(variantOrdinal: nil)))
    }

    func testUnknownLegacyProtocolValueStartsFresh() {
        XCTAssertNil(SibionicsStateDecoder.decodeLegacy(legacyRawState(protocolValue: 3)))
    }

    func testLegacyQRSerialRebuildsIdentity() throws {
        let raw = legacyRawState(
            qrSerial: "P1234567890123",
            shortCode: "ABCD1440"
        )

        let state = try XCTUnwrap(SibionicsStateDecoder.decodeLegacy(raw))

        XCTAssertEqual(state.identity.serial, "P1234567890123")
        XCTAssertEqual(state.identity.shortCode, "ABCD1440")
        XCTAssertEqual(state.sensitivity, 1.44)
    }

    func testLegacyMissingVariantStartsFresh() {
        let raw = legacyRawState(variantOrdinal: nil)

        XCTAssertNil(SibionicsStateDecoder.decodeLegacy(raw))
    }

    func testLegacyWithoutShortCodeOverrideDerivesIt() throws {
        let raw = legacyRawState(shortCode: nil)

        let state = try XCTUnwrap(SibionicsStateDecoder.decodeLegacy(raw))

        XCTAssertEqual(
            state.identity.shortCode,
            SibionicsSensitivity.deriveShortCode(
                source: serial,
                fallback: SibionicsVariant.eu.fallbackShortCode
            )
        )
        XCTAssertEqual(
            state.sensitivity,
            SibionicsSensitivity.sensitivityFor(
                shortCode: state.identity.shortCode,
                variant: .eu
            )
        )
    }

    func testLegacyMACIsParsedBigEndian() throws {
        let state = try XCTUnwrap(
            SibionicsStateDecoder.decodeLegacy(legacyRawState(mac: "02:00:00:00:00:01"))
        )

        XCTAssertEqual(state.address, [0x02, 0x00, 0x00, 0x00, 0x00, 0x01])
    }

    func testLegacyUnusableOrMalformedMACIsDropped() throws {
        XCTAssertNil(
            SibionicsStateDecoder.decodeLegacy(legacyRawState(mac: "not a mac"))?.address
        )
        XCTAssertNil(
            SibionicsStateDecoder.decodeLegacy(legacyRawState(mac: "00:00:00:00:00:00"))?.address
        )
        XCTAssertNil(
            SibionicsStateDecoder.decodeLegacy(legacyRawState(mac: nil))?.address
        )
    }

    func testDecoderPrefersStoredStateOverLegacyKeys() throws {
        var raw = legacyRawState(protocolValue: 1, lastIndex: 10)
        let state = makeState()
        raw.merge(state.rawState) { _, new in new }

        XCTAssertEqual(SibionicsStateDecoder.decode(raw), state)
        XCTAssertEqual(SibionicsStateDecoder.decodeLegacy(raw)?.protocolMode, .chinese)
    }

    // MARK: - Journal identifier

    func testJournalFileIsHashedNotASerial() throws {
        let state = makeState()
        let sameSensor = SibionicsState(
            identity: SibionicsIdentity(
                serial: serial,
                batch: "DIFFERENT",
                shortCode: "ZZZZ9990",
                probeCode: nil,
                variant: .eu
            ),
            protocolMode: .unknown,
            sensitivity: 1.27
        )
        let otherSensor = makeState(serial: "LT99999999X")

        XCTAssertEqual(state.journalFile, sameSensor.journalFile)
        XCTAssertNotEqual(state.journalFile, otherSensor.journalFile)
        XCTAssertFalse(state.journalFile.contains(serial))
        XCTAssertFalse(state.journalFile.contains("/"))
        XCTAssertTrue(state.journalFile.hasPrefix("journal-"))
        XCTAssertTrue(state.journalFile.hasSuffix(".bin"))
    }

    func testJournalFileSurvivesRoundTrip() throws {
        let state = makeState()
        let data = try JSONEncoder().encode(state)

        XCTAssertEqual(
            try JSONDecoder().decode(SibionicsState.self, from: data).journalFile,
            state.journalFile
        )
    }
}
