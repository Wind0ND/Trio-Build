import CoreBluetooth
import Foundation
import XCTest
@testable import HiroSibionicsKit

/// Only the pure parts of the CoreBluetooth layer are reachable from a unit test:
/// the vendor UUID table, the restore-identifier derivation and the GATT address
/// parsers. A `CBCentralManager` needs a powered radio and a sensor, so the
/// delegate plumbing is verified on hardware.
final class SibionicsCentralTransportTests: XCTestCase {
    private func vendorUUID(_ short: String) -> CBUUID {
        CBUUID(string: "0000\(short)-0000-1000-8000-00805F9B34FB")
    }

    func testServiceAndCharacteristicUUIDsMatchVendor() {
        XCTAssertEqual(SibionicsGATT.serviceFF30, vendorUUID("FF30"))
        XCTAssertEqual(SibionicsGATT.notifyFF31, vendorUUID("FF31"))
        XCTAssertEqual(SibionicsGATT.writeFF32, vendorUUID("FF32"))
        XCTAssertEqual(SibionicsGATT.clientCharacteristicConfiguration, vendorUUID("2902"))
        XCTAssertEqual(SibionicsGATT.deviceInformation, vendorUUID("180A"))
        XCTAssertEqual(SibionicsGATT.systemID, vendorUUID("2A23"))
        XCTAssertEqual(SibionicsGATT.serialNumberString, vendorUUID("2A25"))

        XCTAssertEqual(SibionicsGATT.tag(for: vendorUUID("FF31")), 0x31)
        XCTAssertEqual(SibionicsGATT.tag(for: vendorUUID("FF32")), 0x32)
        XCTAssertNil(SibionicsGATT.tag(for: vendorUUID("FF30")))
        XCTAssertNil(SibionicsGATT.tag(for: vendorUUID("FF33")))

        XCTAssertEqual(
            SibionicsGATT.tag(for: SibionicsGATT.notifyFF31),
            SibionicsTransportCharacteristic.notifyFF31
        )
        XCTAssertEqual(
            SibionicsGATT.tag(for: SibionicsGATT.writeFF32),
            SibionicsTransportCharacteristic.writeFF32
        )
    }

    func testRestoreIdentifierIsStablePerSensor() {
        let first = SibionicsCentralTransport.restoreIdentifier(forSensor: "P00000TEST")
        let again = SibionicsCentralTransport.restoreIdentifier(forSensor: "P00000TEST")
        let other = SibionicsCentralTransport.restoreIdentifier(forSensor: "P00000TESU")

        XCTAssertEqual(first, again)
        XCTAssertNotEqual(first, other)
        XCTAssertTrue(first.hasPrefix(SibionicsCentralTransport.restoreIdentifierPrefix + "."))

        // The serial identifies the manager but must not be readable in the
        // identifier that CoreBluetooth persists.
        XCTAssertFalse(first.contains("P00000TEST"))

        // The same sensor scanned with different spacing or case stays one manager.
        XCTAssertEqual(
            first,
            SibionicsCentralTransport.restoreIdentifier(forSensor: " p00000test ")
        )
    }

    func testAddressParsingFromDeviceInformationString() {
        // 0x2A25 on GS1-ECO2 / SiBionics 2 carries the MAC as six raw bytes in
        // little-endian order (`0x08 0x0d ...` shape, address scrubbed here).
        let captured = Data([0x0A, 0x1B, 0x2C, 0x3D, 0x4E, 0x5F])
        XCTAssertEqual(
            SibionicsAddressResolver.macAddress(fromDeviceInformation: captured),
            [0x5F, 0x4E, 0x3D, 0x2C, 0x1B, 0x0A]
        )

        // Firmware that answers the Serial Number String with text is read too;
        // the separators are required so a twelve-character serial cannot pass.
        XCTAssertEqual(
            SibionicsAddressResolver.macAddress(fromDeviceInformation: Data("5f:4e:3d:2c:1b:0a".utf8)),
            [0x5F, 0x4E, 0x3D, 0x2C, 0x1B, 0x0A]
        )
        XCTAssertEqual(
            SibionicsAddressResolver.macAddress(fromDeviceInformation: Data("5F-4E-3D-2C-1B-0A".utf8)),
            [0x5F, 0x4E, 0x3D, 0x2C, 0x1B, 0x0A]
        )
    }

    func testAddressParsingRejectsMalformedString() {
        // An ordinary ASCII sensor serial is not an address.
        XCTAssertNil(SibionicsAddressResolver.macAddress(fromDeviceInformation: Data("P00000TEST".utf8)))
        XCTAssertNil(SibionicsAddressResolver.macAddress(fromDeviceInformation: Data()))
        XCTAssertNil(
            SibionicsAddressResolver.macAddress(fromDeviceInformation: Data([0x01, 0x02, 0x03, 0x04, 0x05]))
        )
        XCTAssertNil(
            SibionicsAddressResolver.macAddress(
                fromDeviceInformation: Data([0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07])
            )
        )
        XCTAssertNil(
            SibionicsAddressResolver.macAddress(fromDeviceInformation: Data("5f:4e:3d:2c:1b".utf8))
        )
        XCTAssertNil(
            SibionicsAddressResolver.macAddress(fromDeviceInformation: Data("zz:4e:3d:2c:1b:0a".utf8))
        )

        // The all-zero / all-0xFF placeholders the old private-API path returned
        // must not shadow a real 0x2A23 read on the same connection.
        XCTAssertNil(
            SibionicsAddressResolver.macAddress(
                fromDeviceInformation: Data(repeating: 0x00, count: 6)
            )
        )
        XCTAssertNil(
            SibionicsAddressResolver.macAddress(
                fromDeviceInformation: Data(repeating: 0xFF, count: 6)
            )
        )
    }

    func testAddressParsingFromSystemID() {
        // EUI-64 as the sensor stores it: little-endian, with FF FE marking the
        // EUI-48 to EUI-64 expansion.
        let systemID = Data([0x0A, 0x1B, 0x2C, 0xFE, 0xFF, 0x3D, 0x4E, 0x5F])
        XCTAssertEqual(
            SibionicsAddressResolver.macAddress(fromSystemID: systemID),
            [0x5F, 0x4E, 0x3D, 0x2C, 0x1B, 0x0A]
        )

        // Eight bytes that are not an expanded EUI-48 are not a MAC.
        XCTAssertNil(
            SibionicsAddressResolver.macAddress(
                fromSystemID: Data([0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07])
            )
        )
        XCTAssertNil(
            SibionicsAddressResolver.macAddress(fromSystemID: Data([0x0A, 0x1B, 0x2C]))
        )
    }

    func testEventsBeforeHandlerAreDeliveredWhenHandlerIsSet() {
        var buffer = SibionicsEventBuffer()
        XCTAssertFalse(buffer.isReady)

        buffer.send(.connected)
        buffer.send(.servicesResolved)

        var received: [SibionicsTransportEvent] = []
        buffer.install { received.append($0) }

        XCTAssertTrue(buffer.isReady)
        XCTAssertEqual(received, [.connected, .servicesResolved])

        buffer.send(.disconnected(nil))
        XCTAssertEqual(received, [.connected, .servicesResolved, .disconnected(nil)])
    }

    func testQueueLabelDoesNotContainCallerText() {
        let label = SibionicsCentralTransport.queueLabel(for: "P00000TEST")

        XCTAssertFalse(label.contains("P00000TEST"))
        XCTAssertTrue(label.hasPrefix("org.loopkit.HiroSibionicsKit.transport."))
        XCTAssertEqual(label, SibionicsCentralTransport.queueLabel(for: "P00000TEST"))
        XCTAssertNotEqual(label, SibionicsCentralTransport.queueLabel(for: "P00000TESU"))
    }
}
