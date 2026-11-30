import Foundation
import XCTest
@testable import AiDEXKit

final class AiDEXActivationLifetimeTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_112_000)
    private var empty: Data { AiDEXLifetimeWritePlan.withCRC(Data([0x21, 1] + Array(repeating: 0, count: 9))) }

    func testFreshActivationPreparesOnceAndNeedsExactReadbackBeforeActivation() throws {
        var session = AiDEXActivationSession(activateNewSensor: true, lifetimeExtraDays: 3)
        XCTAssertEqual(session.receiveClock(empty, now: now), .prepareLifetime)
        XCTAssertNil(session.attemptedAt)
        let info = try XCTUnwrap(AiDEXLifetimeDeviceInfo(response: AiDEXLifetimeWritePlan.withCRC(
            Data([0x10, 1, 0, 0x80, 1, 7, 1, 3, 15, 0] + Array("GX-01S".utf8) + [0, 0]))))
        let original = Data([1, 5, 0, 0, 0x80, 0xC6, 0x13, 0] + Array(repeating: 0x55, count: 160))
        let plan = try XCTUnwrap(AiDEXLifetimeWritePlan(original: original, deviceInfo: info, targetDays: 18, maximumWriteLength: 185))
        XCTAssertFalse(session.confirmLifetimePreparation(plan: plan, readback: original, clock: empty, allAcknowledged: true))
        XCTAssertFalse(session.confirmLifetimePreparation(plan: plan, readback: plan.candidate, clock: empty, allAcknowledged: false))
        XCTAssertTrue(session.confirmLifetimePreparation(plan: plan, readback: plan.candidate, clock: empty, allAcknowledged: true))
        XCTAssertEqual(session.receiveClock(empty, now: now + 20), .activate(now + 20))
        XCTAssertEqual(session.receiveClock(empty, now: now + 21), .awaitingConfirmation)
    }

    func testOrdinaryConnectionDisabledPreferenceAndInterruptedPreparationNeverWrite() {
        var normal = AiDEXActivationSession(lifetimeExtraDays: 3)
        XCTAssertEqual(normal.receiveClock(empty, now: now), .activationRequired)
        var disabled = AiDEXActivationSession(activateNewSensor: true)
        XCTAssertEqual(disabled.receiveClock(empty, now: now), .activate(now))
        var interrupted = AiDEXActivationSession(activateNewSensor: true, lifetimeExtraDays: 3, lifetimePreparationStarted: true)
        XCTAssertEqual(interrupted.receiveClock(empty, now: now), .reject)
        var disabledAfterInterruption = AiDEXActivationSession(activateNewSensor: true, lifetimePreparationStarted: true)
        XCTAssertEqual(disabledAfterInterruption.receiveClock(empty, now: now), .reject)
        let active = AiDEXLifetimeWritePlan.withCRC(Data([0x21, 1, 0xEA, 0x07, 12, 1, 8, 0, 0, 0, 0]))
        XCTAssertEqual(interrupted.receiveClock(active, now: now), .attach(now))
    }

    func testPreferenceSurvivesReloadAndDoesNotEnableItself() throws {
        let name = "AiDEXActivationLifetimeTests-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        XCTAssertEqual(AiDEXActivationLifetimePreference.extraDays(in: defaults), 0)
        defaults.set(4, forKey: AiDEXActivationLifetimePreference.daysKey)
        XCTAssertEqual(AiDEXActivationLifetimePreference.extraDays(in: defaults), 0)
        defaults.set(true, forKey: AiDEXActivationLifetimePreference.enabledKey)
        XCTAssertEqual(AiDEXActivationLifetimePreference.extraDays(in: try XCTUnwrap(UserDefaults(suiteName: name))), 4)
        defaults.set(false, forKey: AiDEXActivationLifetimePreference.enabledKey)
        XCTAssertEqual(AiDEXActivationLifetimePreference.extraDays(in: defaults), 0)
        XCTAssertEqual(defaults.integer(forKey: AiDEXActivationLifetimePreference.daysKey), 4)
    }

    func testRecentReadingsUseActualMinutesAndBoundHistory() {
        var history = AiDEXRecentReadings()
        history.append(date: now, glucoseMgdL: 90)
        history.append(date: now, glucoseMgdL: 100) // repeated minute does not invent another row
        history.append(date: now + 60, glucoseMgdL: 108)
        XCTAssertEqual(history.samples.count, 2)
        XCTAssertEqual(history.samples.first?.rateMgdLPerMinute, 18)
        history.append(date: now + 600, glucoseMgdL: 120)
        XCTAssertNil(history.samples.first?.rateMgdLPerMinute) // missing minutes stay missing
        history.append(date: now - 60, glucoseMgdL: 80)
        XCTAssertEqual(history.samples.count, 3)
        for i in 11...100 { history.append(date: now + Double(i * 60), glucoseMgdL: 120) }
        XCTAssertEqual(history.samples.count, 60)
        XCTAssertEqual(history.samples.first?.date, now + 6000)
        history.append(date: now + 6060, glucoseMgdL: .nan)
        XCTAssertEqual(history.samples.count, 60)
    }
}
