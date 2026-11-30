import AiDEXKit
import Combine
import CryptoKit
import Foundation
import HealthKit
import LoopKit
import LoopKitUI
import Security
import UIKit

/// LoopKit adapter; AiDEXKit owns transport and protocol.
final class HiroAiDEXCGMManager: NSObject, CGMManagerUI, ObservableObject, @unchecked Sendable {
    static let pluginIdentifier = "AiDEXCGMManager"
    static let localizedTitle = "AiDEX X"
    static let healthKitStorageDelay: TimeInterval = 0
    let objectWillChange = ObservableObjectPublisher()
    var pluginIdentifier: String { Self.pluginIdentifier }
    var localizedTitle: String { Self.localizedTitle }

    let serial: String
    private let lock = NSLock()
    private var timeline: AiDEXDirectTimeline?
    private var selectedPeripheralID: UUID?
    private var latest: (value: Double, date: Date)?
    private var connectionState = AiDEXNativeConnectionState.stopped
    private var pendingSample: NewGlucoseSample?
    private var deleted = false
    private var clockMismatch = false
    private var loggedForwarding = false
    @MainActor private var connection: AiDEXNativeConnection?
    private let statusObservers = WeakSynchronizedSet<CGMManagerStatusObserver>()

    weak var cgmManagerDelegate: CGMManagerDelegate? {
        didSet {
            Task { @MainActor [weak self] in
                guard let self else { return }
                if self.cgmManagerDelegate != nil { self.startConnection(); self.flushPendingSample() }
                else { self.connection?.stop(); self.connection = nil }
            }
        }
    }
    var delegateQueue: DispatchQueue!

    required init?(rawState: RawStateValue) {
        guard rawState["version"] as? Int == 1,
              let sourceSerial = rawState["serial"] as? String,
              let matcher = AiDEXSerialMatcher(serial: sourceSerial),
              AiDEXNativeCrypto.material(serial: matcher.serial) != nil else { return nil }
        serial = matcher.serial
        selectedPeripheralID = (rawState["peripheralID"] as? String).flatMap(UUID.init(uuidString:))
        if let start = rawState["startedAt"] as? Date {
            timeline = AiDEXDirectTimeline(startedAt: start, lastAcceptedMinute: rawState["lastAcceptedMinute"] as? Int)
        }
        if let value = rawState["lastGlucose"] as? Double, let date = rawState["lastSampleDate"] as? Date,
           (20...500).contains(value) { latest = (value, date) }
        super.init()
    }

    convenience init?(serial: String) { self.init(rawState: ["version": 1, "serial": serial]) }

    private func locked<T>(_ action: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return action()
    }

    var rawState: RawStateValue {
        locked {
            var raw: RawStateValue = ["version": 1, "serial": serial]
            raw["peripheralID"] = selectedPeripheralID?.uuidString
            raw["startedAt"] = timeline?.startedAt
            raw["lastAcceptedMinute"] = timeline?.lastAcceptedMinute
            raw["lastGlucose"] = latest?.value
            raw["lastSampleDate"] = latest?.date
            return raw // Authentication keys are kept in Keychain, never in exported manager state.
        }
    }

    override var debugDescription: String {
        locked { "AiDEX X state=\(connectionState.rawValue) hasClock=\(timeline != nil) hasReading=\(latest != nil)" }
    }
    var isOnboarded: Bool { true }
    var isInoperable: Bool {
        locked { clockMismatch || expired || [.unsupported, .authenticationFailed].contains(connectionState) }
    }
    // Called only while holding the state lock.
    private var expired: Bool {
        timeline.map { Date().timeIntervalSince($0.startedAt) >= TimeInterval(AiDEXProtocol.maximumActiveMinutes) * 60 } ?? false
    }
    var inSignalLoss: Bool { locked { latest.map { Date().timeIntervalSince($0.date) >= 360 } ?? false } }
    var providesBLEHeartbeat: Bool { true }
    var providesOwnGlucoseAlerts: Bool { false }
    var shouldSyncToRemoteService: Bool { true }
    var managedDataInterval: TimeInterval? { nil }
    var expectedGlucoseSampleInterval: TimeInterval { 60 }
    var appURL: URL? { nil }
    var sensorStartedAt: Date? { locked { timeline?.startedAt } }
    var latestSampleDate: Date? { locked { latest?.date } }
    var latestGlucose: Double? { locked { latest?.value } }

    var cgmManagerStatus: CGMManagerStatus {
        locked {
            let age = latest.map { Date().timeIntervalSince($0.date) }
            let usable = !deleted && !clockMismatch && !expired && timeline != nil &&
                (age.map { $0 >= 0 && $0 < 360 } ?? false) &&
                [.waitingForData, .receiving, .disconnected, .connecting, .authenticating].contains(connectionState)
            return CGMManagerStatus(hasValidSensorSession: usable,
                isInoperable: clockMismatch || expired || [.unsupported, .authenticationFailed].contains(connectionState),
                lastCommunicationDate: latest?.date, device: device)
        }
    }

    private var device: HKDevice {
        HKDevice(name: "AiDEX X", manufacturer: "MicroTech", model: "GX-01S / AiDEX X",
                 hardwareVersion: nil, firmwareVersion: nil, softwareVersion: nil,
                 localIdentifier: nil, udiDeviceIdentifier: nil)
    }

    var glucoseDisplay: GlucoseDisplayable? {
        guard latestSampleDate != nil else { return nil }
        return AiDEXGlucoseDisplay(isStateValid: cgmManagerStatus.hasValidSensorSession)
    }
    var cgmStatusBadge: DeviceStatusBadge? { nil }
    var cgmLifecycleProgress: DeviceLifecycleProgress? { nil }
    var cgmStatusHighlight: DeviceStatusHighlight? { nil }
    static var onboardingImage: UIImage? { UIImage(systemName: "sensor.fill") }
    var smallImage: UIImage? { Self.onboardingImage }
    func markAsDepedency(_: Bool) {}
    func acknowledgeAlert(alertIdentifier _: Alert.AlertIdentifier) async throws {}
    func getSoundBaseURL() -> URL? { nil }
    func getSounds() -> [Alert.Sound] { [] }

    func fetchNewDataIfNeeded(_ completion: @escaping (CGMReadingResult) -> Void) {
        Task { @MainActor [weak self] in self?.connection?.requestReading() }
        completion(.noData) // Fresh data is delivered once through native notifications.
    }

    func addStatusObserver(_ observer: CGMManagerStatusObserver, queue: DispatchQueue) { statusObservers.insert(observer, queue: queue) }
    func removeStatusObserver(_ observer: CGMManagerStatusObserver) { statusObservers.removeElement(observer) }

    func delete() async {
        locked { deleted = true; pendingSample = nil }
        await MainActor.run { self.connection?.stop(); self.connection = nil }
        await cgmManagerDelegate?.cgmManagerWantsDeletion(self)
    }

    @MainActor func startConnection() {
        guard connection == nil, !locked({ deleted }) else { return }
        #if !targetEnvironment(simulator)
        let identifier = locked { selectedPeripheralID }
        guard let native = AiDEXNativeConnection(serial: serial, peripheralID: identifier, pairKey: readPairKey()) else { return }
        connection = native
        native.onEvent = { [weak self] event in self?.ingestNativeEvent(event) }
        native.start()
        #endif
    }

    @MainActor func retryConnection() { startConnection(); connection?.retry() }
    @MainActor func stopSetup() { if cgmManagerDelegate == nil { connection?.stop(); connection = nil } }

    @MainActor func ingestNativeEvent(_ event: AiDEXNativeConnectionEvent) {
        guard !locked({ deleted }) else { return }
        switch event {
        case let .state(state):
            locked { connectionState = state }
        case let .sessionStart(start):
            let hadClock = locked { timeline != nil }
            locked {
                if let timeline, abs(timeline.startedAt.timeIntervalSince(start)) > 1 {
                    clockMismatch = true
                    pendingSample = nil
                } else if timeline == nil { timeline = AiDEXDirectTimeline(startedAt: start) }
            }
            if locked({ clockMismatch }) { AiDEXDiagnosticEvent.record(.clock, .rejected) }
            else if !hadClock { AiDEXDiagnosticEvent.record(.clock, .succeeded) }
        case let .validatedCredential(pairKey, peripheralID):
            guard savePairKey(pairKey) else {
                connection?.stop()
                locked { connectionState = .authenticationFailed; pendingSample = nil }
                notifyChanged()
                return
            }
            locked { selectedPeripheralID = peripheralID }
        case let .reading(reading, receivedAt):
            let sample: NewGlucoseSample? = locked {
                guard !clockMismatch, !expired, var clock = timeline,
                      let date = clock.accept(reading, receivedAt: receivedAt) else { return nil }
                timeline = clock
                latest = (reading.glucoseMgdL, date)
                let name = serial + ":" + String(Int(clock.startedAt.timeIntervalSince1970))
                let identity = SHA256.hash(data: Data(name.utf8)).map { String(format: "%02x", $0) }.joined()
                return NewGlucoseSample(date: date, quantity: LoopQuantity(unit: .milligramsPerDeciliter, doubleValue: reading.glucoseMgdL),
                    condition: nil, trend: nil, trendRate: nil, isDisplayOnly: false, wasUserEntered: false,
                    syncIdentifier: "aidex-\(identity)-\(reading.elapsedMinutes)", device: device)
            }
            if let sample { locked { pendingSample = sample }; flushPendingSample() }
        }
        notifyChanged()
    }

    private func flushPendingSample() {
        guard cgmManagerDelegate != nil else { return }
        let sample: NewGlucoseSample? = locked {
            guard !deleted, !clockMismatch, !expired, let sample = pendingSample,
                  Date().timeIntervalSince(sample.date) >= 0, Date().timeIntervalSince(sample.date) < 360 else {
                pendingSample = nil
                return nil
            }
            pendingSample = nil
            return sample
        }
        guard let sample else { return }
        (delegateQueue ?? .main).async { [weak self] in
            guard let self, !self.locked({ self.deleted || self.clockMismatch || self.expired }),
                  let delegate = self.cgmManagerDelegate,
                  Date().timeIntervalSince(sample.date) < 360,
                  delegate.startDateToFilterNewData(for: self).map({ sample.date > $0 }) ?? true else { return }
            delegate.cgmManager(self, hasNew: .newData([sample]))
            let shouldLog = self.locked { () -> Bool in
                guard !self.loggedForwarding else { return false }
                self.loggedForwarding = true
                return true
            }
            if shouldLog { AiDEXDiagnosticEvent.record(.forwarding, .submitted) }
        }
    }

    @MainActor private func notifyChanged() {
        objectWillChange.send()
        let status = cgmManagerStatus
        statusObservers.forEach { $0.cgmManager(self, didUpdate: status) }
        (delegateQueue ?? .main).async { [weak self] in
            guard let self, !self.locked({ self.deleted }), let delegate = self.cgmManagerDelegate else { return }
            delegate.cgmManagerDidUpdateState(self)
            delegate.cgmManager(self, didUpdate: status)
        }
    }

    private var credentialQuery: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "hiro.aidex.native.pair",
         kSecAttrAccount as String: serial]
    }
    private func readPairKey() -> Data? {
        var query = credentialQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data, data.count == 16 else { return nil }
        return data
    }
    private func savePairKey(_ data: Data) -> Bool {
        guard data.count == 16 else { return false }
        if readPairKey() == data { return true }
        let update = [kSecValueData as String: data]
        let status = SecItemUpdate(credentialQuery as CFDictionary, update as CFDictionary)
        if status == errSecSuccess { return true }
        guard status == errSecItemNotFound else { return false }
        var query = credentialQuery
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        return SecItemAdd(query as CFDictionary, nil) == errSecSuccess
    }

    var localizedConnectionStatus: String {
        let snapshot = locked { (clockMismatch, connectionState) }
        if snapshot.0 { return String(localized: "Sensor session time changed. Add the correct sensor again.") }
        switch snapshot.1 {
        case .stopped: return String(localized: "Not connected")
        case .scanning: return String(localized: "Searching for the selected sensor")
        case .connecting: return String(localized: "Connecting")
        case .authenticating: return String(localized: "Authenticating sensor")
        case .waitingForData: return String(localized: "Waiting for a valid sensor reading")
        case .receiving: return inSignalLoss ? String(localized: "No recent sensor reading") : String(localized: "Receiving sensor readings")
        case .disconnected: return String(localized: "Disconnected. Reconnecting to the selected sensor.")
        case .bluetoothUnavailable: return String(localized: "Bluetooth is unavailable. Check permission and Bluetooth settings.")
        case .unsupported: return String(localized: "Unsupported sensor protocol or unavailable session time.")
        case .authenticationFailed: return String(localized: "Sensor authentication failed. Keep the existing sensor session and export diagnostics.")
        case .invalidData: return String(localized: "Sensor data failed validation. Waiting for a valid reading.")
        }
    }
}

private struct AiDEXGlucoseDisplay: GlucoseDisplayable {
    let isStateValid: Bool
    var trendType: GlucoseTrend? { nil }
    var trendRate: LoopQuantity? { nil }
    var isLocal: Bool { true }
    var glucoseRangeCategory: GlucoseRangeCategory? { nil }
}
