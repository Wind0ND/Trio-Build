import Foundation
import LoopKit
@testable import OttaiKit
import Testing

@Suite("Ottai reconnect grid priority") struct OttaiReconnectGridRecoveryTests {
    private let now = Date(timeIntervalSince1970: 1_800_001_200)

    @Test("Unconfirmed history survives restore and out-of-order acknowledgments") func durableGap() throws {
        var state = OttaiCGMManagerState()
        state.lastGridSequence = 100
        state.observeGrid(120, firstUsable: 30)
        #expect(state.pendingHistoryGrid == [105, 110, 115, 120])
        state.pendingHistoryGrid.remove(120)
        var restored = try #require(OttaiCGMManagerState(rawValue: state.rawValue))
        #expect(restored.pendingHistoryGrid == [105, 110, 115])
        restored.resetSensorSession()
        #expect(restored.pendingHistoryGrid.isEmpty)
    }

    @Test("A stale M8 counter needs independent sequence timing before a live frame can be re-dated") func liveCounterDrift() {
        let activation = now.addingTimeInterval(-12_070)
        let valid = OttaiCGMManager.verifiedGridDate(sequence: 200, activatedAt: activation, receivedAt: now)
        #expect(valid == now.addingTimeInterval(-10))
        #expect(OttaiCGMManager.verifiedGridDate(sequence: 20, activatedAt: activation, receivedAt: now) == nil)
        #expect(OttaiCGMManager.verifiedGridDate(sequence: 300, activatedAt: activation, receivedAt: now) == nil)
    }

    @Test("Rated wear and warmup are independent of displayed extension and drifting clocks") func ratedWindow() {
        #expect(OttaiCGMManager.acceptsForHost(elapsed: 1801, wallAge: 2000, warmup: 1800, ratedWear: 10000))
        #expect(!OttaiCGMManager.acceptsForHost(elapsed: 1800, wallAge: 9000, warmup: 1800, ratedWear: 10000))
        #expect(!OttaiCGMManager.acceptsForHost(elapsed: 9500, wallAge: 10000, warmup: 1800, ratedWear: 10000))
        #expect(!OttaiCGMManager.acceptsForHost(elapsed: 10000, wallAge: 9500, warmup: 1800, ratedWear: 10000))
        #expect(!OttaiCGMManager.acceptsForHost(elapsed: nil, wallAge: 9500, warmup: 1800, ratedWear: 10000))
    }

    @Test("The same connected-grid target is rate limited while a newer target can recover") func connectedRecoveryThrottle() {
        var throttle = OttaiGridRecoveryThrottle()
        let first = throttle.reserve(target: 120, now: now)
        let early = throttle.reserve(target: 120, now: now + 59)
        let retry = throttle.reserve(target: 120, now: now + 60)
        let exhausted = throttle.reserve(target: 120, now: now + 120)
        let next = throttle.reserve(target: 125, now: now + 121)
        #expect(first)
        #expect(!early)
        #expect(retry)
        #expect(!exhausted)
        #expect(next)
    }

    @Test("A rejected connected grid frame cannot discard the earlier history cursor") func connectedFaultPreservesHistory() {
        let pending = OttaiReconnectGridRecovery.preservedCursor(pending: nil, previousGrid: 100)
        #expect(pending == 100) // Invalid120 may advance the receive watermark, never this cursor.
        let next = OttaiReconnectGridRecovery.preservedCursor(pending: pending, previousGrid: 120)
        #expect(next == 100) // Valid121 must still request105/110/115.
        #expect(OttaiReconnectGridRecovery.preservedCursor(pending: 80, previousGrid: 100) == 80)
        #expect(OttaiReconnectGridRecovery.preservedCursor(pending: nil, previousGrid: nil) == nil)
    }

    @Test("A long reconnect gap prioritizes the closest prior grid record") func selectsClosestGrid() {
        let priority = OttaiReconnectGridRecovery.target(
            latestLiveSequence: 124, lastGridSequence: 100, firstUsableSequence: 30,
            lastSubmittedAt: now - 1_200, now: now
        )
        #expect(priority == 120)
    }

    @Test("An exact five-minute gap or live grid point uses the usual path") func keepsRegularPath() {
        #expect(OttaiReconnectGridRecovery.target(
            latestLiveSequence: 124, lastGridSequence: 100, firstUsableSequence: 30,
            lastSubmittedAt: now - 300, now: now
        ) == nil)
        #expect(OttaiReconnectGridRecovery.target(
            latestLiveSequence: 125, lastGridSequence: 100, firstUsableSequence: 30,
            lastSubmittedAt: now - 1_200, now: now
        ) == nil)
    }

    @Test("An older grid or a warmup point is never requested as a new priority point") func skipsUnavailableGrid() {
        #expect(OttaiReconnectGridRecovery.target(
            latestLiveSequence: 124, lastGridSequence: 125, firstUsableSequence: 30,
            lastSubmittedAt: now - 600, now: now
        ) == nil)
        #expect(OttaiReconnectGridRecovery.target(
            latestLiveSequence: 34, lastGridSequence: 25, firstUsableSequence: 31,
            lastSubmittedAt: now - 600, now: now
        ) == nil)
    }

    @Test("A grid at the receive watermark may still need submission") func rechecksReceivedGrid() {
        #expect(OttaiReconnectGridRecovery.target(
            latestLiveSequence: 124, lastGridSequence: 120, firstUsableSequence: 30,
            lastSubmittedAt: now - 600, now: now
        ) == 120)
    }

    @Test("The priority point must be current and newer than the last submission") func verifiesSampleTime() {
        #expect(OttaiReconnectGridRecovery.isFresh(sampleDate: now - 120, newerThan: now - 600, now: now))
        #expect(!OttaiReconnectGridRecovery.isFresh(sampleDate: now - 301, newerThan: now - 600, now: now))
        #expect(!OttaiReconnectGridRecovery.isFresh(sampleDate: now - 120, newerThan: now - 120, now: now))
        #expect(!OttaiReconnectGridRecovery.isFresh(sampleDate: now + 1, newerThan: now - 600, now: now))
    }

    @Test("Grid submission time is independent of sample time and resets with the sensor") func persistsSubmissionTime() throws {
        var state = OttaiCGMManagerState()
        state.latestForwardedToLoopAt = now - 120
        state.lastGridSubmissionAt = now
        var restored = try #require(OttaiCGMManagerState(rawValue: state.rawValue))
        #expect(restored.latestForwardedToLoopAt == now - 120)
        #expect(restored.lastGridSubmissionAt == now)
        restored.resetSensorSession()
        #expect(restored.latestForwardedToLoopAt == nil)
        #expect(restored.lastGridSubmissionAt == nil)
        #expect(OttaiCGMManagerState(rawValue: [:])?.lastGridSubmissionAt == nil)
    }
}

@Suite("Ottai Wake Target Tests") struct OttaiWakeTargetTests {
    private static func candidate(_ mac: String, rssi: Int? = nil) -> OttaiSensorCandidate {
        OttaiSensorCandidate(mac: mac, rssi: rssi)
    }

    @Test("M8 package codes identify a sensor only through a complete GS1 serial")
    func packageIdentity() {
        let product = "0106975130610259"
        let fields = product + "112601011727010110BATCH"
        let example = fields + "\u{1D}21aabbccddeeff"
        #expect(OttaiApplicatorCode.mac(fromDataMatrix: example) == "AABBCCDDEEFF")
        #expect(OttaiApplicatorCode.mac(fromDataMatrix: "]d2" + example) == "AABBCCDDEEFF")
        #expect(OttaiApplicatorCode.mac(fromPayload: "aa:bb:cc:dd:ee:ff") == "AABBCCDDEEFF")
        #expect(OttaiApplicatorCode.mac(fromPayload: "6975130610259") == nil)
        for invalid in [product, "6975130610259", fields + "21aabbccddeeff", example + "0",
                        example + "\u{1D}21AABBCCDDEEFF", fields + "\u{1D}21AABBCCDDEEFZ",
                        example.replacingOccurrences(of: product, with: "0100000000000000")] {
            #expect(OttaiApplicatorCode.mac(fromDataMatrix: invalid) == nil)
        }
    }

    @Test("Bluetooth advertisement extracts MAC with optional trailing bytes")
    func rejectsNonAddressPayloads() {
        #expect(OttaiBLECentral.advertisedMAC(fromManufacturerData: Data([0, 0, 1, 2, 3, 4, 5, 6])) == "010203040506")
        #expect(OttaiBLECentral.advertisedMAC(fromManufacturerData: Data([0, 0, 1, 2, 3, 4, 5, 6, 0xAA, 0xBB])) == "010203040506")
        for length in [0, 2, 7] {
            #expect(OttaiBLECentral.advertisedMAC(fromManufacturerData: Data(repeating: 1, count: length)) == nil)
        }
        #expect(OttaiFrameParser.parseVersion(forDeviceVersion: "V1.9.0") == "V1.7")
        #expect(OttaiFrameParser.parseVersion(forDeviceVersion: "V2.1.3") == "V1.7")
    }

    @Test("A QR-selected MAC is matched case- and separator-insensitively") func matchesNormalizedTarget() {
        let candidates = [
            Self.candidate("AA:BB:CC:DD:EE:02", rssi: -70),
            Self.candidate("aa-bb-cc-dd-ee-01", rssi: -55)
        ]
        let match = OttaiWakeTargetMatcher.match(targetMAC: "AA:BB:CC:DD:EE:01", candidates: candidates)
        #expect(match?.mac == "aa-bb-cc-dd-ee-01")
        #expect(match?.rssi == -55)
    }

    @Test("A different advertiser never counts as the woken target") func rejectsWrongTarget() {
        let candidates = [Self.candidate("AA:BB:CC:DD:EE:02")]
        #expect(OttaiWakeTargetMatcher.match(targetMAC: "AA:BB:CC:DD:EE:01", candidates: candidates) == nil)
        #expect(OttaiWakeTargetMatcher.match(targetMAC: nil, candidates: candidates) == nil)
        #expect(OttaiWakeTargetMatcher.match(targetMAC: "not a mac", candidates: candidates) == nil)
    }

    @Test("The no-QR picker only offers eligible advertisers") func filtersRetiredCandidates() {
        let candidates = [
            Self.candidate("AA:BB:CC:DD:EE:01"),
            Self.candidate("AA:BB:CC:DD:EE:02")
        ]
        let eligible = OttaiWakeTargetMatcher.eligible(candidates, excluding: ["aa:bb:cc:dd:ee:02"])
        #expect(eligible.map(\.mac) == ["AA:BB:CC:DD:EE:01"])
    }
}

@Suite("Ottai Persisted State Tests") struct OttaiPersistedStateTests {
    private static let activatedAt = Date(timeIntervalSince1970: 1_800_000_000)

    private static func device(mac: String = "AA:BB:CC:DD:EE:01") -> DeviceInfo {
        DeviceInfo(
            mac: mac,
            serialNo: "SYNTHETIC-SERIAL",
            batchNo: "SYNTHETIC-BATCH",
            deviceType: "M8",
            deviceVersion: "1.8",
            coefficients: [1, 0, 0, 0, 1, 1, 1],
            k: 1,
            b: 1,
            produceTime: activatedAt.addingTimeInterval(-86_400),
            expireTime: activatedAt.addingTimeInterval(365 * 86_400),
            activeDuration: 10 * 86_400,
            preheatDuration: 3_600
        )
    }

    private static func record(mac: String) -> OttaiSensorRecord {
        OttaiSensorRecord(
            deviceInfo: device(mac: mac),
            keyGroup: OttaiKeyGroup(raw: Data(repeating: 0x42, count: 6)),
            activatedAt: activatedAt
        )
    }

    private static func writeLegacy(
        _ records: [OttaiSensorRecord],
        paths: OttaiSensorHistoryPaths
    ) throws {
        try FileManager.default.createDirectory(at: paths.legacyDirectory, withIntermediateDirectories: true)
        let data = try PropertyListSerialization.data(
            fromPropertyList: records.map(\.rawValue),
            format: .binary,
            options: 0
        )
        try data.write(to: paths.legacyFileURL, options: .atomic)
    }

    @Test("Legacy active sensor migrates only its own record from the old plist") func legacyActiveSensorMigration() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let paths = OttaiSensorHistoryPaths(root: root)
        let active = Self.record(mac: "AA:BB:CC:DD:EE:01")
        let unrelatedLegacy = Self.record(mac: "AA:BB:CC:DD:EE:99")
        let modernUnrelated = Self.record(mac: "AA:BB:CC:DD:EE:02")

        // Build 19: rawState only knows activeMAC; the full record/key lives in
        // the old shared file, alongside an unrelated sensor's record.
        try Self.writeLegacy([unrelatedLegacy, active], paths: paths)
        OttaiSensorHistoryStore.save([modernUnrelated], paths: paths)

        let loaded = OttaiSensorHistoryStore.load(paths: paths)
        var migrated = OttaiSensorHistoryStore.migrateActiveSensor(
            activeMAC: active.mac,
            existing: loaded,
            paths: paths
        )
        OttaiSensorHistoryStore.save(migrated, paths: paths)
        let after = OttaiSensorHistoryStore.load(paths: paths)

        #expect(after.map(\.mac).sorted() == [active.mac, modernUnrelated.mac].sorted())
        #expect(!after.contains { $0.mac == unrelatedLegacy.mac })
        let restoredActive = after.first { $0.mac == active.mac }
        #expect(restoredActive?.activatedAt == Self.activatedAt)
        #expect(restoredActive?.keyGroup.raw == Data(repeating: 0x42, count: 6))
        #expect(FileManager.default.fileExists(atPath: paths.legacyFileURL.path))
        #expect(FileManager.default.fileExists(atPath: paths.fileURL.path))

        // Retried construction does not duplicate the migrated record.
        migrated = OttaiSensorHistoryStore.migrateActiveSensor(activeMAC: active.mac, existing: after, paths: paths)
        #expect(migrated.count == after.count)

        // Without an explicit activeMAC, never infer one from a random record.
        let noActive = OttaiSensorHistoryStore.migrateActiveSensor(activeMAC: nil, existing: loaded, paths: paths)
        #expect(noActive.map(\.mac) == loaded.map(\.mac))
    }

    @Test("Old keys decode without inventing a newly paired sensor") func absentSensorStaysAbsent() {
        let raw: [String: Any] = [
            "latestReadingTimestamp": Self.activatedAt,
            "lastGridSequence": 42,
            "latestElapsedSeconds": 123.0,
            "sensorFaultKind": "obsolete",
            "sensorFaultState": 4,
            "telemetryTier": "minimal",
            "telemetryDisclosureShown": true
        ]
        let state = OttaiCGMManagerState(rawValue: raw)
        #expect(state != nil)
        #expect(state?.mac == nil)
        #expect(state?.sensors.current() == nil)
        #expect(state?.lastGridSequence == 42)
        #expect(state?.latestElapsedSeconds == 123)

        let roundTrip = state?.rawValue
        #expect(roundTrip?["lastGridSequence"] as? Int == 42)
        #expect(roundTrip?["sensorFaultKind"] as? String == "obsolete")
        #expect(roundTrip?["telemetryTier"] as? String == "minimal")
        #expect(roundTrip?["telemetryDisclosureShown"] as? Bool == true)
    }

    @Test("Wire redaction masks phone and SMS validCode while keeping status code") func wireRedactionCoversPhoneAndOTP() throws {
        let payload = try JSONSerialization.data(withJSONObject: [
            "phone": "13800138000",
            "validCode": "654321",
            "code": "OK"
        ])
        let redacted = OttaiEnvelopedClient.redactedJSON(payload)
        #expect(!redacted.contains("13800138000"))
        #expect(!redacted.contains("654321"))
        #expect(redacted.contains("OK"))
    }
}

@Suite("Ottai ingest batching and status observers", .serialized) struct OttaiIngestBatchingTests {
    @MainActor @Test("Ingest batches state updates once per sample and notifies status observers")
    func ingestBatchesSetStateAndNotifiesStatusObserver() async throws {
        let now = Date()
        let activatedAt = now.addingTimeInterval(-3_600)
        var initialState = OttaiCGMManagerState()
        let device = DeviceInfo(
            mac: "AA:BB:CC:DD:EE:01",
            serialNo: "SER1",
            batchNo: "BATCH1",
            deviceType: "M8",
            deviceVersion: "1.8",
            coefficients: [1, 0, 0, 0, 1, 1, 1],
            k: 1,
            b: 1,
            produceTime: activatedAt.addingTimeInterval(-86_400),
            expireTime: activatedAt.addingTimeInterval(365 * 86_400),
            activeDuration: 10 * 86_400,
            preheatDuration: 1_800
        )
        initialState.sensors.adopt(
            device,
            keyGroup: OttaiKeyGroup(raw: Data(repeating: 0x42, count: 6)),
            peripheralID: nil,
            activatedAt: activatedAt
        )
        let manager = try #require(OttaiCGMManager(rawState: initialState.rawValue))
        await Task.yield()
        manager.cancelReconnect()
        defer {
            manager.cancelReconnect()
            manager.cgmManagerDelegate = nil
        }
        let spy = OttaiBatchSpyDelegate()
        let statusSpy = OttaiStatusSpyObserver()
        let queue = DispatchQueue(label: "OttaiIngestBatchingTests")
        manager.delegateQueue = queue
        manager.cgmManagerDelegate = spy
        manager.addStatusObserver(statusSpy, queue: queue)

        let sample = GlucoseSample(
            date: now,
            valueMgDL: 120,
            trend: .stable,
            rateOfChangeMgDLPerMinute: 0,
            sequence: 60,
            rawBaseMgDL: 120,
            rawCurrent: 12,
            elapsedSeconds: 3_600,
            condition: nil,
            hasBlockingIssue: false,
            source: .realtime
        )
        manager.ingest(sample)

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            queue.async { continuation.resume() }
        }
        #expect(spy.didUpdateStateCount == 1)
        #expect(statusSpy.statuses.count == 1)
        #expect(statusSpy.statuses.last?.lastCommunicationDate != nil)
    }

    @MainActor @Test("Ingest forwards grid readings during configured extended wear and stops once extended wear ends")
    func ingestForwardsDuringExtendedWearAndStopsAfterExtension() async throws {
        let key = OttaiWearExtension.defaultsKey
        let previousExtraDays = UserDefaults.standard.object(forKey: key)
        defer {
            if let previousExtraDays {
                UserDefaults.standard.set(previousExtraDays, forKey: key)
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }

        let now = Date()
        let ratedWear: TimeInterval = 14 * 86_400

        func runIngest(elapsed: TimeInterval, sequence: UInt16, extraDays: Int, mac: String) async throws -> Int {
            UserDefaults.standard.set(extraDays, forKey: key)
            let activatedAt = now.addingTimeInterval(-elapsed)
            var initialState = OttaiCGMManagerState()
            let device = DeviceInfo(
                mac: mac,
                serialNo: "SER-" + mac,
                batchNo: "BATCH",
                deviceType: "M8",
                deviceVersion: "1.8",
                coefficients: [1, 0, 0, 0, 1, 1, 1],
                k: 1,
                b: 1,
                produceTime: activatedAt.addingTimeInterval(-86_400),
                expireTime: activatedAt.addingTimeInterval(365 * 86_400),
                activeDuration: ratedWear,
                preheatDuration: 1_800
            )
            initialState.sensors.adopt(
                device,
                keyGroup: OttaiKeyGroup(raw: Data(repeating: 0x42, count: 6)),
                peripheralID: nil,
                activatedAt: activatedAt
            )
            let manager = try #require(OttaiCGMManager(rawState: initialState.rawValue))
            await Task.yield()
            manager.cancelReconnect()
            defer {
                manager.cancelReconnect()
                manager.cgmManagerDelegate = nil
            }
            let spy = OttaiBatchSpyDelegate()
            let queue = DispatchQueue(label: "OttaiExtendedWearTests." + mac)
            manager.delegateQueue = queue
            manager.cgmManagerDelegate = spy

            let sample = GlucoseSample(
                date: now,
                valueMgDL: 118,
                trend: .stable,
                rateOfChangeMgDLPerMinute: 0,
                sequence: sequence,
                rawBaseMgDL: 118,
                rawCurrent: 12,
                elapsedSeconds: elapsed,
                condition: nil,
                hasBlockingIssue: false,
                source: .realtime
            )
            manager.ingest(sample)

            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                queue.async { continuation.resume() }
            }
            return spy.forwardedSampleCount
        }

        // 14d + 10m with +3d wear extension: forwarded to Trio.
        #expect(try await runIngest(elapsed: 14 * 86_400 + 600, sequence: 20_170, extraDays: 3, mac: "AA:BB:CC:DD:EE:02") == 1)
        // 17d + 5m past +3d wear extension: blocked.
        #expect(try await runIngest(elapsed: 17 * 86_400 + 300, sequence: 24_485, extraDays: 3, mac: "AA:BB:CC:DD:EE:03") == 0)
        // 14d + 10m with default 0 extra days: still blocked at rated 14d wear.
        #expect(try await runIngest(elapsed: 14 * 86_400 + 600, sequence: 20_170, extraDays: 0, mac: "AA:BB:CC:DD:EE:04") == 0)
    }

    @MainActor @Test("Extended wear ignores post-14d obsolete cmdState on reconnect while keeping mid-life faults terminal")
    func extendedWearObsoleteReconnectProtection() async throws {
        let key = OttaiWearExtension.defaultsKey
        let previousExtraDays = UserDefaults.standard.object(forKey: key)
        defer {
            if let previousExtraDays {
                UserDefaults.standard.set(previousExtraDays, forKey: key)
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }

        let now = Date()
        let ratedWear: TimeInterval = 14 * 86_400

        func makeState(age: TimeInterval, mac: String, fault: OttaiSensorFault.Kind? = nil) -> OttaiCGMManagerState {
            let activatedAt = now.addingTimeInterval(-age)
            var state = OttaiCGMManagerState()
            let device = DeviceInfo(
                mac: mac,
                serialNo: "SER-" + mac,
                batchNo: "BATCH",
                deviceType: "M8",
                deviceVersion: "1.8",
                coefficients: [1, 0, 0, 0, 1, 1, 1],
                k: 1,
                b: 1,
                produceTime: activatedAt.addingTimeInterval(-86_400),
                expireTime: activatedAt.addingTimeInterval(365 * 86_400),
                activeDuration: ratedWear,
                preheatDuration: 1_800
            )
            state.sensors.adopt(
                device,
                keyGroup: OttaiKeyGroup(raw: Data(repeating: 0x42, count: 6)),
                peripheralID: nil,
                activatedAt: activatedAt
            )
            state.sensorFault = fault
            return state
        }

        // 1. Mid-life sensor (day 5) with +3d extension: NOT in extended wear, obsolete fault still latches.
        UserDefaults.standard.set(3, forKey: key)
        let midLifeState = makeState(age: 5 * 86_400, mac: "AA:BB:CC:DD:EE:10")
        #expect(!midLifeState.isInConfiguredExtendedWear(at: now))
        let midLifeManager = try #require(OttaiCGMManager(rawState: midLifeState.rawValue))
        await Task.yield()
        midLifeManager.cancelReconnect()
        midLifeManager.markSensorFailed(OttaiSensorFault(kind: .deviceStateObsolete(state: 4), raw: Data([4]), receivedAt: now))
        #expect(midLifeManager.state.sensorNeedsReplacement)

        // 2. Default (0 extra days) at day 14+10m: NOT in extended wear, obsolete fault still latches.
        UserDefaults.standard.set(0, forKey: key)
        let defaultState = makeState(age: 14 * 86_400 + 600, mac: "AA:BB:CC:DD:EE:11")
        #expect(!defaultState.isInConfiguredExtendedWear(at: now))
        let defaultManager = try #require(OttaiCGMManager(rawState: defaultState.rawValue))
        await Task.yield()
        defaultManager.cancelReconnect()
        defaultManager.markSensorFailed(OttaiSensorFault(kind: .deviceStateObsolete(state: 4), raw: Data([4]), receivedAt: now))
        #expect(defaultManager.state.sensorNeedsReplacement)

        // 3. Configured +3d extension at day 14+10m with persisted obsolete fault:
        //    restoring clears the stale fault, new obsolete fault is ignored, and readings forward.
        UserDefaults.standard.set(3, forKey: key)
        let extState = makeState(age: 14 * 86_400 + 600, mac: "AA:BB:CC:DD:EE:12", fault: .deviceStateObsolete(state: 4))
        #expect(extState.isInConfiguredExtendedWear(at: now))
        let extManager = try #require(OttaiCGMManager(rawState: extState.rawValue))
        await Task.yield()
        extManager.cancelReconnect()
        defer {
            extManager.cancelReconnect()
            extManager.cgmManagerDelegate = nil
        }
        #expect(!extManager.state.sensorNeedsReplacement)
        extManager.markSensorFailed(OttaiSensorFault(kind: .deviceStateObsolete(state: 4), raw: Data([4]), receivedAt: now))
        #expect(!extManager.state.sensorNeedsReplacement)

        // Implausible signal fault MUST still latch even during extended wear.
        let spy = OttaiBatchSpyDelegate()
        let queue = DispatchQueue(label: "OttaiExtendedWearReconnectTests")
        extManager.delegateQueue = queue
        extManager.cgmManagerDelegate = spy
        extManager.ingest(GlucoseSample(
            date: now,
            valueMgDL: 115,
            trend: .stable,
            rateOfChangeMgDLPerMinute: 0,
            sequence: 20_170,
            rawBaseMgDL: 115,
            rawCurrent: 12,
            elapsedSeconds: 14 * 86_400 + 600,
            condition: nil,
            hasBlockingIssue: false,
            source: .realtime
        ))
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            queue.async { continuation.resume() }
        }
        #expect(spy.forwardedSampleCount == 1)

        extManager.markSensorFailed(OttaiSensorFault(kind: .signalImplausible, raw: Data(), receivedAt: now))
        #expect(extManager.state.sensorNeedsReplacement)
    }
}

private final class OttaiStatusSpyObserver: CGMManagerStatusObserver, @unchecked Sendable {
    private let lock = NSLock()
    private var recorded: [CGMManagerStatus] = []
    var statuses: [CGMManagerStatus] { lock.lock(); defer { lock.unlock() }; return recorded }
    func cgmManager(_: CGMManager, didUpdate status: CGMManagerStatus) {
        lock.lock()
        recorded.append(status)
        lock.unlock()
    }
}

private final class OttaiBatchSpyDelegate: CGMManagerDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var stateCount = 0
    private var forwardedCount = 0
    var didUpdateStateCount: Int { lock.lock(); defer { lock.unlock() }; return stateCount }
    var forwardedSampleCount: Int { lock.lock(); defer { lock.unlock() }; return forwardedCount }
    func startDateToFilterNewData(for _: CGMManager) -> Date? { nil }
    func cgmManager(_: CGMManager, hasNew result: CGMReadingResult) {
        if case let .newData(samples) = result {
            lock.lock()
            forwardedCount += samples.count
            lock.unlock()
        }
    }
    func cgmManager(_: CGMManager, hasNew _: [PersistedCgmEvent]) {}
    func cgmManagerWantsDeletion(_: CGMManager) async {}
    func cgmManagerDidUpdateState(_: CGMManager) { lock.lock(); stateCount += 1; lock.unlock() }
    func cgmManager(_: CGMManager, didUpdate _: CGMManagerStatus) {}
    func credentialStoragePrefix(for _: CGMManager) -> String { "test.ottai" }
    func deviceManager(_: LoopKit.DeviceManager, logEventForDeviceIdentifier _: String?, type _: DeviceLogEntryType,
                       message _: String, completion: ((Error?) -> Void)?) { completion?(nil) }
    @MainActor func issueAlert(_: LoopKit.Alert) async {}
    @MainActor func retractAlert(identifier _: LoopKit.Alert.Identifier) async {}
    @MainActor func doesIssuedAlertExist(identifier _: LoopKit.Alert.Identifier) async throws -> Bool { false }
    @MainActor func lookupAllUnretracted(managerIdentifier _: String) async throws -> [LoopKit.PersistedAlert] { [] }
    @MainActor func lookupAllUnacknowledgedUnretracted(managerIdentifier _: String) async throws -> [LoopKit.PersistedAlert] { [] }
    @MainActor func recordRetractedAlert(_: LoopKit.Alert, at _: Date) async throws {}
}
