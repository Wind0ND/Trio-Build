import CoreBluetooth
import CryptoKit
import Foundation

/// The vendor's GATT identifiers, exactly as `SibionicsConstants.kt` declares
/// them. They are full 128-bit constants rather than hex parsed at runtime, so a
/// typo is a compile-time comparison failure in the tests.
public enum SibionicsGATT {
    public static let serviceFF30 = CBUUID(string: "0000FF30-0000-1000-8000-00805F9B34FB")
    public static let notifyFF31 = CBUUID(string: "0000FF31-0000-1000-8000-00805F9B34FB")
    public static let writeFF32 = CBUUID(string: "0000FF32-0000-1000-8000-00805F9B34FB")
    /// CoreBluetooth writes the client configuration descriptor itself; the
    /// constant is here for provenance and tests.
    public static let clientCharacteristicConfiguration =
        CBUUID(string: "00002902-0000-1000-8000-00805F9B34FB")

    /// Device Information Service, the only public source of the sensor's MAC.
    public static let deviceInformation = CBUUID(string: "0000180A-0000-1000-8000-00805F9B34FB")
    /// System ID: an eight-byte EUI-64 (little-endian) on most variants.
    public static let systemID = CBUUID(string: "00002A23-0000-1000-8000-00805F9B34FB")
    /// Serial Number String: raw six-byte MAC on GS1-ECO2 / SiBionics 2.
    public static let serialNumberString = CBUUID(string: "00002A25-0000-1000-8000-00805F9B34FB")

    /// The session's one-byte channel tag for a characteristic, if it is one of
    /// the two it writes to or reads notifications from.
    public static func tag(for uuid: CBUUID) -> UInt8? {
        switch uuid {
        case notifyFF31:
            return SibionicsTransportCharacteristic.notifyFF31
        case writeFF32:
            return SibionicsTransportCharacteristic.writeFF32
        default:
            return nil
        }
    }
}

/// Turns the two public Device Information characteristics into the six-byte
/// address the auth and probe packets carry.
///
/// The address is only ever resolved through GATT: no `CBPeripheral.BDAddress`,
/// no `retrieveAddressForPeripheral:`. All-zero and all-`FF` placeholders are
/// rejected here, so a placeholder read on one characteristic cannot shadow a
/// usable value on the other.
public enum SibionicsAddressResolver {
    /// 0x2A25. A six-byte value is the MAC in little-endian order; firmware that
    /// answers with text is read when the text is a MAC with `:` or `-`
    /// separators. A bare serial number is never an address.
    public static func macAddress(fromDeviceInformation data: Data) -> [UInt8]? {
        let bytes = [UInt8](data)
        if bytes.count == 6 {
            return usable(Array(bytes.reversed()))
        }
        guard let text = String(data: data, encoding: .utf8) else { return nil }
        return usable(macAddress(fromText: text))
    }

    /// 0x2A23. An eight-byte EUI-64, little-endian, with `FF FE` marking the
    /// EUI-48 to EUI-64 expansion.
    public static func macAddress(fromSystemID data: Data) -> [UInt8]? {
        let bytes = [UInt8](data)
        guard bytes.count == 8 else { return nil }
        let bigEndian = Array(bytes.reversed())
        guard bigEndian[3] == 0xFF, bigEndian[4] == 0xFE else { return nil }
        return usable(Array(bigEndian.prefix(3)) + Array(bigEndian.suffix(3)))
    }

    private static func macAddress(fromText text: String) -> [UInt8]? {
        let separators: Set<Character> = [":", "-"]
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.contains(where: separators.contains) else { return nil }
        let parts = trimmed.split(whereSeparator: separators.contains)
        guard parts.count == 6 else { return nil }
        var bytes: [UInt8] = []
        for part in parts {
            guard part.count == 2, let byte = UInt8(part, radix: 16) else { return nil }
            bytes.append(byte)
        }
        return bytes
    }

    private static func usable(_ bytes: [UInt8]?) -> [UInt8]? {
        guard let bytes, bytes.count == 6 else { return nil }
        guard !bytes.allSatisfy({ $0 == 0x00 }), !bytes.allSatisfy({ $0 == 0xFF }) else {
            return nil
        }
        return bytes
    }
}

/// A CoreBluetooth failure with no sensor identity in it.
public enum SibionicsCentralTransportError: Error, LocalizedError, Equatable {
    case sensorNotFound
    case connectTimedOut
    case serviceNotFound
    case characteristicsMissing

    public var errorDescription: String? {
        switch self {
        case .sensorNotFound:
            return "The sensor was not found"
        case .connectTimedOut:
            return "Connecting to the sensor timed out"
        case .serviceNotFound:
            return "The sensor does not expose the FF30 service"
        case .characteristicsMissing:
            return "The sensor does not expose the FF31 and FF32 characteristics"
        }
    }
}

/// Holds transport events until a handler is installed.
///
/// `CBCentralManager` can deliver delegate callbacks before `init` returns, and
/// the caller can only assign `onEvent` afterwards. Buffering closes that window
/// instead of silently losing a restored connection or an early power event.
struct SibionicsEventBuffer {
    private var pending: [SibionicsTransportEvent] = []
    private var handler: ((SibionicsTransportEvent) -> Void)?

    var isReady: Bool { handler != nil }

    mutating func install(_ handler: @escaping (SibionicsTransportEvent) -> Void) {
        self.handler = handler
        guard !pending.isEmpty else { return }
        let buffered = pending
        pending.removeAll()
        for event in buffered {
            handler(event)
        }
    }

    mutating func send(_ event: SibionicsTransportEvent) {
        if let handler {
            handler(event)
        } else {
            pending.append(event)
        }
    }
}

/// The only CoreBluetooth code in the kit.
///
/// It translates delegate callbacks into `SibionicsTransportEvent`s, executes
/// `SibionicsSessionAction`s, and owns the one timeout the pure session cannot
/// express: the connect-callback watchdog (`CONNECT_CALLBACK_TIMEOUT_MS`, 20 s,
/// SibionicsBleManager.kt:87). The watchdog runs from the requested connect all
/// the way to characteristic discovery, because Android's callback timeout only
/// covers the GATT callback it started.
///
/// It never retries on its own. A failed attempt ends in `.disconnected(error)`;
/// the caller reads `SibionicsConnectionSession.reconnectDelay` and calls
/// `connect(after:)` with that value, so pacing lives in one place.
///
/// Every delegate callback and every action runs on one private serial queue, and
/// `onEvent` is invoked there.
public final class SibionicsCentralTransport: NSObject, SibionicsTransporting {
    /// `CONNECT_CALLBACK_TIMEOUT_MS` (SibionicsBleManager.kt:87).
    public static let connectCallbackTimeout: TimeInterval = 20

    public static let restoreIdentifierPrefix = "org.loopkit.HiroSibionicsKit.central"

    /// A restore identifier that survives relaunches and differs per sensor.
    ///
    /// The serial selects the manager, but is hashed so the identifier iOS stores
    /// in its Bluetooth preferences is not a readable sensor identity.
    public static func restoreIdentifier(forSensor serial: String) -> String {
        let normalized = serial.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let digest = SHA256.hash(data: Data(normalized.utf8))
        let hash = digest.map { String(format: "%02x", $0) }.joined()
        return "\(restoreIdentifierPrefix).\(hash)"
    }

    /// Receives transport events on the transport's queue. Events that arrive
    /// before the first assignment are buffered and delivered in order.
    public var onEvent: (SibionicsTransportEvent) -> Void = { _ in } {
        didSet {
            let handler = onEvent
            queue.async { [weak self] in
                self?.events.install(handler)
            }
        }
    }

    public let restoreIdentifier: String
    public let peripheralIdentifier: UUID?

    /// Decides whether a discovered or restored advertiser is this sensor.
    ///
    /// The arguments are the advertised local name and the advertised address,
    /// both optional. CoreBluetooth exposes no MAC at scan time, so the address
    /// is nil during discovery; the manager closes over the persisted address
    /// and identity and delegates the decision to `SibionicsDiscovery.matches`.
    ///
    /// The FF30 service remains the only scan filter. Nil keeps the old
    /// permissive behaviour for a transport built outside the manager: the first
    /// FF30 advertiser is accepted.
    public let matcher: ((String?, String?) -> Bool)?

    private let queue: DispatchQueue
    private var central: CBCentralManager!
    private var events = SibionicsEventBuffer()

    private var peripheral: CBPeripheral?
    private var knownPeripheral: CBPeripheral?
    private var restoredPeripheral: CBPeripheral?
    private var notifyCharacteristic: CBCharacteristic?
    private var writeCharacteristic: CBCharacteristic?
    private var addressCharacteristics: [CBCharacteristic] = []
    private var queuedActions: [SibionicsSessionAction] = []

    private var wantsConnection = false
    private var isScanning = false
    private var servicesResolved = false
    private var announcedConnection: UUID?

    private var deviceInformationDiscoveryFinished = false
    private var addressReadRequested = false
    private var requestedAddressUUIDs: Set<CBUUID> = []
    private var pendingAddressReads: Set<CBUUID> = []
    private var addressReported = false

    private var suppressedTeardown: UUID?
    private var connectWatchdog: DispatchWorkItem?
    private var pendingConnect: DispatchWorkItem?
    private var centralPoweredOn = false

    /// - Parameters:
    ///   - restoreIdentifier: stable per sensor; see
    ///     `restoreIdentifier(forSensor:)`. Restoration is only requested when
    ///     the host declares the `bluetooth-central` background mode, because
    ///     CoreBluetooth raises an exception otherwise.
    ///   - matcher: whether an advertised name/address is this sensor. See
    ///     `matcher`. Nil accepts the first FF30 advertiser.
    public init(
        restoreIdentifier: String,
        matcher: ((String?, String?) -> Bool)? = nil,
        peripheralIdentifier: UUID? = nil
    ) {
        self.restoreIdentifier = restoreIdentifier
        self.matcher = matcher
        self.peripheralIdentifier = peripheralIdentifier
        self.queue = DispatchQueue(label: Self.queueLabel(for: restoreIdentifier))
        super.init()

        let options: [String: Any]? = Self.restorationOptions(identifier: restoreIdentifier)
            .map { [CBCentralManagerOptionRestoreIdentifierKey: $0] }
        central = CBCentralManager(delegate: self, queue: queue, options: options)
    }

    deinit {
        connectWatchdog?.cancel()
        pendingConnect?.cancel()
    }

    // MARK: - Control

    /// Begin one connection attempt after `delay`, the session's
    /// `reconnectDelay`. Pass the delay here rather than waiting first: the
    /// watchdog covers the wait plus the connect callback, as Kotlin's
    /// `armConnectCallbackTimeout(delayMillis)` does. The transport does not
    /// retry by itself.
    public func connect(after delay: TimeInterval = 0) {
        queue.async { [weak self] in
            guard let self else { return }
            self.wantsConnection = true
            switch self.central.state {
            case .poweredOn:
                self.scheduleConnection(after: delay)
            case .unknown:
                // The state callback has not arrived yet; it resumes the attempt.
                break
            default:
                self.reportCentralState(false)
            }
        }
    }

    /// Drop the link and stop scanning without reporting a disconnect. Used when
    /// the CGM manager is removed.
    public func stop() {
        queue.async { [weak self] in
            guard let self else { return }
            self.wantsConnection = false
            self.cancelPendingConnect()
            self.cancelConnectWatchdog()
            self.stopScan()
            self.queuedActions.removeAll()
            if let current = self.peripheral {
                self.suppressedTeardown = current.identifier
                self.peripheral = nil
                self.clearConnectionState()
                self.central.cancelPeripheralConnection(current)
            }
        }
    }

    /// Execute one session action. Actions that need characteristics which are
    /// not known yet are queued and run when discovery catches up.
    public func send(_ action: SibionicsSessionAction) {
        queue.async { [weak self] in
            guard let self else { return }
            if !self.perform(action) {
                self.queuedActions.append(action)
            }
        }
    }

    // MARK: - Actions

    @discardableResult
    private func perform(_ action: SibionicsSessionAction) -> Bool {
        switch action {
        case .publishStatus, .requestHistory:
            // Status presentation and journal replay belong to the caller.
            return true

        case let .write(tag, data):
            guard let characteristic = characteristic(forTag: tag), let peripheral else {
                return false
            }
            let type: CBCharacteristicWriteType =
                characteristic.properties.contains(.write) ? .withResponse : .withoutResponse
            peripheral.writeValue(data, for: characteristic, type: type)
            return true

        case let .enableNotify(tag):
            guard let characteristic = characteristic(forTag: tag), let peripheral else {
                return false
            }
            peripheral.setNotifyValue(true, for: characteristic)
            return true

        case .resolveAddress:
            return requestAddressRead()

        case .disconnect:
            disconnectLink()
            return true
        }
    }

    private func characteristic(forTag tag: UInt8) -> CBCharacteristic? {
        switch tag {
        case SibionicsTransportCharacteristic.notifyFF31:
            return notifyCharacteristic
        case SibionicsTransportCharacteristic.writeFF32:
            return writeCharacteristic
        default:
            return nil
        }
    }

    private func flushQueuedActions() {
        guard !queuedActions.isEmpty else { return }
        let actions = queuedActions
        queuedActions.removeAll()
        for action in actions where !perform(action) {
            queuedActions.append(action)
        }
    }

    private func requestAddressRead() -> Bool {
        guard !addressReported else { return true }
        guard let peripheral else { return false }
        guard deviceInformationDiscoveryFinished else {
            addressReadRequested = true
            return true
        }
        guard pendingAddressReads.isEmpty else { return true }

        let characteristics = addressCharacteristics
        guard !characteristics.isEmpty else {
            addressReported = true
            emit(.addressResolved([]))
            return true
        }

        let uuids = Set(characteristics.map(\.uuid))
        requestedAddressUUIDs = uuids
        pendingAddressReads = uuids
        for characteristic in characteristics {
            peripheral.readValue(for: characteristic)
        }
        return true
    }

    private func requestAddressReadIfPending() {
        guard addressReadRequested else { return }
        addressReadRequested = false
        if !perform(.resolveAddress) {
            addressReadRequested = true
        }
    }

    private func disconnectLink() {
        let hadAttempt = isScanning || peripheral != nil
        wantsConnection = false
        cancelPendingConnect()
        cancelConnectWatchdog()
        stopScan()
        queuedActions.removeAll()

        if let current = peripheral {
            suppressedTeardown = current.identifier
            peripheral = nil
            clearConnectionState()
            central.cancelPeripheralConnection(current)
        }
        if hadAttempt {
            emit(.disconnected(nil))
        }
    }

    // MARK: - Connection attempts

    private func scheduleConnection(after delay: TimeInterval) {
        cancelPendingConnect()
        guard !isScanning, peripheral == nil else { return }

        let requestedDelay = max(delay, 0)
        let work = DispatchWorkItem { [weak self] in self?.beginConnectionAttempt() }
        pendingConnect = work
        queue.asyncAfter(deadline: .now() + requestedDelay, execute: work)
        armConnectWatchdog(
            after: SibionicsSessionPolicy.connectCallbackTimeoutDelay(
                requestedDelay: requestedDelay,
                callbackTimeout: Self.connectCallbackTimeout
            )
        )
    }

    private func beginConnectionAttempt() {
        pendingConnect = nil
        guard wantsConnection else { return }
        guard central.state == .poweredOn else {
            if central.state != .unknown {
                reportCentralState(false)
            }
            return
        }
        guard !isScanning, peripheral == nil else { return }

        let selected = peripheralIdentifier.flatMap {
            central.retrievePeripherals(withIdentifiers: [$0]).first
        }
        if let known = knownPeripheral ?? restoredPeripheral ?? selected {
            restoredPeripheral = nil
            knownPeripheral = known
            peripheral = known
            known.delegate = self
            clearConnectionState()
            if known.state == .connected {
                adopt(known)
            } else {
                central.connect(known, options: nil)
            }
            return
        }

        isScanning = true
        central.scanForPeripherals(
            withServices: [SibionicsGATT.serviceFF30],
            options: [CBCentralManagerScanOptionAllowDuplicatesKey: false]
        )
    }

    private func stopScan() {
        guard isScanning else { return }
        isScanning = false
        central.stopScan()
    }

    private func adopt(_ peripheral: CBPeripheral, armWatchdog: Bool = false) {
        self.peripheral = peripheral
        knownPeripheral = peripheral
        peripheral.delegate = self
        clearConnectionState()

        if announcedConnection != peripheral.identifier {
            announcedConnection = peripheral.identifier
            emit(.connected)
        }

        peripheral.discoverServices([SibionicsGATT.serviceFF30, SibionicsGATT.deviceInformation])
        if armWatchdog {
            armConnectWatchdog(after: Self.connectCallbackTimeout)
        }
    }

    private func resumeAfterRestore() {
        if let restored = restoredPeripheral {
            restoredPeripheral = nil
            restored.delegate = self
            knownPeripheral = restored
            if restored.state == .connected {
                adopt(restored, armWatchdog: true)
                return
            }
        }
        if wantsConnection, peripheral == nil, !isScanning {
            scheduleConnection(after: 0)
        }
    }

    private func failConnection(_ error: Error) {
        cancelPendingConnect()
        stopScan()
        cancelConnectWatchdog()

        if let current = peripheral {
            suppressedTeardown = current.identifier
            peripheral = nil
            clearConnectionState()
            central.cancelPeripheralConnection(current)
        }
        // Every caller is a GATT setup failure (services or characteristics):
        // the handle cannot serve this sensor, so the next attempt rescans.
        knownPeripheral = nil
        emit(.disconnected(error))
    }

    private func clearConnectionState() {
        notifyCharacteristic = nil
        writeCharacteristic = nil
        addressCharacteristics = []
        queuedActions.removeAll()
        servicesResolved = false
        announcedConnection = nil
        deviceInformationDiscoveryFinished = false
        addressReadRequested = false
        requestedAddressUUIDs = []
        pendingAddressReads = []
        addressReported = false
    }

    // MARK: - Connect watchdog

    private func armConnectWatchdog(after interval: TimeInterval) {
        cancelConnectWatchdog()
        let work = DispatchWorkItem { [weak self] in self?.connectWatchdogFired() }
        connectWatchdog = work
        queue.asyncAfter(deadline: .now() + max(interval, 0), execute: work)
    }

    private func cancelConnectWatchdog() {
        connectWatchdog?.cancel()
        connectWatchdog = nil
    }

    private func cancelPendingConnect() {
        pendingConnect?.cancel()
        pendingConnect = nil
    }

    private func connectWatchdogFired() {
        connectWatchdog = nil
        let scanning = isScanning
        let wasConnected = peripheral?.state == .connected
        cancelPendingConnect()
        stopScan()

        if let current = peripheral {
            suppressedTeardown = current.identifier
            peripheral = nil
            clearConnectionState()
            central.cancelPeripheralConnection(current)
        }
        // A handle that never completed a connection may be stale; the next
        // attempt rediscovers the sensor instead of retrying it blind.
        if wasConnected != true {
            knownPeripheral = nil
        }
        emit(.disconnected(scanning ? SibionicsCentralTransportError.sensorNotFound
                : SibionicsCentralTransportError.connectTimedOut))
    }

    // MARK: - Events

    private func emit(_ event: SibionicsTransportEvent) {
        events.send(event)
    }

    /// Queue labels appear in crash reports and spindumps, so the caller's text
    /// is hashed rather than embedded. Deterministic for one identifier.
    static func queueLabel(for identifier: String) -> String {
        let digest = SHA256.hash(data: Data(identifier.utf8))
        let suffix = digest.prefix(6).map { String(format: "%02x", $0) }.joined()
        return "org.loopkit.HiroSibionicsKit.transport.\(suffix)"
    }

    /// Publish power transitions once. A repeated `poweredOn` from CoreBluetooth
    /// must not republish `.scanning` over a live session.
    private func reportCentralState(_ on: Bool) {
        guard on != centralPoweredOn else { return }
        centralPoweredOn = on
        emit(.centralStateChanged(on))
    }

    private static func restorationOptions(identifier: String) -> String? {
        let modes = Bundle.main.object(forInfoDictionaryKey: "UIBackgroundModes") as? [String]
        guard modes?.contains("bluetooth-central") == true else { return nil }
        return identifier
    }

    /// A matcher-less transport accepts every FF30 advertiser, as the kit did
    /// before discovery compared anything.
    private func accepts(_ name: String?, address: String? = nil) -> Bool {
        matcher?(name, address) ?? true
    }
}

// MARK: - CBCentralManagerDelegate

extension SibionicsCentralTransport: CBCentralManagerDelegate {
    public func centralManagerDidUpdateState(_ central: CBCentralManager) {
        guard central === self.central else { return }

        switch central.state {
        case .poweredOn:
            reportCentralState(true)
            resumeAfterRestore()

        case .unknown:
            break

        default:
            cancelPendingConnect()
            cancelConnectWatchdog()
            stopScan()
            if let current = peripheral {
                suppressedTeardown = current.identifier
                peripheral = nil
                clearConnectionState()
                central.cancelPeripheralConnection(current)
            }
            reportCentralState(false)
        }
    }

    /// iOS relaunched the app in the background and is handing back the
    /// peripheral it was connected to. Adopt it before the state callback, then
    /// discover services from `resumeAfterRestore`.
    public func centralManager(
        _ central: CBCentralManager,
        willRestoreState dict: [String: Any]
    ) {
        guard central === self.central else { return }
        guard let peripherals =
            dict[CBCentralManagerRestoredStatePeripheralsKey] as? [CBPeripheral],
            !peripherals.isEmpty
        else { return }

        let eligible = peripherals.filter {
            SibionicsDiscovery.matchesSelectedPeripheral($0.identifier, selected: peripheralIdentifier)
        }
        restoredPeripheral = eligible.first { accepts($0.name) } ?? eligible.first
        if let restored = restoredPeripheral, !accepts(restored.name) {
            // The OS scoped this peripheral to the app, so it stays the restore
            // target even when the advertised name is not one the matcher knows.
            SibionicsLogger.info(
                "restored peripheral name is not recognised by the discovery matcher; keeping the OS-scoped peripheral"
            )
        }
    }

    public func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi _: NSNumber
    ) {
        guard central === self.central, isScanning else { return }
        let advertisedName = advertisementData[CBAdvertisementDataLocalNameKey] as? String

        // The FF30 service says "a sensor", not "this sensor". Keep scanning
        // past another sensor nearby instead of connecting to it.
        guard SibionicsDiscovery.matchesSelectedPeripheral(
            peripheral.identifier, selected: peripheralIdentifier
        ) else { return }
        guard peripheralIdentifier != nil || accepts(advertisedName ?? peripheral.name) else { return }

        stopScan()
        self.peripheral = peripheral
        knownPeripheral = peripheral
        peripheral.delegate = self
        clearConnectionState()
        central.connect(peripheral, options: nil)
    }

    public func centralManager(
        _ central: CBCentralManager,
        didConnect peripheral: CBPeripheral
    ) {
        guard central === self.central, self.peripheral === peripheral else { return }
        adopt(peripheral)
    }

    public func centralManager(
        _ central: CBCentralManager,
        didFailToConnect peripheral: CBPeripheral,
        error: Error?
    ) {
        guard central === self.central else { return }
        if suppressedTeardown == peripheral.identifier {
            suppressedTeardown = nil
            return
        }
        guard self.peripheral === peripheral || self.peripheral == nil else { return }

        cancelConnectWatchdog()
        stopScan()
        self.peripheral = nil
        knownPeripheral = nil
        clearConnectionState()
        emit(.disconnected(error))
    }

    public func centralManager(
        _ central: CBCentralManager,
        didDisconnectPeripheral peripheral: CBPeripheral,
        error: Error?
    ) {
        guard central === self.central else { return }
        if suppressedTeardown == peripheral.identifier {
            suppressedTeardown = nil
            return
        }
        guard self.peripheral === peripheral else { return }

        cancelConnectWatchdog()
        self.peripheral = nil
        knownPeripheral = peripheral
        clearConnectionState()
        emit(.disconnected(error))
    }
}

// MARK: - CBPeripheralDelegate

extension SibionicsCentralTransport: CBPeripheralDelegate {
    public func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard peripheral === self.peripheral else { return }
        if let error {
            failConnection(error)
            return
        }

        let services = peripheral.services ?? []
        guard services.contains(where: { $0.uuid == SibionicsGATT.serviceFF30 }) else {
            failConnection(SibionicsCentralTransportError.serviceNotFound)
            return
        }

        deviceInformationDiscoveryFinished = false
        for service in services {
            switch service.uuid {
            case SibionicsGATT.serviceFF30:
                peripheral.discoverCharacteristics(
                    [SibionicsGATT.notifyFF31, SibionicsGATT.writeFF32],
                    for: service
                )
            case SibionicsGATT.deviceInformation:
                peripheral.discoverCharacteristics(
                    [SibionicsGATT.systemID, SibionicsGATT.serialNumberString],
                    for: service
                )
            default:
                break
            }
        }

        if !services.contains(where: { $0.uuid == SibionicsGATT.deviceInformation }) {
            deviceInformationDiscoveryFinished = true
            addressCharacteristics = []
            requestAddressReadIfPending()
        }
    }

    public func peripheral(
        _ peripheral: CBPeripheral,
        didDiscoverCharacteristicsFor service: CBService,
        error: Error?
    ) {
        guard peripheral === self.peripheral else { return }

        if service.uuid == SibionicsGATT.deviceInformation {
            deviceInformationDiscoveryFinished = true
            if error == nil {
                addressCharacteristics = (service.characteristics ?? []).filter {
                    $0.uuid == SibionicsGATT.systemID
                        || $0.uuid == SibionicsGATT.serialNumberString
                }
            } else {
                addressCharacteristics = []
            }
            requestAddressReadIfPending()
            return
        }

        guard service.uuid == SibionicsGATT.serviceFF30 else { return }

        if let error {
            failConnection(error)
            return
        }

        let characteristics = service.characteristics ?? []
        notifyCharacteristic = characteristics.first { $0.uuid == SibionicsGATT.notifyFF31 }
        writeCharacteristic = characteristics.first { $0.uuid == SibionicsGATT.writeFF32 }
        guard notifyCharacteristic != nil, writeCharacteristic != nil else {
            failConnection(SibionicsCentralTransportError.characteristicsMissing)
            return
        }

        if !servicesResolved {
            servicesResolved = true
            // The session's 15 s GATT setup window covers address resolution
            // from here; the connect watchdog no longer applies.
            cancelConnectWatchdog()
            emit(.servicesResolved)
            flushQueuedActions()
        }
    }

    public func peripheral(
        _ peripheral: CBPeripheral,
        didUpdateValueFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        guard peripheral === self.peripheral else { return }

        if characteristic.uuid == SibionicsGATT.notifyFF31 {
            if error == nil, let value = characteristic.value {
                emit(.notification(SibionicsTransportCharacteristic.notifyFF31, value))
            }
            return
        }

        guard characteristic.uuid == SibionicsGATT.systemID
            || characteristic.uuid == SibionicsGATT.serialNumberString
        else { return }

        handleAddressValue(characteristic, error: error)
    }

    public func peripheral(
        _ peripheral: CBPeripheral,
        didWriteValueFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        guard peripheral === self.peripheral,
              error == nil,
              let tag = SibionicsGATT.tag(for: characteristic.uuid)
        else { return }
        emit(.writeCompleted(tag))
    }

    private func handleAddressValue(_ characteristic: CBCharacteristic, error: Error?) {
        guard requestedAddressUUIDs.contains(characteristic.uuid), !addressReported else {
            return
        }
        pendingAddressReads.remove(characteristic.uuid)

        var mac: [UInt8]?
        if error == nil, let value = characteristic.value {
            if characteristic.uuid == SibionicsGATT.systemID {
                mac = SibionicsAddressResolver.macAddress(fromSystemID: value)
            } else {
                mac = SibionicsAddressResolver.macAddress(fromDeviceInformation: value)
            }
        }

        if let mac {
            addressReported = true
            pendingAddressReads.removeAll()
            emit(.addressResolved(mac))
        } else if pendingAddressReads.isEmpty {
            addressReported = true
            // The session treats an unusable address as terminal and stops
            // reconnecting until the caller resets it.
            emit(.addressResolved([]))
        }
    }
}
