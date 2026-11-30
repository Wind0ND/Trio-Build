import Foundation
import LoopKit
import XCTest
#if canImport(HiroSibionicsKit)
@testable import HiroSibionicsKit
#else
@testable import SibionicsSession
@testable import SibionicsCore
#endif

/// History backfill, replay, the upgrade path and reset execution.
///
/// Every serial, address and code in this file is a placeholder. The fake
/// transport is the Task 18 shape: it records session actions and never touches
/// CoreBluetooth.
final class SibionicsHistoryReplayTests: XCTestCase {
    private let notifyTag = SibionicsTransportCharacteristic.notifyFF31
    private let writeTag = SibionicsTransportCharacteristic.writeFF32
    private let address: [UInt8] = [0x02, 0x11, 0x22, 0x33, 0x44, 0x55]

    private final class Clock {
        var date = Date(timeIntervalSince1970: 1_700_000_000)
    }

    private final class Uptime {
        var value: TimeInterval = 0
    }

    private final class FakeTransport: SibionicsTransporting {
        var onEvent: (SibionicsTransportEvent) -> Void = { _ in }
        private(set) var sent: [SibionicsSessionAction] = []
        private(set) var connectDelays: [TimeInterval] = []
        private(set) var stopCount = 0

        func send(_ action: SibionicsSessionAction) {
            sent.append(action)
        }

        func connect(after delay: TimeInterval) {
            connectDelays.append(delay)
        }

        func stop() {
            stopCount += 1
        }

        func emit(_ event: SibionicsTransportEvent) {
            onEvent(event)
        }

        var resetWrites: [Data] {
            sent.compactMap { action in
                guard case let .write(tag, data) = action, tag == 0x32 else { return nil }
                return data == Data(SibionicsHandshake.reset()) ? data : nil
            }
        }

        var historyRequests: [Data] {
            sent.compactMap { action in
                guard case let .write(tag, data) = action, tag == 0x32 else { return nil }
                return data
            }
        }
    }

    private final class StatusObserver: CGMManagerStatusObserver {
        let expectation: XCTestExpectation?
        init(expectation: XCTestExpectation? = nil) {
            self.expectation = expectation
        }

        func cgmManager(_: CGMManager, didUpdate _: CGMManagerStatus) {
            expectation?.fulfill()
        }
    }

    @MainActor
    private final class RecordingDelegate: @preconcurrency CGMManagerDelegate {
        private let expectation: XCTestExpectation?
        private(set) var events: [PersistedCgmEvent] = []

        init(expectation: XCTestExpectation? = nil) {
            self.expectation = expectation
        }

        func startDateToFilterNewData(for _: CGMManager) -> Date? { nil }
        func cgmManager(_: CGMManager, hasNew _: CGMReadingResult) {}
        func cgmManager(_: CGMManager, hasNew events: [PersistedCgmEvent]) {
            self.events.append(contentsOf: events)
            expectation?.fulfill()
        }
        func cgmManagerWantsDeletion(_: CGMManager) async {}
        func cgmManagerDidUpdateState(_: CGMManager) {}
        func credentialStoragePrefix(for _: CGMManager) -> String { "test" }
        func cgmManager(_: CGMManager, didUpdate _: CGMManagerStatus) {}
        func issueAlert(_: Alert) async {}
        func retractAlert(identifier _: Alert.Identifier) async {}
        func doesIssuedAlertExist(identifier _: Alert.Identifier) async throws -> Bool { false }
        func lookupAllUnretracted(managerIdentifier _: String) async throws -> [PersistedAlert] { [] }
        func lookupAllUnacknowledgedUnretracted(managerIdentifier _: String) async throws -> [PersistedAlert] { [] }
        func recordRetractedAlert(_: Alert, at _: Date) async throws {}
        func deviceManager(
            _: DeviceManager,
            logEventForDeviceIdentifier _: String?,
            type _: DeviceLogEntryType,
            message _: String,
            completion _: ((Error?) -> Void)?
        ) {}
    }

    private var journalDirectories: [URL] = []

    override func tearDown() {
        for directory in journalDirectories {
            try? FileManager.default.removeItem(at: directory)
        }
        journalDirectories.removeAll()
        super.tearDown()
    }

    // MARK: - Fixtures

    private func identity(variant: SibionicsVariant = .eu) -> SibionicsIdentity {
        SibionicsIdentity(
            serial: "SN000000000019",
            batch: "B019",
            shortCode: "ABCD5678",
            probeCode: nil,
            variant: variant
        )
    }

    private func makeManager(
        clock: Clock,
        variant: SibionicsVariant = .eu,
        start: Date? = nil,
        startVerified: Bool = false,
        lastIndex: Int? = nil,
        liveWatermarkIndex: Int? = nil,
        lastGlucose: Float? = nil,
        lastReadingAt: Date? = nil,
        autoResetDays: Int? = nil,
        uptime: (() -> TimeInterval)? = nil
    ) -> (SibionicsCGMManager, FakeTransport) {
        let state = SibionicsState(
            identity: identity(variant: variant),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: startVerified,
            lastIndex: lastIndex,
            liveWatermarkIndex: liveWatermarkIndex,
            lastGlucoseMgdl: lastGlucose,
            lastReadingAt: lastReadingAt,
            autoResetDays: autoResetDays
        )
        return makeManager(state: state, clock: clock, uptime: uptime)
    }

    private func makeManager(
        state: SibionicsState,
        clock: Clock,
        journalDirectory: URL? = nil,
        uptime: (() -> TimeInterval)? = nil
    ) -> (SibionicsCGMManager, FakeTransport) {
        let transport = FakeTransport()
        let directory = journalDirectory ?? newJournalDirectory()
        let manager = SibionicsCGMManager(
            state: state,
            transport: transport,
            journalDirectory: directory,
            now: { clock.date },
            uptime: uptime ?? { ProcessInfo.processInfo.systemUptime }
        )
        return (manager, transport)
    }

    private func newJournalDirectory() -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("sibionics-replay-\(UUID().uuidString)", isDirectory: true)
        journalDirectories.append(directory)
        return directory
    }

    private func v120Handshake(_ opcode: UInt8) -> Data {
        var plaintext: [UInt8] = [0x04, opcode, 0x00, 0x00, 0x00]
        plaintext[4] = SibionicsKeys.checksum(Array(plaintext[0 ..< 4]))
        return Data(SibionicsKeys.encrypt(plaintext))
    }

    private func v120DataFrame(
        baseIndex: UInt16,
        baseEventTime: UInt32,
        entries: [(temp: UInt16, impedance: UInt16, glucose: UInt16, flags: UInt8)]
    ) -> Data {
        let count = entries.count
        var plaintext = [UInt8](repeating: 0, count: 9 + count * 8 + 1)
        let checksumIndex = plaintext.count - 1
        plaintext[0] = UInt8(checksumIndex)
        plaintext[1] = 0x08
        plaintext[2] = UInt8(count)
        plaintext[3] = UInt8(baseIndex & 0xFF)
        plaintext[4] = UInt8((baseIndex >> 8) & 0xFF)
        plaintext[5] = UInt8(baseEventTime & 0xFF)
        plaintext[6] = UInt8((baseEventTime >> 8) & 0xFF)
        plaintext[7] = UInt8((baseEventTime >> 16) & 0xFF)
        plaintext[8] = UInt8((baseEventTime >> 24) & 0xFF)

        for (i, entry) in entries.enumerated() {
            let offset = 9 + i * 8
            plaintext[offset] = UInt8(entry.temp & 0xFF)
            plaintext[offset + 1] = UInt8((entry.temp >> 8) & 0xFF)
            plaintext[offset + 2] = UInt8(entry.impedance & 0xFF)
            plaintext[offset + 3] = UInt8((entry.impedance >> 8) & 0xFF)
            plaintext[offset + 4] = UInt8(entry.glucose & 0xFF)
            plaintext[offset + 5] = UInt8((entry.glucose >> 8) & 0xFF)
            plaintext[offset + 6] = entry.flags
            plaintext[offset + 7] = 0x00
        }

        plaintext[checksumIndex] = SibionicsKeys.checksum(Array(plaintext[0 ..< checksumIndex]))
        return Data(SibionicsKeys.encrypt(plaintext))
    }

    private func entries(
        count: Int,
        rawTenths: UInt16 = 56,
        temperatureTenths: UInt16 = 248
    ) -> [(temp: UInt16, impedance: UInt16, glucose: UInt16, flags: UInt8)] {
        Array(
            repeating: (temp: temperatureTenths, impedance: 1200, glucose: rawTenths, flags: 0x01),
            count: count
        )
    }

    private func driveToStreaming(_ transport: FakeTransport) {
        transport.emit(.connected)
        transport.emit(.servicesResolved)
        transport.emit(.addressResolved(address))
        transport.emit(.notification(notifyTag, v120Handshake(0x01)))
        transport.emit(.notification(notifyTag, v120Handshake(0x08)))
    }

    private func emitPage(
        _ transport: FakeTransport,
        baseIndex: Int,
        count: Int,
        sessionStart: Date,
        rawTenths: UInt16 = 56
    ) {
        let baseTime = UInt32(sessionStart.timeIntervalSince1970)
            + UInt32((baseIndex - 1) * 60)
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(
                baseIndex: UInt16(baseIndex),
                baseEventTime: baseTime,
                entries: entries(count: count, rawTenths: rawTenths)
            )
        ))
    }

    private func emitRawPage(
        _ transport: FakeTransport,
        baseIndex: Int,
        count: Int,
        baseEventTime: UInt32,
        rawTenths: UInt16 = 56
    ) {
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(
                baseIndex: UInt16(baseIndex),
                baseEventTime: baseEventTime,
                entries: entries(count: count, rawTenths: rawTenths)
            )
        ))
    }

    private func emitPages(
        _ transport: FakeTransport,
        from: Int,
        through: Int,
        pageSize: Int = 5,
        sessionStart: Date,
        rawTenths: UInt16 = 56
    ) {
        var index = from
        while index <= through {
            let count = min(pageSize, through - index + 1)
            emitPage(
                transport,
                baseIndex: index,
                count: count,
                sessionStart: sessionStart,
                rawTenths: rawTenths
            )
            index += count
        }
    }

    private func fetch(_ manager: SibionicsCGMManager, file: StaticString = #filePath, line: UInt = #line) -> [NewGlucoseSample] {
        var result: CGMReadingResult?
        manager.fetchNewDataIfNeeded { result = $0 }
        guard let result else {
            XCTFail("fetchNewDataIfNeeded did not call its completion", file: file, line: line)
            return []
        }
        switch result {
        case let .newData(samples):
            return samples
        case .noData:
            return []
        case .unreliableData:
            XCTFail("unexpected unreliableData result", file: file, line: line)
            return []
        case let .error(error):
            XCTFail("unexpected error result: \(error)", file: file, line: line)
            return []
        }
    }

    private func values(_ samples: [NewGlucoseSample]) -> [Double] {
        samples.map { $0.quantity.doubleValue(for: .milligramsPerDeciliter) }
    }

    // MARK: - Replay determinism

    func testReplayIsDeterministic() {
        let base = Date(timeIntervalSince1970: 1_700_100_000)
        let pages = (0 ..< 6).map { page -> [SibionicsReading] in
            (0 ..< 5).map { offset in
                let index = page * 5 + offset + 1
                return SibionicsReading(
                    index: index,
                    rawMmol: 5.0 + Float(index % 7) * 0.1,
                    temperatureC: 24.8,
                    impedance: 1200,
                    eventTime: base.addingTimeInterval(TimeInterval(index - 1) * 60),
                    isCadence: index % 5 == 0
                )
            }
        }

        func run(_ directory: URL) -> (readings: [SibionicsReading], snapshot: Data, journalCount: Int, contiguous: Bool) {
            try? FileManager.default.createDirectory(
                at: directory,
                withIntermediateDirectories: true
            )
            let journal = SibionicsSampleJournal(
                url: directory.appendingPathComponent("journal.bin")
            )
            let pipeline = SibionicsStockPipeline(
                sensorID: "SN000000000019",
                variant: .eu,
                sensitivity: 1.44
            )
            var replay = SibionicsHistoryReplay(journal: journal, pipeline: pipeline)
            var produced: [SibionicsReading] = []
            for page in pages {
                produced.append(contentsOf: replay.ingest(page))
            }
            return (produced, pipeline.snapshot(), journal.samples.count, replay.isContiguous)
        }

        let first = run(newJournalDirectory())
        let second = run(newJournalDirectory())

        XCTAssertEqual(first.readings, second.readings)
        XCTAssertEqual(first.snapshot, second.snapshot)
        XCTAssertEqual(first.journalCount, 30)
        XCTAssertEqual(second.journalCount, 30)
        XCTAssertTrue(first.contiguous)
        XCTAssertTrue(second.contiguous)

        // Replaying the same journal again must not duplicate records and must
        // produce the same readings from a fresh pipeline.
        let directory = newJournalDirectory()
        let firstOnDisk = run(directory)
        XCTAssertEqual(firstOnDisk.readings, first.readings)

        let journal = SibionicsSampleJournal(url: directory.appendingPathComponent("journal.bin"))
        let pipeline = SibionicsStockPipeline(
            sensorID: "SN000000000019",
            variant: .eu,
            sensitivity: 1.44
        )
        var replayedAgain = SibionicsHistoryReplay(journal: journal, pipeline: pipeline)
        var producedAgain: [SibionicsReading] = []
        for page in pages {
            producedAgain.append(contentsOf: replayedAgain.ingest(page))
        }
        XCTAssertEqual(journal.samples.count, 30)
        XCTAssertEqual(producedAgain, first.readings)
        XCTAssertTrue(replayedAgain.isContiguous)
    }

    // MARK: - Restart, replay and publication

    func testReplayFromIndexOneWarmsPipelineBeforePublishing() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        // The saved cursor is the live frontier of this wear; the journal is
        // gone, so the upgrade replay has to rebuild it from index 1.
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true,
            lastIndex: 180
        )
        driveToStreaming(transport)

        // The first page below the cursor is replayed, never published.
        emitPage(transport, baseIndex: 1, count: 1, sessionStart: start)
        XCTAssertEqual(manager.session.status, .restoringHistory)
        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertEqual(fetch(manager).count, 0)

        // A full history from index 1 warms the new pipeline but publishes
        // nothing while the replay is in flight.
        emitPages(transport, from: 1, through: 175, sessionStart: start)
        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertEqual(fetch(manager).count, 0)

        // The page that reaches the live frontier is a contiguous continuation:
        // the replay ends and its fresh readings are published.
        emitPages(transport, from: 176, through: 180, sessionStart: start)
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertEqual(manager.session.status, .streaming)
        XCTAssertEqual(fetch(manager).count, 5)
    }

    func testRestartRecreatesPipelineAndDoesNotPublishUntilContiguous() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true
        )
        driveToStreaming(transport)

        // Feed the old session with a rising raw value so the vendor core
        // carries a non-zero correction into any reused pipeline.
        emitPages(
            transport,
            from: 1,
            through: 10,
            pageSize: 5,
            sessionStart: start,
            rawTenths: 100
        )
        _ = fetch(manager)

        emitPage(transport, baseIndex: 1, count: 1, sessionStart: start)
        XCTAssertEqual(manager.session.status, .restoringHistory)
        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertEqual(fetch(manager).count, 0)

        emitPages(transport, from: 1, through: 175, sessionStart: start)
        XCTAssertEqual(fetch(manager).count, 0)

        emitPages(transport, from: 176, through: 180, sessionStart: start)
        let published = values(fetch(manager))

        // A pipeline that had re-used the old session's delta/core state would
        // not match one fed only the new session's samples from minute one.
        XCTAssertEqual(published.count, 5)
        XCTAssertEqual(published, referenceValues(clock: clock, sessionStart: start))
        XCTAssertFalse(manager.isReplayingHistory)
    }

    /// The values a cold pipeline fed the same session from index 1 publishes
    /// for the final page. Comparing against it proves the restart rebuilt the
    /// pipeline instead of continuing the previous session's state.
    private func referenceValues(clock: Clock, sessionStart: Date) -> [Double] {
        let (reference, transport) = makeManager(
            clock: clock,
            start: sessionStart,
            startVerified: true
        )
        driveToStreaming(transport)
        emitPages(transport, from: 1, through: 175, sessionStart: sessionStart)
        _ = fetch(reference)
        emitPages(transport, from: 176, through: 180, sessionStart: sessionStart)
        return values(fetch(reference))
    }

    func testPartialJournalBlocksLiveValuesUntilContiguous() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true,
            lastIndex: 180
        )
        driveToStreaming(transport)

        emitPage(transport, baseIndex: 1, count: 1, sessionStart: start)
        XCTAssertTrue(manager.isReplayingHistory)

        // Pages 4 and 5 never arrive: the journal keeps a hole.
        emitPages(transport, from: 1, through: 3, sessionStart: start)
        emitPages(transport, from: 6, through: 180, sessionStart: start)

        // A live page does not open the gate while the hole remains.
        emitPages(transport, from: 181, through: 182, sessionStart: start)
        XCTAssertFalse(manager.isHistoryReplayContiguous)
        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertEqual(fetch(manager).count, 0)

        // Filling the hole makes the series contiguous, still without
        // publishing anything from the replay itself.
        emitPages(transport, from: 4, through: 5, sessionStart: start)
        XCTAssertTrue(manager.isHistoryReplayContiguous)
        XCTAssertEqual(fetch(manager).count, 0)

        // The next contiguous live page ends the replay and publishes.
        emitPages(transport, from: 183, through: 187, sessionStart: start)
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertGreaterThan(fetch(manager).count, 0)
    }

    func testForeignResetDoesNotCorruptPipeline() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true
        )
        driveToStreaming(transport)

        emitPages(
            transport,
            from: 1,
            through: 10,
            sessionStart: start,
            rawTenths: 100
        )
        _ = fetch(manager)
        XCTAssertGreaterThan(manager.journalSampleCount, 0)

        // Another app reset the sensor: the index restarts while the pipeline
        // still carries the previous session's delta and core state.
        emitPage(transport, baseIndex: 1, count: 1, sessionStart: start)
        XCTAssertEqual(manager.session.status, .restoringHistory)

        // The old journal describes the previous session and must be gone.
        XCTAssertEqual(manager.journalSampleCount, 1)
        XCTAssertEqual(fetch(manager).count, 0)

        emitPages(transport, from: 1, through: 175, sessionStart: start)
        XCTAssertEqual(fetch(manager).count, 0)

        emitPages(transport, from: 176, through: 180, sessionStart: start)
        let published = values(fetch(manager))
        XCTAssertEqual(published.count, 5)
        XCTAssertEqual(published, referenceValues(clock: clock, sessionStart: start))
    }

    func testReplayTimeoutSurfacesError() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true,
            lastIndex: 500
        )
        driveToStreaming(transport)

        emitRawPage(transport, baseIndex: 1, count: 1, baseEventTime: 0)
        XCTAssertEqual(manager.session.status, .restoringHistory)
        XCTAssertTrue(manager.isReplayingHistory)

        // No page ever arrives. The session's restore deadline, not a hang,
        // ends the replay.
        clock.date = clock.date.addingTimeInterval(181)
        manager.tick()

        XCTAssertEqual(manager.session.status, .failed(.historyTimeout))
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertEqual(manager.lastReplayError, "History restore timed out")
        XCTAssertEqual(manager.cgmStatusHighlight?.state, .warning)
        XCTAssertEqual(fetch(manager).count, 0)
    }

    func testReplayWithoutProgressTimesOut() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true,
            lastIndex: 500
        )
        driveToStreaming(transport)

        emitPage(transport, baseIndex: 1, count: 1, sessionStart: start)
        XCTAssertTrue(manager.isReplayingHistory)
        emitPages(transport, from: 1, through: 5, sessionStart: start)

        // A repeated page adds no journal records, so it must not buy another
        // 180 s: the window keeps running from the last real progress.
        clock.date = clock.date.addingTimeInterval(170)
        emitPages(transport, from: 1, through: 5, sessionStart: start)
        XCTAssertTrue(manager.isReplayingHistory)

        clock.date = clock.date.addingTimeInterval(20)
        manager.tick()

        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertEqual(manager.lastReplayError, SibionicsCGMManager.replayTimeoutMessage)
        XCTAssertEqual(fetch(manager).count, 0)
    }

    func testReplayAbsoluteCapEndsReplay() {
        let clock = Clock()
        let uptime = Uptime()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true,
            lastIndex: 500,
            uptime: { uptime.value }
        )
        driveToStreaming(transport)

        emitPage(transport, baseIndex: 1, count: 1, sessionStart: start)
        XCTAssertTrue(manager.isReplayingHistory)
        emitPages(transport, from: 1, through: 5, sessionStart: start)
        XCTAssertTrue(manager.isReplayingHistory)

        // Every page still makes progress and is under the 180 s window, so
        // only the absolute ceiling can end this transfer.
        uptime.value = SibionicsCGMManager.maximumReplayDuration
        emitPages(transport, from: 6, through: 10, sessionStart: start)

        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertEqual(manager.lastReplayError, SibionicsCGMManager.replayTimeoutMessage)
        XCTAssertEqual(fetch(manager).count, 0)
    }

    func testHistoryReplayProgressIsPublic() throws {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-16 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: clock.date.addingTimeInterval(-3 * 60 * 60),
            startVerified: true,
            // The cursor is the live frontier of the twenty minutes replayed
            // below.
            lastIndex: 20
        )
        driveToStreaming(transport)

        emitPage(transport, baseIndex: 1, count: 1, sessionStart: start)
        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertEqual(try XCTUnwrap(manager.historyReplayProgress), 1, accuracy: 0.001)

        // Indices 6...10 are missing: half the stored series is still unfed.
        emitPages(transport, from: 1, through: 5, sessionStart: start)
        emitPages(transport, from: 11, through: 15, sessionStart: start)
        XCTAssertEqual(try XCTUnwrap(manager.historyReplayProgress), 0.5, accuracy: 0.001)

        emitPages(transport, from: 6, through: 10, sessionStart: start)
        XCTAssertEqual(try XCTUnwrap(manager.historyReplayProgress), 1, accuracy: 0.001)

        // Reaching the live minute ends the replay; there is no progress to
        // show while streaming.
        emitPages(transport, from: 16, through: 20, sessionStart: start)
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertNil(manager.historyReplayProgress)
    }

    func testLaunchRebuildsPipelineWhenJournalIsAheadOfState() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let identity = identity()
        let state = SibionicsState(
            identity: identity,
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: true
        )
        let directory = newJournalDirectory()

        // The first run writes the journal but its lastIndex is never persisted
        // (the state passed to the relaunched manager is the original value).
        let firstTransport = FakeTransport()
        let first = SibionicsCGMManager(
            state: state,
            transport: firstTransport,
            journalDirectory: directory,
            now: { clock.date }
        )
        driveToStreaming(firstTransport)
        emitPages(firstTransport, from: 1, through: 6, sessionStart: start)
        XCTAssertEqual(first.journalSampleCount, 6)

        let transport = FakeTransport()
        let relaunched = SibionicsCGMManager(
            state: state,
            transport: transport,
            journalDirectory: directory,
            now: { clock.date }
        )
        driveToStreaming(transport)

        // The restored pipeline snapshot does not cover the journal, so the
        // launch re-feeds from minute one and publishes nothing.
        XCTAssertTrue(relaunched.isReplayingHistory)
        XCTAssertEqual(fetch(relaunched).count, 0)

        // A live continuation ends the replay and publishes its new minutes.
        emitPages(
            transport,
            from: 7,
            through: 11,
            sessionStart: clock.date.addingTimeInterval(-10 * 60)
        )
        XCTAssertFalse(relaunched.isReplayingHistory)
        XCTAssertGreaterThan(fetch(relaunched).count, 0)
    }

    func testLaunchReplayTimeoutWaitsForConnect() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let state = SibionicsState(
            identity: identity(),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: true
        )
        let directory = newJournalDirectory()

        let firstTransport = FakeTransport()
        let first = SibionicsCGMManager(
            state: state,
            transport: firstTransport,
            journalDirectory: directory,
            now: { clock.date }
        )
        driveToStreaming(firstTransport)
        emitPages(firstTransport, from: 1, through: 6, sessionStart: start)
        XCTAssertEqual(first.journalSampleCount, 6)

        let transport = FakeTransport()
        let relaunched = SibionicsCGMManager(
            state: state,
            transport: transport,
            journalDirectory: directory,
            now: { clock.date }
        )
        XCTAssertTrue(relaunched.isReplayingHistory)

        // Still scanning: a slow connect must not consume the 180 s transfer
        // window and report an unfinished history transfer.
        clock.date = clock.date.addingTimeInterval(181)
        relaunched.tick()
        XCTAssertTrue(relaunched.isReplayingHistory)
        XCTAssertNil(relaunched.lastReplayError)

        driveToStreaming(transport)
        clock.date = clock.date.addingTimeInterval(181)
        relaunched.tick()

        XCTAssertFalse(relaunched.isReplayingHistory)
        XCTAssertEqual(relaunched.lastReplayError, SibionicsCGMManager.replayTimeoutMessage)
    }

    func testMidSessionGapBlocksPublicationUntilBackfilled() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-120 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true
        )
        driveToStreaming(transport)

        emitPages(transport, from: 1, through: 100, pageSize: 10, sessionStart: start)
        XCTAssertGreaterThan(fetch(manager).count, 0)

        // Minutes 101...110 were missed: the page jumps past the frontier.
        emitPages(transport, from: 111, through: 115, sessionStart: start)
        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertEqual(fetch(manager).count, 0)

        // The backfill closes the hole; nothing is published from the replay.
        emitPages(transport, from: 101, through: 110, pageSize: 10, sessionStart: start)
        XCTAssertTrue(manager.isHistoryReplayContiguous)
        XCTAssertEqual(fetch(manager).count, 0)

        // The live frontier continues and publication resumes.
        emitPages(transport, from: 116, through: 120, sessionStart: start)
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertGreaterThan(fetch(manager).count, 0)
    }

    func testFreshStateMidWearStartsReplayFromIndexOne() {
        let clock = Clock()
        let (manager, transport) = makeManager(clock: clock)
        driveToStreaming(transport)

        // A sensor that has been running for 500 minutes: the first page this
        // fresh state sees is 501..., not a series the cold pipeline may start
        // from.
        let sensorStart = clock.date.addingTimeInterval(-500 * 60)
        emitPages(transport, from: 501, through: 505, sessionStart: sensorStart)

        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertEqual(fetch(manager).count, 0)
        XCTAssertTrue(transport.historyRequests.contains(
            Data(SibionicsHandshake.dataRequest(lastIndex: 1))
        ))
    }

    // MARK: - Fresh-pairing fast-forward

    /// A fresh pairing asks from index 0, so the sensor answers with the wear's
    /// beginning. Two days of backfill must not be streamed to the host: one
    /// request at the index for "now" replaces it, and nothing old is published.
    func testFreshPairingFastForwardsOldBackfill() {
        let clock = Clock()
        let (manager, transport) = makeManager(clock: clock)
        driveToStreaming(transport)

        let sensorStart = clock.date.addingTimeInterval(-2 * 24 * 60 * 60)
        emitPages(transport, from: 1, through: 16, pageSize: 16, sessionStart: sensorStart)

        let target = SibionicsSessionPolicy.estimatedCurrentIndex(
            newestIndex: 16,
            newestEventTime: sensorStart.addingTimeInterval(15 * 60),
            now: clock.date
        )
        XCTAssertEqual(target, 16 + 2 * 24 * 60 - 15)
        let jump = Data(SibionicsHandshake.dataRequest(lastIndex: target))
        XCTAssertEqual(transport.historyRequests.filter { $0 == jump }.count, 1)
        XCTAssertEqual(fetch(manager).count, 0, "days-old minutes must not reach the host")
        XCTAssertEqual(manager.journalSampleCount, 16, "the abandoned backfill is still journaled")

        // The answer to the jump request is a page at "now": it publishes.
        emitPages(transport, from: target, through: target + 9, sessionStart: sensorStart)
        XCTAssertGreaterThan(fetch(manager).count, 0)
        XCTAssertFalse(manager.isReplayingHistory)

        // The jump is once per pairing; later pages cannot request it again.
        emitPages(transport, from: target + 10, through: target + 14, sessionStart: sensorStart)
        XCTAssertEqual(transport.historyRequests.filter { $0 == jump }.count, 1)
    }

    /// A first page inside the recent window is a current reading, not a
    /// backfill: it publishes with no jump request.
    func testRecentPagePublishesWithoutJump() {
        let clock = Clock()
        // The start is already past warm-up; only the pages are what a fresh
        // pairing would receive.
        let state = SibionicsState(
            identity: identity(),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: clock.date.addingTimeInterval(-3 * 60 * 60),
            sessionStartVerified: true
        )
        let (manager, transport) = makeManager(state: state, clock: clock)
        driveToStreaming(transport)

        let pageStart = clock.date.addingTimeInterval(-10 * 60)
        emitPages(transport, from: 1, through: 6, sessionStart: pageStart)
        XCTAssertGreaterThan(fetch(manager).count, 0)

        let estimated = SibionicsSessionPolicy.estimatedCurrentIndex(
            newestIndex: 6,
            newestEventTime: pageStart.addingTimeInterval(5 * 60),
            now: clock.date
        )
        XCTAssertFalse(transport.historyRequests.contains(
            Data(SibionicsHandshake.dataRequest(lastIndex: estimated))
        ))
    }

    /// A pairing with a cursor is the legitimate gap/upgrade replay path: an old
    /// page neither triggers a jump nor suppresses publication.
    func testResumedPairingDoesNotFastForwardOrSuppress() throws {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let state = SibionicsState(
            identity: identity(),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: true,
            lastIndex: 11
        )
        let directory = newJournalDirectory()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let journal = SibionicsSampleJournal(
            url: directory.appendingPathComponent(state.journalFile)
        )
        journal.append(contentsOf: (1 ... 10).map { index in
            SibionicsSourceSample(
                index: index,
                timestamp: start.addingTimeInterval(Double(index - 1) * 60),
                rawMmol: 5.6,
                temperatureC: 24.8,
                impedance: 1200,
                variant: .eu
            )
        })
        XCTAssertEqual(journal.samples.count, 10)

        let (manager, transport) = makeManager(
            state: state,
            clock: clock,
            journalDirectory: directory
        )
        XCTAssertFalse(manager.isReplayingHistory, "the journal closes the cursor")
        driveToStreaming(transport)

        // A page above the cursor reaches the host even though it is days old:
        // only a fresh pairing may suppress backfill publication.
        let oldStart = clock.date.addingTimeInterval(-2 * 24 * 60 * 60)
        emitPages(transport, from: 11, through: 20, sessionStart: oldStart)
        XCTAssertGreaterThan(fetch(manager).count, 0)

        let estimated = SibionicsSessionPolicy.estimatedCurrentIndex(
            newestIndex: 20,
            newestEventTime: oldStart.addingTimeInterval(19 * 60),
            now: clock.date
        )
        XCTAssertFalse(transport.historyRequests.contains(
            Data(SibionicsHandshake.dataRequest(lastIndex: estimated))
        ), "a persisted cursor must not be fast-forwarded")
    }

    /// A launch replay can be replaying a journal an earlier pairing left
    /// behind: its first page is days old and starts anywhere in the ring. The
    /// fresh-pairing jump must still fire once, at the estimated current index,
    /// and suppress every stale page. A cursor keeps the legitimate replay
    /// untouched.
    func testReplayPathFastForwardsFreshPairing() throws {
        let clock = Clock()
        let identity = identity()
        let oldStart = clock.date.addingTimeInterval(-2 * 24 * 60 * 60)
        let directory = newJournalDirectory()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        // The deleted pairing's journal survives the re-pairing: init sees a
        // journal with no cursor and starts a launch replay.
        let state = SibionicsState(
            identity: identity,
            protocolMode: .v120,
            sensitivity: 1.44
        )
        let journal = SibionicsSampleJournal(
            url: directory.appendingPathComponent(state.journalFile)
        )
        journal.append(contentsOf: (1 ... 5).map { index in
            SibionicsSourceSample(
                index: index,
                timestamp: oldStart.addingTimeInterval(Double(index - 1) * 60),
                rawMmol: 5.6,
                temperatureC: 24.8,
                impedance: 1200,
                variant: .eu
            )
        })

        let (manager, transport) = makeManager(
            state: state,
            clock: clock,
            journalDirectory: directory
        )
        XCTAssertTrue(manager.isReplayingHistory)
        driveToStreaming(transport)

        // The sensor answers the replay at 17, not at its first minute.
        emitPage(transport, baseIndex: 17, count: 1, sessionStart: oldStart)
        let target = SibionicsSessionPolicy.estimatedCurrentIndex(
            newestIndex: 17,
            newestEventTime: oldStart.addingTimeInterval(16 * 60),
            now: clock.date
        )
        let jump = Data(SibionicsHandshake.dataRequest(lastIndex: target))
        XCTAssertEqual(transport.historyRequests.filter { $0 == jump }.count, 1)
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertEqual(fetch(manager).count, 0, "a two-day-old page must not be published")
        XCTAssertEqual(manager.journalSampleCount, 6, "the stale page is still journaled")

        // The answer to the jump is a current page: publication resumes.
        emitPages(transport, from: target, through: target + 4, sessionStart: oldStart)
        XCTAssertGreaterThan(fetch(manager).count, 0)
        XCTAssertEqual(transport.historyRequests.filter { $0 == jump }.count, 1)

        // A cursor is the legitimate gap/upgrade replay: an old page is neither
        // jumped over nor suppressed.
        let cursorState = SibionicsState(
            identity: identity,
            protocolMode: .v120,
            sensitivity: 1.44,
            lastIndex: 17
        )
        let cursorDirectory = newJournalDirectory()
        try FileManager.default.createDirectory(
            at: cursorDirectory,
            withIntermediateDirectories: true
        )
        let cursorJournal = SibionicsSampleJournal(
            url: cursorDirectory.appendingPathComponent(cursorState.journalFile)
        )
        cursorJournal.append(contentsOf: (1 ... 16).map { index in
            SibionicsSourceSample(
                index: index,
                timestamp: oldStart.addingTimeInterval(Double(index - 1) * 60),
                rawMmol: 5.6,
                temperatureC: 24.8,
                impedance: 1200,
                variant: .eu
            )
        })
        let (cursorManager, cursorTransport) = makeManager(
            state: cursorState,
            clock: clock,
            journalDirectory: cursorDirectory
        )
        XCTAssertFalse(cursorManager.isReplayingHistory)
        driveToStreaming(cursorTransport)
        emitPages(cursorTransport, from: 17, through: 21, sessionStart: oldStart)
        XCTAssertGreaterThan(fetch(cursorManager).count, 0)

        let cursorTarget = SibionicsSessionPolicy.estimatedCurrentIndex(
            newestIndex: 21,
            newestEventTime: oldStart.addingTimeInterval(20 * 60),
            now: clock.date
        )
        XCTAssertFalse(cursorTransport.historyRequests.contains(
            Data(SibionicsHandshake.dataRequest(lastIndex: cursorTarget))
        ), "a persisted cursor must not be fast-forwarded")
    }

    func testCentralOffDuringReplayKeepsRestoringStatus() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true,
            lastIndex: 500
        )
        driveToStreaming(transport)

        emitPage(transport, baseIndex: 1, count: 1, sessionStart: start)
        XCTAssertEqual(manager.session.status, .restoringHistory)

        // The radio goes off mid-replay. The gate stays closed, so the visible
        // state must not say streaming.
        transport.emit(.centralStateChanged(false))
        XCTAssertEqual(manager.session.status, .restoringHistory)
        XCTAssertTrue(manager.isReplayingHistory)

        transport.emit(.centralStateChanged(true))
        XCTAssertEqual(manager.session.status, .restoringHistory)

        emitPages(transport, from: 1, through: 5, sessionStart: start)
        XCTAssertEqual(manager.session.status, .restoringHistory)
        XCTAssertEqual(fetch(manager).count, 0)
    }

    // MARK: - Upgrade path

    func testUpgradeReplayStartsFromIndexOneAndIsSafeToCallTwice() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        // The persisted cursor is the previous session's live frontier, and this
        // fixture replays the same 180 minutes, so the replay must reach 180.
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true,
            lastIndex: 180,
            liveWatermarkIndex: 180
        )
        driveToStreaming(transport)

        manager.startUpgradeReplay()
        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertEqual(manager.session.status, .restoringHistory)
        XCTAssertEqual(manager.journalSampleCount, 0)
        XCTAssertTrue(transport.historyRequests.contains(
            Data(SibionicsHandshake.dataRequest(lastIndex: 0))
        ))

        // A second call must not restart the transfer or clear fresh records.
        emitPages(transport, from: 1, through: 5, sessionStart: start)
        let countAfterFirstPages = manager.journalSampleCount
        XCTAssertEqual(countAfterFirstPages, 5)

        manager.startUpgradeReplay()
        XCTAssertEqual(manager.journalSampleCount, countAfterFirstPages)

        // Re-delivering the same page must not duplicate journal entries.
        emitPages(transport, from: 1, through: 5, sessionStart: start)
        XCTAssertEqual(manager.journalSampleCount, countAfterFirstPages)
        XCTAssertEqual(fetch(manager).count, 0)

        emitPages(transport, from: 6, through: 175, sessionStart: start)
        XCTAssertEqual(fetch(manager).count, 0)
        XCTAssertTrue(manager.isReplayingHistory)

        emitPages(transport, from: 176, through: 180, sessionStart: start)
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertGreaterThan(fetch(manager).count, 0)
    }

    @MainActor
    func testUpgradeStartsWithReplayAndHoldsPublication() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        var state = SibionicsState(
            identity: identity(),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: true,
            lastIndex: 180,
            liveWatermarkIndex: 180
        )
        state.migratedFromLegacy = true

        let (manager, transport) = makeManager(state: state, clock: clock)
        XCTAssertTrue(manager.needsUpgradeReplay)
        XCTAssertFalse(manager.isReplayingHistory, "nothing starts before the link is up")

        // The first connect starts the replay from the sensor's first minute; no
        // action from the user is needed and no cold-pipeline value can escape.
        driveToStreaming(transport)
        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertFalse(manager.needsUpgradeReplay)
        XCTAssertEqual(manager.session.status, .restoringHistory)
        XCTAssertTrue(transport.historyRequests.contains(
            Data(SibionicsHandshake.dataRequest(lastIndex: 0))
        ))

        // A live page that the cold core would otherwise publish is held: the
        // replay has not seen the beginning of the wear yet.
        emitPages(transport, from: 181, through: 185, sessionStart: start)
        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertEqual(fetch(manager).count, 0)

        // Backfilling from index 1 feeds the whole series but publishes nothing.
        emitPages(transport, from: 1, through: 180, pageSize: 20, sessionStart: start)
        XCTAssertEqual(fetch(manager).count, 0)
        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertTrue(manager.isHistoryReplayContiguous)

        // The next contiguous live page ends the replay, and only then does
        // publication resume.
        emitPages(transport, from: 186, through: 190, sessionStart: start)
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertGreaterThan(fetch(manager).count, 0)
    }

    /// A sensor whose own clock lags by minutes must still finish its upgrade
    /// replay: the replay's "reached the live minute" test uses the observed
    /// offset, not a fixed comparison with the phone clock.
    /// The replay ends on the index the wear reached, not on a timestamp.
    ///
    /// Every page here, including the last, is six minutes behind the phone
    /// clock. The old rule compared the page with `now()` inside a 90-second
    /// window (or an offset that could not exceed it without opening the gate
    /// early), so this series would never complete and the transfer would time
    /// out even though it had downloaded the whole wear.
    func testReplayCompletesOnIndexNotClock() {
        let clock = Clock()
        // The sensor's own clock is six minutes behind the phone's; its start is
        // derived from its pages, so indexes and event times agree with each
        // other but not with `now()`.
        let sensorStart = clock.date.addingTimeInterval(-3 * 60 * 60 - 6 * 60)
        var state = SibionicsState(
            identity: identity(),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: sensorStart,
            sessionStartVerified: true,
            lastIndex: 180,
            liveWatermarkIndex: 180
        )
        state.migratedFromLegacy = true

        let (manager, transport) = makeManager(state: state, clock: clock)
        driveToStreaming(transport)
        XCTAssertTrue(manager.isReplayingHistory)

        emitPages(transport, from: 1, through: 175, pageSize: 5, sessionStart: sensorStart)
        XCTAssertEqual(fetch(manager).count, 0)
        XCTAssertTrue(manager.isReplayingHistory)

        // The final page reaches the persisted cursor (index 180); its event time
        // is six minutes old and irrelevant to the decision.
        emitPages(transport, from: 176, through: 180, sessionStart: sensorStart)
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertNil(manager.lastReplayError)
        XCTAssertGreaterThan(fetch(manager).count, 0)
    }

    /// A page far behind the live index must not open the gate however fresh its
    /// timestamp: only the index says where the wear has got to.
    func testBacklogPageDoesNotCompleteReplay() {
        let clock = Clock()
        // Pages and the session start agree, so this is one running wear, not a
        // restart; the timestamps are as fresh as a backlog page can be.
        let freshStart = clock.date.addingTimeInterval(-25 * 60)
        var state = SibionicsState(
            identity: identity(),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: freshStart,
            sessionStartVerified: true,
            lastIndex: 180,
            liveWatermarkIndex: 180
        )
        state.migratedFromLegacy = true

        let (manager, transport) = makeManager(state: state, clock: clock)
        driveToStreaming(transport)
        XCTAssertTrue(manager.isReplayingHistory)

        emitPages(transport, from: 1, through: 19, pageSize: 5, sessionStart: freshStart)
        XCTAssertEqual(fetch(manager).count, 0)
        XCTAssertTrue(manager.isReplayingHistory)

        // A contiguous continuation to index 25, whose newest minute is one
        // minute old, yet far below the live index (180): publication stays
        // closed.
        emitPages(transport, from: 20, through: 25, sessionStart: freshStart)
        XCTAssertEqual(fetch(manager).count, 0)
        XCTAssertTrue(
            manager.isReplayingHistory,
            "a fresh timestamp must not stand in for the live index"
        )
    }

    /// A stale fetch cursor is not an anchor: a previous session paged through a
    /// hole and left `lastIndex` at 20 while the wear had been observed at 180.
    /// A page reaching the cursor must not open the gate.
    func testStaleCursorDoesNotCompleteReplayEarly() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true,
            lastIndex: 20,
            liveWatermarkIndex: 180
        )
        driveToStreaming(transport)
        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertEqual(manager.currentState.liveWatermarkIndex, 180)

        emitPages(transport, from: 1, through: 20, pageSize: 5, sessionStart: start)

        XCTAssertTrue(
            manager.isReplayingHistory,
            "the stale cursor must not stand in for where the wear was observed"
        )
        XCTAssertEqual(fetch(manager).count, 0)
        XCTAssertEqual(manager.currentState.liveWatermarkIndex, 180)

        // Reaching the watermark is what opens it.
        emitPages(transport, from: 21, through: 180, pageSize: 20, sessionStart: start)
        XCTAssertFalse(manager.isReplayingHistory)
    }

    /// A kill during a replay persists a fetch cursor inside the hole it was
    /// paging through. The relaunch must use the persisted live watermark, not
    /// that cursor, or the first backlog page opens a partly fed pipeline.
    func testKilledMidReplayLowCursorDoesNotOpenGate() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        var state = SibionicsState(
            identity: identity(),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: true,
            lastIndex: 180,
            liveWatermarkIndex: 180
        )
        state.migratedFromLegacy = true

        let (manager, transport) = makeManager(state: state, clock: clock)
        driveToStreaming(transport)
        emitPages(transport, from: 1, through: 5, sessionStart: start)

        let killed = manager.currentState
        XCTAssertEqual(killed.liveWatermarkIndex, 180)
        XCTAssertLessThan(
            killed.lastIndex ?? 0,
            180,
            "the replay winds the fetch cursor back to what it has fed"
        )

        // Relaunch with the killed state and an empty journal, as after a kill.
        let (relaunched, relaunchedTransport) = makeManager(state: killed, clock: clock)
        XCTAssertTrue(relaunched.needsUpgradeReplay)
        driveToStreaming(relaunchedTransport)
        XCTAssertTrue(relaunched.isReplayingHistory)

        // The second page is a contiguous continuation past the low cursor. It
        // must not open the gate: the wear was observed at 180.
        emitPages(relaunchedTransport, from: 1, through: 10, sessionStart: start)
        XCTAssertTrue(relaunched.isReplayingHistory)
        XCTAssertEqual(fetch(relaunched).count, 0)
    }

    @MainActor
    func testUpgradeNoticeIsSurfacedWithFirstReading() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        var state = SibionicsState(
            identity: identity(),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: true
        )
        state.migratedFromLegacy = true

        let (manager, transport) = makeManager(state: state, clock: clock)
        let delegate = RecordingDelegate(
            expectation: expectation(description: "calibration-drop event")
        )
        manager.cgmManagerDelegate = delegate
        driveToStreaming(transport)

        // The notice is pending, but there is no reading yet: Home has nothing
        // to attach it to until the first value is published.
        XCTAssertTrue(manager.needsUpgradeNotice)
        XCTAssertNil(manager.cgmStatusHighlight)

        emitPages(transport, from: 1, through: 5, sessionStart: start)
        XCTAssertFalse(fetch(manager).isEmpty)
        XCTAssertEqual(
            manager.cgmStatusHighlight?.localizedMessage,
            String(
                localized: "Calibration points dropped",
                comment: "CGM status: previous calibration points were not migrated"
            )
        )
        XCTAssertEqual(manager.cgmStatusHighlight?.state, .warning)

        waitForExpectations(timeout: 2)
        XCTAssertEqual(delegate.events.map(\.type), [.sensorIssue])
        XCTAssertEqual(delegate.events.first?.error?.code, "calibrationPointsDropped")

        manager.acknowledgeUpgradeNotice()
        XCTAssertFalse(manager.needsUpgradeNotice)
        XCTAssertNil(manager.cgmStatusHighlight)
    }

    func testRestoreHistoryIsNotRepeatedAfterAutoReplay() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true,
            lastIndex: 180,
            liveWatermarkIndex: 180
        )
        driveToStreaming(transport)

        // The empty journal behind a saved cursor makes the manager rebuild it
        // on its own, from the first connect.
        emitPage(transport, baseIndex: 1, count: 1, sessionStart: start)
        XCTAssertTrue(manager.isReplayingHistory)
        emitPages(transport, from: 1, through: 175, sessionStart: start)
        emitPages(transport, from: 176, through: 180, sessionStart: start)
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertGreaterThan(manager.journalSampleCount, 0)
        let completedCount = manager.journalSampleCount

        // Tapping "Restore history" after that must not clear the rebuilt
        // journal or download the same wear again.
        manager.startUpgradeReplay()
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertEqual(manager.journalSampleCount, completedCount)
        XCTAssertEqual(manager.session.status, .streaming)

        // A lost journal invalidates the completion marker: the restore must
        // be usable again instead of a permanent no-op.
        let lostState = manager.currentState
        XCTAssertEqual(lostState.historyReplayCompleted, true)
        let (replaced, _) = makeManager(state: lostState, clock: clock)
        XCTAssertTrue(replaced.needsUpgradeReplay)
        replaced.startUpgradeReplay()
        XCTAssertTrue(replaced.isReplayingHistory)
    }

    func testStatusHighlightCopyIsLocalised() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true,
            lastIndex: 500
        )
        driveToStreaming(transport)
        emitRawPage(transport, baseIndex: 1, count: 1, baseEventTime: 0)
        clock.date = clock.date.addingTimeInterval(181)
        manager.tick()

        XCTAssertEqual(manager.session.status, .failed(.historyTimeout))
        // The kit's copy comes from the framework bundle, not Bundle.main, and
        // not from the fallback.
        XCTAssertNotEqual(SibionicsLocalized.bundle, Bundle.main)
        XCTAssertEqual(
            SibionicsLocalized.string("status.failure.historyTimeout", fallback: "missing resource"),
            "History restore timed out"
        )
        XCTAssertEqual(
            manager.cgmStatusHighlight?.localizedMessage,
            SibionicsFailure.historyTimeout.localizedMessage
        )
        XCTAssertEqual(
            manager.cgmStatusHighlight?.localizedMessage,
            "History restore timed out"
        )
        XCTAssertEqual(
            SibionicsLocalized.string("status.inoperable.wrongVariant", fallback: "missing resource"),
            "The sensor is not answering with the configured model."
        )
    }

    func testWarmupHighlightReturnsAfterRestart() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        var state = SibionicsState(
            identity: identity(),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: true
        )
        state.migratedFromLegacy = true

        let (manager, transport) = makeManager(state: state, clock: clock)
        driveToStreaming(transport)
        emitPages(transport, from: 1, through: 5, sessionStart: start)
        XCTAssertFalse(fetch(manager).isEmpty)
        XCTAssertEqual(
            manager.cgmStatusHighlight?.localizedMessage,
            SibionicsLocalized.string("status.calibrationDropped", fallback: "Calibration points dropped")
        )

        // A restart starts a new, clock-filled session. Its warm-up must win
        // over the still-pending migration notice.
        emitPages(transport, from: 1, through: 1, sessionStart: clock.date)
        XCTAssertTrue(manager.isReplayingHistory)
        XCTAssertEqual(manager.journalSampleCount, 1)
        emitPages(transport, from: 2, through: 10, sessionStart: clock.date)
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertTrue(manager.cgmManagerStatus.inSensorWarmup)
        XCTAssertEqual(
            manager.cgmStatusHighlight?.localizedMessage,
            SibionicsLocalized.string("status.warmUp", fallback: "Sensor warm-up")
        )
        XCTAssertEqual(manager.cgmStatusHighlight?.state, .normalCGM)
    }

    @MainActor
    func testUpgradeNoticeEventIsPersistedOncePerEpoch() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        var state = SibionicsState(
            identity: identity(),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: true
        )
        state.migratedFromLegacy = true

        let (manager, transport) = makeManager(state: state, clock: clock)
        driveToStreaming(transport)

        // No delegate: the event must not be marked sent.
        emitPages(transport, from: 1, through: 5, sessionStart: start)
        XCTAssertFalse(fetch(manager).isEmpty)
        XCTAssertNil(manager.currentState.upgradeNoticeEventEpoch)

        let delegate = RecordingDelegate(
            expectation: expectation(description: "calibration-drop event")
        )
        manager.cgmManagerDelegate = delegate
        emitPages(transport, from: 6, through: 10, sessionStart: start)
        XCTAssertFalse(fetch(manager).isEmpty)
        waitForExpectations(timeout: 2)
        XCTAssertEqual(delegate.events.count, 1)
        XCTAssertEqual(delegate.events.first?.error?.code, "calibrationPointsDropped")
        let epoch = manager.currentState.upgradeNoticeEventEpoch
        XCTAssertNotNil(epoch)

        // Another published page in the same epoch does not repeat it.
        emitPages(transport, from: 11, through: 15, sessionStart: start)
        XCTAssertFalse(fetch(manager).isEmpty)
        XCTAssertEqual(delegate.events.count, 1)
        XCTAssertEqual(manager.currentState.upgradeNoticeEventEpoch, epoch)

        // The marker survives a relaunch of the same state.
        let (relaunched, _) = makeManager(state: manager.currentState, clock: clock)
        XCTAssertEqual(relaunched.currentState.upgradeNoticeEventEpoch, epoch)
    }

    // MARK: - Epoch refinement

    func testRefinedEpochDoesNotReemitPublishedIndices() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true
        )
        driveToStreaming(transport)
        // A running session whose cursor is past its first minute.
        emitPages(transport, from: 1, through: 6, sessionStart: start)

        // A restart whose page has no event time: the start is the phone clock
        // at detection, and it is not a sensor start.
        emitRawPage(transport, baseIndex: 1, count: 1, baseEventTime: 0)
        XCTAssertEqual(manager.session.status, .restoringHistory)
        XCTAssertTrue(manager.isReplayingHistory)

        // The replay reaches the current minute. Its pages carry real event
        // times, but they place the session hours after the detection instant,
        // so they cannot be the start the restart replaced.
        clock.date = clock.date.addingTimeInterval(3 * 60 * 60)
        let frontier = clock.date.addingTimeInterval(-10 * 60)
        emitPages(transport, from: 1, through: 6, sessionStart: frontier)
        XCTAssertTrue(manager.isReplayingHistory)
        emitPages(transport, from: 7, through: 11, sessionStart: frontier)

        let first = values(fetch(manager))
        XCTAssertGreaterThan(first.count, 0)
        XCTAssertFalse(manager.isReplayingHistory)
        let identifierBefore = manager.syncIdentifier(index: 11)
        XCTAssertFalse(manager.currentState.sessionStartVerified)

        // Sensor evidence that predates the detection instant refines the
        // clock-filled start; the sync epoch changes with it.
        let refined = clock.date.addingTimeInterval(-3 * 60 * 60 - 10 * 60)
        manager.refineSessionStartFromReplay([
            SibionicsReading(
                index: 1,
                rawMmol: 5.6,
                temperatureC: 24.8,
                impedance: 1200,
                eventTime: refined.addingTimeInterval(60),
                isCadence: false
            ),
        ])
        XCTAssertTrue(manager.currentState.sessionStartVerified)
        XCTAssertNotEqual(manager.syncIdentifier(index: 11), identifierBefore)

        // The same minutes are re-delivered under the new epoch. They were
        // already published, so they must not reach the delegate again.
        emitPages(transport, from: 7, through: 11, sessionStart: refined)
        XCTAssertEqual(fetch(manager).count, 0)
    }

    // MARK: - Reset execution

    func testNewSibionics2StateHasResetDisabled() {
        let state = SibionicsState(
            identity: identity(variant: .sibionics2),
            sensitivity: 1.44
        )

        XCTAssertEqual(state.autoResetDays, SibionicsResetPolicy.defaultDays)
        XCTAssertEqual(state.autoResetDays, SibionicsResetPolicy.disabledDays)
        XCTAssertFalse(SibionicsResetPolicy.isEnabled(state.autoResetDays))

        let (manager, _) = makeManager(state: state, clock: Clock())
        XCTAssertEqual(manager.currentState.variant, .sibionics2)
        XCTAssertFalse(manager.isAutomaticResetEnabled)
    }

    func testResetIsNotAutomaticWhenDisabled() {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-22 * 24 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            variant: .sibionics2,
            start: start,
            startVerified: true
        )
        XCTAssertEqual(manager.currentState.autoResetDays, SibionicsResetPolicy.disabledDays)

        driveToStreaming(transport)
        // Fresh, comfortable readings: the comfort gate is open, so only the
        // disabled setting can keep the packet from being written.
        emitPages(
            transport,
            from: 1,
            through: 6,
            sessionStart: now.addingTimeInterval(-6 * 60)
        )
        XCTAssertGreaterThan(fetch(manager).count, 0)
        XCTAssertFalse(manager.resetDecision(now: now).resetNow)
        XCTAssertFalse(manager.isResetReminderDue)
        XCTAssertNil(manager.cgmStatusHighlight)

        manager.tick()

        XCTAssertEqual(transport.resetWrites.count, 0)
        XCTAssertNil(manager.currentState.lastResetAt)
        XCTAssertNil(manager.currentState.lastReminderAt)
        // Even a manual host call cannot write with the policy off.
        XCTAssertFalse(manager.executeReset())
        XCTAssertEqual(transport.resetWrites.count, 0)
        XCTAssertNil(manager.currentState.lastResetResult)
    }

    @MainActor
    func testReminderIsSurfacedAndPostponable() {
        let clock = Clock()
        let now = clock.date
        // Two hours before the due date: inside the reminder lead. No glucose has
        // been published, so the comfort gate cannot open and the reset cannot
        // fire; only the reminder may appear.
        let start = now.addingTimeInterval(-22 * 24 * 60 * 60 + 2 * 60 * 60)
        let state = SibionicsState(
            identity: identity(variant: .sibionics2),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: true,
            autoResetDays: SibionicsResetPolicy.enabledDays
        )
        let (manager, transport) = makeManager(state: state, clock: clock)
        let delegate = RecordingDelegate(
            expectation: expectation(description: "maintenance reminder event")
        )
        manager.cgmManagerDelegate = delegate
        driveToStreaming(transport)

        let decision = manager.resetDecision(now: now)
        XCTAssertTrue(decision.showReminder)
        XCTAssertFalse(decision.resetNow)
        XCTAssertFalse(decision.forced)
        XCTAssertTrue(manager.isResetReminderDue)

        manager.tick()
        waitForExpectations(timeout: 2)

        XCTAssertEqual(manager.currentState.lastReminderAt, now)
        XCTAssertEqual(
            manager.cgmStatusHighlight?.localizedMessage,
            SibionicsLocalized.string(
                "status.maintenanceResetDue",
                fallback: "Maintenance reset due"
            )
        )
        XCTAssertEqual(manager.cgmStatusHighlight?.state, .warning)
        XCTAssertEqual(delegate.events.map(\.error?.code), ["maintenanceResetDue"])

        // The reminder the policy shows is the one that can be postponed, and the
        // postponement is persisted rather than living in the view.
        XCTAssertTrue(manager.postponeResetReminder())
        let postponedUntil = now.addingTimeInterval(SibionicsResetPolicy.postpone)
        XCTAssertEqual(manager.currentState.postponedUntil, postponedUntil)
        XCTAssertFalse(manager.isResetReminderDue)
        XCTAssertNil(manager.cgmStatusHighlight)

        clock.date = postponedUntil.addingTimeInterval(-1)
        XCTAssertFalse(manager.isResetReminderDue)

        clock.date = postponedUntil
        XCTAssertTrue(manager.isResetReminderDue)

        // A relaunch keeps the postponement: the two hours are state, not a
        // transient banner.
        let (relaunched, _) = makeManager(state: manager.currentState, clock: clock)
        XCTAssertEqual(relaunched.currentState.postponedUntil, postponedUntil)
        XCTAssertTrue(relaunched.isResetReminderDue)
    }

    /// The automatic write follows the notice: the window opens with the
    /// reminder, and the packet waits `postpone` so the user can react.
    func testAutomaticResetWaitsForTheNotice() {
        let clock = Clock()
        let now = clock.date
        // Exactly at the reminder window: due date is four hours out.
        let start = now.addingTimeInterval(-22 * 24 * 60 * 60 + 4 * 60 * 60)
        let state = SibionicsState(
            identity: identity(variant: .sibionics2),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: true,
            autoResetDays: SibionicsResetPolicy.enabledDays
        )
        let (manager, transport) = makeManager(state: state, clock: clock)
        driveToStreaming(transport)
        emitPages(
            transport,
            from: 1,
            through: 6,
            sessionStart: now.addingTimeInterval(-6 * 60)
        )
        XCTAssertGreaterThan(fetch(manager).count, 0)
        XCTAssertTrue(manager.resetDecision(now: now).resetNow)

        manager.tick()
        XCTAssertEqual(transport.resetWrites.count, 0, "the notice comes first")
        XCTAssertEqual(manager.currentState.lastReminderAt, now)
        XCTAssertTrue(manager.isResetReminderDue)

        // Two hours later, still comfortable and not postponed, the reset goes
        // out. Fresh readings keep the comfort gate open.
        clock.date = now.addingTimeInterval(SibionicsResetPolicy.postpone)
        emitPages(
            transport,
            from: 7,
            through: 11,
            sessionStart: clock.date.addingTimeInterval(-11 * 60)
        )
        XCTAssertGreaterThan(fetch(manager).count, 0)
        manager.tick()

        XCTAssertEqual(transport.resetWrites.count, 1)
        XCTAssertEqual(manager.currentState.lastResetAt, clock.date)
    }

    /// A terminal session outranks the reset advisory: the user must see why no
    /// readings are arriving.
    func testFailureHighlightOutranksTheResetReminder() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-22 * 24 * 60 * 60 + 2 * 60 * 60)
        let state = SibionicsState(
            identity: identity(variant: .sibionics2),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: true,
            autoResetDays: SibionicsResetPolicy.enabledDays
        )
        let (manager, transport) = makeManager(state: state, clock: clock)
        XCTAssertTrue(manager.isResetReminderDue, "the reminder would otherwise be shown")

        transport.emit(.connected)
        transport.emit(.servicesResolved)
        transport.emit(.addressResolved([]))

        XCTAssertEqual(manager.session.status, .addressUnavailable)
        XCTAssertEqual(
            manager.cgmStatusHighlight?.localizedMessage,
            SibionicsLocalized.string(
                "status.addressUnavailable",
                fallback: "Sensor address unavailable"
            )
        )
    }

    func testForcedDecisionDoesNotResetAutomatically() {
        let clock = Clock()
        let now = clock.date
        // Past the hard deadline: the expected lifetime minus the guard.
        let start = now.addingTimeInterval(-23 * 24 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            variant: .sibionics2,
            start: start,
            startVerified: true,
            autoResetDays: SibionicsResetPolicy.enabledDays
        )
        driveToStreaming(transport)

        let decision = manager.resetDecision(now: now)
        XCTAssertTrue(decision.forced)
        XCTAssertTrue(decision.resetNow, "the policy still reports the overdue reset")

        // Even a comfortable reading must not turn the forced decision into an
        // unattended write.
        emitPages(
            transport,
            from: 1,
            through: 6,
            sessionStart: now.addingTimeInterval(-6 * 60)
        )
        _ = fetch(manager)
        manager.tick()

        XCTAssertEqual(transport.resetWrites.count, 0)
        XCTAssertNil(manager.currentState.lastResetAt)
        XCTAssertEqual(
            manager.cgmStatusHighlight?.localizedMessage,
            SibionicsLocalized.string(
                "status.maintenanceResetOverdue",
                fallback: "Maintenance reset overdue"
            )
        )
        XCTAssertEqual(manager.cgmStatusHighlight?.state, .critical)
        XCTAssertFalse(manager.isResetReminderDue)
    }


    func testResetPacketIsSentOnceAndPostsConfirmEvent() {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-22 * 24 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            variant: .sibionics2,
            start: start,
            startVerified: true,
            autoResetDays: SibionicsResetPolicy.enabledDays
        )
        driveToStreaming(transport)

        // Two fresh, comfortable readings give the policy a glucose and a rate.
        emitPages(
            transport,
            from: 1,
            through: 6,
            sessionStart: now.addingTimeInterval(-6 * 60)
        )
        XCTAssertGreaterThan(fetch(manager).count, 0)
        XCTAssertTrue(manager.resetDecision(now: now).resetNow)

        let expectation = expectation(description: "reset confirm status")
        let observer = StatusObserver(expectation: expectation)
        manager.addStatusObserver(observer, queue: .main)

        XCTAssertTrue(manager.executeReset())
        wait(for: [expectation], timeout: 2)

        XCTAssertEqual(transport.resetWrites.count, 1)
        XCTAssertEqual(transport.resetWrites.first, Data(SibionicsHandshake.reset()))
        XCTAssertEqual(manager.currentState.lastResetAt, now)
        XCTAssertEqual(manager.currentState.lastResetResult, "sent")
        XCTAssertTrue(manager.isPostResetGuardActive)

        // The decision is still `resetNow` on the next evaluation; the guard
        // keeps it from being sent twice.
        XCTAssertTrue(manager.resetDecision(now: now).resetNow)
        XCTAssertFalse(manager.executeReset())
        XCTAssertEqual(transport.resetWrites.count, 1)
    }

    func testResetIsSentOncePerDecision() {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-22 * 24 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            variant: .sibionics2,
            start: start,
            startVerified: true,
            autoResetDays: SibionicsResetPolicy.enabledDays
        )
        driveToStreaming(transport)
        emitPages(
            transport,
            from: 1,
            through: 6,
            sessionStart: now.addingTimeInterval(-6 * 60)
        )
        _ = fetch(manager)

        XCTAssertTrue(manager.executeReset())
        XCTAssertFalse(manager.executeReset())
        XCTAssertFalse(manager.executeReset())
        XCTAssertEqual(transport.resetWrites.count, 1)
    }

    func testResetSkippedWhenComfortGateBlocks() {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-22 * 24 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            variant: .sibionics2,
            start: start,
            startVerified: true,
            lastGlucose: 300,
            lastReadingAt: now,
            autoResetDays: SibionicsResetPolicy.enabledDays
        )
        driveToStreaming(transport)

        XCTAssertFalse(manager.resetDecision(now: now).resetNow)
        XCTAssertFalse(manager.executeReset())
        XCTAssertEqual(transport.resetWrites.count, 0)
        XCTAssertNil(manager.currentState.lastResetAt)
        XCTAssertNil(manager.currentState.lastResetResult)
        XCTAssertFalse(manager.isPostResetGuardActive)
    }

    func testPostResetGuardExpiresWithoutADisconnect() {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-22 * 24 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            variant: .sibionics2,
            start: start,
            startVerified: true,
            autoResetDays: SibionicsResetPolicy.enabledDays
        )
        driveToStreaming(transport)
        emitPages(
            transport,
            from: 1,
            through: 6,
            sessionStart: now.addingTimeInterval(-6 * 60)
        )
        _ = fetch(manager)
        XCTAssertTrue(manager.executeReset())
        XCTAssertTrue(manager.isPostResetGuardActive)

        // A quiet stream arms no session deadline, so the guard must expire on
        // its own clock. Inside 15 s the notification is still discarded.
        clock.date = clock.date.addingTimeInterval(5)
        let before = manager.journalSampleCount
        emitPages(
            transport,
            from: 7,
            through: 11,
            sessionStart: now.addingTimeInterval(-6 * 60)
        )
        XCTAssertTrue(manager.isPostResetGuardActive)
        XCTAssertEqual(manager.journalSampleCount, before)
        XCTAssertEqual(fetch(manager).count, 0)

        // After the guard's window the same page is processed normally: a
        // sensor that ignored the reset and stayed connected is not muted
        // until relaunch.
        clock.date = clock.date.addingTimeInterval(16)
        emitPages(
            transport,
            from: 7,
            through: 11,
            sessionStart: now.addingTimeInterval(-6 * 60)
        )
        XCTAssertFalse(manager.isPostResetGuardActive)
        XCTAssertGreaterThan(fetch(manager).count, 0)
    }

    func testLivePublicationClearsStaleReplayError() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true,
            lastIndex: 500
        )
        driveToStreaming(transport)

        emitRawPage(transport, baseIndex: 1, count: 1, baseEventTime: 0)
        XCTAssertTrue(manager.isReplayingHistory)
        clock.date = clock.date.addingTimeInterval(181)
        manager.tick()
        XCTAssertEqual(manager.lastReplayError, SibionicsCGMManager.replayTimeoutMessage)
        XCTAssertEqual(manager.session.status, .failed(.historyTimeout))

        // Recover on a later connection and publish a live value: the healthy
        // stream must clear the settings-screen error.
        clock.date = clock.date.addingTimeInterval(3 * 60 * 60)
        transport.emit(.disconnected(nil))
        transport.emit(.connected)
        transport.emit(.servicesResolved)
        transport.emit(.addressResolved(address))
        transport.emit(.notification(notifyTag, v120Handshake(0x01)))
        transport.emit(.notification(notifyTag, v120Handshake(0x08)))
        emitPages(
            transport,
            from: 1,
            through: 6,
            sessionStart: clock.date.addingTimeInterval(-6 * 60)
        )

        XCTAssertGreaterThan(fetch(manager).count, 0)
        XCTAssertNil(manager.lastReplayError)
    }
}
