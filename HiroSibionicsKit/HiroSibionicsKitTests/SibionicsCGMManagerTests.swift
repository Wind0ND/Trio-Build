import Foundation
import LoopKit
import XCTest
@testable import HiroSibionicsKit

/// The manager surface: state, warm-up, lifetime, status, persistence and the
/// single reading path. A fake transport drives the real connection session and
/// decoder, so no CoreBluetooth and no wall-clock waits are involved.
///
/// Every serial, address and code in this file is a placeholder.
final class SibionicsCGMManagerTests: XCTestCase {
    private let notifyTag = SibionicsTransportCharacteristic.notifyFF31
    private let writeTag = SibionicsTransportCharacteristic.writeFF32
    private let address: [UInt8] = [0x02, 0x11, 0x22, 0x33, 0x44, 0x55]

    private final class Clock {
        var date = Date(timeIntervalSince1970: 1_700_000_000)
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
            serial: "SN000000000001",
            batch: "B000",
            shortCode: "ABCD1234",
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
        lastGlucose: Float? = nil,
        lastReadingAt: Date? = nil
    ) -> (SibionicsCGMManager, FakeTransport) {
        let state = SibionicsState(
            identity: identity(variant: variant),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: startVerified,
            lastIndex: lastIndex,
            lastGlucoseMgdl: lastGlucose,
            lastReadingAt: lastReadingAt
        )
        return makeManager(state: state, clock: clock)
    }

    private func makeManager(
        state: SibionicsState,
        clock: Clock,
        journalDirectory provided: URL? = nil
    ) -> (SibionicsCGMManager, FakeTransport) {
        let transport = FakeTransport()
        let directory = provided ?? FileManager.default.temporaryDirectory
            .appendingPathComponent("sibionics-manager-\(UUID().uuidString)", isDirectory: true)
        if provided == nil {
            journalDirectories.append(directory)
        }

        let manager = SibionicsCGMManager(
            state: state,
            transport: transport,
            journalDirectory: directory,
            now: { clock.date }
        )
        return (manager, transport)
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

    private func emitPages(
        _ transport: FakeTransport,
        from: Int,
        through: Int,
        pageSize: Int = 5,
        sessionStart: Date
    ) {
        var index = from
        while index <= through {
            let count = min(pageSize, through - index + 1)
            let baseTime = UInt32(sessionStart.timeIntervalSince1970)
                + UInt32((index - 1) * 60)
            transport.emit(.notification(
                notifyTag,
                v120DataFrame(
                    baseIndex: UInt16(index),
                    baseEventTime: baseTime,
                    entries: entries(count: count)
                )
            ))
            index += count
        }
    }

    private func authenticate(_ transport: FakeTransport) {
        transport.emit(.connected)
        transport.emit(.servicesResolved)
        transport.emit(.addressResolved(address))
        transport.emit(.notification(notifyTag, v120Handshake(0x01)))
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

    // MARK: - Fresh-pairing fast-forward

    func testFastForwardRequestsARunUpOfContiguousMinutes() throws {
        let clock = Clock()
        let (manager, transport) = makeManager(clock: clock)
        driveToStreaming(transport)

        // A fresh pairing asks from index 0, so the sensor answers with the
        // wear's first minute. This page is 70 minutes old: the estimate for
        // "now" is index 71, and the jump must leave a contiguous run-up.
        let firstMinute = clock.date.addingTimeInterval(-70 * 60)
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(
                baseIndex: 1,
                baseEventTime: UInt32(firstMinute.timeIntervalSince1970),
                entries: entries(count: 3)
            )
        ))

        XCTAssertEqual(
            transport.sent.last,
            SibionicsSessionAction.write(
                writeTag,
                Data(SibionicsHandshake.dataRequest(lastIndex: 63))
            )
        )
        XCTAssertEqual(manager.pipelineFrontier, 62)
    }

    // MARK: - Warm-up

    func testWarmupSuppressesReadings() {
        let clock = Clock()
        let start = clock.date
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true
        )
        driveToStreaming(transport)

        let base = UInt32(clock.date.timeIntervalSince1970)
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: base, entries: entries(count: 5))
        ))

        XCTAssertEqual(fetch(manager).count, 0)
        XCTAssertTrue(manager.cgmManagerStatus.inSensorWarmup)
        XCTAssertEqual(manager.cgmStatusHighlight?.state, .normalCGM)

        // 121 minutes after the sensor's own start the warm-up is over and the
        // same pipeline value is publishable. The minutes in between are
        // delivered as contiguous pages: a jump would be a journal gap, and a
        // gap blocks live values until it is backfilled (Task 19).
        clock.date = start.addingTimeInterval(121 * 60)
        emitPages(transport, from: 6, through: 125, pageSize: 20, sessionStart: start)

        XCTAssertFalse(manager.cgmManagerStatus.inSensorWarmup)
        XCTAssertGreaterThan(fetch(manager).count, 0)
    }

    func testSibionics2WarmupIs120Minutes() throws {
        // The warm-up lived on the host's SensorType before the driver moved
        // out; this is the equivalent assertion for the kit's own manager.
        XCTAssertEqual(SibionicsCGMManager.warmupDuration, 120 * 60)

        let clock = Clock()
        let start = clock.date
        let (manager, transport) = makeManager(
            clock: clock,
            variant: .sibionics2,
            start: start,
            startVerified: true
        )
        XCTAssertEqual(manager.currentState.variant, .sibionics2)
        driveToStreaming(transport)

        let base = UInt32(clock.date.timeIntervalSince1970)
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: base, entries: entries(count: 5))
        ))

        // SiBionics 2 suppresses readings for the same 120 minutes as every
        // other variant: nothing before the boundary, nothing one minute
        // before it, and no warm-up at the boundary itself. The anchor is the
        // sensor's own start, one minute before the first page.
        let sensorStart = try XCTUnwrap(manager.currentState.sessionStart)
        XCTAssertEqual(sensorStart, start.addingTimeInterval(-60))
        XCTAssertEqual(fetch(manager).count, 0)
        XCTAssertTrue(manager.cgmManagerStatus.inSensorWarmup)

        clock.date = sensorStart.addingTimeInterval(119 * 60)
        XCTAssertTrue(manager.cgmManagerStatus.inSensorWarmup, "\(manager.session.status)")

        clock.date = sensorStart.addingTimeInterval(120 * 60)
        XCTAssertFalse(manager.cgmManagerStatus.inSensorWarmup)
    }

    func testUnverifiedPersistedStartStillSuppressesWarmup() {
        let clock = Clock()
        // The legacy manager guessed a start at pairing. It is three hours old
        // and unverified; the reading-derived start is what warm-up must use.
        let guessedStart = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: guessedStart,
            startVerified: false
        )
        driveToStreaming(transport)

        let base = UInt32(clock.date.timeIntervalSince1970)
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: base, entries: entries(count: 5))
        ))

        XCTAssertEqual(fetch(manager).count, 0)
        XCTAssertTrue(manager.cgmManagerStatus.inSensorWarmup)

        // The guess was replaced by the sensor's own first-reading start, and
        // that start is now verified.
        XCTAssertTrue(manager.currentState.sessionStartVerified)
        XCTAssertEqual(manager.currentState.sessionStart, clock.date.addingTimeInterval(-60))
    }

    // MARK: - Lifetime

    func testLifetimeComesFromVariant() throws {
        let clock = Clock()
        let now = clock.date

        let sibionics2Start = now.addingTimeInterval(-11 * 24 * 60 * 60)
        let (sibionics2, _) = makeManager(
            clock: clock,
            variant: .sibionics2,
            start: sibionics2Start,
            startVerified: true
        )
        let sibionics2Progress = try XCTUnwrap(sibionics2.cgmLifecycleProgress)
        XCTAssertEqual(sibionics2Progress.percentComplete, 0.5, accuracy: 0.001)

        let euStart = now.addingTimeInterval(-7 * 24 * 60 * 60)
        let (eu, _) = makeManager(clock: clock, variant: .eu, start: euStart, startVerified: true)
        let euProgress = try XCTUnwrap(eu.cgmLifecycleProgress)
        XCTAssertEqual(euProgress.percentComplete, 0.5, accuracy: 0.001)

        // An unverified start is not a lifetime. The UI shows "Unknown".
        let (unverified, _) = makeManager(clock: clock, start: euStart, startVerified: false)
        XCTAssertNil(unverified.cgmLifecycleProgress)
    }

    func testUnverifiedStartStillYieldsNoLifetimeProgress() {
        let clock = Clock()
        let (manager, _) = makeManager(
            clock: clock,
            start: clock.date.addingTimeInterval(-7 * 24 * 60 * 60),
            startVerified: false
        )
        XCTAssertNil(manager.cgmLifecycleProgress)
    }

    func testClockFilledRestartStillSuppressesWarmup() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true
        )
        driveToStreaming(transport)
        // A running session: the cursor is past its first minute, so a live index
        // of 1 is the restart probe.
        emitPages(transport, from: 1, through: 6, sessionStart: start)
        _ = fetch(manager)

        // A confirmed restart whose page carries no event time. The policy
        // substitutes the phone clock; that start is unverified but is still
        // the only age estimate available for warm-up.
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: 0, entries: entries(count: 1))
        ))
        XCTAssertEqual(manager.session.status, .restoringHistory)
        XCTAssertEqual(manager.session.sessionStart, clock.date)
        XCTAssertFalse(manager.session.sessionStartVerified)

        // Nothing may be published while the replay is in flight. The sensor's
        // own history carries real event times, so the clock-filled start is
        // refined once the replay proves it; the start is minutes old, so the
        // warm-up still suppresses every value.
        let sensorStart = clock.date.addingTimeInterval(-60)
        emitPages(transport, from: 1, through: 6, pageSize: 5, sessionStart: sensorStart)
        XCTAssertEqual(fetch(manager).count, 0)
        XCTAssertTrue(manager.currentState.sessionStartVerified)
        XCTAssertTrue(manager.cgmManagerStatus.inSensorWarmup)

        // A usable live page ends the replay; the refined start is still inside
        // the warm-up window, so the value is suppressed and lifetime progress
        // is available from the sensor-derived start.
        emitPages(transport, from: 7, through: 11, pageSize: 5, sessionStart: sensorStart)

        XCTAssertEqual(manager.session.status, .streaming)
        XCTAssertTrue(manager.cgmManagerStatus.inSensorWarmup)
        XCTAssertEqual(fetch(manager).count, 0)
        XCTAssertNotNil(manager.cgmLifecycleProgress)
    }

    func testPhoneClockStartIsNotMarkedVerified() {
        let clock = Clock()
        let (manager, transport) = makeManager(
            clock: clock,
            start: clock.date.addingTimeInterval(-3 * 60 * 60),
            startVerified: true
        )
        driveToStreaming(transport)
        emitPages(
            transport,
            from: 1,
            through: 6,
            sessionStart: clock.date.addingTimeInterval(-3 * 60 * 60)
        )
        _ = fetch(manager)

        // A confirmed restart whose event time is zero. The session policy
        // substitutes the caller's clock for the start; it is not a sensor
        // start and must not become a lifetime or reset anchor.
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: 0, entries: entries(count: 1))
        ))

        XCTAssertEqual(manager.session.status, .restoringHistory)
        XCTAssertEqual(manager.session.sessionStart, clock.date)
        XCTAssertFalse(manager.session.sessionStartVerified)
        XCTAssertEqual(manager.currentState.sessionStart, clock.date)
        XCTAssertFalse(manager.currentState.sessionStartVerified)
        XCTAssertNil(manager.cgmLifecycleProgress)
    }

    // MARK: - Status

    func testStatusHighlightReflectsSessionState() throws {
        let clock = Clock()
        let (streaming, streamingTransport) = makeManager(clock: clock)
        driveToStreaming(streamingTransport)
        XCTAssertEqual(streaming.session.status, .streaming)
        XCTAssertNil(streaming.cgmStatusHighlight)
        XCTAssertTrue(streaming.cgmManagerStatus.hasValidSensorSession)
        XCTAssertFalse(streaming.cgmManagerStatus.isInoperable)

        let (unavailable, unavailableTransport) = makeManager(clock: clock)
        unavailableTransport.emit(.connected)
        unavailableTransport.emit(.servicesResolved)
        unavailableTransport.emit(.addressResolved([]))

        XCTAssertEqual(unavailable.session.status, .addressUnavailable)
        let highlight = try XCTUnwrap(unavailable.cgmStatusHighlight)
        XCTAssertEqual(highlight.state, .critical)
        XCTAssertFalse(highlight.localizedMessage.isEmpty)
        XCTAssertFalse(unavailable.cgmManagerStatus.hasValidSensorSession)
        XCTAssertTrue(unavailable.cgmManagerStatus.isInoperable)
    }

    // MARK: - Discovery

    /// The transport must connect to the paired sensor, not the first nearby
    /// device advertising FF30.
    ///
    /// The matcher is built from the persisted identity and address. The paired
    /// name and address are accepted; a foreign sensor advertising the same
    /// service is rejected and the scan keeps looking.
    func testDiscoveryMatcherSelectsThePairedSensor() throws {
        let pairedAddress: [UInt8] = [0x02, 0x11, 0x22, 0x33, 0x44, 0x55]
        let state = SibionicsState(
            identity: SibionicsIdentity(
                serial: "P123TEST0001",
                batch: "B000",
                shortCode: "P123TEST",
                probeCode: nil,
                variant: .sibionics2
            ),
            protocolMode: .v120,
            sensitivity: 1.44,
            address: pairedAddress
        )
        let configuration = SibionicsCGMManager.transportConfiguration(for: state)
        let matcher = try XCTUnwrap(configuration.matcher)
        XCTAssertTrue(
            configuration.restoreIdentifier.hasPrefix(
                SibionicsCentralTransport.restoreIdentifierPrefix
            )
        )

        // The paired advertiser, by name and by address in any spelling.
        XCTAssertTrue(matcher("P123TEST0001", nil))
        XCTAssertTrue(matcher("p123test0001", nil))
        XCTAssertTrue(matcher(nil, "02:11:22:33:44:55"))
        XCTAssertTrue(matcher(nil, "021122334455"))

        // A foreign sensor on the same FF30 service is not ours.
        XCTAssertFalse(matcher("ZZZ999888", nil))
        XCTAssertFalse(matcher("P666000999", nil))
        XCTAssertFalse(matcher(nil, "02:11:22:33:44:56"))
        XCTAssertFalse(matcher(nil, nil))
    }

    /// A sensor whose own clock lags the phone must not have every reading
    /// labelled as backfill for the whole wear.
    ///
    /// The old rule compared each sample with `now()` inside a fixed ninety-second
    /// window. Labelling is now relative to the newest minute of the same page,
    /// which is the offset the session observes from the sensor's own samples.
    func testSensorClockLagDoesNotMarkEveryReadingAsBackfill() {
        let clock = Clock()
        // The sensor's clock runs ten minutes behind the phone and its start is
        // derived from its own samples, so index and event time agree with each
        // other but not with `now()`.
        let sensorStart = clock.date.addingTimeInterval(-3 * 60 * 60 - 10 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: sensorStart,
            startVerified: true
        )
        driveToStreaming(transport)

        emitPages(transport, from: 1, through: 185, sessionStart: sensorStart)
        let samples = fetch(manager)

        XCTAssertFalse(samples.isEmpty)
        XCTAssertFalse(
            samples.allSatisfy(\.isBackfill),
            "a lagging sensor clock must not mark the whole page as backfill"
        )
        XCTAssertEqual(samples.last?.isBackfill, false, "the newest minute is the live value")
        if let first = samples.first, samples.count > 2 {
            XCTAssertTrue(first.isBackfill, "the oldest minute of the page is a backlog record")
        }
    }


    func testFetchReturnsStoredReadingRatio() {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(clock: clock, start: start, startVerified: true)
        driveToStreaming(transport)

        XCTAssertEqual(manager.expectedGlucoseSampleInterval, SibionicsSessionPolicy.readingInterval)

        // Ten contiguous minutes, one entry per minute. The first refresh lands
        // at the fifth sample, so five minutes are publishable and they are one
        // minute apart.
        let firstMinute = UInt32(now.timeIntervalSince1970) - 9 * 60
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: firstMinute, entries: entries(count: 10))
        ))

        let firstFetch = fetch(manager)
        XCTAssertGreaterThanOrEqual(firstFetch.count, 5)
        for pair in zip(firstFetch, firstFetch.dropFirst()) {
            XCTAssertEqual(pair.1.date.timeIntervalSince(pair.0.date), 60, accuracy: 0.001)
        }
        XCTAssertEqual(fetch(manager).count, 0)
    }

    // MARK: - Pipeline snapshot

    func testPipelineSnapshotIsBoundToSensorAndSensitivity() throws {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-3 * 60 * 60)
        let journalDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("sibionics-manager-\(UUID().uuidString)", isDirectory: true)
        journalDirectories.append(journalDirectory)
        let (source, sourceTransport) = makeManager(
            state: SibionicsState(
                identity: identity(),
                protocolMode: .v120,
                sensitivity: 1.44,
                sessionStart: start,
                sessionStartVerified: true
            ),
            clock: clock,
            journalDirectory: journalDirectory
        )
        driveToStreaming(sourceTransport)

        let base = UInt32(now.timeIntervalSince1970) - 9 * 60
        sourceTransport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: base, entries: entries(count: 10))
        ))
        XCTAssertFalse(fetch(source).isEmpty)
        let snapshot = try XCTUnwrap(source.currentState.pipeline)

        // The restored manager keeps the same journal: a documented snapshot
        // without the samples it was produced from is the upgrade path, not a
        // continuation.
        let matching = SibionicsState(
            identity: identity(),
            protocolMode: .v120,
            sensitivity: 1.44,
            sessionStart: start,
            sessionStartVerified: true,
            lastIndex: 11,
            pipeline: SibionicsPipelineSnapshot(sensitivity: 1.44, data: snapshot)
        )
        let (restored, restoredTransport) = makeManager(
            state: matching,
            clock: clock,
            journalDirectory: journalDirectory
        )
        driveToStreaming(restoredTransport)
        XCTAssertFalse(restored.isReplayingHistory)

        // The same bytes at another sensitivity describe another pipeline; it
        // must not be restored, and the cold continuation differs. It is built
        // against the same journal now, while the journal still ends at index 10
        // and the state's cursor is 11, so this is a continuation rather than the
        // upgrade path.
        var wrongSensitivity = matching
        wrongSensitivity.sensitivity = 1.50
        let (cold, coldTransport) = makeManager(
            state: wrongSensitivity,
            clock: clock,
            journalDirectory: journalDirectory
        )
        driveToStreaming(coldTransport)
        XCTAssertFalse(cold.isReplayingHistory)

        let nextBase = base + 10 * 60
        clock.date = now.addingTimeInterval(5 * 60)
        sourceTransport.emit(.notification(
            notifyTag,
            v120DataFrame(
                baseIndex: 11,
                baseEventTime: nextBase,
                entries: entries(count: 5, rawTenths: 90, temperatureTenths: 340)
            )
        ))
        let sourceValues = fetch(source).map {
            $0.quantity.doubleValue(for: .milligramsPerDeciliter)
        }
        XCTAssertEqual(sourceValues.count, 5)

        restoredTransport.emit(.notification(
            notifyTag,
            v120DataFrame(
                baseIndex: 11,
                baseEventTime: nextBase,
                entries: entries(count: 5, rawTenths: 90, temperatureTenths: 340)
            )
        ))
        let restoredValues = fetch(restored).map {
            $0.quantity.doubleValue(for: .milligramsPerDeciliter)
        }
        XCTAssertEqual(restoredValues, sourceValues)

        coldTransport.emit(.notification(
            notifyTag,
            v120DataFrame(
                baseIndex: 11,
                baseEventTime: nextBase,
                entries: entries(count: 5, rawTenths: 90, temperatureTenths: 340)
            )
        ))
        let coldValues = fetch(cold).map {
            $0.quantity.doubleValue(for: .milligramsPerDeciliter)
        }
        XCTAssertNotEqual(coldValues, sourceValues)
    }

    // MARK: - Sensitivity

    func testSetSensitivityPersists() throws {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(clock: clock, start: start, startVerified: true)
        driveToStreaming(transport)

        let firstMinute = UInt32(now.timeIntervalSince1970) - 9 * 60
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: firstMinute, entries: entries(count: 10))
        ))
        XCTAssertFalse(fetch(manager).isEmpty)

        XCTAssertEqual(manager.setSensitivity(1.90), .updated(rebuiltSamples: 10))

        let state = manager.currentState
        XCTAssertEqual(state.sensitivity, 1.90)
        XCTAssertEqual(state.sensitivitySource, .manual)

        // A relaunch reads the value and its provenance back from rawState.
        let decoded = try XCTUnwrap(SibionicsStateDecoder.decode(manager.rawState))
        XCTAssertEqual(decoded.sensitivity, 1.90)
        XCTAssertEqual(decoded.sensitivitySource, .manual)
    }

    func testOutOfRangeSensitivityIsRejected() {
        let clock = Clock()
        let (manager, _) = makeManager(clock: clock)
        let original = manager.currentState.sensitivity

        for rejected: Float in [0.79, 2.51, 0, -1, .nan, .infinity] {
            XCTAssertEqual(
                manager.setSensitivity(rejected),
                .unsupported,
                "\(rejected) is outside the supported range"
            )
        }
        XCTAssertEqual(manager.currentState.sensitivity, original)

        // The bounds themselves are supported.
        XCTAssertEqual(manager.setSensitivity(0.80), .updated(rebuiltSamples: 0))
        XCTAssertEqual(manager.setSensitivity(2.50), .updated(rebuiltSamples: 0))
    }

    func testSensitivityChangeRebuildsThePipelineFromTheJournal() throws {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(clock: clock, start: start, startVerified: true)
        driveToStreaming(transport)

        let firstMinute = UInt32(now.timeIntervalSince1970) - 9 * 60
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: firstMinute, entries: entries(count: 10))
        ))
        let before = fetch(manager)
        XCTAssertFalse(before.isEmpty)

        XCTAssertEqual(manager.setSensitivity(2.00), .updated(rebuiltSamples: 10))
        XCTAssertFalse(
            manager.isReplayingHistory,
            "a journal rebuild is not a sensor history transfer"
        )

        let continuationBase = firstMinute + 10 * 60
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 11, baseEventTime: continuationBase, entries: entries(count: 5))
        ))
        let after = fetch(manager)
        XCTAssertEqual(after.count, 5)

        // A cold replay at the new sensitivity is the reference: the rebuilt
        // pipeline must continue exactly where it would have been.
        let cold = coldValues(through: 15, first: start, sensitivity: 2.00)
        for (offset, sample) in after.enumerated() {
            let index = 11 + offset
            XCTAssertEqual(
                sample.quantity.doubleValue(for: .milligramsPerDeciliter),
                Double(try XCTUnwrap(cold[index], "cold value at index \(index)")),
                accuracy: 1e-3,
                "published value at index \(index)"
            )
        }
        // The values are the new sensitivity's, not the old pipeline's.
        XCTAssertNotEqual(
            after.map { $0.quantity.doubleValue(for: .milligramsPerDeciliter) },
            before.map { $0.quantity.doubleValue(for: .milligramsPerDeciliter) },
            "the change must reach publication"
        )

        // The published series has no hole across the change: one minute per
        // sample, from the first page into the continuation.
        let series = before + after
        for pair in zip(series, series.dropFirst()) {
            XCTAssertEqual(pair.1.date.timeIntervalSince(pair.0.date), 60, accuracy: 0.001)
        }
    }

    /// The values a fresh pipeline at `sensitivity` produces for the constant
    /// page values the fake transport emits, from index 1 through `lastIndex`.
    private func coldValues(
        through lastIndex: Int,
        first: Date,
        sensitivity: Float,
        calibration: SibionicsCalibration = .none
    ) -> [Int: Float] {
        let pipeline = SibionicsStockPipeline(
            sensorID: identity().serial,
            variant: .eu,
            sensitivity: sensitivity,
            calibration: calibration
        )
        var values: [Int: Float] = [:]
        for index in 1...lastIndex {
            let reading = SibionicsReading(
                index: index,
                rawMmol: 5.6,
                temperatureC: 24.8,
                impedance: 1200,
                eventTime: first.addingTimeInterval(TimeInterval(index - 1) * 60),
                isCadence: index % 5 == 0
            )
            if let value = pipeline.process(reading) {
                values[index] = value
            }
        }
        return values
    }

    // MARK: - Calibration

    func testManualCalibrationIsUnsupported() {
        let clock = Clock()
        let (manager, _) = makeManager(clock: clock)
        XCTAssertFalse(manager.supportsManualCalibration)
    }

    func testNoAnchorsKeepsCurrentOutput() throws {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(clock: clock, start: start, startVerified: true)
        driveToStreaming(transport)

        let firstMinute = UInt32(now.timeIntervalSince1970) - 9 * 60
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: firstMinute, entries: entries(count: 10))
        ))

        XCTAssertTrue(manager.calibration.isEmpty)
        XCTAssertNil(manager.calibration.baselineOffsetMgdl)

        let published = fetch(manager)
        XCTAssertEqual(published.count, 10)

        // Without references the manager publishes exactly the cold pipeline's
        // values: the correction layer is not in the path at all.
        let cold = coldValues(
            through: 10,
            first: Date(timeIntervalSince1970: Double(firstMinute)),
            sensitivity: 1.44
        )
        XCTAssertEqual(cold.count, 10)
        for (offset, sample) in published.enumerated() {
            let index = 1 + offset
            XCTAssertEqual(
                sample.quantity.doubleValue(for: .milligramsPerDeciliter),
                Double(try XCTUnwrap(cold[index], "cold value at index \(index)")),
                accuracy: 1e-3
            )
        }

        let observation = try XCTUnwrap(manager.latestObservation)
        XCTAssertEqual(observation.referenceOffsetMgdl, 0)
        XCTAssertEqual(observation.displayMgdl, observation.correctedMgdl)
        XCTAssertNotNil(observation.activeSensitivity)
    }

    func testAnchorsRebuildThePipeline() throws {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(clock: clock, start: start, startVerified: true)
        driveToStreaming(transport)

        let firstMinute = UInt32(now.timeIntervalSince1970) - 9 * 60
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: firstMinute, entries: entries(count: 10))
        ))
        let before = fetch(manager)
        XCTAssertEqual(before.count, 10)
        let display = try XCTUnwrap(manager.latestObservation?.displayMgdl)
        let anchorDate = Date(timeIntervalSince1970: Double(firstMinute) + 9 * 60)

        // A reference well below the display value must move the published
        // value down, not just the diagnostics.
        XCTAssertEqual(
            manager.addReference(at: anchorDate, mgdl: display - 20),
            .updated(rebuiltSamples: 10)
        )
        XCTAssertFalse(manager.isReplayingHistory)
        XCTAssertEqual(manager.calibration.anchors.count, 1)

        let anchor = try XCTUnwrap(manager.calibration.anchors.first)
        XCTAssertEqual(anchor.date, anchorDate)
        XCTAssertEqual(anchor.sensorMgdl, display, accuracy: 1e-4)
        XCTAssertEqual(anchor.referenceMgdl, display - 20, accuracy: 1e-4)

        let continuation = firstMinute + 10 * 60
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 11, baseEventTime: continuation, entries: entries(count: 5))
        ))
        let after = fetch(manager)
        XCTAssertEqual(after.count, 5)

        let cold = coldValues(
            through: 15,
            first: Date(timeIntervalSince1970: Double(firstMinute)),
            sensitivity: 1.44,
            calibration: manager.calibration
        )
        for (offset, sample) in after.enumerated() {
            let index = 11 + offset
            XCTAssertEqual(
                sample.quantity.doubleValue(for: .milligramsPerDeciliter),
                Double(try XCTUnwrap(cold[index], "cold value at index \(index)")),
                accuracy: 1e-3,
                "published value at index \(index)"
            )
        }

        // The stored history is rebuilt through the same correction: index 10
        // now sits 20 mg/dL lower than it did before the reference.
        let rebuiltDisplay = coldValues(
            through: 10,
            first: Date(timeIntervalSince1970: Double(firstMinute)),
            sensitivity: 1.44,
            calibration: manager.calibration
        )
        XCTAssertLessThan(
            try XCTUnwrap(rebuiltDisplay[10]),
            try XCTUnwrap(coldValues(
                through: 10,
                first: Date(timeIntervalSince1970: Double(firstMinute)),
                sensitivity: 1.44
            )[10])
        )

        let observation = try XCTUnwrap(manager.latestObservation)
        XCTAssertLessThan(observation.referenceOffsetMgdl, -10)

        // A value outside the vendor's anchor range is refused, not clamped.
        XCTAssertEqual(
            manager.addReference(at: now, mgdl: 700),
            .unsupportedValue
        )
        // No processed minute is close enough to this date to know the display.
        XCTAssertEqual(
            manager.addReference(
                at: anchorDate.addingTimeInterval(-6 * 60 * 60),
                mgdl: 120
            ),
            .noSensorValue
        )
    }

    func testAnchorPersistsAcrossRelaunch() throws {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-3 * 60 * 60)
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("sibionics-reference-\(UUID().uuidString)", isDirectory: true)
        journalDirectories.append(directory)

        let (manager, transport) = makeManager(
            state: SibionicsState(
                identity: identity(),
                protocolMode: .v120,
                sensitivity: 1.44,
                sessionStart: start,
                sessionStartVerified: true
            ),
            clock: clock,
            journalDirectory: directory
        )
        driveToStreaming(transport)

        let firstMinute = UInt32(now.timeIntervalSince1970) - 9 * 60
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: firstMinute, entries: entries(count: 10))
        ))
        XCTAssertFalse(fetch(manager).isEmpty)
        let anchorDate = Date(timeIntervalSince1970: Double(firstMinute) + 9 * 60)
        XCTAssertEqual(
            manager.addReference(at: anchorDate, mgdl: 80),
            .updated(rebuiltSamples: 10)
        )

        let saved = manager.calibration
        XCTAssertEqual(saved.anchors.count, 1)

        // A relaunch decodes the references from rawState.
        let decoded = try XCTUnwrap(SibionicsStateDecoder.decode(manager.rawState))
        XCTAssertEqual(decoded.calibration, saved)

        // The restored manager's snapshot already carries the correction, and
        // the next live page continues on the corrected series.
        let (relaunched, relaunchedTransport) = makeManager(
            state: decoded,
            clock: clock,
            journalDirectory: directory
        )
        driveToStreaming(relaunchedTransport)
        XCTAssertFalse(relaunched.isReplayingHistory)
        XCTAssertEqual(relaunched.calibration, saved)

        let continuation = firstMinute + 10 * 60
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 11, baseEventTime: continuation, entries: entries(count: 5))
        ))
        relaunchedTransport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 11, baseEventTime: continuation, entries: entries(count: 5))
        ))
        let originalValues = fetch(manager).map {
            $0.quantity.doubleValue(for: .milligramsPerDeciliter)
        }
        let relaunchedValues = fetch(relaunched).map {
            $0.quantity.doubleValue(for: .milligramsPerDeciliter)
        }
        XCTAssertEqual(originalValues.count, 5)
        XCTAssertEqual(relaunchedValues, originalValues)

        // Removing the only reference returns to the factory series and forgets
        // the anchor.
        XCTAssertTrue(relaunched.removeReference(at: anchorDate))
        XCTAssertTrue(relaunched.calibration.isEmpty)
        XCTAssertNil(SibionicsStateDecoder.decode(relaunched.rawState)?.calibration)
    }

    // MARK: - Logging

    func testLoggerUsesSibionicsSubsystem() {
        XCTAssertEqual(SibionicsLogger.subsystem, "HiroSibionicsKit")
        XCTAssertEqual(SibionicsLogger.category, "cgm")

        SibionicsLogger.info("manager test marker 5100")
        let lines = SibionicsLogger.recentLines(limit: 5)
        XCTAssertTrue(lines.contains { $0.contains("manager test marker 5100") })
        XCTAssertTrue(SibionicsLogger.recentLines(limit: 0).isEmpty)
    }

    // MARK: - Reset comfort freshness

    func testStaleGlucoseIsNotUsedForResetComfort() throws {
        let clock = Clock()
        let now = clock.date
        let start = now.addingTimeInterval(-22 * 24 * 60 * 60)

        let (stale, _) = makeManager(
            clock: clock,
            variant: .sibionics2,
            start: start,
            startVerified: true,
            lastGlucose: 110,
            lastReadingAt: now.addingTimeInterval(-20 * 60)
        )
        XCTAssertNil(stale.freshGlucoseForReset(now: now))
        XCTAssertFalse(stale.resetDecision(now: now).resetNow)

        let (fresh, _) = makeManager(
            clock: clock,
            variant: .sibionics2,
            start: start,
            startVerified: true,
            lastGlucose: 110,
            lastReadingAt: now.addingTimeInterval(-60)
        )
        XCTAssertEqual(try XCTUnwrap(fresh.freshGlucoseForReset(now: now)), 110)
        // A finite comfort rate is still required; with only one reading the
        // manager reports no rate rather than inventing one.
        XCTAssertFalse(fresh.resetDecision(now: now).resetNow)
    }

    // MARK: - Wrong-variant counter

    func testReconnectDuringRestoreDoesNotDeclareWrongVariant() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true,
            lastIndex: 500
        )
        driveToStreaming(transport)

        // A live index below the cursor is a transmitter restart: the session
        // asks for a replay from the first minute.
        let base = UInt32(clock.date.timeIntervalSince1970)
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: base, entries: entries(count: 1))
        ))
        XCTAssertEqual(manager.session.status, .restoringHistory)
        XCTAssertTrue(transport.sent.contains(
            .write(writeTag, Data(SibionicsHandshake.dataRequest(lastIndex: 0)))
        ))

        // Reconnect in the middle of the replay and accept auth; the no-stream
        // evidence window is armed while the transfer is still in flight.
        transport.emit(.disconnected(nil))
        transport.emit(.connected)
        transport.emit(.servicesResolved)
        transport.emit(.addressResolved(address))
        transport.emit(.notification(notifyTag, v120Handshake(0x01)))

        clock.date = clock.date.addingTimeInterval(31)
        manager.tick()

        // 31 s of silence is the wrong-variant evidence on a normal connection,
        // but not while a restore is in progress.
        XCTAssertEqual(manager.session.status, .restoringHistory)

        clock.date = clock.date.addingTimeInterval(200)
        manager.tick()
        XCTAssertEqual(manager.session.status, .failed(.historyTimeout))
    }

    func testSyncIdentifierChangesAcrossSessionRestart() {
        let clock = Clock()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let (manager, transport) = makeManager(
            clock: clock,
            start: start,
            startVerified: true
        )
        driveToStreaming(transport)
        emitPages(transport, from: 1, through: 10, sessionStart: start)

        let before = manager.syncIdentifier(index: 5)
        XCTAssertTrue(before.hasPrefix("sibionics-"))

        // A live index below the cursor is a restart: the new session starts
        // again at index 1, so the same index must not reuse the old identity.
        let base = UInt32(clock.date.timeIntervalSince1970)
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: base, entries: entries(count: 1))
        ))
        XCTAssertEqual(manager.session.status, .restoringHistory)

        let after = manager.syncIdentifier(index: 5)
        XCTAssertNotEqual(before, after)

        // The epoch is the persisted session start, so relaunching the same
        // session keeps the identifiers LoopKit and HealthKit already hold.
        let (relaunched, _) = makeManager(state: manager.currentState, clock: clock)
        XCTAssertEqual(relaunched.syncIdentifier(index: 5), after)
    }

    func testReadingArrivalResetsWrongVariantCounter() {
        let clock = Clock()
        let (manager, transport) = makeManager(
            clock: clock,
            start: clock.date,
            startVerified: true
        )

        for _ in 0 ..< 2 {
            authenticate(transport)
            transport.emit(.disconnected(nil))
        }
        XCTAssertNotEqual(manager.session.status, .wrongVariant)

        // A reading arrives on the next authenticated connection and clears the
        // no-data counter before the link drops.
        authenticate(transport)
        let base = UInt32(clock.date.timeIntervalSince1970)
        transport.emit(.notification(
            notifyTag,
            v120DataFrame(baseIndex: 1, baseEventTime: base, entries: entries(count: 1))
        ))
        transport.emit(.disconnected(nil))

        for _ in 0 ..< 2 {
            authenticate(transport)
            transport.emit(.disconnected(nil))
        }
        XCTAssertNotEqual(manager.session.status, .wrongVariant)

        // The third accepted-auth connection without data is the wrong-variant
        // evidence only after the reset has been forgotten.
        authenticate(transport)
        transport.emit(.disconnected(nil))
        XCTAssertEqual(manager.session.status, .wrongVariant)
    }

    // MARK: - Deletion

    func testDeleteRemovesTheSensorJournal() async throws {
        let clock = Clock()
        let state = SibionicsState(
            identity: identity(),
            protocolMode: .v120,
            sensitivity: 1.44
        )
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("sibionics-delete-\(UUID().uuidString)", isDirectory: true)
        journalDirectories.append(directory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let journalURL = directory.appendingPathComponent(state.journalFile)
        let otherURL = directory.appendingPathComponent("journal-other.bin")
        let journal = SibionicsSampleJournal(url: journalURL)
        journal.append(contentsOf: (1 ... 3).map { index in
            SibionicsSourceSample(
                index: index,
                timestamp: clock.date.addingTimeInterval(Double(index - 1) * 60),
                rawMmol: 5.6,
                temperatureC: 24.8,
                impedance: 1200,
                variant: .eu
            )
        })
        try Data([0x01]).write(to: otherURL)
        XCTAssertTrue(FileManager.default.fileExists(atPath: journalURL.path))

        let (manager, transport) = makeManager(
            state: state,
            clock: clock,
            journalDirectory: directory
        )
        await manager.delete()

        XCTAssertFalse(
            FileManager.default.fileExists(atPath: journalURL.path),
            "the deleted sensor's journal must not replay on a later pairing"
        )
        XCTAssertTrue(
            FileManager.default.fileExists(atPath: otherURL.path),
            "another sensor's journal must be left alone"
        )
        XCTAssertGreaterThanOrEqual(transport.stopCount, 1)
    }

    // MARK: - Retention and validation

    private final class WeakManagerReference {
        weak var value: SibionicsCGMManager?

        init(_ value: SibionicsCGMManager) {
            self.value = value
        }
    }

    func testHandlerDoesNotRetainManager() {
        let clock = Clock()
        var manager: SibionicsCGMManager? = makeManager(clock: clock).0
        let reference = WeakManagerReference(manager!)
        XCTAssertNotNil(reference.value)

        manager = nil
        XCTAssertNil(reference.value)
    }

    func testNonFinitePipelineValueIsDropped() {
        XCTAssertNil(SibionicsCGMManager.publishableGlucose(.nan))
        XCTAssertNil(SibionicsCGMManager.publishableGlucose(.infinity))
        XCTAssertNil(SibionicsCGMManager.publishableGlucose(-.infinity))
        XCTAssertNil(SibionicsCGMManager.publishableGlucose(38.9))
        XCTAssertNil(SibionicsCGMManager.publishableGlucose(500.1))
        XCTAssertNil(SibionicsCGMManager.publishableGlucose(nil))
        XCTAssertEqual(SibionicsCGMManager.publishableGlucose(39), 39)
        XCTAssertEqual(SibionicsCGMManager.publishableGlucose(500), 500)
    }
}
