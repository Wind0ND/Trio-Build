import XCTest
@testable import SibionicsCore

/// The 22-day maintenance reset for SIBIONICS2: when the reminder appears, when
/// a reset may go out, and the forced reset at the end of the expected lifetime.
///
/// Every case uses a synthetic start and a clock passed in explicitly, so no
/// test depends on the wall clock.
final class SibionicsResetPolicyTests: XCTestCase {
    private static let day: TimeInterval = 24 * 60 * 60
    private static let hour: TimeInterval = 60 * 60
    private static let start = Date(timeIntervalSince1970: 1_760_000_000)

    private func evaluate(
        after interval: TimeInterval,
        autoResetDays: Int = SibionicsResetPolicy.enabledDays,
        postponedUntil: Date? = nil,
        lastReminderAt: Date? = nil,
        glucoseMgdl: Float = 120,
        rateMgdlPerMin: Float = 0,
        start: Date = SibionicsResetPolicyTests.start
    ) -> SibionicsResetPolicy.Decision {
        SibionicsResetPolicy.evaluate(
            now: start.addingTimeInterval(interval),
            start: start,
            autoResetDays: autoResetDays,
            postponedUntil: postponedUntil,
            lastReminderAt: lastReminderAt,
            glucoseMgdl: glucoseMgdl,
            rateMgdlPerMin: rateMgdlPerMin
        )
    }

    private func at(_ interval: TimeInterval) -> Date {
        Self.start.addingTimeInterval(interval)
    }

    // MARK: - Days

    func testDaysAreClampedToTwentyTwo() {
        XCTAssertEqual(SibionicsResetPolicy.enabledDays, 22)

        XCTAssertEqual(
            SibionicsResetPolicy.normalizedDays(
                variant: .sibionics2,
                persistedDays: 50,
                hasPersistedSetting: true
            ),
            SibionicsResetPolicy.disabledDays,
            "a value outside 1...22 is not turned into an enabled reset"
        )
        XCTAssertEqual(
            SibionicsResetPolicy.normalizedDays(
                variant: .sibionics2,
                persistedDays: -3,
                hasPersistedSetting: true
            ),
            SibionicsResetPolicy.disabledDays
        )
        XCTAssertEqual(
            SibionicsResetPolicy.normalizedDays(
                variant: .sibionics2,
                persistedDays: 14,
                hasPersistedSetting: true
            ),
            14,
            "a persisted value inside the allowed range is kept"
        )
        XCTAssertEqual(
            SibionicsResetPolicy.normalizedDays(
                variant: .sibionics2,
                persistedDays: 22,
                hasPersistedSetting: true
            ),
            22
        )
        XCTAssertEqual(
            SibionicsResetPolicy.normalizedDays(
                variant: .sibionics2,
                persistedDays: 0,
                hasPersistedSetting: true
            ),
            SibionicsResetPolicy.disabledDays,
            "0 is not the disabled sentinel and still must not enable the reset"
        )
        XCTAssertEqual(
            SibionicsResetPolicy.normalizedDays(
                variant: .sibionics2,
                persistedDays: 50,
                hasPersistedSetting: false
            ),
            SibionicsResetPolicy.disabledDays,
            "no persisted setting leaves the reset off"
        )
        XCTAssertEqual(SibionicsResetPolicy.defaultDays, SibionicsResetPolicy.disabledDays)
    }

    func testDisabledSentinelIsThreeHundred() {
        XCTAssertEqual(SibionicsResetPolicy.disabledDays, 300)
        XCTAssertFalse(SibionicsResetPolicy.isEnabled(SibionicsResetPolicy.disabledDays))
    }

    func testPersistedThreeHundredStaysDisabled() {
        let days = SibionicsResetPolicy.normalizedDays(
            variant: .sibionics2,
            persistedDays: 300,
            hasPersistedSetting: true
        )
        XCTAssertEqual(days, SibionicsResetPolicy.disabledDays)
        XCTAssertFalse(SibionicsResetPolicy.isEnabled(days))
    }

    func testDisabledForNonSibionics2Variants() {
        for variant in SibionicsVariant.allCases where variant != .sibionics2 {
            XCTAssertEqual(
                SibionicsResetPolicy.normalizedDays(
                    variant: variant,
                    persistedDays: 22,
                    hasPersistedSetting: true
                ),
                SibionicsResetPolicy.disabledDays,
                "\(variant) has no reset path"
            )
            XCTAssertEqual(
                SibionicsResetPolicy.normalizedDays(
                    variant: variant,
                    persistedDays: SibionicsResetPolicy.disabledDays,
                    hasPersistedSetting: false
                ),
                SibionicsResetPolicy.disabledDays,
                "\(variant) has no reset path even without a persisted setting"
            )
        }
        XCTAssertEqual(
            SibionicsResetPolicy.normalizedDays(
                variant: .sibionics2,
                persistedDays: 22,
                hasPersistedSetting: true
            ),
            22
        )
    }

    func testIsEnabledRange() {
        XCTAssertFalse(SibionicsResetPolicy.isEnabled(0))
        XCTAssertTrue(SibionicsResetPolicy.isEnabled(1))
        XCTAssertTrue(SibionicsResetPolicy.isEnabled(22))
        XCTAssertFalse(SibionicsResetPolicy.isEnabled(23))
        XCTAssertFalse(SibionicsResetPolicy.isEnabled(-1))
    }

    // MARK: - Window

    func testNotDueBeforeWindow() {
        let window = Self.day * 22 - Self.hour * 4

        let before = evaluate(after: window - 1)
        XCTAssertFalse(before.showReminder)
        XCTAssertFalse(before.resetNow)
        XCTAssertFalse(before.forced)

        let early = evaluate(after: Self.day * 21)
        XCTAssertFalse(early.showReminder)
        XCTAssertFalse(early.resetNow)
    }

    func testReminderBeforeDue() {
        let window = Self.day * 22 - Self.hour * 4
        let decision = evaluate(after: window)

        XCTAssertTrue(decision.showReminder, "the reminder opens four hours before the due date")
        XCTAssertTrue(decision.resetNow, "the reset window is already open")
        XCTAssertFalse(decision.forced)
    }

    func testResetDueAtTwentyTwoDays() {
        XCTAssertEqual(
            SibionicsResetPolicy.dueAt(
                start: Self.start,
                autoResetDays: SibionicsResetPolicy.enabledDays
            ),
            at(Self.day * 22)
        )

        let justBefore = evaluate(after: Self.day * 22 - 1)
        XCTAssertTrue(justBefore.resetNow)
        XCTAssertFalse(justBefore.forced)

        let due = evaluate(after: Self.day * 22)
        XCTAssertTrue(due.showReminder)
        XCTAssertTrue(due.resetNow)
        XCTAssertFalse(due.forced)

        let justAfter = evaluate(after: Self.day * 22 + 1)
        XCTAssertTrue(justAfter.resetNow)
        XCTAssertFalse(justAfter.forced)
    }

    func testDisabledDaysNeverResetInsideTheLifetime() {
        let dayTwentyTwo = evaluate(after: Self.day * 22, autoResetDays: SibionicsResetPolicy.disabledDays)
        XCTAssertFalse(dayTwentyTwo.resetNow)

        let late = evaluate(
            after: Self.day * 22 + Self.hour * 19,
            autoResetDays: SibionicsResetPolicy.disabledDays
        )
        XCTAssertFalse(late.resetNow)
        XCTAssertFalse(late.forced)
    }

    func testNonSibionics2VariantsNeverReset() {
        for variant in SibionicsVariant.allCases where variant != .sibionics2 {
            let days = SibionicsResetPolicy.normalizedDays(
                variant: variant,
                persistedDays: 22,
                hasPersistedSetting: true
            )
            for offset in [Self.day * 21, Self.day * 22, Self.day * 22 + Self.hour * 19] {
                let decision = evaluate(after: offset, autoResetDays: days)
                XCTAssertFalse(decision.resetNow, "\(variant) must not reset at \(offset)")
                XCTAssertFalse(decision.forced, "\(variant) must not be forced at \(offset)")
            }
        }
    }

    /// The window is what a UI keeps visible while `showReminder` only fires the
    /// event once per postpone.
    func testReminderWindowStaysOpenBetweenEvents() {
        let window = Self.day * 22 - Self.hour * 4
        let postponed = at(window + Self.hour * 2)

        XCTAssertFalse(SibionicsResetPolicy.isReminderWindowOpen(
            now: at(window - 1),
            start: Self.start,
            autoResetDays: SibionicsResetPolicy.enabledDays,
            postponedUntil: nil
        ))
        XCTAssertTrue(SibionicsResetPolicy.isReminderWindowOpen(
            now: at(window),
            start: Self.start,
            autoResetDays: SibionicsResetPolicy.enabledDays,
            postponedUntil: nil
        ))
        XCTAssertTrue(
            SibionicsResetPolicy.isReminderWindowOpen(
                now: at(window + Self.hour),
                start: Self.start,
                autoResetDays: SibionicsResetPolicy.enabledDays,
                postponedUntil: nil
            ),
            "the window outlives the throttled event"
        )
        XCTAssertFalse(SibionicsResetPolicy.isReminderWindowOpen(
            now: at(window + Self.hour),
            start: Self.start,
            autoResetDays: SibionicsResetPolicy.enabledDays,
            postponedUntil: postponed
        ))
    }

    // MARK: - Hard deadline

    func testHardDeadlineIsExpectedLifetimeMinusGuard() {
        XCTAssertEqual(
            SibionicsResetPolicy.hardDeadline(start: Self.start),
            at(SibionicsVariant.sibionics2.expectedLifetime - Self.hour * 4)
        )

        let deadline = at(Self.day * 23 - Self.hour * 4)
        let justBeforeDeadline = SibionicsResetPolicy.evaluate(
            now: deadline.addingTimeInterval(-1),
            start: Self.start,
            autoResetDays: SibionicsResetPolicy.enabledDays,
            postponedUntil: nil,
            lastReminderAt: nil,
            glucoseMgdl: 300,
            rateMgdlPerMin: 5
        )
        XCTAssertFalse(justBeforeDeadline.forced)
        XCTAssertFalse(justBeforeDeadline.resetNow, "the comfort gate still applies before the deadline")

        let forced = SibionicsResetPolicy.evaluate(
            now: deadline,
            start: Self.start,
            autoResetDays: SibionicsResetPolicy.enabledDays,
            postponedUntil: deadline.addingTimeInterval(Self.hour * 2),
            lastReminderAt: deadline,
            glucoseMgdl: 300,
            rateMgdlPerMin: 5
        )
        XCTAssertTrue(forced.forced, "the deadline overrides postponement and the comfort gate")
        XCTAssertTrue(forced.resetNow)
        XCTAssertFalse(forced.showReminder)
    }

    // MARK: - Comfort gate

    func testComfortGateBlocksResetDuringFastRise() {
        let due = Self.day * 22

        let rising = evaluate(after: due, rateMgdlPerMin: 3)
        XCTAssertFalse(rising.resetNow)
        XCTAssertTrue(rising.showReminder, "a blocked reset still reminds")

        XCTAssertFalse(evaluate(after: due, rateMgdlPerMin: -3).resetNow)
        XCTAssertFalse(evaluate(after: due, glucoseMgdl: 79).resetNow)
        XCTAssertFalse(evaluate(after: due, glucoseMgdl: 181).resetNow)
        XCTAssertFalse(evaluate(after: due, glucoseMgdl: .nan).resetNow)
        XCTAssertFalse(evaluate(after: due, rateMgdlPerMin: .infinity).resetNow)

        XCTAssertTrue(evaluate(after: due, glucoseMgdl: 80, rateMgdlPerMin: 2).resetNow)
        XCTAssertTrue(evaluate(after: due, glucoseMgdl: 180, rateMgdlPerMin: -2).resetNow)
    }

    // MARK: - Postponement and reminder throttling

    func testPostponedResetIsNotDueBeforePostponement() {
        let due = Self.day * 22
        let postponedUntil = at(due + Self.hour * 2)

        let postponed = evaluate(
            after: due,
            postponedUntil: postponedUntil,
            lastReminderAt: at(due - Self.hour)
        )
        XCTAssertFalse(postponed.showReminder)
        XCTAssertFalse(postponed.resetNow)
        XCTAssertFalse(postponed.forced)

        let stillPostponed = evaluate(
            after: due + Self.hour * 2 - 1,
            postponedUntil: postponedUntil
        )
        XCTAssertFalse(stillPostponed.resetNow)

        let resumed = evaluate(
            after: due + Self.hour * 2,
            postponedUntil: postponedUntil,
            lastReminderAt: at(due - Self.hour)
        )
        XCTAssertTrue(resumed.resetNow)
        XCTAssertTrue(resumed.showReminder)
    }

    func testReminderIsNotRepeatedWithinLeadWindow() {
        let window = Self.day * 22 - Self.hour * 4

        XCTAssertTrue(
            evaluate(after: window).showReminder,
            "the first reminder appears when the window opens"
        )

        let suppressed = evaluate(
            after: window + Self.hour,
            lastReminderAt: at(window)
        )
        XCTAssertFalse(suppressed.showReminder)

        XCTAssertFalse(
            evaluate(
                after: window + SibionicsResetPolicy.postpone - 1,
                lastReminderAt: at(window)
            ).showReminder
        )

        XCTAssertTrue(
            evaluate(
                after: window + SibionicsResetPolicy.postpone,
                lastReminderAt: at(window)
            ).showReminder,
            "the reminder repeats only after the postpone interval"
        )
    }

    // MARK: - Invalid start

    func testUnsetOrFutureStartDecidesNothing() {
        let unset = SibionicsResetPolicy.evaluate(
            now: Date(timeIntervalSince1970: 1_760_000_000),
            start: Date(timeIntervalSince1970: 0),
            autoResetDays: SibionicsResetPolicy.enabledDays,
            postponedUntil: nil,
            lastReminderAt: nil,
            glucoseMgdl: 120,
            rateMgdlPerMin: 0
        )
        XCTAssertEqual(unset, SibionicsResetPolicy.Decision())

        let futureStart = evaluate(after: -1)
        XCTAssertEqual(futureStart, SibionicsResetPolicy.Decision())
    }
}
