import XCTest
#if canImport(HiroSibionicsKit)
@testable import HiroSibionicsKit
#else
@testable import SibionicsSession
@testable import SibionicsCore
#endif

/// Recorded event scripts for the transport state machine. Every script advances
/// an injected clock by hand, so no test waits on wall time.
final class SibionicsConnectionSessionTests: XCTestCase {
    func testUnsupportedGS3NeverWritesLegacyProtocol() {
        let clock = Clock()
        let session = makeSession(variant: .gs3, clock: clock)
        let actions = session.handle(.connected)
        XCTAssertEqual(session.status, .wrongVariant)
        XCTAssertTrue(actions.contains(.disconnect))
        XCTAssertFalse(actions.contains { if case .write = $0 { return true }; return false })
    }

    func testFreshAppAttachDoesNotActivateAnExistingSensor() {
        let clock = Clock()
        let session = makeSession(activateNewSensor: false, clock: clock)
        openLink(session, address: address)
        let actions = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        let sync = Data(SibionicsHandshake.timeSync(unixSeconds: UInt32(clock.date.timeIntervalSince1970)))
        XCTAssertTrue(actions.contains(.write(writeTag, sync)))
    }

    func testExplicitActivationRetriesUntilConfirmedThenStops() {
        let clock = Clock()
        let session = makeSession(activateNewSensor: true, clock: clock)
        openLink(session, address: address)
        let firstActions = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        let activation = Data(SibionicsHandshake.activation(unixSeconds: UInt32(clock.date.timeIntervalSince1970)))
        XCTAssertTrue(firstActions.contains(.write(writeTag, activation)))

        // Disconnect before confirmation (0x07): retry should resend activation.
        _ = session.handle(.disconnected(nil))
        session.reset()
        openLink(session, address: address)
        let retryActions = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        XCTAssertTrue(retryActions.contains(.write(writeTag, activation)))

        // Receive 0x07 confirmation: subsequent reconnect must send timeSync, not activation.
        _ = session.handle(.notification(notifyTag, v120Handshake(0x07)))
        _ = session.handle(.disconnected(nil))
        session.reset()
        openLink(session, address: address)
        let afterConfirm = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        XCTAssertFalse(afterConfirm.contains(.write(writeTag, activation)))
    }

    func testEstablishedSessionReconnectDoesNotReactivate() {
        let clock = Clock()
        let session = makeSession(sessionStart: clock.date.addingTimeInterval(-3600), clock: clock)
        session.setLastIndex(61)
        openLink(session, address: address)
        let actions = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        let activation = Data(SibionicsHandshake.activation(unixSeconds: UInt32(clock.date.timeIntervalSince1970)))
        let sync = Data(SibionicsHandshake.timeSync(unixSeconds: UInt32(clock.date.timeIntervalSince1970)))
        XCTAssertFalse(actions.contains(.write(writeTag, activation)))
        XCTAssertTrue(actions.contains(.write(writeTag, sync)))
    }

    private let notifyTag = SibionicsTransportCharacteristic.notifyFF31
    private let writeTag = SibionicsTransportCharacteristic.writeFF32
    private let address: [UInt8] = [0x02, 0x11, 0x22, 0x33, 0x44, 0x55]

    private final class Clock {
        var date = Date(timeIntervalSince1970: 1_700_000_000)
    }

    private func makeSession(
        variant: SibionicsVariant = .eu,
        protocolMode: SibionicsProtocolMode = .unknown,
        sessionStart: Date? = nil,
        activateNewSensor: Bool = true,
        clock: Clock
    ) -> SibionicsConnectionSession {
        SibionicsConnectionSession(
            identity: SibionicsIdentity(
                serial: "SN000000000000",
                batch: "B000",
                shortCode: "ABCD1234",
                probeCode: nil,
                variant: variant
            ),
            protocolMode: protocolMode,
            sessionStart: sessionStart,
            activateNewSensor: activateNewSensor,
            now: { clock.date }
        )
    }

    private func v120Handshake(_ opcode: UInt8) -> Data {
        var plaintext: [UInt8] = [0x04, opcode, 0x00, 0x00, 0x00]
        plaintext[4] = SibionicsKeys.checksum(Array(plaintext[0 ..< 4]))
        return Data(SibionicsKeys.encrypt(plaintext))
    }

    private let v120AuthMarker = Data([0x23, 0xF7, 0x6F, 0xD9, 0xF4])

    private func chineseEcho() -> Data {
        Data(SibionicsFraming.aa55(command: 0x07, payload: []))
    }

    private func chineseDataFrame() -> Data {
        Data(SibionicsFraming.aa55(command: 0x09, payload: [0x00]))
    }

    /// An opcode-`0x08` frame that is not the five-byte handshake: classified as
    /// a V120 data page even though the session itself never decodes it.
    private func v120DataFrame() -> Data {
        var plaintext: [UInt8] = [0x05, 0x08, 0x00, 0x00, 0x00, 0x00]
        plaintext[5] = SibionicsKeys.checksum(Array(plaintext[0 ..< 5]))
        return Data(SibionicsKeys.encrypt(plaintext))
    }

    /// Complete the V120 handshake and take the first page, leaving the session
    /// in `.streaming` with one poll armed.
    private func stream(_ session: SibionicsConnectionSession) {
        openLink(session, address: address)
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        _ = session.handle(.notification(notifyTag, v120Handshake(0x08)))
        _ = session.handle(.notification(notifyTag, v120DataFrame()))
    }

    private func reading(index: Int, at date: Date) -> SibionicsReading {
        SibionicsReading(
            index: index,
            rawMmol: 5.5,
            temperatureC: 34.0,
            impedance: 1200,
            eventTime: date,
            isCadence: false
        )
    }

    @discardableResult
    private func openLink(
        _ session: SibionicsConnectionSession,
        address: [UInt8],
        variant: SibionicsVariant = .eu
    ) -> [SibionicsSessionAction] {
        var actions = session.handle(.connected)
        actions += session.handle(.servicesResolved)
        actions += session.handle(.addressResolved(address))
        return actions
    }

    // MARK: - Acceptance

    func testAuthAcceptedLeadsToTimeSyncThenDataRequest() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)

        XCTAssertEqual(session.handle(.connected), [.publishStatus(.connecting)])
        XCTAssertEqual(
            session.handle(.servicesResolved),
            [.resolveAddress, .enableNotify(notifyTag)]
        )

        let auth = SibionicsHandshake.auth(
            address: address,
            sessionKey: SibionicsKeys.key(for: .eu)
        )
        XCTAssertEqual(
            session.handle(.addressResolved(address)),
            [.write(writeTag, Data(auth)), .publishStatus(.authenticating)]
        )

        let unixSeconds = UInt32(clock.date.timeIntervalSince1970)
        let activation = SibionicsHandshake.activation(unixSeconds: unixSeconds)
        XCTAssertEqual(
            session.handle(.notification(notifyTag, v120Handshake(0x01))),
            [.write(writeTag, Data(activation)), .publishStatus(.syncing)]
        )

        let timeSync = SibionicsHandshake.timeSync(unixSeconds: unixSeconds)
        XCTAssertEqual(
            session.handle(.notification(notifyTag, v120Handshake(0x07))),
            [.write(writeTag, Data(timeSync))]
        )

        let dataRequest = SibionicsHandshake.dataRequest(lastIndex: 0)
        XCTAssertEqual(
            session.handle(.notification(notifyTag, v120Handshake(0x03))),
            [.write(writeTag, Data(dataRequest))]
        )

        XCTAssertEqual(
            session.handle(.notification(notifyTag, v120Handshake(0x08))),
            [.publishStatus(.streaming)]
        )
        XCTAssertEqual(session.status, .streaming)
    }

    func testRepeatedDataRequestedWritesOnce() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        openLink(session, address: address)
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        XCTAssertEqual(session.status, .syncing)

        let expected = SibionicsHandshake.dataRequest(lastIndex: 0)
        XCTAssertEqual(
            session.handle(.notification(notifyTag, v120Handshake(0x03))),
            [.write(writeTag, Data(expected))]
        )
        XCTAssertEqual(session.handle(.notification(notifyTag, v120Handshake(0x03))), [])
        XCTAssertEqual(session.handle(.notification(notifyTag, v120Handshake(0x03))), [])
    }

    func testHandshakeBeforeAuthAcceptIsIgnored() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        openLink(session, address: address)
        XCTAssertEqual(session.status, .authenticating)

        XCTAssertEqual(session.handle(.notification(notifyTag, v120Handshake(0x03))), [])
        XCTAssertEqual(session.handle(.notification(notifyTag, v120Handshake(0x08))), [])
        XCTAssertEqual(session.status, .authenticating)

        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        XCTAssertEqual(
            session.handle(.notification(notifyTag, v120Handshake(0x03))),
            [.write(writeTag, Data(SibionicsHandshake.dataRequest(lastIndex: 0)))]
        )
    }

    func testHandshakeStepTimeoutReSendsAuthWithoutExtendingNoStream() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        openLink(session, address: address)
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))

        let adopted = clock.date
        let noStream = try XCTUnwrap(
            session.deadlines.first { $0.kind == .noStream }
        )
        XCTAssertEqual(noStream.date, adopted.addingTimeInterval(30))

        clock.date = clock.date.addingTimeInterval(15)
        XCTAssertEqual(
            session.tick(),
            [
                .write(
                    writeTag,
                    Data(
                        SibionicsHandshake.auth(
                            address: address,
                            sessionKey: SibionicsKeys.key(for: .eu)
                        )
                    )
                ),
                .publishStatus(.authenticating),
            ]
        )
        XCTAssertEqual(session.status, .authenticating)
        let preserved = try XCTUnwrap(
            session.deadlines.first { $0.kind == .noStream }
        )
        XCTAssertEqual(preserved.date, adopted.addingTimeInterval(30))
    }

    // MARK: - Wrong variant

    func testAckWithoutDataIsReportedAsWrongVariant() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        openLink(session, address: address)

        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        let step = try XCTUnwrap(session.deadline)
        XCTAssertEqual(step.kind, .handshakeStep)
        XCTAssertEqual(step.date, clock.date.addingTimeInterval(15))

        let acceptedAt = try XCTUnwrap(
            session.deadlines.first { $0.kind == .noStream }
        )
        XCTAssertEqual(acceptedAt.date, clock.date.addingTimeInterval(30))

        _ = session.handle(.notification(notifyTag, v120Handshake(0x08)))
        XCTAssertEqual(session.status, .streaming)

        clock.date = clock.date.addingTimeInterval(29)
        XCTAssertEqual(session.tick(), [])
        XCTAssertEqual(session.status, .streaming)

        clock.date = clock.date.addingTimeInterval(1)
        XCTAssertEqual(
            session.tick(),
            [.publishStatus(.wrongVariant), .disconnect]
        )
        XCTAssertEqual(session.status, .wrongVariant)
        XCTAssertNil(session.deadline)
        XCTAssertNil(session.reconnectDelay)

        XCTAssertEqual(session.handle(.disconnected(nil)), [])
        XCTAssertNil(session.reconnectDelay)
        XCTAssertEqual(session.status, .wrongVariant)
    }

    func testDisconnectBeforeNoStreamWindowRotatesKey() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        openLink(session, address: address)
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        XCTAssertNotNil(session.deadlines.first { $0.kind == .noStream })

        XCTAssertEqual(session.handle(.disconnected(nil)), [.publishStatus(.connecting)])
        XCTAssertEqual(session.status, .connecting)
        XCTAssertNotEqual(session.status, .wrongVariant)
        XCTAssertEqual(session.reconnectDelay, 2)

        _ = session.handle(.connected)
        _ = session.handle(.servicesResolved)
        XCTAssertEqual(
            session.handle(.addressResolved(address)),
            [
                .write(
                    writeTag,
                    Data(
                        SibionicsHandshake.auth(
                            address: address,
                            sessionKey: SibionicsKeys.key(for: .hematonix)
                        )
                    )
                ),
                .publishStatus(.authenticating),
            ]
        )
    }

    func testThirdAuthAcceptWithoutDataEndsInWrongVariant() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)

        for cycle in 0 ..< 3 {
            _ = session.handle(.connected)
            _ = session.handle(.servicesResolved)
            _ = session.handle(.addressResolved(address))
            _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
            XCTAssertNotNil(session.deadlines.first { $0.kind == .noStream })

            let actions = session.handle(.disconnected(nil))
            if cycle < 2 {
                XCTAssertEqual(actions, [.publishStatus(.connecting)])
                XCTAssertEqual(session.status, .connecting)
                XCTAssertEqual(session.reconnectDelay, [2, 4][cycle])
            } else {
                XCTAssertEqual(actions, [.publishStatus(.wrongVariant)])
                XCTAssertEqual(session.status, .wrongVariant)
                XCTAssertNil(session.reconnectDelay)
            }
        }

        XCTAssertEqual(session.handle(.disconnected(nil)), [])
        XCTAssertEqual(session.status, .wrongVariant)
    }

    func testSlowConnectionIsNotAWrongVariant() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        _ = session.handle(.connected)
        _ = session.handle(.servicesResolved)

        clock.date = clock.date.addingTimeInterval(14)
        XCTAssertEqual(session.tick(), [])
        XCTAssertEqual(session.status, .connecting)

        clock.date = clock.date.addingTimeInterval(1)
        XCTAssertEqual(
            session.tick(),
            [.publishStatus(.failed(.setupTimeout)), .disconnect]
        )
        XCTAssertNotEqual(session.status, .wrongVariant)

        let retry = makeSession(clock: clock)
        openLink(retry, address: address)
        XCTAssertEqual(retry.status, .authenticating)
        clock.date = clock.date.addingTimeInterval(4)
        XCTAssertEqual(retry.tick(), [])
        XCTAssertEqual(retry.status, .authenticating)

        clock.date = clock.date.addingTimeInterval(1)
        let actions = retry.tick()
        XCTAssertEqual(actions.count, 1)
        guard case .write = actions[0] else {
            return XCTFail("expected the next key group's auth, got \(actions)")
        }
        XCTAssertEqual(retry.status, .authenticating)
        XCTAssertNotEqual(retry.status, .wrongVariant)
    }

    // MARK: - Address

    func testZeroAddressStopsReconnectAndSurfacesError() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        _ = session.handle(.connected)
        _ = session.handle(.servicesResolved)

        XCTAssertEqual(
            session.handle(.addressResolved([0, 0, 0, 0, 0, 0])),
            [.publishStatus(.addressUnavailable), .disconnect]
        )
        XCTAssertEqual(session.status, .addressUnavailable)
        XCTAssertNil(session.reconnectDelay)
        XCTAssertNil(session.deadline)

        clock.date = clock.date.addingTimeInterval(3_600)
        XCTAssertEqual(session.tick(), [])
        XCTAssertEqual(session.handle(.disconnected(nil)), [])
        XCTAssertNil(session.reconnectDelay)
        XCTAssertEqual(session.status, .addressUnavailable)

        session.reset()
        XCTAssertEqual(session.status, .idle)
        XCTAssertEqual(session.handle(.centralStateChanged(true)), [.publishStatus(.scanning)])
    }

    func testShortAddressIsAlsoTerminal() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        _ = session.handle(.connected)
        _ = session.handle(.servicesResolved)

        XCTAssertEqual(
            session.handle(.addressResolved([0x02, 0x11])),
            [.publishStatus(.addressUnavailable), .disconnect]
        )
        XCTAssertNil(session.reconnectDelay)
    }

    // MARK: - Reconnect backoff

    func testReconnectBackoffGrowsToCap() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)

        var delays: [TimeInterval] = []
        for _ in 0 ..< 7 {
            XCTAssertEqual(session.handle(.disconnected(nil)), [.publishStatus(.connecting)])
            delays.append(try XCTUnwrap(session.reconnectDelay))
        }
        XCTAssertEqual(delays, [2, 4, 8, 16, 32, 60, 60])

        let deadline = try XCTUnwrap(session.deadline)
        XCTAssertEqual(deadline.kind, .reconnect)
        XCTAssertEqual(deadline.date, clock.date.addingTimeInterval(60))

        openLink(session, address: address)
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        XCTAssertEqual(
            session.handleReadings([reading(index: 50, at: clock.date)], live: true),
            [.publishStatus(.streaming)]
        )

        XCTAssertEqual(session.handle(.disconnected(nil)), [.publishStatus(.connecting)])
        XCTAssertEqual(session.reconnectDelay, 2)
    }

    func testFailureKeepsStatusAndSingleBackoffStep() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        _ = session.handle(.connected)
        _ = session.handle(.servicesResolved)

        clock.date = clock.date.addingTimeInterval(15)
        XCTAssertEqual(
            session.tick(),
            [.publishStatus(.failed(.setupTimeout)), .disconnect]
        )
        XCTAssertEqual(session.status, .failed(.setupTimeout))
        XCTAssertEqual(session.reconnectDelay, 2)
        let armed = try XCTUnwrap(session.deadline)
        XCTAssertEqual(armed.kind, .reconnect)
        XCTAssertEqual(armed.date, clock.date.addingTimeInterval(2))

        XCTAssertEqual(session.handle(.disconnected(nil)), [])
        XCTAssertEqual(session.status, .failed(.setupTimeout))
        XCTAssertEqual(session.reconnectDelay, 2)
        XCTAssertEqual(session.deadline?.date, clock.date.addingTimeInterval(2))

        XCTAssertEqual(session.handle(.disconnected(nil)), [])
        XCTAssertEqual(session.status, .failed(.setupTimeout))
        XCTAssertEqual(session.reconnectDelay, 2)

        XCTAssertEqual(session.handle(.connected), [.publishStatus(.connecting)])
        XCTAssertEqual(session.handle(.disconnected(nil)), [.publishStatus(.connecting)])
        XCTAssertEqual(session.reconnectDelay, 4)
    }

    func testCentralPowerCycleReturnsToScanningWithoutReconnectLoop() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        openLink(session, address: address)
        XCTAssertEqual(session.status, .authenticating)

        XCTAssertEqual(session.handle(.centralStateChanged(false)), [.publishStatus(.idle)])
        XCTAssertEqual(session.status, .idle)
        XCTAssertNil(session.reconnectDelay)
        XCTAssertTrue(session.deadlines.isEmpty)

        XCTAssertEqual(session.handle(.disconnected(nil)), [])
        XCTAssertEqual(session.status, .idle)
        XCTAssertNil(session.reconnectDelay)
        XCTAssertTrue(session.deadlines.isEmpty)

        clock.date = clock.date.addingTimeInterval(60)
        XCTAssertEqual(session.tick(), [])
        XCTAssertNil(session.reconnectDelay)

        XCTAssertEqual(session.handle(.centralStateChanged(true)), [.publishStatus(.scanning)])
        XCTAssertEqual(session.status, .scanning)
    }

    // MARK: - Reconnect after streaming

    func testDisconnectDuringStreamingReturnsToReconnect() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        openLink(session, address: address)
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        _ = session.handle(.notification(notifyTag, v120Handshake(0x08)))
        XCTAssertEqual(
            session.handleReadings([reading(index: 100, at: clock.date)], live: true),
            []
        )
        XCTAssertEqual(session.status, .streaming)
        XCTAssertEqual(session.lastIndex, 101)

        XCTAssertEqual(
            session.handle(.disconnected(URLError(.networkConnectionLost))),
            [.publishStatus(.connecting)]
        )
        XCTAssertEqual(session.reconnectDelay, 2)

        clock.date = clock.date.addingTimeInterval(2)
        XCTAssertEqual(session.tick(), [])
        XCTAssertEqual(session.status, .connecting)

        _ = session.handle(.connected)
        _ = session.handle(.servicesResolved)
        _ = session.handle(.addressResolved(address))
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        _ = session.handle(.notification(notifyTag, v120Handshake(0x07)))

        XCTAssertEqual(
            session.handle(.notification(notifyTag, v120Handshake(0x03))),
            [.write(writeTag, Data(SibionicsHandshake.dataRequest(lastIndex: 101)))]
        )
    }

    // MARK: - Chinese probe

    func testChineseProbeFallsBackToV120() throws {
        let clock = Clock()
        let session = makeSession(variant: .chinese, clock: clock)

        XCTAssertEqual(session.handle(.connected), [.publishStatus(.connecting)])
        XCTAssertEqual(
            session.handle(.servicesResolved),
            [.resolveAddress, .enableNotify(notifyTag)]
        )

        let probe = SibionicsHandshake.chineseDataRequest(lastIndex: 0, address: address)
        XCTAssertEqual(
            session.handle(.addressResolved(address)),
            [.write(writeTag, Data(probe)), .publishStatus(.syncing)]
        )
        XCTAssertEqual(session.deadline?.kind, .chineseProbe)
        XCTAssertEqual(session.deadline?.date, clock.date.addingTimeInterval(5))

        clock.date = clock.date.addingTimeInterval(5)
        let auth = SibionicsHandshake.auth(
            address: address,
            sessionKey: SibionicsKeys.key(for: .chinese)
        )
        XCTAssertEqual(
            session.tick(),
            [.write(writeTag, Data(auth)), .publishStatus(.authenticating)]
        )
        XCTAssertEqual(session.status, .authenticating)
        XCTAssertNotEqual(session.deadline?.kind, .chineseProbe)
    }

    func testChineseProbeAnsweredByEchoWaitsForData() throws {
        let clock = Clock()
        let session = makeSession(variant: .chinese, clock: clock)
        openLink(session, address: address)

        XCTAssertEqual(
            session.handle(.notification(notifyTag, chineseEcho())),
            []
        )
        XCTAssertEqual(session.status, .syncing)
        XCTAssertEqual(session.deadline?.kind, .dataRequest)
        XCTAssertEqual(session.deadline?.date, clock.date.addingTimeInterval(30))
    }

    func testChineseDataBeforeEchoConfirmsChinese() throws {
        let clock = Clock()
        let session = makeSession(variant: .chinese, clock: clock)
        openLink(session, address: address)
        XCTAssertEqual(session.deadline?.kind, .chineseProbe)

        XCTAssertEqual(
            session.handle(.notification(notifyTag, chineseDataFrame())),
            [.publishStatus(.streaming)]
        )
        XCTAssertEqual(session.status, .streaming)
        XCTAssertEqual(session.protocolMode, .chinese)
        XCTAssertFalse(session.deadlines.contains { $0.kind == .chineseProbe })

        let poll = try XCTUnwrap(session.deadlines.first { $0.kind == .dataRequest })
        XCTAssertEqual(poll.date, clock.date.addingTimeInterval(60))

        clock.date = clock.date.addingTimeInterval(5)
        XCTAssertEqual(session.tick(), [])
        XCTAssertEqual(session.status, .streaming)

        clock.date = clock.date.addingTimeInterval(55)
        XCTAssertEqual(
            session.tick(),
            [
                .write(
                    writeTag,
                    Data(
                        SibionicsHandshake.chineseDataRequest(
                            lastIndex: 0,
                            address: address
                        )
                    )
                ),
            ]
        )
    }

    func testRestoredChineseModeSkipsProbe() throws {
        let clock = Clock()
        let session = makeSession(
            variant: .chinese,
            protocolMode: .chinese,
            clock: clock
        )

        _ = session.handle(.connected)
        XCTAssertEqual(
            session.handle(.servicesResolved),
            [.resolveAddress, .enableNotify(notifyTag)]
        )
        XCTAssertEqual(
            session.handle(.addressResolved(address)),
            [
                .write(
                    writeTag,
                    Data(
                        SibionicsHandshake.chineseDataRequest(
                            lastIndex: 0,
                            address: address
                        )
                    )
                ),
                .publishStatus(.syncing),
            ]
        )
        XCTAssertFalse(session.deadlines.contains { $0.kind == .chineseProbe })
        let wait = try XCTUnwrap(session.deadlines.first { $0.kind == .dataRequest })
        XCTAssertEqual(wait.date, clock.date.addingTimeInterval(30))
    }

    func testAuthMarkerFallsBackToV120Immediately() throws {
        let clock = Clock()
        let session = makeSession(variant: .chinese, clock: clock)
        openLink(session, address: address)

        let auth = SibionicsHandshake.auth(
            address: address,
            sessionKey: SibionicsKeys.key(for: .chinese)
        )
        XCTAssertEqual(
            session.handle(.notification(notifyTag, v120AuthMarker)),
            [.write(writeTag, Data(auth)), .publishStatus(.authenticating)]
        )
        XCTAssertEqual(session.status, .authenticating)
    }

    // MARK: - V120 streaming poll

    func testV120StreamingPollsEveryMinute() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        stream(session)
        XCTAssertEqual(session.status, .streaming)
        session.setLastIndex(11_460)

        let poll = try XCTUnwrap(session.deadlines.first { $0.kind == .v120DataPoll })
        XCTAssertEqual(poll.date, clock.date.addingTimeInterval(60))

        clock.date = clock.date.addingTimeInterval(60)
        XCTAssertEqual(
            session.tick(),
            [.write(writeTag, Data(SibionicsHandshake.dataRequest(lastIndex: 11_460)))]
        )
        XCTAssertEqual(session.deadlines.filter { $0.kind == .v120DataPoll }.count, 1)

        clock.date = clock.date.addingTimeInterval(60)
        XCTAssertEqual(
            session.tick(),
            [.write(writeTag, Data(SibionicsHandshake.dataRequest(lastIndex: 11_460)))]
        )
    }

    func testV120PageRearmsThePoll() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        stream(session)

        clock.date = clock.date.addingTimeInterval(30)
        XCTAssertEqual(session.handle(.notification(notifyTag, v120DataFrame())), [])

        let poll = try XCTUnwrap(session.deadlines.first { $0.kind == .v120DataPoll })
        XCTAssertEqual(poll.date, clock.date.addingTimeInterval(60))

        clock.date = clock.date.addingTimeInterval(59)
        XCTAssertEqual(session.tick(), [])

        clock.date = clock.date.addingTimeInterval(1)
        XCTAssertEqual(
            session.tick(),
            [.write(writeTag, Data(SibionicsHandshake.dataRequest(lastIndex: 0)))]
        )
    }

    func testV120PollStopsOnDisconnect() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        stream(session)

        XCTAssertEqual(
            session.handle(.disconnected(URLError(.networkConnectionLost))),
            [.publishStatus(.connecting)]
        )
        XCTAssertFalse(session.deadlines.contains { $0.kind == .v120DataPoll })

        clock.date = clock.date.addingTimeInterval(60)
        XCTAssertEqual(session.tick(), [])
        XCTAssertEqual(session.tick(), [])
        XCTAssertFalse(session.deadlines.contains { $0.kind == .v120DataPoll })
    }

    // MARK: - Restart

    func testSessionRestartRequestsHistoryFromStart() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        openLink(session, address: address)
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        _ = session.handle(.notification(notifyTag, v120Handshake(0x08)))

        XCTAssertEqual(
            session.handleReadings(
                [reading(index: 100, at: clock.date), reading(index: 101, at: clock.date)],
                live: true
            ),
            []
        )
        XCTAssertEqual(session.lastIndex, 102)

        clock.date = clock.date.addingTimeInterval(600)
        XCTAssertEqual(
            session.handleReadings([reading(index: 1, at: clock.date)], live: true),
            [.requestHistory(from: 0), .publishStatus(.restoringHistory)]
        )
        XCTAssertEqual(session.status, .restoringHistory)
        XCTAssertEqual(session.lastIndex, 0)

        XCTAssertEqual(
            session.handleReadings(
                [reading(index: 0, at: clock.date), reading(index: 1, at: clock.date)],
                live: false
            ),
            []
        )
        XCTAssertEqual(session.status, .restoringHistory)
        XCTAssertEqual(session.lastIndex, 2)

        XCTAssertEqual(
            session.handleReadings([reading(index: 2, at: clock.date)], live: true),
            [.publishStatus(.streaming)]
        )
        XCTAssertEqual(session.status, .streaming)
    }

    func testLiveRestartPageDuringRestoreDoesNotReRequestHistory() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        openLink(session, address: address)
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        _ = session.handle(.notification(notifyTag, v120Handshake(0x08)))
        _ = session.handleReadings([reading(index: 100, at: clock.date)], live: true)

        let restart = session.handleReadings(
            [reading(index: 1, at: clock.date)],
            live: true
        )
        XCTAssertTrue(restart.contains(.requestHistory(from: 0)))
        XCTAssertEqual(session.status, .restoringHistory)

        XCTAssertEqual(
            session.handleReadings(
                [reading(index: 2, at: clock.date), reading(index: 3, at: clock.date)],
                live: false
            ),
            []
        )
        XCTAssertEqual(session.lastIndex, 4)

        clock.date = clock.date.addingTimeInterval(120)
        let again = session.handleReadings(
            [reading(index: 1, at: clock.date)],
            live: true
        )
        XCTAssertFalse(again.contains(.requestHistory(from: 0)))
        XCTAssertEqual(session.status, .streaming)
        XCTAssertEqual(session.lastIndex, 4)
    }

    func testReconnectDuringRestoreStaysRestoring() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        openLink(session, address: address)
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        _ = session.handle(.notification(notifyTag, v120Handshake(0x08)))
        _ = session.handleReadings([reading(index: 100, at: clock.date)], live: true)
        _ = session.handleReadings([reading(index: 1, at: clock.date)], live: true)
        XCTAssertEqual(session.status, .restoringHistory)

        XCTAssertEqual(session.handle(.disconnected(nil)), [])
        XCTAssertEqual(session.status, .restoringHistory)
        XCTAssertEqual(session.reconnectDelay, 2)

        _ = session.handle(.connected)
        XCTAssertEqual(session.status, .restoringHistory)
        _ = session.handle(.servicesResolved)
        _ = session.handle(.addressResolved(address))
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        XCTAssertEqual(session.status, .restoringHistory)

        XCTAssertEqual(
            session.handle(.notification(notifyTag, v120Handshake(0x07))),
            [
                .write(
                    writeTag,
                    Data(SibionicsHandshake.timeSync(unixSeconds: UInt32(clock.date.timeIntervalSince1970)))
                ),
            ]
        )
        XCTAssertEqual(
            session.handle(.notification(notifyTag, v120Handshake(0x03))),
            [.write(writeTag, Data(SibionicsHandshake.dataRequest(lastIndex: 0)))]
        )
        XCTAssertEqual(
            session.handle(.notification(notifyTag, v120Handshake(0x08))),
            []
        )
        XCTAssertEqual(session.status, .restoringHistory)

        XCTAssertEqual(
            session.handleReadings(
                [reading(index: 2, at: clock.date)],
                live: false
            ),
            []
        )
        XCTAssertEqual(session.status, .restoringHistory)

        XCTAssertEqual(
            session.handleReadings(
                [reading(index: 3, at: clock.date)],
                live: true
            ),
            [.publishStatus(.streaming)]
        )
        XCTAssertEqual(session.status, .streaming)
    }

    func testRestoreWithoutLiveReadingTimesOut() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        openLink(session, address: address)
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        _ = session.handle(.notification(notifyTag, v120Handshake(0x08)))
        _ = session.handleReadings([reading(index: 100, at: clock.date)], live: true)
        _ = session.handleReadings([reading(index: 1, at: clock.date)], live: true)
        XCTAssertEqual(session.status, .restoringHistory)

        clock.date = clock.date.addingTimeInterval(180)
        XCTAssertEqual(
            session.tick(),
            [.publishStatus(.failed(.historyTimeout)), .disconnect]
        )
        XCTAssertEqual(session.status, .failed(.historyTimeout))
        XCTAssertEqual(session.reconnectDelay, 2)
    }

    func testCentralOffKeepsHistoryRestore() throws {
        let clock = Clock()
        let session = makeSession(clock: clock)
        openLink(session, address: address)
        _ = session.handle(.notification(notifyTag, v120Handshake(0x01)))
        _ = session.handle(.notification(notifyTag, v120Handshake(0x08)))
        _ = session.handleReadings([reading(index: 100, at: clock.date)], live: true)
        _ = session.handleReadings([reading(index: 1, at: clock.date)], live: true)
        XCTAssertEqual(session.status, .restoringHistory)

        // The gate is still closed, so the radio going off must not make the
        // next page look like a live stream (Task 19 review, Important 5).
        XCTAssertEqual(session.handle(.centralStateChanged(false)), [])
        XCTAssertEqual(session.status, .restoringHistory)
        XCTAssertTrue(session.deadlines.isEmpty)

        XCTAssertEqual(session.handle(.centralStateChanged(true)), [])
        XCTAssertEqual(session.status, .restoringHistory)
        XCTAssertEqual(session.handle(.connected), [])
        XCTAssertEqual(session.status, .restoringHistory)
        XCTAssertFalse(session.deadlines.isEmpty)
    }

    func testRestoredSessionStartIsReused() throws {
        let clock = Clock()
        let knownStart = clock.date.addingTimeInterval(-4 * 60 * 60)

        let seeded = makeSession(sessionStart: knownStart, clock: clock)
        seeded.setLastIndex(200)
        _ = seeded.handle(.connected)
        _ = seeded.handle(.servicesResolved)
        _ = seeded.handle(.addressResolved(address))
        _ = seeded.handle(.notification(notifyTag, v120Handshake(0x01)))
        XCTAssertEqual(
            seeded.handleReadings(
                [reading(index: 10, at: clock.date)],
                live: true
            ),
            [.requestHistory(from: 0), .publishStatus(.restoringHistory)]
        )

        let fresh = makeSession(clock: clock)
        fresh.setLastIndex(200)
        _ = fresh.handle(.connected)
        _ = fresh.handle(.servicesResolved)
        _ = fresh.handle(.addressResolved(address))
        _ = fresh.handle(.notification(notifyTag, v120Handshake(0x01)))
        XCTAssertEqual(
            fresh.handleReadings(
                [reading(index: 10, at: clock.date)],
                live: true
            ),
            [.publishStatus(.streaming)]
        )
    }
}
