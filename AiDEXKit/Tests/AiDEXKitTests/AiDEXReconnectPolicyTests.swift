import XCTest
@testable import AiDEXKit

final class AiDEXReconnectPolicyTests: XCTestCase {
    func testLeavingRangeDoesNotPermanentlyDisableTheSelectedSensor() throws {
        var policy = AiDEXReconnectPolicy()
        // A connected sensor leaves range, a new connection times out, then it returns.
        XCTAssertNotNil(policy.connectionFailed())
        XCTAssertNotNil(policy.connectionFailed())
        XCTAssertFalse(policy.requiresManualRetry)
        policy.reset() // valid data arrived after reconnection
        XCTAssertEqual(policy.connectionFailed(), 2)
    }
    func testRetriesStayBoundedAndExplicitCredentialFailureRemainsBlocked() throws {
        var policy = AiDEXReconnectPolicy()
        for _ in 0..<100 {
            let delay = try XCTUnwrap(policy.connectionFailed())
            XCTAssertGreaterThanOrEqual(delay, 2)
            XCTAssertLessThanOrEqual(delay, 60)
        }
        policy.credentialsRejected()
        XCTAssertNil(policy.connectionFailed())
        XCTAssertTrue(policy.requiresManualRetry)
        policy.reset() // explicit user retry
        XCTAssertNotNil(policy.connectionFailed())
    }
}
