import Foundation
import XCTest
@testable import OttaiActivationCore

final class ActivationPreferenceTests: XCTestCase {
    func testSavedSwitchOnlyEnablesNewActivationWhenExtraDaysArePositive() throws {
        let name = "OttaiActivationPreferenceTests-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set(14, forKey: OttaiWearExtension.defaultsKey)
        XCTAssertFalse(OttaiWearExtension.activationWriteEnabled(in: defaults))
        defaults.set(true, forKey: OttaiWearExtension.activationWriteEnabledKey)
        XCTAssertTrue(OttaiWearExtension.activationWriteEnabled(in: try XCTUnwrap(UserDefaults(suiteName: name))))
        defaults.set(false, forKey: OttaiWearExtension.activationWriteEnabledKey)
        XCTAssertFalse(OttaiWearExtension.activationWriteEnabled(in: defaults))
        XCTAssertEqual(defaults.integer(forKey: OttaiWearExtension.defaultsKey), 14)
        defaults.set(true, forKey: OttaiWearExtension.activationWriteEnabledKey)
        defaults.set(0, forKey: OttaiWearExtension.defaultsKey)
        XCTAssertFalse(OttaiWearExtension.activationWriteEnabled(in: defaults))
    }
}
