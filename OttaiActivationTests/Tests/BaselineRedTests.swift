import Foundation
import XCTest
@testable import OttaiActivationCore

final class BaselineRedTests: XCTestCase {
    // This compiles against the pre-change API and fails at runtime because
    // the real DeviceInfo currently drops verified/requested device duration.
    func testVerifiedDeviceLifetimeSurvivesRestoreIndependentlyOfRatedWear() throws {
        let raw: [String: Any] = ["mac": "TEST", "coefficients": [1.0], "k": 1.0, "b": 0.0,
            "activeDurationSeconds": 1209600.0, "preheatDurationSeconds": 1800.0,
            "requestedDeviceDurationSeconds": 1814400, "verifiedDeviceDurationSeconds": 1814400]
        let restored = try XCTUnwrap(DeviceInfo(rawValue: raw))
        XCTAssertEqual(restored.activeDuration, 1209600)
        XCTAssertEqual(restored.rawValue["verifiedDeviceDurationSeconds"] as? UInt32, 1814400)
        XCTAssertEqual(restored.rawValue["requestedDeviceDurationSeconds"] as? UInt32, 1814400)
    }
}
