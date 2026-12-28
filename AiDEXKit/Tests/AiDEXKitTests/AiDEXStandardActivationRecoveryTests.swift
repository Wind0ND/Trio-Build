import Foundation
import XCTest
@testable import AiDEXKit

final class AiDEXStandardActivationRecoveryTests: XCTestCase {
    func testOnlyUnwrittenPreflightFailureOffersStandardActivation() {
        for stage in [AiDEXLifetimeExperimentStatus.Stage.unsupported, .failed, .interrupted] {
            XCTAssertTrue(AiDEXActivationSession.canUseStandardLifetime(activateNewSensor: true,
                hasClock: false, hasActivationAttempt: false, preparationMayHaveWritten: false, stage: stage))
        }
        for (newSensor, clock, activation, preparation, stage) in [
            (false, false, false, false, AiDEXLifetimeExperimentStatus.Stage.unsupported),
            (true, true, false, false, .unsupported),
            (true, false, true, false, .unsupported),
            (true, false, false, true, .unsupported),
            (true, false, false, false, .writing),
            (true, false, false, false, .idle)
        ] {
            XCTAssertFalse(AiDEXActivationSession.canUseStandardLifetime(activateNewSensor: newSensor,
                hasClock: clock, hasActivationAttempt: activation, preparationMayHaveWritten: preparation, stage: stage))
        }
    }

    func testHistoryMarksOnlyDatesActuallyAcceptedAndPreservesOldArchives() throws {
        let start = Date(timeIntervalSince1970: 1_796_112_000)
        var history = AiDEXRecentReadings()
        for minute in 0..<6 { history.append(date: start.addingTimeInterval(Double(minute * 60)), glucoseMgdL: Double(100 + minute)) }
        XCTAssertTrue(history.markAccepted(dates: [start, start.addingTimeInterval(300)]))
        XCTAssertEqual(history.samples.filter { $0.wasAccepted == true }.map(\.date), [start.addingTimeInterval(300), start])
        XCTAssertFalse(history.markAccepted(dates: [start, start.addingTimeInterval(3600)]))
        let restored = try JSONDecoder().decode([AiDEXRecentReadings.Sample].self, from: JSONEncoder().encode(history.samples))
        XCTAssertEqual(restored, history.samples)
        let old = Data("[{\"date\":0,\"glucoseMgdL\":100}]".utf8)
        XCTAssertNil(try JSONDecoder().decode([AiDEXRecentReadings.Sample].self, from: old).first?.wasAccepted)
    }
}
