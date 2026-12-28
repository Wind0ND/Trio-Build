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
    private var readingHistory = AiDEXRecentReadings()
    private var connectionState = AiDEXNativeConnectionState.stopped
    private var pendingSample: NewGlucoseSample?
    private var deleted = false
    private var clockMismatch = false
    private var loggedForwarding = false
    private var activateNewSensor = false
    private var standardLifetimeActivation = false
    private var activationAttemptedAt: Date?
    private var clockVerified = false
    private var reportedLifetimeDays: Int?
    private var lifetimeSnapshot = AiDEXLifetimeExperimentStatus()
    private var cachedActivationAttempt: Date?
    private var didLoadActivationAttempt = false
    private var cachedLifetimePreparationAttempt: Bool?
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
        activateNewSensor = rawState["activateNewSensor"] as? Bool ?? false
        activationAttemptedAt = rawState["activationAttemptedAt"] as? Date
        if let savedStage = rawState["lifetimeStage"] as? String {
            // Only unfinished operations become interrupted on restart.
            var restoredLifetime = AiDEXLifetimeExperimentStatus()
            let stage = AiDEXLifetimeExperimentStatus.Stage(rawValue: savedStage) ?? .interrupted
            switch stage {
            case .reading, .ready, .writing, .verifying:
                restoredLifetime.stage = .interrupted
            case .idle, .savedOnly, .verified, .failed, .unsupported, .interrupted:
                restoredLifetime.stage = stage
            }
            restoredLifetime.originalHash = rawState["lifetimeOriginalHash"] as? String
            restoredLifetime.candidateHash = rawState["lifetimeCandidateHash"] as? String
            restoredLifetime.originalDays = rawState["lifetimeOriginalDays"] as? Int
            restoredLifetime.targetDays = rawState["lifetimeTargetDays"] as? Int
            restoredLifetime.reportedDays = rawState["lifetimeReportedDays"] as? Int
            lifetimeSnapshot = restoredLifetime
        }
        selectedPeripheralID = (rawState["peripheralID"] as? String).flatMap(UUID.init(uuidString:))
        if let days = rawState["reportedLifetimeDays"] as? Int, (15 ... 30).contains(days) {
            reportedLifetimeDays = days
        }
        if let start = rawState["startedAt"] as? Date {
            let maxMinutes = AiDEXProtocol.activeMinutes(forReportedDays: reportedLifetimeDays)
            timeline = AiDEXDirectTimeline(
                startedAt: start,
                lastAcceptedMinute: rawState["lastAcceptedMinute"] as? Int,
                maximumActiveMinutes: maxMinutes
            )
        }
        if let value = rawState["lastGlucose"] as? Double, let date = rawState["lastSampleDate"] as? Date,
           (20...500).contains(value) { latest = (value, date) }
        if let data = rawState["recentReadings"] as? Data,
           let samples = try? JSONDecoder().decode([AiDEXRecentReadings.Sample].self, from: data), let start = timeline?.startedAt {
            for sample in samples.sorted(by: { $0.date < $1.date }).suffix(60)
                where sample.date >= start && sample.date <= (latest?.date ?? .distantPast) {
                readingHistory.append(date: sample.date, glucoseMgdL: sample.glucoseMgdL)
            }
            readingHistory.markAccepted(dates: Set(samples.filter { $0.wasAccepted == true }.map(\.date)))
        } else if let latest { readingHistory.append(date: latest.date, glucoseMgdL: latest.value) }
        super.init()
    }

    convenience init?(serial: String, peripheralID: UUID? = nil, activateNewSensor: Bool = false) {
        var state: RawStateValue = ["version": 1, "serial": serial, "activateNewSensor": activateNewSensor]
        state["peripheralID"] = peripheralID?.uuidString
        self.init(rawState: state)
    }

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
            raw["recentReadings"] = try? JSONEncoder().encode(readingHistory.samples)
            raw["activateNewSensor"] = activateNewSensor
            raw["activationAttemptedAt"] = activationAttemptedAt
            if let reportedLifetimeDays {
                raw["reportedLifetimeDays"] = reportedLifetimeDays
            }
            if lifetimeSnapshot.stage != .idle {
                raw["lifetimeStage"] = lifetimeSnapshot.stage.rawValue
                raw["lifetimeOriginalHash"] = lifetimeSnapshot.originalHash
                raw["lifetimeCandidateHash"] = lifetimeSnapshot.candidateHash
                raw["lifetimeOriginalDays"] = lifetimeSnapshot.originalDays
                raw["lifetimeTargetDays"] = lifetimeSnapshot.targetDays
                raw["lifetimeReportedDays"] = lifetimeSnapshot.reportedDays
            }
            return raw // Authentication keys are kept in Keychain, never in exported manager state.
        }
    }

    override var debugDescription: String {
        locked { "AiDEX X state=\(connectionState.rawValue) hasClock=\(timeline != nil) hasReading=\(latest != nil)" }
    }
    var isOnboarded: Bool { true }
    var isInoperable: Bool { locked { inoperable } }
    // Called only while holding the state lock.
    private var inoperable: Bool {
        clockMismatch || expired || [.unsupported, .authenticationFailed, .activationUnconfirmed].contains(connectionState)
    }
    private var activeMinutes: Int {
        timeline?.maximumActiveMinutes ?? AiDEXProtocol.activeMinutes(forReportedDays: reportedLifetimeDays)
    }

    // Called only while holding the state lock.
    private var expired: Bool {
        timeline.map { Date().timeIntervalSince($0.startedAt) >= TimeInterval(activeMinutes) * 60 } ?? false
    }
    var inSignalLoss: Bool { locked { latest.map { Date().timeIntervalSince($0.date) >= 360 } ?? false } }
    var providesBLEHeartbeat: Bool { true }
    var providesOwnGlucoseAlerts: Bool { false }
    var shouldSyncToRemoteService: Bool { true }
    var managedDataInterval: TimeInterval? { nil }
    var expectedGlucoseSampleInterval: TimeInterval { 60 }
    var appURL: URL? { nil }
    var sensorStartedAt: Date? { locked { timeline?.startedAt } }
    var sensorExpirationDate: Date? {
        locked { timeline.map { $0.startedAt.addingTimeInterval(TimeInterval($0.maximumActiveMinutes) * 60) } }
    }
    // The protocol reference expects about seven minutes. A validated hardware
    // glucose frame ends the displayed warmup sooner; no synthetic sample is made.
    private static let warmupDuration: TimeInterval = 7 * 60
    // Called with the state lock held, including when building CGMManagerStatus.
    private var warmupEnd: Date? {
        guard !deleted, !inoperable, latest == nil, connectionState != .invalidData,
              let start = timeline?.startedAt, start <= Date()
        else { return nil }
        return start.addingTimeInterval(Self.warmupDuration)
    }
    var sensorWarmupEndDate: Date? {
        locked { warmupEnd }
    }
    var canCompleteSetup: Bool {
        locked {
            guard !deleted, !clockMismatch, !expired, clockVerified, let timeline,
                  [.waitingForData, .receiving].contains(connectionState) else { return false }
            if let latest {
                let age = Date().timeIntervalSince(latest.date)
                return age >= -AiDEXDirectTimeline.clockDriftTolerance && age < 360
            }
            return Date() < timeline.startedAt.addingTimeInterval(Self.warmupDuration)
        }
    }
    var latestSampleDate: Date? { locked { latest?.date } }
    var latestGlucose: Double? { locked { latest?.value } }
    var recentReadings: [AiDEXRecentReadings.Sample] { locked { readingHistory.samples } }
    var lifetimeExperimentStatus: AiDEXLifetimeExperimentStatus { locked { lifetimeSnapshot } }

    var canActivateWithStandardLifetime: Bool {
        let snapshot = locked { (activateNewSensor, timeline != nil, activationAttemptedAt != nil, lifetimeSnapshot.stage) }
        return AiDEXActivationSession.canUseStandardLifetime(activateNewSensor: snapshot.0,
            hasClock: snapshot.1, hasActivationAttempt: snapshot.2 || readActivationAttempt() != nil,
            preparationMayHaveWritten: hasLifetimePreparationAttempt(), stage: snapshot.3)
    }

    @MainActor func activateWithStandardLifetime() {
        guard canActivateWithStandardLifetime else { return }
        connection?.stop()
        connection = nil
        locked { standardLifetimeActivation = true; lifetimeSnapshot.stage = .idle }
        startConnection()
        notifyChanged()
    }

    func recordAcceptedReadings(at dates: Set<Date>) {
        guard locked({ readingHistory.markAccepted(dates: dates) }) else { return }
        Task { @MainActor [weak self] in self?.notifyChanged() }
    }

    var cgmManagerStatus: CGMManagerStatus {
        locked {
            let age = latest.map { Date().timeIntervalSince($0.date) }
            let usable = !deleted && !clockMismatch && !expired && timeline != nil &&
                (age.map { $0 >= -AiDEXDirectTimeline.clockDriftTolerance && $0 < 360 } ?? false) &&
                [.waitingForData, .receiving, .disconnected, .connecting, .authenticating].contains(connectionState)
            return CGMManagerStatus(hasValidSensorSession: usable,
                inSensorWarmup: warmupEnd.map { $0 > Date() } ?? false,
                isInoperable: inoperable,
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
        SecItemDelete(credentialQuery as CFDictionary)
        await MainActor.run { self.connection?.stop(); self.connection = nil }
        await cgmManagerDelegate?.cgmManagerWantsDeletion(self)
    }

    @MainActor func startConnection() {
        guard connection == nil, !locked({ deleted }) else { return }
        #if !targetEnvironment(simulator)
        let snapshot = locked { (selectedPeripheralID, activateNewSensor && timeline == nil, activationAttemptedAt, timeline?.startedAt, standardLifetimeActivation, reportedLifetimeDays) }
        let attempted = snapshot.2 ?? readActivationAttempt()
        let allowRestoration = cgmManagerDelegate != nil
        guard let native = AiDEXNativeConnection(serial: serial, peripheralID: snapshot.0, pairKey: readPairKey(),
                                                 activateNewSensor: snapshot.1, activationAttemptedAt: attempted,
                                                 expectedStart: snapshot.3,
                                                 reportedLifetimeDays: snapshot.5,
                                                 activationLifetimeExtraDays: snapshot.1 && !snapshot.4 ? AiDEXActivationLifetimePreference.extraDays() : 0,
                                                 lifetimePreparationStarted: hasLifetimePreparationAttempt(),
                                                 restorationEnabled: allowRestoration) else { return }
        connection = native
        native.persistActivationAttempt = { [weak self] date in self?.saveActivationAttempt(date) ?? false }
        native.preserveLifetimeOriginal = { [weak self] table in self?.preserveLifetimeOriginal(table) ?? false }
        native.persistLifetimePreparationAttempt = { [weak self] in self?.saveLifetimePreparationAttempt() ?? false }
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
            locked {
                connectionState = state
                // A rejected frame keeps the same authenticated link and sensor clock.
                if ![.waitingForData, .receiving, .invalidData].contains(state) { clockVerified = false }
            }
        case let .activationAttempted(date):
            locked { activationAttemptedAt = date }
        case let .deviceInfo(info):
            locked {
                guard (15 ... 30).contains(info.reportedDays) else { return }
                reportedLifetimeDays = info.reportedDays
                let limit = AiDEXProtocol.activeMinutes(forReportedDays: info.reportedDays)
                if let existing = timeline, existing.maximumActiveMinutes != limit {
                    timeline = AiDEXDirectTimeline(
                        startedAt: existing.startedAt,
                        lastAcceptedMinute: existing.lastAcceptedMinute,
                        maximumActiveMinutes: limit
                    )
                }
            }
        case let .lifetime(status):
            locked { lifetimeSnapshot = status }
        case let .sessionStart(start):
            let hadClock = locked { timeline != nil }
            locked {
                if let timeline, abs(timeline.startedAt.timeIntervalSince(start)) > 1 {
                    clockMismatch = true
                    pendingSample = nil
                } else if timeline == nil {
                    timeline = AiDEXDirectTimeline(
                        startedAt: start,
                        maximumActiveMinutes: AiDEXProtocol.activeMinutes(forReportedDays: reportedLifetimeDays)
                    )
                }
                clockVerified = !clockMismatch
                if !clockMismatch { activateNewSensor = false }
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
                readingHistory.append(date: date, glucoseMgdL: reading.glucoseMgdL)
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
            guard !deleted, !clockMismatch, !expired, let sample = pendingSample else {
                pendingSample = nil
                return nil
            }
            let age = Date().timeIntervalSince(sample.date)
            guard age >= -AiDEXDirectTimeline.clockDriftTolerance, age < 360 else {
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

    private var activationQuery: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "hiro.aidex.native.activation",
         kSecAttrAccount as String: serial]
    }
    private func readActivationAttempt() -> Date? {
        if let cached = locked({ didLoadActivationAttempt ? cachedActivationAttempt : nil }) {
            return cached
        }
        if locked({ didLoadActivationAttempt }) { return nil }
        var query = activationQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        let loaded: Date?
        if status == errSecSuccess,
           let data = result as? Data, let text = String(data: data, encoding: .utf8),
           let timestamp = Double(text), timestamp.isFinite {
            loaded = Date(timeIntervalSince1970: timestamp)
        } else {
            loaded = nil
        }
        if status == errSecSuccess || status == errSecItemNotFound {
            locked {
                didLoadActivationAttempt = true
                cachedActivationAttempt = loaded
            }
        }
        return loaded
    }
    private func saveActivationAttempt(_ date: Date) -> Bool {
        if let saved = readActivationAttempt() { return saved == date }
        var query = activationQuery
        query[kSecValueData as String] = Data(String(date.timeIntervalSince1970).utf8)
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        // Add only. An existing attempt is never overwritten to authorize a replay.
        guard SecItemAdd(query as CFDictionary, nil) == errSecSuccess else { return false }
        locked {
            didLoadActivationAttempt = true
            cachedActivationAttempt = date
        }
        return true
    }

    private var lifetimePreparationQuery: [String: Any] {
        var query = activationQuery
        query[kSecAttrService as String] = "hiro.aidex.native.lifetime-preparation-attempt"
        return query
    }
    private func hasLifetimePreparationAttempt() -> Bool {
        if let cached = locked({ cachedLifetimePreparationAttempt }) { return cached }
        // An unavailable keychain is not permission to replay a preparation.
        let status = SecItemCopyMatching(lifetimePreparationQuery as CFDictionary, nil)
        let exists = status != errSecItemNotFound
        if status == errSecSuccess || status == errSecItemNotFound {
            locked { cachedLifetimePreparationAttempt = exists }
        }
        return exists
    }
    private func saveLifetimePreparationAttempt() -> Bool {
        var query = lifetimePreparationQuery
        query[kSecValueData as String] = Data([1])
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        guard SecItemAdd(query as CFDictionary, nil) == errSecSuccess else { return false }
        locked { cachedLifetimePreparationAttempt = true }
        return true
    }

    private func preserveLifetimeOriginal(_ table: Data) -> Bool {
        guard table.count == 168 else { return false }
        let owner = SHA256.hash(data: Data(serial.utf8)).map { String(format: "%02x", $0) }.joined()
        let hash = SHA256.hash(data: table).map { String(format: "%02x", $0) }.joined()
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                   kSecAttrService as String: "hiro.aidex.native.lifetime-original",
                                   kSecAttrAccount as String: owner + ":" + hash]
        var read = query
        read[kSecReturnData as String] = true
        read[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(read as CFDictionary, &result)
        if status == errSecSuccess { return (result as? Data) == table }
        guard status == errSecItemNotFound else { return false }
        var add = query
        add[kSecValueData as String] = table
        add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        return SecItemAdd(add as CFDictionary, nil) == errSecSuccess
    }

    var localizedLifetimeStatus: String {
        switch lifetimeExperimentStatus.stage {
        case .idle: return ""
        case .reading, .ready: return String(localized: "Reading and backing up original lifetime parameters before activation…")
        case .writing: return String(localized: "Writing lifetime parameters before activation…")
        case .verifying: return String(localized: "Verifying all lifetime parameters and the unused sensor clock…")
        case .verified, .savedOnly: return String(localized: "Parameters match the target. Longer usable wear remains unverified.")
        case .failed, .interrupted: return String(localized: "Lifetime preparation is unconfirmed. No write or activation will be replayed automatically. Export diagnostics.")
        case .unsupported: return String(localized: "The sensor model, original parameters or backup could not be verified. Activation with lifetime writing was stopped.")
        }
    }

    var localizedConnectionStatus: String {
        let snapshot = locked { (clockMismatch, connectionState) }
        if snapshot.0 { return String(localized: "Sensor session time changed. Add the correct sensor again.") }
        if let end = sensorWarmupEndDate, end > Date(), snapshot.1 == .waitingForData {
            return String(localized: "Sensor warming up. Waiting for a valid sensor reading.")
        }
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
        case .activationRequired: return String(localized: "This sensor is not activated. Choose new sensor activation to start it.")
        case .activating: return String(localized: "Activating sensor and verifying its start time")
        case .activationUnconfirmed: return String(localized: "Activation could not be verified. Retry reads the sensor without repeating activation.")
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
