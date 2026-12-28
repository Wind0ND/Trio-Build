import CryptoKit
import Foundation

/// Everything the kit must survive a relaunch with, stored as one JSON blob in
/// the CGM manager's LoopKit `rawState`.
///
/// `schemaVersion` is the shape of this blob, not the sensor's protocol. A state
/// written by a later build carries a higher number and is rejected instead of
/// being decoded into the older shape and overwritten; a state from the first
/// release carries no number and decodes with the defaults below.
///
/// `pipeline` is the Task 14 snapshot and is only meaningful with the
/// `sensitivity` it was taken at (the stock core bakes sensitivity into its
/// state), so the initializer takes them as one snapshot value. `journalFile` is
/// a file name, never a path: the app container moves between installs. The
/// sensor serial is not part of that name; it is hashed because `rawState`
/// values travel with backups.
public struct SibionicsState: Codable, Equatable {
    /// The newest schema this build writes and reads.
    ///
    /// Version 1 is the first release. Version 2 distinguishes a persisted
    /// `autoResetDays` from the value the pre-toggle build always wrote: that
    /// build had no toggle and stored `22` for every SIBIONICS2 sensor. Version 1
    /// did have the toggle, but it also re-encoded those old `22` values as
    /// version 1 without migrating them, so a stored `22` under version 1 (or no
    /// version) cannot be told apart from an explicit round-1 choice. Because
    /// that build is an unreleased prerelease and the reset is irreversible, such
    /// a value decodes as disabled and the user can turn it back on. Version 3
    /// adds ``liveWatermarkIndex``, which is optional, so a version-2 state
    /// decodes with no watermark and falls back to the old freshness rule.
    /// ``sensitivitySource`` was added without a bump for the same reason: it is
    /// optional in the decoder and derived from the identity when absent. Every
    /// field added after the first release is optional in the decoder and
    /// defaults here, so a versionless state still decodes. A version this build
    /// does not know is rejected as a whole instead of being decoded into a shape
    /// this build would then overwrite.
    public static let currentSchemaVersion = 3

    public var schemaVersion: Int
    public var identity: SibionicsIdentity
    public var variant: SibionicsVariant
    public var protocolMode: SibionicsProtocolMode
    public var sensitivity: Float
    /// Where ``sensitivity`` came from: the label's short code, a SiBionics 2
    /// probe code, the model default, or the user's own choice on the settings
    /// screen. Optional in the encoding so a state written before this field
    /// existed still decodes; it is then derived from the identity and the
    /// stored value.
    public var sensitivitySource: SibionicsSensitivitySource
    public var address: [UInt8]?
    /// Local CoreBluetooth handle explicitly selected during nearby onboarding.
    public var peripheralIdentifier: UUID?
    public var sessionStart: Date?
    /// Whether `sessionStart` came from the sensor rather than a `Date()`
    /// placeholder the old driver had to guess at pairing. Consumers must not
    /// derive a reset deadline or lifetime progress from an unverified start.
    public var sessionStartVerified: Bool
    /// The next index to request for paging. A replay lowers this while it
    /// fetches a hole, so it is **not** a publication anchor: use
    /// ``liveWatermarkIndex`` for that.
    public var lastIndex: Int?
    /// The highest sensor index ever seen on an arriving page, monotone for one
    /// wear. It is never lowered by a history request, so it says where the wear
    /// was last observed live even when ``lastIndex`` has been wound back to page
    /// through a gap. The replay gate compares against it; nil means no page has
    /// been observed yet (a fresh pairing, or a restarted wear).
    public var liveWatermarkIndex: Int?
    /// Only meaningful together with ``lastReadingAt``.
    public var lastGlucoseMgdl: Float?
    /// When ``lastGlucoseMgdl`` was observed. A glucose value without a date is
    /// not a reading, so the initializer and both decoders clear the pair
    /// together. Only a value newer than the caller's freshness window may be
    /// passed to the reset comfort gate; Task 18 enforces that window before
    /// calling `SibionicsResetPolicy.evaluate`.
    public var lastReadingAt: Date?
    public var journalFile: String
    public var autoResetDays: Int
    public var postponedUntil: Date?
    public var lastReminderAt: Date?
    /// When a SIBIONICS2 maintenance reset was last written, and what happened
    /// to it. The settings screen reads both; neither carries the serial.
    public var lastResetAt: Date?
    /// `sent` once the reset packet reached the transport. Kept as a string so
    /// a future acknowledgement state can be added without changing the
    /// encoding of existing values.
    public var lastResetResult: String?
    /// True when the state was migrated from the previous TrioSensorKit driver.
    /// It survives persistence so the UI can still show the calibration-drop
    /// notice after the manager has begun rebuilding the journal.
    public var migratedFromLegacy: Bool?
    /// The session epoch (the tracked start's whole-second timestamp) for which
    /// the calibration-drop notice was acknowledged. A different sensor or a
    /// new session does not inherit the acknowledgement.
    public var legacyNoticeAcknowledgedEpoch: String?
    /// The session epoch for which the calibration-drop event was sent, so a
    /// relaunch does not repeat it and a missing delegate does not lose it.
    public var upgradeNoticeEventEpoch: String?
    /// Whether a history replay already rebuilt this state's journal to the
    /// live frontier. It stops a later "Restore history" tap from clearing and
    /// downloading the same wear again.
    public var historyReplayCompleted: Bool?
    /// Reference readings the published value is corrected with. Optional in
    /// the encoding: a state written before this field existed decodes with no
    /// references, and the factory value is published unchanged.
    public var calibration: SibionicsCalibration?
    public var pipeline: Data?

    /// - Parameters:
    ///   - variant: defaults to `identity.variant`; the two are kept equal.
    ///   - journalFile: defaults to ``journalFile(forSerial:)`` of the identity.
    ///   - autoResetDays: defaults to ``SibionicsResetPolicy/defaultDays`` for
    ///     SIBIONICS2, the disabled sentinel for every other variant.
    ///   - pipeline: when present, its own `sensitivity` is the state's
    ///     sensitivity, because the snapshot bytes are only meaningful at the
    ///     value they were produced with. The `sensitivity` argument is used
    ///     when there is no snapshot.
    ///   - sensitivitySource: defaults to the provenance the identity implies;
    ///     a value that does not match its label is recorded as manual.
    public init(
        identity: SibionicsIdentity,
        variant: SibionicsVariant? = nil,
        protocolMode: SibionicsProtocolMode = .unknown,
        sensitivity: Float,
        sensitivitySource: SibionicsSensitivitySource? = nil,
        address: [UInt8]? = nil,
        peripheralIdentifier: UUID? = nil,
        sessionStart: Date? = nil,
        sessionStartVerified: Bool = false,
        lastIndex: Int? = nil,
        liveWatermarkIndex: Int? = nil,
        lastGlucoseMgdl: Float? = nil,
        lastReadingAt: Date? = nil,
        journalFile: String? = nil,
        autoResetDays: Int? = nil,
        postponedUntil: Date? = nil,
        lastReminderAt: Date? = nil,
        lastResetAt: Date? = nil,
        lastResetResult: String? = nil,
        migratedFromLegacy: Bool? = nil,
        calibration: SibionicsCalibration? = nil,
        pipeline: SibionicsPipelineSnapshot? = nil
    ) {
        let resolvedVariant = variant ?? identity.variant
        self.schemaVersion = Self.currentSchemaVersion
        self.identity = identity
        self.variant = resolvedVariant
        self.protocolMode = protocolMode
        let resolvedSensitivity = pipeline?.sensitivity ?? sensitivity
        self.sensitivity = resolvedSensitivity
        self.sensitivitySource = sensitivitySource ?? SibionicsSensitivity.source(
            for: resolvedSensitivity,
            shortCode: identity.shortCode,
            variant: resolvedVariant,
            probeCode: identity.probeCode
        )
        self.address = address
        self.peripheralIdentifier = peripheralIdentifier
        self.sessionStart = sessionStart
        self.sessionStartVerified = sessionStartVerified
        self.lastIndex = lastIndex
        self.liveWatermarkIndex = liveWatermarkIndex
        if let lastReadingAt, let lastGlucoseMgdl {
            self.lastReadingAt = lastReadingAt
            self.lastGlucoseMgdl = lastGlucoseMgdl
        } else {
            self.lastReadingAt = nil
            self.lastGlucoseMgdl = nil
        }
        self.journalFile = journalFile ?? Self.journalFile(forSerial: identity.serial)
        self.autoResetDays = autoResetDays ?? SibionicsResetPolicy.normalizedDays(
            variant: resolvedVariant,
            persistedDays: 0,
            hasPersistedSetting: false
        )
        self.postponedUntil = postponedUntil
        self.lastReminderAt = lastReminderAt
        self.lastResetAt = lastResetAt
        self.lastResetResult = lastResetResult
        self.migratedFromLegacy = migratedFromLegacy
        self.calibration = calibration?.isEmpty == false ? calibration : nil
        self.pipeline = pipeline?.data
    }

    private enum CodingKeys: String, CodingKey {
        case schemaVersion
        case identity
        case variant
        case protocolMode
        case sensitivity
        case sensitivitySource
        case address
        case peripheralIdentifier
        case sessionStart
        case sessionStartVerified
        case lastIndex
        case liveWatermarkIndex
        case lastGlucoseMgdl
        case lastReadingAt
        case journalFile
        case autoResetDays
        case postponedUntil
        case lastReminderAt
        case lastResetAt
        case lastResetResult
        case migratedFromLegacy
        case legacyNoticeAcknowledgedEpoch
        case upgradeNoticeEventEpoch
        case historyReplayCompleted
        case calibration
        case pipeline
    }

    /// Decodes a state written by any released build.
    ///
    /// - A missing schema version means version 1, the shape the first release
    ///   wrote: every field is either present or defaulted here.
    /// - A version newer than ``currentSchemaVersion`` is rejected, so a state a
    ///   later release wrote is never silently down-converted and overwritten.
    /// - Only `identity` is required. Every other field falls back to the same
    ///   value the memberwise initializer would have chosen, so a release that
    ///   adds a field cannot make an existing user's sensor undecodable.
    /// - Version 1 had the toggle, but it also re-encoded pre-toggle states that
    ///   carried the old `autoResetDays = 22` default, so a stored `22` there is
    ///   indistinguishable from an explicit choice. Migrating it to the disabled
    ///   sentinel is what makes the default-off reset reach those users; a version
    ///   2 state keeps `22`, because this build writes nothing else there without
    ///   the toggle.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let storedVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion)
            ?? 1
        guard storedVersion >= 1, storedVersion <= Self.currentSchemaVersion else {
            throw DecodingError.dataCorruptedError(
                forKey: .schemaVersion,
                in: container,
                debugDescription: "SibionicsState schema \(storedVersion) is not supported by this build"
            )
        }
        guard let identity = try container.decodeIfPresent(
            SibionicsIdentity.self,
            forKey: .identity
        ) else {
            throw DecodingError.keyNotFound(
                CodingKeys.identity,
                DecodingError.Context(
                    codingPath: decoder.codingPath,
                    debugDescription: "SibionicsState has no sensor identity"
                )
            )
        }

        let variant = try container.decodeIfPresent(SibionicsVariant.self, forKey: .variant)
            ?? identity.variant
        self.schemaVersion = Self.currentSchemaVersion
        self.identity = identity
        self.variant = variant
        self.protocolMode = try container.decodeIfPresent(
            SibionicsProtocolMode.self,
            forKey: .protocolMode
        ) ?? .unknown
        self.sensitivity = try container.decodeIfPresent(Float.self, forKey: .sensitivity)
            ?? SibionicsSensitivity.sensitivityFor(
                shortCode: identity.shortCode,
                variant: variant,
                probeCode: identity.probeCode
            )
        self.sensitivitySource = try container.decodeIfPresent(
            SibionicsSensitivitySource.self,
            forKey: .sensitivitySource
        ) ?? SibionicsSensitivity.source(
            for: self.sensitivity,
            shortCode: identity.shortCode,
            variant: variant,
            probeCode: identity.probeCode
        )
        self.address = try container.decodeIfPresent([UInt8].self, forKey: .address)
        self.peripheralIdentifier = try container.decodeIfPresent(UUID.self, forKey: .peripheralIdentifier)
        self.sessionStart = try container.decodeIfPresent(Date.self, forKey: .sessionStart)
        self.sessionStartVerified = try container.decodeIfPresent(
            Bool.self,
            forKey: .sessionStartVerified
        ) ?? false
        self.lastIndex = try container.decodeIfPresent(Int.self, forKey: .lastIndex)
        self.liveWatermarkIndex = try container.decodeIfPresent(
            Int.self,
            forKey: .liveWatermarkIndex
        )
        let glucose = try container.decodeIfPresent(Float.self, forKey: .lastGlucoseMgdl)
        let readingAt = try container.decodeIfPresent(Date.self, forKey: .lastReadingAt)
        if let glucose, let readingAt {
            self.lastGlucoseMgdl = glucose
            self.lastReadingAt = readingAt
        } else {
            self.lastGlucoseMgdl = nil
            self.lastReadingAt = nil
        }
        self.journalFile = try container.decodeIfPresent(String.self, forKey: .journalFile)
            ?? Self.journalFile(forSerial: identity.serial)
        var days = try container.decodeIfPresent(Int.self, forKey: .autoResetDays)
            ?? SibionicsResetPolicy.normalizedDays(
                variant: variant,
                persistedDays: SibionicsResetPolicy.defaultDays,
                hasPersistedSetting: false
            )
        if storedVersion < 2, days == SibionicsResetPolicy.enabledDays {
            // Version 1 had no toggle and always wrote the 22-day default, so
            // this value cannot be a user choice.
            days = SibionicsResetPolicy.disabledDays
        }
        self.autoResetDays = days
        self.postponedUntil = try container.decodeIfPresent(Date.self, forKey: .postponedUntil)
        self.lastReminderAt = try container.decodeIfPresent(Date.self, forKey: .lastReminderAt)
        self.lastResetAt = try container.decodeIfPresent(Date.self, forKey: .lastResetAt)
        self.lastResetResult = try container.decodeIfPresent(String.self, forKey: .lastResetResult)
        self.migratedFromLegacy = try container.decodeIfPresent(
            Bool.self,
            forKey: .migratedFromLegacy
        )
        self.legacyNoticeAcknowledgedEpoch = try container.decodeIfPresent(
            String.self,
            forKey: .legacyNoticeAcknowledgedEpoch
        )
        self.upgradeNoticeEventEpoch = try container.decodeIfPresent(
            String.self,
            forKey: .upgradeNoticeEventEpoch
        )
        self.historyReplayCompleted = try container.decodeIfPresent(
            Bool.self,
            forKey: .historyReplayCompleted
        )
        self.calibration = try container.decodeIfPresent(
            SibionicsCalibration.self,
            forKey: .calibration
        )
        self.pipeline = try container.decodeIfPresent(Data.self, forKey: .pipeline)
    }

    /// The stable journal file name for one sensor.
    ///
    /// Derived from the serial so a relocated app container finds the same
    /// journal, and hashed so the serial does not become a file-system name.
    public static func journalFile(forSerial serial: String) -> String {
        let normalized = serial
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        let digest = SHA256.hash(data: Data(normalized.utf8))
        let hex = digest.map { String(format: "%02x", $0) }.joined()
        return "journal-\(hex).bin"
    }

    /// Drops a glucose value that has no observation date, and a date with no
    /// value: neither half is a reading on its own.
    mutating func clearIncompleteReading() {
        if lastReadingAt == nil || lastGlucoseMgdl == nil {
            lastReadingAt = nil
            lastGlucoseMgdl = nil
        }
    }
}

/// A Task 14 snapshot and the sensitivity it was produced at. The core bakes
/// sensitivity into its state, so restoring the bytes at another sensitivity
/// would silently produce wrong values.
public struct SibionicsPipelineSnapshot: Codable, Equatable {
    public let sensitivity: Float
    public let data: Data

    public init(sensitivity: Float, data: Data) {
        self.sensitivity = sensitivity
        self.data = data
    }
}

public extension SibionicsState {
    /// The key that holds the encoded state in the manager's `rawState`.
    /// It carries no sensor identity.
    static let rawStateKey = "sibionicsState"

    /// The encoded form written to LoopKit's `rawState`. An empty dictionary
    /// means encoding failed; the caller keeps its previous raw state.
    var rawState: [String: Any] {
        guard let data = try? JSONEncoder().encode(self) else { return [:] }
        return [Self.rawStateKey: data]
    }
}

// MARK: - Protocol mode persistence

/// The protocol mode has no raw value in the transport; the persisted spelling
/// is fixed here so a state written today decodes the same forever.
extension SibionicsProtocolMode: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let value = try container.decode(String.self)
        switch value {
        case "unknown":
            self = .unknown
        case "chinese":
            self = .chinese
        case "v120":
            self = .v120
        default:
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unknown protocol mode"
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(stateValue)
    }

    private var stateValue: String {
        switch self {
        case .unknown: return "unknown"
        case .chinese: return "chinese"
        case .v120: return "v120"
        }
    }
}

// MARK: - Raw-state decoding and legacy migration

/// Reads a manager's raw state.
///
/// One upgrade path, two formats: the encoded ``SibionicsState`` written by
/// this kit, and the flat `SensorCGMManagerState` dictionary the previous
/// `TrioSensorKit` manager wrote. A stored state that exists but cannot be
/// decoded is a hard `nil`; it never falls through to the legacy keys, so a
/// damaged state cannot resurrect stale identity or cursors.
public enum SibionicsStateDecoder {
    public static func decode(_ raw: [String: Any]) -> SibionicsState? {
        if let stored = raw[SibionicsState.rawStateKey] {
            guard let data = stored as? Data,
                  var state = try? JSONDecoder().decode(SibionicsState.self, from: data)
            else { return nil }
            state.clearIncompleteReading()
            return state
        }
        return decodeLegacy(raw)
    }

    /// Migrates the raw state of the previous SiBionics manager.
    ///
    /// Mapping is by value, never by proximity: the legacy variant ordinal and
    /// protocol integer must be one this kit knows (GS3's iOS and Android
    /// ordinals both mean `.gs3`). When the variant is absent or unknown, or a
    /// protocol integer is present but unknown, the whole state is `nil` and
    /// the sensor starts fresh; no field is defaulted to a plausible-looking
    /// variant. An absent protocol integer is the old driver's "not probed
    /// yet" and maps to `.unknown`.
    ///
    /// Legacy calibration points and the old algorithm context are not
    /// migrated: the kit's reference layer stores a different shape (the
    /// display value each reference was taken against) and inventing that
    /// number for an old point would apply a correction nobody measured. The
    /// pipeline snapshot also has a different format.
    public static func decodeLegacy(_ raw: [String: Any]) -> SibionicsState? {
        guard let serial = raw["sensorSerial"] as? String,
              !serial.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let driverState = raw["driverState"] as? [String: Data]
        else { return nil }

        guard let variant = legacyVariant(
            driverState["sibionics_variant_\(serial)"].flatMap { legacyInteger($0) }
        ) else { return nil }

        let protocolMode: SibionicsProtocolMode
        if let value = driverState["sibionics_protocol_\(serial)"] {
            guard let mapped = legacyProtocol(legacyInteger(value)) else { return nil }
            protocolMode = mapped
        } else {
            protocolMode = .unknown
        }

        let qrSerial = driverState["sibionics_qr_serial_\(serial)"]
            .flatMap { legacyString($0) }
            .flatMap { $0.isEmpty ? nil : $0 }
        guard let baseIdentity = SibionicsQR.identity(
            raw: qrSerial ?? serial,
            variant: variant,
            bleName: serial
        ) else { return nil }

        let override = driverState["sibionics_short_code_override_\(serial)"]
            .flatMap { legacyString($0) }
            .map { $0.uppercased().filter { $0.isLetter || $0.isNumber } }
        let shortCode = (override?.count == 8 ? override : nil) ?? baseIdentity.shortCode
        let identity = SibionicsIdentity(
            serial: baseIdentity.serial,
            batch: baseIdentity.batch,
            shortCode: shortCode,
            probeCode: baseIdentity.probeCode,
            variant: variant
        )

        let address = driverState["sibionics_mac_\(serial)"]
            .flatMap { legacyString($0) }
            .flatMap { parseMAC($0) }
        let lastIndex = driverState["sibionics_last_index_\(serial)"]
            .flatMap { legacyInteger($0) }
            .flatMap { $0 >= 0 ? $0 : nil }
        let lastGlucose = (raw["latestGlucoseMgDl"] as? Double)
            .map(Float.init)
            .flatMap { $0.isFinite ? $0 : nil }
        let lastReadingAt = raw["latestReadingDate"] as? Date

        return SibionicsState(
            identity: identity,
            protocolMode: protocolMode,
            sensitivity: SibionicsSensitivity.sensitivityFor(
                shortCode: shortCode,
                variant: variant,
                probeCode: baseIdentity.probeCode
            ),
            address: address,
            sessionStart: raw["sensorStartDate"] as? Date,
            sessionStartVerified: (raw["sensorStartDateVerified"] as? Bool) ?? false,
            lastIndex: lastIndex,
            lastGlucoseMgdl: lastGlucose,
            lastReadingAt: lastReadingAt,
            migratedFromLegacy: true
        )
    }

    // MARK: - Legacy value mapping

    /// The old `SiBionicsVariant` ordinals are fixed: `0` chinese, `1` eu,
    /// `2` hematonix, `3` sibionics2, `4` gs3iOS, `5` gs3Android. Both GS3
    /// spellings are the same family here.
    private static func legacyVariant(_ ordinal: Int?) -> SibionicsVariant? {
        switch ordinal {
        case 0: return .chinese
        case 1: return .eu
        case 2: return .hematonix
        case 3: return .sibionics2
        case 4, 5: return .gs3
        default: return nil
        }
    }

    /// The old `SiBionicsProtocolMode` ordinals: `0` unknown, `1` chinese,
    /// `2` v120.
    private static func legacyProtocol(_ value: Int?) -> SibionicsProtocolMode? {
        switch value {
        case 0: return .unknown
        case 1: return .chinese
        case 2: return .v120
        default: return nil
        }
    }

    /// The old state store wrote every number as the UTF-8 text of a `Double`.
    /// A value that is not an exact integer is not a value this kit wrote.
    private static func legacyInteger(_ data: Data) -> Int? {
        guard let text = String(data: data, encoding: .utf8),
              let value = Double(text.trimmingCharacters(in: .whitespacesAndNewlines)),
              value.isFinite,
              let integer = Int(exactly: value)
        else { return nil }
        return integer
    }

    private static func legacyString(_ data: Data) -> String? {
        String(data: data, encoding: .utf8)
    }

    /// "AA:BB:CC:DD:EE:FF", big-endian, as the old driver wrote it. An all-zero
    /// or all-`FF` address is a placeholder the old driver refused to use, so
    /// it is dropped rather than persisted again.
    private static func parseMAC(_ text: String) -> [UInt8]? {
        let parts = text.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 6 else { return nil }
        var bytes: [UInt8] = []
        for part in parts {
            guard part.count == 2, let byte = UInt8(part, radix: 16) else { return nil }
            bytes.append(byte)
        }
        guard !bytes.allSatisfy({ $0 == 0x00 }),
              !bytes.allSatisfy({ $0 == 0xFF })
        else { return nil }
        return bytes
    }
}
