import CoreBluetooth
import CryptoKit
import Foundation

/// One FF30 advertiser seen during a pairing scan.
///
/// `id` is the CoreBluetooth peripheral identifier, which is stable only on this
/// device and only for this peripheral: it is a scan handle, not a sensor
/// identity. Nothing here is persisted.
public struct SibionicsDiscoveredSensor: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let name: String?
    public let rssi: Int

    public init(id: UUID, name: String?, rssi: Int) {
        self.id = id
        self.name = name
        self.rssi = rssi
    }
}

/// A discovery scan for the pairing screen. The real scanner is
/// ``SibionicsSensorScanner``; tests inject a list.
public protocol SibionicsScanning: AnyObject {
    /// Receives the current list, strongest first, on the main queue. A new
    /// value replaces the old one: the list is a snapshot, not a delta.
    var onUpdate: (([SibionicsDiscoveredSensor]) -> Void)? { get set }

    /// Begin advertising reports. Idempotent.
    func start()

    /// Stop the radio. Idempotent, and the list is kept for the caller.
    func stop()
}

/// Lists the FF30 advertisers that nearby sensors report.
///
/// This is deliberately not the transport: the pairing screen only names the
/// candidates, so it never connects, never reads GATT and never needs a sensor
/// identity. FF30 is the only scan filter, exactly as in the transport; the
/// advertised name is shown, not trusted, and selecting one is the caller's
/// decision.
///
/// The scan asks for duplicates so RSSI keeps moving while the list is open.
/// Reports are deduplicated by peripheral identifier, which is what keeps one
/// row per sensor.
public final class SibionicsSensorScanner: NSObject, SibionicsScanning {
    /// Same rule as ``SibionicsCentralTransport/queueLabel(for:)``: queue labels
    /// appear in crash reports, so the purpose is hashed instead of embedded.
    static func queueLabel(for purpose: String) -> String {
        let digest = SHA256.hash(data: Data(purpose.utf8))
        let suffix = digest.prefix(6).map { String(format: "%02x", $0) }.joined()
        return "org.loopkit.HiroSibionicsKit.scanner.\(suffix)"
    }

    private let queue: DispatchQueue
    private var central: CBCentralManager!

    private var discovered: [UUID: SibionicsDiscoveredSensor] = [:]
    private var wantsScan = false
    private var isScanning = false

    private let handlerLock = NSLock()
    private var handler: (([SibionicsDiscoveredSensor]) -> Void)?

    public var onUpdate: (([SibionicsDiscoveredSensor]) -> Void)? {
        get {
            handlerLock.lock()
            defer { handlerLock.unlock() }
            return handler
        }
        set {
            handlerLock.lock()
            handler = newValue
            handlerLock.unlock()
        }
    }

    public override init() {
        queue = DispatchQueue(label: Self.queueLabel(for: "discovery"))
        super.init()
        central = CBCentralManager(delegate: self, queue: queue, options: nil)
    }

    deinit {
        central?.stopScan()
    }

    public func start() {
        queue.async { [weak self] in
            guard let self else { return }
            if !self.wantsScan {
                self.discovered.removeAll()
            }
            self.wantsScan = true
            self.beginScanIfPossible()
        }
    }

    public func stop() {
        queue.async { [weak self] in
            guard let self else { return }
            self.wantsScan = false
            self.stopScan()
        }
    }

    private func beginScanIfPossible() {
        guard wantsScan, central.state == .poweredOn, !isScanning else { return }
        isScanning = true
        central.scanForPeripherals(
            withServices: [SibionicsGATT.serviceFF30],
            options: [CBCentralManagerScanOptionAllowDuplicatesKey: true]
        )
    }

    private func stopScan() {
        guard isScanning else { return }
        isScanning = false
        central.stopScan()
    }

    /// Publish the deduplicated list, strongest first. Ties keep a stable order
    /// so a publisher update is not a reshuffle on every advertisement.
    private func report() {
        let sensors = discovered.values.sorted { left, right in
            if left.rssi != right.rssi { return left.rssi > right.rssi }
            let leftName = left.name ?? ""
            let rightName = right.name ?? ""
            let order = leftName.localizedCompare(rightName)
            if order != .orderedSame { return order == .orderedAscending }
            return left.id.uuidString < right.id.uuidString
        }

        handlerLock.lock()
        let handler = handler
        handlerLock.unlock()
        guard let handler else { return }
        DispatchQueue.main.async { handler(sensors) }
    }
}

// MARK: - CBCentralManagerDelegate

extension SibionicsSensorScanner: CBCentralManagerDelegate {
    public func centralManagerDidUpdateState(_ central: CBCentralManager) {
        guard central === self.central else { return }

        guard central.state == .poweredOn else {
            stopScan()
            if !discovered.isEmpty {
                discovered.removeAll()
                report()
            }
            return
        }
        beginScanIfPossible()
    }

    public func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        guard central === self.central, isScanning else { return }

        let localName = advertisementData[CBAdvertisementDataLocalNameKey] as? String
        discovered[peripheral.identifier] = SibionicsDiscoveredSensor(
            id: peripheral.identifier,
            name: localName ?? peripheral.name,
            rssi: RSSI.intValue
        )
        report()
    }
}
