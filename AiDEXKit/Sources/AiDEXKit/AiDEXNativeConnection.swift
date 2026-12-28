#if os(iOS)
import CoreBluetooth
import CryptoKit
import Foundation
import UIKit

public enum AiDEXNativeConnectionState: String, Codable, Sendable {
    case stopped, scanning, connecting, authenticating, waitingForData, receiving, disconnected
    case bluetoothUnavailable, unsupported, authenticationFailed, invalidData
    case activationRequired, activating, activationUnconfirmed
}

public enum AiDEXNativeConnectionEvent {
    case state(AiDEXNativeConnectionState)
    case sessionStart(Date)
    case reading(AiDEXNativeReading, receivedAt: Date)
    case validatedCredential(pairKey: Data, peripheralID: UUID)
    case activationAttempted(Date)
    case deviceInfo(AiDEXLifetimeDeviceInfo)
    case lifetime(AiDEXLifetimeExperimentStatus)
}

/// A connection to one explicitly selected AiDEX X sensor. Active sessions are
/// retained; new activation requires a separate intent and a verified empty clock.
@MainActor
public final class AiDEXNativeConnection: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    public var onEvent: ((AiDEXNativeConnectionEvent) -> Void)?
    /// Must durably save the attempt BEFORE the activation command is sent.
    /// Failure or a missing handler prevents the write.
    public var persistActivationAttempt: ((Date) -> Bool)?
    /// Retains the complete original table locally before a target can be written.
    public var preserveLifetimeOriginal: ((Data) -> Bool)?
    public var persistLifetimePreparationAttempt: (() -> Bool)?

    private static let services = [CBUUID(string: "181F"), CBUUID(string: "F000")]
    private static let dis = CBUUID(string: "180A")
    private static let auth = CBUUID(string: "F001")
    static let bond = CBUUID(string: "F002")
    private static let data = CBUUID(string: "F003")
    private static let startTime = CBUUID(string: "2AAA")
    private static let serialNumber = CBUUID(string: "2A25")

    private let matcher: AiDEXSerialMatcher
    private let material: AiDEXNativeCrypto.Material
    private let restorationEnabled: Bool
    private var savedPairKey: Data?
    private var selectedID: UUID?
    private var central: CBCentralManager?
    var peripheral: CBPeripheral?
    var characteristics: [CBUUID: CBCharacteristic] = [:]
    private var outstandingServices = Set<CBUUID>()
    private var notificationQueue: [CBCharacteristic] = []
    private var pairKey: Data?
    var sessionKey: Data?
    private var awaitingPair = false
    private var awaitingBond = false
    var pendingCommand: UInt8?
    var commands: [(UInt8, Data)] = []
    private var queuedWrite: (CBCharacteristic, Data)?
    var startDate: Date?
    private let persistedMaximumMinutes: Int
    private var sessionMaximumMinutes: Int
    private var startupQueued = false
    private var streamingQueued = false
    var activationSession: AiDEXActivationSession
    private var clockConfirmationAttempts = 0
    private var credentialPublished = false
    private var retryPolicy = AiDEXReconnectPolicy()
    var blocked: Bool { retryPolicy.requiresManualRetry }
    var running = false
    private var generation = UUID()
    var watchdog: Task<Void, Never>?
    private var reconnectTask: Task<Void, Never>?
    private var lastQueryAt = Date.distantPast
    private var state = AiDEXNativeConnectionState.stopped
    enum LifetimePhase: Equatable { case metadata, historyBefore, original, ready, writing, readback, clock, historyAfter, reported }
    var lifetimePhase: LifetimePhase?
    var lifetimeStatus = AiDEXLifetimeExperimentStatus()
    var lifetimeReader = AiDEXLifetimeParameterReader()
    var lifetimeOriginal: Data?
    var lifetimeBaselineStart: Date?
    var lifetimeBaselineHistory: Data?
    var lifetimePlan: AiDEXLifetimeWritePlan?
    var lifetimeTransfer: AiDEXLifetimeWriteTransfer?
    var lifetimeOpcode: UInt8?
    var lifetimeAllACKs = false
    var preparingActivationLifetime = false
    private var consecutiveDataTimeouts = 0
    var lifetimeBusy: Bool { lifetimePhase != nil && lifetimePhase != .ready }

    public init?(serial: String, peripheralID: UUID? = nil, pairKey: Data? = nil,
                 activateNewSensor: Bool = false, activationAttemptedAt: Date? = nil, expectedStart: Date? = nil,
                 reportedLifetimeDays: Int? = nil,
                 activationLifetimeExtraDays: Int = 0, lifetimePreparationStarted: Bool = false,
                 restorationEnabled: Bool = true) {
        guard let matcher = AiDEXSerialMatcher(serial: serial),
              let material = AiDEXNativeCrypto.material(serial: matcher.serial) else { return nil }
        self.matcher = matcher
        self.material = material
        self.restorationEnabled = restorationEnabled
        let initialMaximum = AiDEXProtocol.activeMinutes(forReportedDays: reportedLifetimeDays)
        self.persistedMaximumMinutes = initialMaximum
        self.sessionMaximumMinutes = initialMaximum
        selectedID = peripheralID
        savedPairKey = pairKey?.count == 16 ? pairKey : nil
        activationSession = AiDEXActivationSession(activateNewSensor: activateNewSensor,
                                                   attemptedAt: activationAttemptedAt, confirmedStart: expectedStart,
                                                   lifetimeExtraDays: activationLifetimeExtraDays,
                                                   lifetimePreparationStarted: lifetimePreparationStarted)
        super.init()
    }

    public func start() {
        guard !running else { return }
        running = true
        retryPolicy.reset()
        var options: [String: Any] = [CBCentralManagerOptionShowPowerAlertKey: false]
        if restorationEnabled {
            let hashPrefix = SHA256.hash(data: Data(matcher.serial.utf8)).prefix(8).map { String(format: "%02x", $0) }.joined()
            options[CBCentralManagerOptionRestoreIdentifierKey] = "hiro.aidex.native." + hashPrefix
        }
        central = CBCentralManager(delegate: self, queue: .main, options: options)
        for name in [UIApplication.didBecomeActiveNotification, UIApplication.didEnterBackgroundNotification] {
            NotificationCenter.default.addObserver(self, selector: #selector(discoveryVisibilityChanged), name: name, object: nil)
        }
    }

    public func stop() {
        running = false
        NotificationCenter.default.removeObserver(self)
        generation = UUID()
        watchdog?.cancel(); reconnectTask?.cancel()
        central?.stopScan()
        peripheral?.delegate = nil
        if let peripheral { central?.cancelPeripheralConnection(peripheral) }
        central?.delegate = nil
        central = nil
        peripheral = nil
        resetLink()
        setState(.stopped)
    }

    public func retry() {
        guard running else { start(); return }
        retryPolicy.reset()
        activationSession.allowRetryAfterUnconfirmedEmptyClock()
        if let peripheral { central?.cancelPeripheralConnection(peripheral) }
        else { connectSelected() }
    }

    /// A host/pump wake can request a fresh measurement; it never replays cached data.
    public func requestReading() {
        guard !lifetimeBusy, sessionKey != nil, startDate != nil, pendingCommand == nil, Date().timeIntervalSince(lastQueryAt) >= 20 else { return }
        lastQueryAt = Date()
        enqueue(0x11)
    }

    func setState(_ next: AiDEXNativeConnectionState) {
        guard state != next else { return }
        state = next
        switch next {
        case .scanning: AiDEXDiagnosticEvent.record(.scan, .started)
        case .connecting: AiDEXDiagnosticEvent.record(.connection, .connecting)
        case .authenticating: AiDEXDiagnosticEvent.record(.authentication, .started)
        case .waitingForData: AiDEXDiagnosticEvent.record(.authentication, .succeeded)
        case .receiving: AiDEXDiagnosticEvent.record(.reading, .present)
        case .disconnected: AiDEXDiagnosticEvent.record(.connection, .disconnected)
        case .bluetoothUnavailable: AiDEXDiagnosticEvent.record(.connection, .unavailable)
        case .unsupported: AiDEXDiagnosticEvent.record(.connection, .unsupportedFrame)
        case .authenticationFailed: AiDEXDiagnosticEvent.record(.authentication, .failed)
        case .invalidData: AiDEXDiagnosticEvent.record(.reading, .checksumMismatch)
        case .stopped: AiDEXDiagnosticEvent.record(.connection, .cancelled)
        case .activationRequired: AiDEXDiagnosticEvent.record(.clock, .absent)
        case .activating: AiDEXDiagnosticEvent.record(.clock, .started)
        case .activationUnconfirmed: AiDEXDiagnosticEvent.record(.clock, .rejected)
        }
        onEvent?(.state(next))
    }

    private func resetLink() {
        if lifetimePhase != nil {
            lifetimeStatus.stage = .interrupted
            onEvent?(.lifetime(lifetimeStatus))
        }
        lifetimePhase = nil; lifetimeOpcode = nil; lifetimeOriginal = nil
        preparingActivationLifetime = false
        lifetimePlan = nil; lifetimeTransfer = nil; lifetimeBaselineStart = nil; lifetimeBaselineHistory = nil
        characteristics.removeAll(); outstandingServices.removeAll(); notificationQueue.removeAll()
        pairKey = nil; sessionKey = nil; awaitingPair = false; awaitingBond = false
        pendingCommand = nil; commands.removeAll(); queuedWrite = nil; startDate = nil
        sessionMaximumMinutes = max(sessionMaximumMinutes, persistedMaximumMinutes)
        startupQueued = false; streamingQueued = false; credentialPublished = false
        clockConfirmationAttempts = 0; consecutiveDataTimeouts = 0
    }

    private func connectSelected() {
        guard running, !blocked, peripheral == nil, let central, central.state == .poweredOn else { return }
        reconnectTask?.cancel()
        if let selectedID, let known = central.retrievePeripherals(withIdentifiers: [selectedID]).first {
            connect(known)
            return
        }

        // A sensor already connected to iOS need not advertise again. Its cached
        // name only nominates a candidate; existing DIS/auth/data checks still apply.
        var seen = Set<UUID>()
        let connected = central.retrieveConnectedPeripherals(withServices: Self.services)
            .filter { seen.insert($0.identifier).inserted }
        if let index = matcher.uniqueMatchingIndex(in: connected.map(\.name)) {
            connect(connected[index])
            return
        }

        setState(.scanning)
        // AiDEX may omit service UUIDs from advertisements. iOS background
        // discovery requires explicit services; foreground setup scans all names.
        let services = UIApplication.shared.applicationState == .background ? Self.services : nil
        central.scanForPeripherals(withServices: services, options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
    }

    @objc private func discoveryVisibilityChanged() {
        guard running, peripheral == nil else { return }
        central?.stopScan()
        connectSelected()
    }

    private func connect(_ device: CBPeripheral) {
        guard running, !blocked, peripheral == nil else { return }
        central?.stopScan()
        resetLink()
        generation = UUID()
        peripheral = device
        device.delegate = self
        setState(.connecting)
        // Keep central.connect registered continuously in bluetoothd without a pre-connect cancellation timer
        // so iOS wakes the suspended app as soon as an out-of-range sensor returns.
        central?.connect(device, options: nil)
    }

    private func armWatchdog() {
        watchdog?.cancel()
        let token = generation
        watchdog = Task { [weak self] in
            let timeout: UInt64 = self?.sessionKey == nil ? 40_000_000_000 : 6_000_000_000
            try? await Task.sleep(nanoseconds: timeout)
            guard !Task.isCancelled, let self, self.generation == token, self.running else { return }
            if self.sessionKey == nil { self.fail(.disconnected, block: false) }
            else if let opcode = self.pendingCommand {
                self.pendingCommand = nil
                if opcode == self.lifetimeOpcode { self.lifetimeTimedOut(opcode) }
                else if opcode == 0 { self.beginStartupCommands() }
                else if opcode == 0x20 {
                    // A lost ACK is ambiguous: read the clock, never repeat the write.
                    self.enqueue(0x21)
                }
                else if opcode == 0x21, self.startDate == nil {
                    AiDEXDiagnosticEvent.record(.clock, .timedOut)
                    self.fail(.disconnected, block: false)
                }
                else if opcode == 0x21 { self.beginStreamingCommands() }
                else if opcode == 0x11 {
                    self.consecutiveDataTimeouts += 1
                    if self.consecutiveDataTimeouts >= 2 {
                        self.fail(.disconnected, block: false)
                    } else {
                        self.sendNextCommand()
                    }
                }
                else { self.sendNextCommand() } // optional metadata/control replies never refresh a reading
            }
        }
    }

    func fail(_ reason: AiDEXNativeConnectionState, block: Bool) {
        if block { retryPolicy.credentialsRejected() }
        watchdog?.cancel()
        generation = UUID()
        resetLink()
        setState(reason)
        if let peripheral { central?.cancelPeripheralConnection(peripheral) }
    }

    private func discover(_ device: CBPeripheral) {
        device.discoverServices(Self.services + [Self.dis])
    }

    private func finishDiscovery() {
        guard outstandingServices.isEmpty, let peripheral,
              let a = characteristics[Self.auth], let b = characteristics[Self.bond], let d = characteristics[Self.data],
              a.properties.contains(.notify), b.properties.contains(.notify), b.properties.contains(.read),
              d.properties.contains(.notify) else {
            if outstandingServices.isEmpty { fail(.unsupported, block: true) }
            return
        }
        if let serial = characteristics[Self.serialNumber], serial.properties.contains(.read) {
            peripheral.readValue(for: serial)
        } else { enableNotifications() }
    }

    private func enableNotifications() {
        notificationQueue = [Self.auth, Self.bond, Self.data].compactMap { characteristics[$0] }
        enableNextNotification()
    }

    private func enableNextNotification() {
        guard let next = notificationQueue.first else { authenticate(); return }
        peripheral?.setNotifyValue(true, for: next)
    }

    private func authenticate() {
        setState(.authenticating)
        if let savedPairKey {
            pairKey = savedPairKey
            readBond()
        } else if let auth = characteristics[Self.auth] {
            awaitingPair = true
            write(material.challenge, to: auth)
        }
    }

    private func readBond() {
        guard let bond = characteristics[Self.bond] else { fail(.unsupported, block: true); return }
        awaitingBond = true
        peripheral?.readValue(for: bond)
    }

    private func write(_ bytes: Data, to characteristic: CBCharacteristic) {
        guard let peripheral else { return }
        if characteristic.properties.contains(.write) {
            peripheral.writeValue(bytes, for: characteristic, type: .withResponse)
        } else if characteristic.properties.contains(.writeWithoutResponse) {
            if peripheral.canSendWriteWithoutResponse {
                peripheral.writeValue(bytes, for: characteristic, type: .withoutResponse)
            } else { queuedWrite = (characteristic, bytes) }
        } else { fail(.unsupported, block: true) }
    }

    func enqueue(_ opcode: UInt8) {
        guard let plain = AiDEXNativeProtocol.command(opcode) else { return }
        commands.append((opcode, plain))
        sendNextCommand()
    }

    func sendNextCommand() {
        guard pendingCommand == nil, !commands.isEmpty, let sessionKey,
              let characteristic = characteristics[Self.bond] else { return }
        let (opcode, plain) = commands.removeFirst()
        guard let encrypted = AiDEXNativeCrypto.encrypt(plain, key: sessionKey, iv: material.iv) else {
            fail(.authenticationFailed, block: true); return
        }
        pendingCommand = opcode
        armWatchdog()
        write(encrypted, to: characteristic)
    }

    private func publishCredential() {
        guard !credentialPublished, let pairKey, let peripheral else { return }
        savedPairKey = pairKey
        selectedID = peripheral.identifier
        credentialPublished = true
        onEvent?(.validatedCredential(pairKey: pairKey, peripheralID: peripheral.identifier))
    }

    func acceptStart(_ data: Data) {
        switch activationSession.receiveClock(data, now: Date()) {
        case let .attach(date):
            publishCredential()
            guard running, sessionKey != nil else { return }
            let changed = startDate != date
            startDate = date
            setState(.waitingForData)
            if changed {
                AiDEXDiagnosticEvent.record(.clock, .succeeded)
                onEvent?(.sessionStart(date))
            }
        case let .activate(date):
            // Keep the authenticated pair credential before the one-time write,
            // so a process interruption can reconnect to verify the same attempt.
            publishCredential()
            guard running, sessionKey != nil else { return }
            guard let plain = AiDEXNativeProtocol.activationCommand(startedAt: date),
                  persistActivationAttempt?(date) == true else {
                fail(.activationUnconfirmed, block: true); return
            }
            onEvent?(.activationAttempted(date))
            guard running, sessionKey != nil else { return }
            setState(.activating)
            commands.insert((0x20, plain), at: 0)
        case .prepareLifetime:
            publishCredential()
            guard running, sessionKey != nil else { return }
            preparingActivationLifetime = true
            setState(.activating)
        case .activationRequired:
            fail(.activationRequired, block: true)
        case .awaitingConfirmation:
            // Some firmware updates 2AAA/0x21 after a short delay. Read again a
            // bounded number of times; a stale zero clock never allows a rewrite automatically.
            clockConfirmationAttempts += 1
            guard clockConfirmationAttempts <= 8 else { fail(.activationUnconfirmed, block: true); return }
            setState(.activating)
            let token = generation
            reconnectTask?.cancel()
            reconnectTask = Task { [weak self] in
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                guard !Task.isCancelled, let self, self.running, self.generation == token else { return }
                self.enqueue(0x21)
            }
        case .reject:
            AiDEXDiagnosticEvent.record(.clock, .rejected)
            fail(activationSession.attemptedAt == nil ? .unsupported : .activationUnconfirmed, block: true)
        }
    }

    private func receivedBond(_ data: Data) {
        guard awaitingBond, let pairKey,
              let key = AiDEXNativeCrypto.sessionKey(bond: data, pairKey: pairKey, iv: material.iv) else {
            fail(.authenticationFailed, block: true); return
        }
        awaitingBond = false
        sessionKey = key
        watchdog?.cancel()
        setState(.waitingForData)
        if let time = characteristics[Self.startTime], time.properties.contains(.read) {
            pendingCommand = 0 // serialize this read before F002 requests
            armWatchdog()
            peripheral?.readValue(for: time)
        } else { beginStartupCommands() }
    }

    private func beginStartupCommands() {
        guard !startupQueued else { return }
        startupQueued = true
        enqueue(0x10)
        enqueue(0x21)
    }

    private func beginStreamingCommands() {
        guard startDate != nil, !streamingQueued else { return }
        streamingQueued = true
        commands.append((0x34, AiDEXNativeProtocol.autoUpdateCommand()))
        enqueue(0x11)
    }

    private func receivedResponse(_ encrypted: Data) {
        guard let sessionKey,
              let plain = AiDEXNativeCrypto.decrypt(encrypted, key: sessionKey, iv: material.iv) else { return }
        if let lifetimeOpcode, pendingCommand == lifetimeOpcode, plain.first == lifetimeOpcode {
            receivedLifetimeResponse(plain)
            return
        }
        if pendingCommand == 0x20, plain.first == 0x20 {
            guard AiDEXNativeProtocol.activationAccepted(plain) else {
                fail(.activationUnconfirmed, block: true); return
            }
            pendingCommand = nil
            watchdog?.cancel()
            enqueue(0x21) // ACK alone never creates a session or an invented start date.
            return
        }
        // Some firmware ACKs optional device-info / push-mode requests without a CRC.
        // These ACKs advance only the control queue and can never create a glucose sample.
        if plain.count == 2, let opcode = plain.first, opcode == pendingCommand, [0x10,0x34].contains(opcode) {
            pendingCommand = nil
            watchdog?.cancel()
            sendNextCommand()
            return
        }
        guard AiDEXNativeProtocol.validResponse(plain) else { setState(.invalidData); return }
        let opcode = plain[plain.startIndex]
        let bytes = [UInt8](plain)
        if bytes[1] == 1 {
            if opcode == 0x10, let info = AiDEXLifetimeDeviceInfo(response: plain) {
                sessionMaximumMinutes = AiDEXProtocol.activeMinutes(forReportedDays: info.reportedDays)
                onEvent?(.deviceInfo(info))
            }
            if opcode == 0x21 { acceptStart(plain) }
            if opcode == 0x11,
               let reading = AiDEXNativeProtocol.connectedBroadcast(plain, maximumActiveMinutes: sessionMaximumMinutes) {
                deliver(reading)
            }
        }
        if opcode == 0x21 {
            if bytes[1] == 0 {
                acceptStart(plain)
            } else if bytes[1] != 1 {
                AiDEXDiagnosticEvent.record(.clock, .rejected, count: bytes.count)
                fail(.disconnected, block: false)
                return
            }
        }
        if pendingCommand == opcode {
            pendingCommand = nil
            watchdog?.cancel()
            if opcode == 0x21, preparingActivationLifetime { beginActivationLifetime(); return }
            if opcode == 0x21, startDate != nil { beginStreamingCommands() }
            sendNextCommand()
        }
    }

    private func deliver(_ reading: AiDEXNativeReading) {
        guard running, !blocked, sessionKey != nil, startDate != nil else { return }
        publishCredential()
        guard running, !blocked, sessionKey != nil else { return }
        retryPolicy.reset()
        setState(.receiving)
        onEvent?(.reading(reading, receivedAt: Date()))
    }

    private func handleValue(_ characteristic: CBCharacteristic, error: Error?) {
        guard error == nil, let value = characteristic.value else {
            if characteristic.uuid == Self.startTime {
                pendingCommand = nil
                beginStartupCommands()
                return
            }
            fail(.disconnected, block: false); return
        }
        consecutiveDataTimeouts = 0
        switch characteristic.uuid {
        case Self.serialNumber:
            guard let serial = String(data: value, encoding: .utf8),
                  AiDEXSerialMatcher.normalizedSerial(serial.trimmingCharacters(in: .controlCharacters)) == matcher.serial else {
                fail(.unsupported, block: true); return
            }
            enableNotifications()
        case Self.auth:
            guard awaitingPair else { return }
            guard value.count == 16 else { fail(.authenticationFailed, block: true); return }
            awaitingPair = false
            pairKey = value
            readBond()
        case Self.bond:
            if awaitingBond { receivedBond(value) } else { receivedResponse(value) }
        case Self.startTime:
            // A direct characteristic with a valid clock can attach immediately.
            // Empty/invalid direct reads defer to the authenticated 0x21 reply.
            if AiDEXNativeProtocol.sessionStart(value) != nil { acceptStart(value) }
            pendingCommand = nil
            beginStartupCommands()
        case Self.data:
            guard let sessionKey, let plain = AiDEXNativeCrypto.decrypt(value, key: sessionKey, iv: material.iv) else { return }
            if let reading = AiDEXNativeProtocol.decodeGlucose(plain, maximumActiveMinutes: sessionMaximumMinutes) {
                deliver(reading)
            }
        default: break
        }
    }

    // CoreBluetooth uses the explicitly requested main queue.
    public nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        MainActor.assumeIsolated {
            guard central === self.central, running else { return }
            if central.state == .poweredOn { connectSelected() }
            else {
                generation = UUID()
                watchdog?.cancel(); reconnectTask?.cancel()
                peripheral?.delegate = nil
                peripheral = nil
                resetLink()
                setState(.bluetoothUnavailable)
            }
        }
    }

    public nonisolated func centralManager(_ central: CBCentralManager, willRestoreState dict: [String: Any]) {
        MainActor.assumeIsolated {
            guard central === self.central, running, let selectedID,
                  let devices = dict[CBCentralManagerRestoredStatePeripheralsKey] as? [CBPeripheral],
                  let restored = devices.first(where: { $0.identifier == selectedID }) else { return }
            peripheral = restored
            restored.delegate = self
            if restored.state == .connected { armWatchdog(); discover(restored) }
            else { peripheral = nil; connectSelected() }
        }
    }

    public nonisolated func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                                           advertisementData: [String: Any], rssi RSSI: NSNumber) {
        MainActor.assumeIsolated {
            guard central === self.central, running, self.peripheral == nil,
                  matcher.matches(localName: (advertisementData[CBAdvertisementDataLocalNameKey] as? String) ?? peripheral.name) else { return }
            connect(peripheral)
        }
    }

    public nonisolated func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        MainActor.assumeIsolated {
            guard central === self.central, peripheral === self.peripheral, running else { return }
            armWatchdog()
            discover(peripheral)
        }
    }

    public nonisolated func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        disconnected(central, peripheral: peripheral)
    }
    public nonisolated func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        disconnected(central, peripheral: peripheral)
    }

    private nonisolated func disconnected(_ central: CBCentralManager, peripheral: CBPeripheral) {
        MainActor.assumeIsolated {
            guard central === self.central, peripheral === self.peripheral else { return }
            let hadAuthenticatedSession = sessionKey != nil
            self.peripheral = nil
            generation = UUID()
            watchdog?.cancel()
            resetLink()
            guard running, !blocked else { return }
            setState(.disconnected)
            reconnectTask?.cancel()
            // When an established session drops (e.g. walking out of range) or while backgrounded with a known peripheral,
            // immediately re-register central.connect with bluetoothd so iOS wakes Trio on sensor return without a Task.sleep gap.
            if selectedID != nil && (hadAuthenticatedSession || UIApplication.shared.applicationState == .background) {
                if hadAuthenticatedSession { retryPolicy.reset() }
                connectSelected()
                return
            }
            guard let delay = retryPolicy.connectionFailed() else { return }
            reconnectTask = Task { [weak self] in
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                guard !Task.isCancelled else { return }
                self?.connectSelected()
            }
        }
    }

    public nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        MainActor.assumeIsolated {
            guard peripheral === self.peripheral, running, !blocked else { return }
            guard error == nil, let services = peripheral.services, !services.isEmpty else { fail(.disconnected, block: false); return }
            outstandingServices = Set(services.map(\.uuid))
            for service in services {
                peripheral.discoverCharacteristics([Self.auth, Self.bond, Self.data, Self.startTime, Self.serialNumber], for: service)
            }
        }
    }

    public nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        MainActor.assumeIsolated {
            guard peripheral === self.peripheral, running, !blocked else { return }
            guard error == nil else { fail(.disconnected, block: false); return }
            for characteristic in service.characteristics ?? [] { characteristics[characteristic.uuid] = characteristic }
            outstandingServices.remove(service.uuid)
            if outstandingServices.isEmpty { finishDiscovery() }
        }
    }

    public nonisolated func peripheral(_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?) {
        MainActor.assumeIsolated {
            guard peripheral === self.peripheral, running, !blocked,
                  characteristics[characteristic.uuid] === characteristic else { return }
            guard error == nil, characteristic.isNotifying, notificationQueue.first === characteristic else { fail(.disconnected, block: false); return }
            notificationQueue.removeFirst()
            enableNextNotification()
        }
    }

    public nonisolated func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        MainActor.assumeIsolated {
            guard peripheral === self.peripheral, running, !blocked,
                  characteristics[characteristic.uuid] === characteristic else { return }
            handleValue(characteristic, error: error)
        }
    }

    public nonisolated func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
        MainActor.assumeIsolated {
            guard peripheral === self.peripheral, running, !blocked,
                  characteristics[characteristic.uuid] === characteristic else { return }
            if error != nil { fail(.disconnected, block: false) }
        }
    }

    public nonisolated func peripheralIsReady(toSendWriteWithoutResponse peripheral: CBPeripheral) {
        MainActor.assumeIsolated {
            guard peripheral === self.peripheral, running, let queuedWrite else { return }
            self.queuedWrite = nil
            write(queuedWrite.1, to: queuedWrite.0)
        }
    }
}
#endif
