import Foundation
import AiDEXKit
import LoopKit
import LoopKitUI
import Testing
@testable import Trio

@Suite("AiDEX formal CGM integration")
struct AiDEXCGMIntegrationTests {
    @MainActor @Test("Only stored AiDEX samples are highlighted and the markers survive restoration")
    func acceptedHistory() throws {
        let start = Date().addingTimeInterval(-1800)
        let manager = try #require(HiroAiDEXCGMManager(rawState: ["version": 1, "serial": "TEST000009", "startedAt": start]))
        manager.ingestNativeEvent(.state(.receiving))
        let first = start.addingTimeInterval(29 * 60)
        manager.ingestNativeEvent(.reading(.init(elapsedMinutes: 29, glucoseMgdL: 120), receivedAt: first))
        manager.ingestNativeEvent(.reading(.init(elapsedMinutes: 30, glucoseMgdL: 122), receivedAt: start.addingTimeInterval(1800)))
        #expect(manager.recentReadings.allSatisfy { $0.wasAccepted != true })
        manager.recordAcceptedReadings(at: [first])
        #expect(manager.recentReadings.filter { $0.wasAccepted == true }.map(\.date) == [first])
        let restored = try #require(HiroAiDEXCGMManager(rawState: manager.rawState))
        #expect(restored.recentReadings == manager.recentReadings)
    }

    @MainActor @Test("Standard activation recovery does not replay a previous activation")
    func standardActivationRecovery() throws {
        let manager = try #require(HiroAiDEXCGMManager(serial: "TEST000009", activateNewSensor: true))
        var status = AiDEXLifetimeExperimentStatus()
        status.stage = .unsupported
        manager.ingestNativeEvent(.lifetime(status))
        #expect(manager.canActivateWithStandardLifetime)
        manager.ingestNativeEvent(.activationAttempted(Date()))
        #expect(!manager.canActivateWithStandardLifetime)
        let existing = try #require(HiroAiDEXCGMManager(serial: "TEST000008", activateNewSensor: false))
        existing.ingestNativeEvent(.lifetime(status))
        #expect(!existing.canActivateWithStandardLifetime)
    }
    @Test("MicroTech AiDEX is a selectable real CGM plugin")
    func catalog() throws {
        let entry = try #require(DeviceCatalog.cgms.first { $0.id == "AiDEXCGMManager" })
        #expect(entry.isSelectableInPicker)
        #expect(entry.cgmType == .plugin)
        #expect(entry.managerType != nil)
        #expect(entry.manufacturer.displayName == "MicroTech")
    }

    @Test("The driver restores separately configured sensors without a hardcoded identifier")
    func separateSensors() throws {
        let entry = try #require(DeviceCatalog.cgms.first { $0.id == "AiDEXCGMManager" })
        let managerType = try #require(entry.managerType)
        let first = try #require(managerType.init(rawState: ["version": 1, "serial": "TEST000001"]))
        let second = try #require(managerType.init(rawState: ["version": 1, "serial": "TEST000002"]))
        #expect(first.pluginIdentifier == "AiDEXCGMManager")
        #expect(first.rawState["serial"] as? String == "TEST000001")
        #expect(second.rawState["serial"] as? String == "TEST000002")
        #expect(managerType.init(rawState: ["version": 1, "serial": ""]) == nil)
        #expect(!first.cgmManagerStatus.hasValidSensorSession)
        #expect(!second.cgmManagerStatus.hasValidSensorSession)
    }

    @MainActor @Test("Wear expiry blocks even a recent final reading")
    func expiredSession() async throws {
        let now = Date()
        let manager = try #require(HiroAiDEXCGMManager(rawState: [
            "version": 1, "serial": "TEST000001", "startedAt": now.addingTimeInterval(-1_296_000),
            "lastGlucose": 123.0, "lastSampleDate": now.addingTimeInterval(-60)
        ]))
        let delegate = AiDEXTestDelegate()
        let queue = DispatchQueue(label: "AiDEXIntegrationTest.expired")
        manager.delegateQueue = queue
        manager.cgmManagerDelegate = delegate
        manager.ingestNativeEvent(.state(.receiving))
        manager.ingestNativeEvent(.reading(.init(elapsedMinutes: 21_599, glucoseMgdL: 124), receivedAt: now))
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in queue.async { continuation.resume() } }
        #expect(manager.isInoperable)
        #expect(!manager.cgmManagerStatus.hasValidSensorSession)
        #expect(delegate.samples.isEmpty)
        #expect(manager.rawState["lastAcceptedMinute"] == nil)
        manager.cgmManagerDelegate = nil
    }

    @MainActor @Test("A verified warming sensor can be adopted and restored without publishing glucose")
    func warmupAdoption() throws {
        let start = Date().addingTimeInterval(-60)
        let manager = try #require(HiroAiDEXCGMManager(serial: "TEST000003", activateNewSensor: true))
        #expect(!manager.canCompleteSetup)
        manager.ingestNativeEvent(.state(.waitingForData))
        manager.ingestNativeEvent(.activationAttempted(start))
        manager.ingestNativeEvent(.sessionStart(start))
        #expect(manager.canCompleteSetup)
        #expect(!manager.cgmManagerStatus.hasValidSensorSession)
        #expect(manager.latestGlucose == nil)
        #expect(manager.sensorWarmupEndDate == start.addingTimeInterval(420))
        #expect(manager.cgmManagerStatus.inSensorWarmup)
        #expect(CGMWarmup.dates(manager: manager, source: nil)?.start == start)
        #expect(manager.rawState["activateNewSensor"] as? Bool == false)
        let restored = try #require(HiroAiDEXCGMManager(rawState: manager.rawState))
        #expect(restored.sensorStartedAt == start)
        #expect(restored.rawState["activationAttemptedAt"] as? Date == start)
        #expect(restored.rawState["activateNewSensor"] as? Bool == false)
        #expect(!restored.cgmManagerStatus.hasValidSensorSession)
        #expect(!restored.canCompleteSetup) // Reconnect must verify the retained clock.
        restored.ingestNativeEvent(.state(.waitingForData))
        restored.ingestNativeEvent(.sessionStart(start))
        #expect(restored.canCompleteSetup)
        #expect(!restored.cgmManagerStatus.hasValidSensorSession)
        #expect(restored.cgmManagerStatus.inSensorWarmup)
        restored.ingestNativeEvent(.reading(.init(elapsedMinutes: 1, glucoseMgdL: 123), receivedAt: Date()))
        #expect(!restored.cgmManagerStatus.inSensorWarmup)
        #expect(restored.sensorWarmupEndDate == nil)
        manager.ingestNativeEvent(.state(.authenticationFailed))
        #expect(!manager.cgmManagerStatus.inSensorWarmup)
        #expect(manager.cgmManagerStatus.isInoperable)
    }

    @MainActor @Test("Actual adapter forwards current samples once, preserves their dates and blocks a changed session clock")
    func forwardingAndRestore() async throws {
        let now = Date()
        let start = now.addingTimeInterval(-5_460)
        let delegate = AiDEXTestDelegate()
        let queue = DispatchQueue(label: "AiDEXIntegrationTest.delegate")
        let manager = try #require(HiroAiDEXCGMManager(serial: "TEST000001"))
        manager.delegateQueue = queue
        manager.cgmManagerDelegate = delegate
        manager.ingestNativeEvent(.state(.waitingForData))
        manager.ingestNativeEvent(.sessionStart(start))
        manager.ingestNativeEvent(.reading(.init(elapsedMinutes: 90, glucoseMgdL: 123), receivedAt: now))
        manager.ingestNativeEvent(.reading(.init(elapsedMinutes: 90, glucoseMgdL: 124), receivedAt: now))
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in queue.async { continuation.resume() } }
        #expect(delegate.samples.count == 1)
        #expect(manager.recentReadings.count == 1)
        #expect(manager.recentReadings.first?.glucoseMgdL == 123)
        #expect(delegate.samples.first?.date == start.addingTimeInterval(5_400))
        #expect(delegate.samples.first?.isDisplayOnly == false)
        #expect(manager.cgmManagerStatus.hasValidSensorSession)

        let restored = try #require(HiroAiDEXCGMManager(rawState: manager.rawState))
        restored.delegateQueue = queue
        restored.cgmManagerDelegate = delegate
        restored.ingestNativeEvent(.state(.waitingForData))
        restored.ingestNativeEvent(.sessionStart(start))
        restored.ingestNativeEvent(.reading(.init(elapsedMinutes: 90, glucoseMgdL: 123), receivedAt: now))
        restored.ingestNativeEvent(.reading(.init(elapsedMinutes: 91, glucoseMgdL: 125), receivedAt: now))
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in queue.async { continuation.resume() } }
        #expect(delegate.samples.count == 2)
        #expect(delegate.samples.last?.date == now)
        #expect(restored.rawState["lastAcceptedMinute"] as? Int == 91)
        #expect(restored.recentReadings.count == 2)
        #expect(restored.recentReadings.first?.glucoseMgdL == 125)
        #expect(restored.recentReadings.first?.rateMgdLPerMinute == 2)
        restored.ingestNativeEvent(.sessionStart(start.addingTimeInterval(3_600)))
        restored.ingestNativeEvent(.reading(.init(elapsedMinutes: 92, glucoseMgdL: 126), receivedAt: now))
        #expect(restored.isInoperable)
        #expect(!restored.cgmManagerStatus.hasValidSensorSession)
        #expect(restored.rawState["lastAcceptedMinute"] as? Int == 91)
        #expect(restored.recentReadings.count == 2)
        manager.cgmManagerDelegate = nil
        restored.cgmManagerDelegate = nil
    }

    @MainActor @Test("A bad frame blocks setup only until this verified connection receives a valid reading")
    func setupRecoversAfterInvalidFrame() throws {
        let now = Date()
        let start = now.addingTimeInterval(-3_600)
        let manager = try #require(HiroAiDEXCGMManager(serial: "TEST000003"))
        manager.ingestNativeEvent(.state(.waitingForData))
        manager.ingestNativeEvent(.sessionStart(start))
        manager.ingestNativeEvent(.state(.invalidData))
        #expect(!manager.canCompleteSetup)
        manager.ingestNativeEvent(.state(.receiving))
        manager.ingestNativeEvent(.reading(.init(elapsedMinutes: 60, glucoseMgdL: 120), receivedAt: now))
        #expect(manager.latestSampleDate == now)
        #expect(manager.canCompleteSetup)

        manager.ingestNativeEvent(.state(.disconnected))
        manager.ingestNativeEvent(.state(.invalidData))
        manager.ingestNativeEvent(.state(.receiving))
        #expect(!manager.canCompleteSetup)
        manager.ingestNativeEvent(.state(.waitingForData))
        #expect(!manager.canCompleteSetup)
        manager.ingestNativeEvent(.sessionStart(start))
        #expect(manager.canCompleteSetup)
    }

    @MainActor @Test("The current AiDEX reading uses the selected glucose unit")
    func currentReadingDisplayUnits() throws {
        let manager = try #require(HiroAiDEXCGMManager(rawState: [
            "version": 1, "serial": "TEST000001", "lastGlucose": 180.0, "lastSampleDate": Date()
        ]))
        let examples: [(LoopUnit, String)] = [(.milligramsPerDeciliter, "180 mg/dL"), (.millimolesPerLiter, "10.0 mmol/L")]
        for (unit, expected) in examples {
            let preference = DisplayGlucosePreference(displayGlucoseUnit: unit)
            preference.formatter.locale = Locale(identifier: "en_US")
            preference.formatter.avoidLineBreaking = false
            #expect(manager.formattedLatestGlucose(using: preference) == expected)
        }
    }

    @Test("Lifetime preparation retains its terminal outcome across restart; unfinished work is interrupted")
    func lifetimeResultRestore() throws {
        let terminal = ["savedOnly", "verified", "unsupported", "failed", "interrupted"]
        for stage in terminal + ["writing", "reading", "ready", "verifying", "unknown"] {
            let manager = try #require(HiroAiDEXCGMManager(rawState: [
                "version": 1, "serial": "TEST000004", "lifetimeStage": stage, "lifetimeTargetDays": 18
            ]))
            #expect(manager.lifetimeExperimentStatus.stage.rawValue == (terminal.contains(stage) ? stage : "interrupted"))
            #expect(manager.lifetimeExperimentStatus.targetDays == 18)
            #expect(manager.rawState["activateNewSensor"] as? Bool == false)
            #expect(!manager.canCompleteSetup)
        }
    }

    @MainActor @Test("Hardware 0x10 lifetime extends active window past 15d and negative clock drift stays bounded")
    func extendedHardwareLifetimeAndDrift() async throws {
        var meta = Data([0x10, 1, 0, 0x80, 1, 7, 1, 3, 20, 0] + Array("GX-01S".utf8) + [0, 0])
        let crc = AiDEXNativeProtocol.crc16(meta)
        meta.append(UInt8(crc & 255)); meta.append(UInt8(crc >> 8))
        let info = try #require(AiDEXLifetimeDeviceInfo(response: meta))

        let now = Date()
        let start = now.addingTimeInterval(-TimeInterval(22_000 * 60 + 20))
        let delegate = AiDEXTestDelegate()
        let queue = DispatchQueue(label: "AiDEXIntegrationTest.extended")
        let manager = try #require(HiroAiDEXCGMManager(serial: "TEST000010"))
        manager.delegateQueue = queue
        manager.cgmManagerDelegate = delegate
        manager.ingestNativeEvent(.state(.waitingForData))
        manager.ingestNativeEvent(.deviceInfo(info))
        manager.ingestNativeEvent(.sessionStart(start))
        manager.ingestNativeEvent(.reading(.init(elapsedMinutes: 22_000, glucoseMgdL: 132), receivedAt: now))
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in queue.async { continuation.resume() } }
        #expect(!manager.isInoperable)
        #expect(delegate.samples.count == 1)
        #expect(manager.rawState["reportedLifetimeDays"] as? Int == 20)

        let restored = try #require(HiroAiDEXCGMManager(rawState: manager.rawState))
        #expect(restored.sensorExpirationDate == start.addingTimeInterval(TimeInterval(20 * 1_440 * 60)))

        // Slightly ahead sensor clock (-90s) is clamped and accepted.
        let slightlyAhead = start.addingTimeInterval(TimeInterval(22_001 * 60) - 90)
        manager.ingestNativeEvent(.reading(.init(elapsedMinutes: 22_001, glucoseMgdL: 134), receivedAt: slightlyAhead))
        #expect(manager.latestSampleDate == slightlyAhead)
        manager.cgmManagerDelegate = nil
    }
}

private final class AiDEXTestDelegate: CGMManagerDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [NewGlucoseSample] = []
    var samples: [NewGlucoseSample] { lock.lock(); defer { lock.unlock() }; return stored }
    func startDateToFilterNewData(for _: CGMManager) -> Date? { nil }
    func cgmManager(_: CGMManager, hasNew result: CGMReadingResult) {
        if case let .newData(samples) = result { lock.lock(); stored.append(contentsOf: samples); lock.unlock() }
    }
    func cgmManager(_: CGMManager, hasNew _: [PersistedCgmEvent]) {}
    func cgmManagerWantsDeletion(_: CGMManager) async {}
    func cgmManagerDidUpdateState(_: CGMManager) {}
    func cgmManager(_: CGMManager, didUpdate _: CGMManagerStatus) {}
    func credentialStoragePrefix(for _: CGMManager) -> String { "test.aidex" }
    func deviceManager(_: LoopKit.DeviceManager, logEventForDeviceIdentifier _: String?, type _: DeviceLogEntryType,
                       message _: String, completion: ((Error?) -> Void)?) { completion?(nil) }
    @MainActor func issueAlert(_: LoopKit.Alert) async {}
    @MainActor func retractAlert(identifier _: LoopKit.Alert.Identifier) async {}
    @MainActor func doesIssuedAlertExist(identifier _: LoopKit.Alert.Identifier) async throws -> Bool { false }
    @MainActor func lookupAllUnretracted(managerIdentifier _: String) async throws -> [LoopKit.PersistedAlert] { [] }
    @MainActor func lookupAllUnacknowledgedUnretracted(managerIdentifier _: String) async throws -> [LoopKit.PersistedAlert] { [] }
    @MainActor func recordRetractedAlert(_: LoopKit.Alert, at _: Date) async throws {}
}
