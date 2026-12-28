import XCTest
@testable import SibionicsCore

final class SmokeTests: XCTestCase {
    func testPackageBuildsAndVariantHasFiveCases() {
        XCTAssertEqual(SibionicsVariant.allCases.count, 5)
    }
}
