import CoreBluetooth
import Foundation
import XCTest
@testable import OttaiActivationCore

final class ActivationTests: XCTestCase {
    let key = Data(repeating: 0, count: 16)
    let duration: UInt32 = 21 * 86400

    func testEncryptedDurationMustReadBackExactlyBeforeActivation() async throws {
        let transport = FakeTransport(state: 2, duration: duration, key: key)
        var armed = false
        try await OttaiActivationSequence.runLifetime(transport: transport, coefficients: [1, 2], sessionKey: key,
            requestedSeconds: duration, activationMayHaveStarted: false, beforeActivation: { armed = true })
        XCTAssertTrue(armed)
        XCTAssertEqual(transport.events, ["read.cmd", "write.coefficient", "write.duration", "read.duration", "write.rtc", "write.activate", "read.cmd", "read.duration"])
        XCTAssertEqual(transport.durationWire, try AESECB().encryptECB(OttaiActivationFrame.zeroPadToBlock(OttaiActivationFrame.activeDurationPayload(seconds: duration)), key: key, padding: false))
    }

    func testMismatchingReadbackNeverWritesRTCOrActivate() async throws {
        let transport = FakeTransport(state: 2, duration: duration - 1, key: key)
        do {
            try await OttaiActivationSequence.runLifetime(transport: transport, coefficients: [1], sessionKey: key,
                requestedSeconds: duration, activationMayHaveStarted: false, beforeActivation: { XCTFail("must not arm") })
            XCTFail("must reject mismatch")
        } catch {}
        XCTAssertFalse(transport.events.contains("write.rtc"))
        XCTAssertFalse(transport.events.contains("write.activate"))
    }

    func testExistingActiveAndFaultSensorsAreNeverWritten() async throws {
        for state in [0, 1, 3, 4, 5] {
            let transport = FakeTransport(state: state, duration: duration, key: key)
            do {
                try await OttaiActivationSequence.runLifetime(transport: transport, coefficients: [1], sessionKey: key,
                    requestedSeconds: duration, activationMayHaveStarted: false, beforeActivation: {})
                XCTFail("must refuse state \(state)")
            } catch {}
            XCTAssertEqual(transport.events, ["read.cmd"])
        }
    }

    func testInterruptedActivationResumesActiveSensorReadOnly() async throws {
        let transport = FakeTransport(state: 3, duration: duration, key: key)
        try await OttaiActivationSequence.runLifetime(transport: transport, coefficients: [1], sessionKey: key,
            requestedSeconds: duration, activationMayHaveStarted: true, beforeActivation: { XCTFail("already armed") })
        XCTAssertEqual(transport.events, ["read.cmd", "read.duration"])
    }

    func testPostActivationStateMustBeThree() async throws {
        let transport = FakeTransport(state: 2, duration: duration, key: key)
        transport.activatedState = 4
        do {
            try await OttaiActivationSequence.runLifetime(transport: transport, coefficients: [1], sessionKey: key,
                requestedSeconds: duration, activationMayHaveStarted: false, beforeActivation: {})
            XCTFail("must reject failed activation")
        } catch {}
    }

    func testNormalRemoteActivationOrderIsUnchanged() async throws {
        let transport = FakeTransport(state: 2, duration: duration, key: key)
        let activation = OttaiRemoteActivation(authHost: Data(), authFlag: Data(), coefficientFrame: Data([9]), durationFrame: Data([1]), activateFrame: Data([3]))
        try await OttaiActivationSequence.run(transport: transport, activation: activation)
        XCTAssertEqual(transport.events, ["read.cmd", "write.coefficient", "write.duration", "write.rtc", "write.activate"])
    }

    func testMissingReadbackOrDurableWriteFailureNeverStartsClock() async throws {
        for missingReadback in [true, false] {
            let transport = FakeTransport(state: 2, duration: duration, key: key)
            transport.missingReadback = missingReadback
            do {
                try await OttaiActivationSequence.runLifetime(transport: transport, coefficients: [1], sessionKey: key,
                    requestedSeconds: duration, activationMayHaveStarted: false, beforeActivation: { throw TestError.disk })
                XCTFail("must fail")
            } catch {}
            XCTAssertFalse(transport.events.contains("write.rtc"))
            XCTAssertFalse(transport.events.contains("write.activate"))
        }
    }

    func testInterruptedCommandResumesWithoutRewriting() async throws {
        let transport = FakeTransport(state: 2, duration: duration, key: key)
        transport.disconnectOnActivate = true
        var armed = false
        do {
            try await OttaiActivationSequence.runLifetime(transport: transport, coefficients: [1], sessionKey: key,
                requestedSeconds: duration, activationMayHaveStarted: false, beforeActivation: { armed = true })
            XCTFail("must propagate interrupted command")
        } catch {}
        XCTAssertTrue(armed)
        XCTAssertEqual(transport.state, 3)
        transport.events = []
        transport.disconnectOnActivate = false
        try await OttaiActivationSequence.runLifetime(transport: transport, coefficients: [1], sessionKey: key,
            requestedSeconds: duration, activationMayHaveStarted: armed, beforeActivation: { XCTFail("no rearm") })
        XCTAssertEqual(transport.events, ["read.cmd", "read.duration"])
    }

    private enum TestError: Error { case disk }

    func testAESKnownVectorAndPlainReadback() throws {
        let ciphertext = try AESECB().encryptECB(Data(repeating: 0, count: 16), key: key, padding: false)
        XCTAssertEqual(ciphertext.map { String(format: "%02x", $0) }.joined(), "66e94bd4ef8a2c3b884cfa59ca342b2e")
        XCTAssertEqual(try OttaiActivationSequence.durationSeconds(from: OttaiActivationFrame.activeDurationPayload(seconds: duration), sessionKey: key), duration)
        XCTAssertThrowsError(try OttaiActivationSequence.durationSeconds(from: Data([1]), sessionKey: key))
    }

    func testTargetIsSnapshotCappedAtThirtyDaysAndNotDoubleExtended() throws {
        let info = DeviceInfo(mac: "TEST", serialNo: "", batchNo: "", deviceType: "", deviceVersion: "", coefficients: [1], k: 1, b: 0, produceTime: .distantPast, activeDuration: 14 * 86400, preheatDuration: 1800)
        XCTAssertEqual(try OttaiLifetimeActivationIntent.targetSeconds(rated: info.activeDuration, extraDays: 90), 30 * 86400)
        XCTAssertThrowsError(try OttaiLifetimeActivationIntent.targetSeconds(rated: info.activeDuration, extraDays: 0))
        let programmed = info.withVerifiedLifetime(requested: duration, verified: duration)
        let previous = UserDefaults.standard.object(forKey: OttaiWearExtension.defaultsKey)
        UserDefaults.standard.set(7, forKey: OttaiWearExtension.defaultsKey)
        defer { UserDefaults.standard.set(previous, forKey: OttaiWearExtension.defaultsKey) }
        XCTAssertEqual(programmed.lifecycleDuration, Double(duration))
        XCTAssertEqual(programmed.activeDuration, 14 * 86400)
        XCTAssertEqual(DeviceInfo(rawValue: programmed.rawValue), programmed)
        var store = OttaiSensorStore()
        store.adopt(programmed, keyGroup: OttaiKeyGroup(raw: Data(repeating: 0, count: 96)), peripheralID: nil, activatedAt: Date())
        store.updateActiveDeviceInfo(info)
        store.updateActiveCalibration(Calibration(coefficients: [2], k: 1, b: 0))
        XCTAssertEqual(store.current()?.deviceInfo.verifiedDeviceDurationSeconds, duration)
    }

    func testLifecycleUsesVerifiedDurationWithoutAddingExtraPreference() {
        let previous = UserDefaults.standard.object(forKey: OttaiWearExtension.defaultsKey)
        UserDefaults.standard.set(7, forKey: OttaiWearExtension.defaultsKey)
        defer { UserDefaults.standard.set(previous, forKey: OttaiWearExtension.defaultsKey) }
        let start = Date(timeIntervalSince1970: 0)
        let now = start.addingTimeInterval(15 * 86400)
        let lifecycle = OttaiSensorLifecycle.compute(sensorPaired: true, activatedAt: start,
            latestReadingAt: now, hasLiveMonitor: true, activeDuration: 14 * 86400,
            verifiedDuration: 21 * 86400, preheatDuration: 1800, now: now)
        XCTAssertEqual(lifecycle, .active(remaining: 6 * 86400, total: 21 * 86400))
    }

    func testPostActivationReadbackMismatchIsNotVerified() async throws {
        let transport = FakeTransport(state: 2, duration: duration, key: key)
        transport.postActivationDuration = duration - 1
        do {
            try await OttaiActivationSequence.runLifetime(transport: transport, coefficients: [1], sessionKey: key,
                requestedSeconds: duration, activationMayHaveStarted: false, beforeActivation: {})
            XCTFail("post-activation mismatch must not succeed")
        } catch {}
        XCTAssertEqual(transport.state, 3)
        XCTAssertEqual(transport.events.last, "read.duration")
    }

    func testArmedFaultSensorIsStillNeverWritten() async throws {
        let transport = FakeTransport(state: 4, duration: duration, key: key)
        do {
            try await OttaiActivationSequence.runLifetime(transport: transport, coefficients: [1], sessionKey: key,
                requestedSeconds: duration, activationMayHaveStarted: true, beforeActivation: {})
            XCTFail("fault state must not resume")
        } catch {}
        XCTAssertEqual(transport.events, ["read.cmd"])
    }

    func testCorruptPendingCredentialsFailClosed() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = OttaiLifetimeActivationStore(fileURL: url)
        let raw: [String: Any] = ["mac": "TEST", "deviceVersion": "V1.7", "extraDays": 7, "requestedSeconds": 1814400]
        try PropertyListSerialization.data(fromPropertyList: raw, format: .binary, options: 0).write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }
        XCTAssertThrowsError(try store.load())
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
    }

    func testPendingIntentOnlyRoutesItsOwnSensor() throws {
        let intent = OttaiLifetimeActivationIntent(mac: "PENDING", deviceVersion: "V1.7", extraDays: 7)
        XCTAssertTrue(intent.applies(to: "PENDING"))
        XCTAssertTrue(intent.applies(to: "pending"))
        XCTAssertFalse(intent.applies(to: "REPLACEMENT"))
        XCTAssertTrue(intent.applies(to: nil))
    }

    func testOnlyUnstartedIntentCanBeExplicitlyAbandoned() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = OttaiLifetimeActivationStore(fileURL: url)
        let intent = OttaiLifetimeActivationIntent(mac: "PENDING", deviceVersion: "V1.7", extraDays: 7)
        try store.save(intent)
        XCTAssertFalse(try store.abandonUnstarted(mac: "REPLACEMENT"))
        XCTAssertEqual(try store.load(), intent)
        XCTAssertTrue(try store.abandonUnstarted(mac: "PENDING"))
        XCTAssertNil(try store.load())
    }

    func testAmbiguousStartedIntentCannotBeAbandoned() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = OttaiLifetimeActivationStore(fileURL: url)
        var intent = OttaiLifetimeActivationIntent(mac: "TEST", deviceVersion: "V1.7", extraDays: 7)
        intent.deviceInfo = DeviceInfo(mac: "TEST", serialNo: "", batchNo: "", deviceType: "", deviceVersion: "V1.7", coefficients: [1], k: 1, b: 0, produceTime: .distantPast, activeDuration: 14 * 86400, preheatDuration: 1800)
        intent.keyGroup = OttaiKeyGroup(raw: Data(repeating: 9, count: 96))
        intent.requestedSeconds = duration
        intent.activationAttemptedAt = Date(timeIntervalSince1970: 1234)
        try store.save(intent)
        defer { try? store.clear() }
        XCTAssertThrowsError(try store.abandonUnstarted(mac: "TEST"))
        XCTAssertEqual(try store.load(), intent)
    }

    func testIntentSurvivesDiskReloadIncludingCredentialsAndAttempt() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = OttaiLifetimeActivationStore(fileURL: url)
        var intent = OttaiLifetimeActivationIntent(mac: "TEST", deviceVersion: "V1.7", extraDays: 7)
        intent.activationAttemptedAt = Date(timeIntervalSince1970: 1234)
        intent.deviceInfo = DeviceInfo(mac: "TEST", serialNo: "", batchNo: "", deviceType: "", deviceVersion: "V1.7", coefficients: [1], k: 1, b: 0, produceTime: .distantPast, activeDuration: 14 * 86400, preheatDuration: 1800)
        intent.keyGroup = OttaiKeyGroup(raw: Data(repeating: 9, count: 96))
        intent.requestedSeconds = duration
        try store.save(intent)
        XCTAssertEqual(try store.load(), intent)
        try store.clear()
        XCTAssertNil(try store.load())
    }
}

private final class FakeTransport: OttaiGATTTransport {
    let peripheralID = UUID()
    var state: Int
    var activatedState = 3
    let duration: UInt32
    let key: Data
    var events: [String] = []
    var durationWire: Data?
    var missingReadback = false
    var disconnectOnActivate = false
    var postActivationDuration: UInt32?
    enum LinkError: Error { case disconnected }
    init(state: Int, duration: UInt32, key: Data) { self.state = state; self.duration = duration; self.key = key }
    func read(_ characteristic: CBUUID) async throws -> Data {
        if characteristic == OttaiGATT.cmd { events.append("read.cmd"); return Data([UInt8(state)]) }
        events.append("read.duration")
        if missingReadback { return Data() }
        return try AESECB().encryptECB(OttaiActivationFrame.zeroPadToBlock(OttaiActivationFrame.activeDurationPayload(seconds: state == 3 ? (postActivationDuration ?? duration) : duration)), key: key, padding: false)
    }
    func write(_ data: Data, to characteristic: CBUUID, withResponse: Bool) async throws {
        if characteristic == OttaiGATT.activeDuration { events.append("write.duration"); durationWire = data }
        else if characteristic == OttaiGATT.ctlDevice { events.append("write.coefficient") }
        else if characteristic == OttaiGATT.currentTime { events.append("write.rtc") }
        else if characteristic == OttaiGATT.cmd { events.append("write.activate"); state = activatedState; if disconnectOnActivate { throw LinkError.disconnected } }
    }
    func notifications(for characteristic: CBUUID) -> AsyncStream<Data> { AsyncStream { $0.finish() } }
    func disconnect() {}
}
