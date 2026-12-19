import Foundation

public struct AiDEXDiscoveredSensor: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let serial: String
    public let rssi: Int?

    public init?(id: UUID, advertisedName: String?, peripheralName: String?, rssi: Int?) {
        guard let serial = AiDEXSerialMatcher.serial(inLocalName: advertisedName ?? peripheralName),
              serial.utf8.count == 10,
              serial.utf8.allSatisfy({ (48...57).contains($0) || (65...90).contains($0) }) else { return nil }
        self.id = id
        self.serial = serial
        self.rssi = rssi
    }
}

public struct AiDEXUnmatchedCandidate: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let name: String
    public let rssi: Int?
    public let serviceUUIDs: [String]
    public let hasMicroTechManufacturer: Bool

    public init(id: UUID, name: String, rssi: Int?, serviceUUIDs: [String], hasMicroTechManufacturer: Bool) {
        self.id = id
        self.name = name
        self.rssi = rssi
        self.serviceUUIDs = serviceUUIDs
        self.hasMicroTechManufacturer = hasMicroTechManufacturer
    }
}

#if os(iOS)
import Combine
import CoreBluetooth

/// Foreground onboarding discovery. A candidate's name nominates it for
/// selection; the native connection still checks DIS identity and authenticates.
@MainActor
public final class AiDEXNearbyDiscovery: NSObject, ObservableObject, CBCentralManagerDelegate {
    public enum State: Equatable { case stopped, scanning, unavailable }
    @Published public private(set) var sensors: [AiDEXDiscoveredSensor] = []
    @Published public private(set) var unmatchedCGMDevices: [AiDEXUnmatchedCandidate] = []
    @Published public private(set) var state: State = .stopped
    private var central: CBCentralManager?
    private var running = false
    private static let services = [CBUUID(string: "181F"), CBUUID(string: "F000")]

    public override init() { super.init() }

    public func start() {
        guard !running else { return }
        running = true
        sensors = []
        unmatchedCGMDevices = []
        central = CBCentralManager(delegate: self, queue: .main, options: [CBCentralManagerOptionShowPowerAlertKey: false])
    }

    public func stop() {
        running = false
        central?.stopScan()
        central?.delegate = nil
        central = nil
        state = .stopped
    }

    private func add(_ peripheral: CBPeripheral, advertisedName: String?, rssi: Int?, advertisementData: [String: Any] = [:]) {
        if let candidate = AiDEXDiscoveredSensor(id: peripheral.identifier, advertisedName: advertisedName,
                                                 peripheralName: peripheral.name, rssi: rssi) {
            unmatchedCGMDevices.removeAll { $0.id == candidate.id }
            sensors.removeAll { $0.id == candidate.id }
            sensors.append(candidate)
            sensors.sort {
                if $0.rssi != $1.rssi { return ($0.rssi ?? -127) > ($1.rssi ?? -127) }
                return $0.serial < $1.serial
            }
            return
        }
        // Surface nearby CGM / MicroTech advertisers whose local name didn't match
        // the strict 10-char rule so unactivated sensors are never silently invisible.
        let advServices = (advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID] ?? []).map(\.uuidString)
        let matchesService = advServices.contains { $0.caseInsensitiveCompare("181F") == .orderedSame || $0.caseInsensitiveCompare("F000") == .orderedSame }
        let mfr = advertisementData[CBAdvertisementDataManufacturerDataKey] as? Data
        let hasMicroTechMfr = (mfr?.count ?? 0) >= 2 && mfr?[0] == 0x59 && mfr?[1] == 0x00
        let rawName = (advertisedName ?? peripheral.name)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let matchesNameHint = ["aidex", "linx", "gx01"].contains { rawName.lowercased().contains($0) }
        guard matchesService || hasMicroTechMfr || matchesNameHint else { return }
        let item = AiDEXUnmatchedCandidate(
            id: peripheral.identifier,
            name: rawName.isEmpty ? "Unknown CGM" : rawName,
            rssi: rssi,
            serviceUUIDs: advServices,
            hasMicroTechManufacturer: hasMicroTechMfr
        )
        unmatchedCGMDevices.removeAll { $0.id == item.id }
        unmatchedCGMDevices.append(item)
        unmatchedCGMDevices.sort { ($0.rssi ?? -127) > ($1.rssi ?? -127) }
    }

    public nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        MainActor.assumeIsolated {
            guard central === self.central, running else { return }
            guard central.state == .poweredOn else { state = .unavailable; return }
            for peripheral in central.retrieveConnectedPeripherals(withServices: Self.services) {
                add(peripheral, advertisedName: nil, rssi: nil)
            }
            state = .scanning
            // AiDEX names can advertise without a service UUID in foreground.
            central.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
        }
    }

    public nonisolated func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                                           advertisementData: [String: Any], rssi RSSI: NSNumber) {
        MainActor.assumeIsolated {
            guard central === self.central, running else { return }
            add(peripheral, advertisedName: advertisementData[CBAdvertisementDataLocalNameKey] as? String,
                rssi: RSSI.intValue == 127 ? nil : RSSI.intValue, advertisementData: advertisementData)
        }
    }
}
#endif
