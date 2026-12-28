import Foundation
import XCTest
@testable import PrivacyKit

final class FinalReviewRegressionTests: XCTestCase {
    func testRetirementCapturesAndRemovesOldDeliveryBeforeRearmingTheSameIdentifier() {
        let barrier = NotificationRetirementBarrier()
        var trace: [String] = []
        var complete: (() -> Void)?
        barrier.retire("same", capture: { finish in trace.append("capture"); complete = finish },
                       remove: { trace.append("remove-old") })
        barrier.schedule("same") { trace.append("obsolete-plan") }
        barrier.schedule("same") { trace.append("latest-plan") }
        XCTAssertEqual(trace, ["capture"])
        complete?()
        XCTAssertEqual(trace, ["capture", "remove-old", "latest-plan"])
    }
}
