import XCTest
@testable import SibionicsCore

/// Session identity: when a session started, when its index restarted, and
/// whether history has to be downloaded again from the first minute.
///
/// Times are synthetic epoch seconds. `oldStart` is the start of a long-running
/// session; `defaultCursor` is the next index the driver would request, so the
/// last record it holds is `defaultCursor - 1`.
final class SibionicsSessionPolicyTests: XCTestCase {
    func testOnlyRecentNonFutureSensorTimestampsArePublishable() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        XCTAssertTrue(SibionicsSessionPolicy.isPublishableTimestamp(now, now: now, maximumAge: 900))
        XCTAssertTrue(SibionicsSessionPolicy.isPublishableTimestamp(now.addingTimeInterval(-900), now: now, maximumAge: 900))
        XCTAssertFalse(SibionicsSessionPolicy.isPublishableTimestamp(now.addingTimeInterval(-901), now: now, maximumAge: 900))
        XCTAssertFalse(SibionicsSessionPolicy.isPublishableTimestamp(now.addingTimeInterval(1), now: now, maximumAge: 900))
    }

    private static let minute: TimeInterval = 60
    private static let oldStart = Date(timeIntervalSince1970: 1_757_000_000)
    private static let defaultCursor = 26_000

    private static var defaultNow: Date {
        oldStart.addingTimeInterval(Double(defaultCursor) * minute)
    }

    private func sample(
        _ index: Int,
        _ eventTime: Date,
        live: Bool = false
    ) -> SibionicsSessionPolicy.Sample {
        SibionicsSessionPolicy.Sample(index: index, eventTime: eventTime, live: live)
    }

    private func restartedAt(
        _ samples: [SibionicsSessionPolicy.Sample],
        knownStart: Date? = SibionicsSessionPolicyTests.oldStart,
        cursor: Int = SibionicsSessionPolicyTests.defaultCursor,
        lastSeen: Date? = nil,
        isRehydrating: Bool = false,
        now: Date? = nil
    ) -> Date? {
        SibionicsSessionPolicy.restartedSessionStart(
            samples: samples,
            knownStart: knownStart,
            lastSeen: lastSeen,
            previousNextIndex: cursor,
            isRehydrating: isRehydrating,
            now: now ?? SibionicsSessionPolicyTests.defaultNow
        )
    }

    // MARK: - Reset cases (iglucco/Tests/SiBionicsResetDetectionTests.swift)

    func testDetectsReset_whenIndexRegressedFrom32kTo48() {
        let cursor = 32_364
        let lastSeen = Self.oldStart.addingTimeInterval(Double(cursor - 1) * Self.minute)
        let newStart = lastSeen.addingTimeInterval(2 * Self.minute)
        let event = newStart.addingTimeInterval(48 * Self.minute)

        XCTAssertEqual(
            restartedAt([sample(48, event)], cursor: cursor, lastSeen: lastSeen, now: event),
            newStart
        )
    }

    func testNoFalsePositive_onNormalIncrement() {
        let cursor = 32_364
        let lastSeen = Self.oldStart.addingTimeInterval(Double(cursor - 1) * Self.minute)
        let event = Self.oldStart.addingTimeInterval(Double(cursor) * Self.minute)

        XCTAssertNil(restartedAt([sample(cursor, event)], cursor: cursor, lastSeen: lastSeen, now: event))
        XCTAssertNil(restartedAt([sample(cursor + 1, event)], cursor: cursor, lastSeen: lastSeen, now: event))
    }

    /// iglucco's old path called any index under 10 a reset (`5 -> 6`). The
    /// ported policy removed that absolute rule: a low index proves a restart
    /// only when it is a live `idx <= 1`, and a fresh sensor's start is derived
    /// by rebasing its native window instead.
    func testDetectsReset_absoluteLowIndex_oldPath() {
        let event = Self.oldStart.addingTimeInterval(6 * Self.minute)

        XCTAssertNil(restartedAt([sample(6, event)], cursor: 6, lastSeen: event, now: event))
        XCTAssertTrue(
            SibionicsSessionPolicy.isConfirmedIndexRestart(
                index: 1,
                previousNextIndex: 5,
                isCurrentReading: true,
                isRehydrating: false
            )
        )
        XCTAssertTrue(SibionicsSessionPolicy.shouldRebaseNativeWindow(hadStartTime: false, index: 6))
    }

    /// A first-ever connect has no tracked session to restart. Its start is
    /// derived from the first sample, so the policy reports no restart.
    func testDetectsReset_firstEverConnect() {
        let event = Self.oldStart.addingTimeInterval(Self.minute)

        XCTAssertNil(restartedAt([sample(1, event)], knownStart: nil, cursor: 0, now: event))
        XCTAssertEqual(SibionicsSessionPolicy.impliedStart(index: 1, eventTime: event), Self.oldStart)
    }

    func testNoFalsePositive_lowLastKnownIndex_moderateIncrement() {
        let cursor = 15
        let lastSeen = Self.oldStart.addingTimeInterval(Double(cursor - 1) * Self.minute)
        let event = Self.oldStart.addingTimeInterval(25 * Self.minute)

        XCTAssertNil(restartedAt([sample(25, event)], cursor: cursor, lastSeen: lastSeen, now: event))
    }

    func testDetectsReset_moderateRegression() {
        let cursor = 150
        let lastSeen = Self.oldStart.addingTimeInterval(Double(cursor - 1) * Self.minute)
        let newStart = lastSeen.addingTimeInterval(2 * Self.minute)
        let event = newStart.addingTimeInterval(55 * Self.minute)

        XCTAssertEqual(
            restartedAt([sample(55, event)], cursor: cursor, lastSeen: lastSeen, now: event),
            newStart
        )
    }

    // MARK: - History restart

    func testIndexRestartTriggersHistoryDownloadFromStart() {
        let now = Self.defaultNow

        XCTAssertTrue(
            SibionicsSessionPolicy.shouldDownloadRestartedSessionFromStart(
                samples: [sample(1024, now, live: true)]
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldDownloadRestartedSessionFromStart(
                samples: [sample(1, now, live: true)]
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldDownloadRestartedSessionFromStart(
                samples: (0 ..< 1000).map { sample($0, now.addingTimeInterval(Double($0) * Self.minute)) }
            )
        )
        XCTAssertFalse(SibionicsSessionPolicy.shouldDownloadRestartedSessionFromStart(samples: []))
    }

    // MARK: - Plausibility of a session start

    func testFutureSessionStartIsRejectedAndKept() {
        let now = Self.defaultNow
        let latest = now.addingTimeInterval(5 * Self.minute)
        let beyond = now.addingTimeInterval(5 * Self.minute + 1)

        // More than five minutes ahead is an unset clock: no evidence, and the
        // start is not moved back to the boundary.
        XCTAssertNil(
            restartedAt([sample(1, beyond.addingTimeInterval(Self.minute))], lastSeen: now, now: now)
        )
        // The boundary itself is still a usable start.
        XCTAssertEqual(
            restartedAt([sample(1, latest.addingTimeInterval(Self.minute))], lastSeen: now, now: now),
            latest
        )
        // A start before 2000 is a clock that never synced.
        XCTAssertNil(
            restartedAt(
                [sample(5, Date(timeIntervalSince1970: 946_000_000))],
                lastSeen: now,
                now: now
            )
        )
    }

    func testSessionShiftUnderOneHourIsNotANewSession() {
        // A full wear drifts a minute or two.
        let drift = Self.oldStart.addingTimeInterval(4 * Self.minute)
        let drifted = (1 ... 50).map {
            sample($0, drift.addingTimeInterval(Double($0) * Self.minute))
        }
        XCTAssertNil(restartedAt(drifted))

        // Isolate the one-hour rule near a session start: a 30-minute shift
        // passes every other gate but is still the same session.
        let lastSeen = Self.oldStart.addingTimeInterval(59 * Self.minute)
        let thirtyMinutes = Self.oldStart.addingTimeInterval(31 * Self.minute)
        XCTAssertNil(
            restartedAt([sample(1, thirtyMinutes)], cursor: 60, lastSeen: lastSeen, now: thirtyMinutes)
        )

        // At exactly one hour the shift is a new session.
        let oneHour = Self.oldStart.addingTimeInterval(61 * Self.minute)
        XCTAssertEqual(
            restartedAt([sample(1, oneHour)], cursor: 60, lastSeen: lastSeen, now: oneHour),
            Self.oldStart.addingTimeInterval(60 * Self.minute)
        )
    }

    // MARK: - Wire order

    func testSamplesInDescendingOrderBehaveIdentically() {
        let now = Self.defaultNow
        let newStart = now.addingTimeInterval(10 * Self.minute)
        let ascending = (1 ... 6).map {
            sample($0, newStart.addingTimeInterval(Double($0) * Self.minute))
        }
        let decisionTime = newStart.addingTimeInterval(6 * Self.minute)

        // A descending live page (the Chinese family) is the same page.
        XCTAssertEqual(restartedAt(ascending, lastSeen: now, now: decisionTime), newStart)
        XCTAssertEqual(restartedAt(ascending.reversed(), lastSeen: now, now: decisionTime), newStart)
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldDownloadRestartedSessionFromStart(samples: ascending)
        )
        XCTAssertEqual(
            SibionicsSessionPolicy.shouldDownloadRestartedSessionFromStart(samples: ascending.reversed()),
            SibionicsSessionPolicy.shouldDownloadRestartedSessionFromStart(samples: ascending)
        )

        // Two samples that would each prove a *different* start: the page is
        // sorted by index, so the lower index wins regardless of wire order.
        // Here `idx=1` is a live reading whose clock has not synced yet, and
        // `idx=45` is a history record that implies a start five minutes ahead.
        let page = [
            sample(1, Date(timeIntervalSince1970: 0), live: true),
            sample(45, now.addingTimeInterval(50 * Self.minute)),
        ]
        XCTAssertEqual(restartedAt(page, lastSeen: now, now: now), now)
        XCTAssertEqual(restartedAt(page.reversed(), lastSeen: now, now: now), now)

        // A repeated index (a history record and the live record of the same
        // minute) is ordered by event time, not by which one came first.
        let duplicate = [
            sample(7, now.addingTimeInterval(7 * Self.minute)),
            sample(7, now.addingTimeInterval(5 * Self.minute + 7 * Self.minute)),
        ]
        XCTAssertEqual(
            restartedAt(duplicate, lastSeen: now, now: now),
            restartedAt(duplicate.reversed(), lastSeen: now, now: now)
        )
        XCTAssertEqual(restartedAt(duplicate, lastSeen: now, now: now), now)

        // The tracked session is also order-independent: no decision here may
        // read "the last sample is the newest".
        let tracked = (100 ... 1100).map {
            sample($0, Self.oldStart.addingTimeInterval(Double($0) * Self.minute))
        }
        XCTAssertNil(restartedAt(tracked, now: now.addingTimeInterval(2 * Self.minute)))
        XCTAssertNil(restartedAt(tracked.reversed(), now: now.addingTimeInterval(2 * Self.minute)))
    }

    // MARK: - The evidence behind the rules

    /// 2026-09-24 20:04 capture: a stale cursor answered with the current
    /// record (`idx=1024` against cursor 23437) proves the session restarted.
    func testStaleCursorAnsweredByCurrentRecordIsARestart() {
        let cursor = 23_437
        let lastSeen = Self.oldStart.addingTimeInterval(Double(cursor - 1) * Self.minute)
        let newStart = lastSeen.addingTimeInterval(2 * Self.minute)
        let event = newStart.addingTimeInterval(1024 * Self.minute)

        XCTAssertEqual(
            restartedAt([sample(1024, event, live: true)], cursor: cursor, lastSeen: lastSeen, now: event),
            newStart
        )
    }

    /// An index the sensor skipped must not make a re-served old sample look
    /// new: the comparison uses the later of the last seen time and the time
    /// the cursor implies.
    func testIndexSkipDoesNotMakeAnOldSampleLookNew() {
        let skip = 90 * Self.minute
        let lastSeen = Self.oldStart.addingTimeInterval(skip + 59 * Self.minute)

        XCTAssertNil(
            restartedAt(
                [sample(45, Self.oldStart.addingTimeInterval(skip + 45 * Self.minute))],
                cursor: 60,
                lastSeen: lastSeen,
                now: lastSeen.addingTimeInterval(2 * Self.minute)
            )
        )

        let newStart = Self.oldStart.addingTimeInterval(skip + 70 * Self.minute)
        XCTAssertEqual(
            restartedAt(
                [sample(3, newStart.addingTimeInterval(3 * Self.minute))],
                cursor: 60,
                lastSeen: lastSeen,
                now: newStart.addingTimeInterval(4 * Self.minute)
            ),
            newStart
        )
    }

    func testReplayedOldSessionPagesAreNotARestart() {
        let page = (1 ... 1000).map {
            sample($0, Self.oldStart.addingTimeInterval(Double($0) * Self.minute))
        }

        XCTAssertNil(restartedAt(page, now: Self.defaultNow.addingTimeInterval(2 * Self.minute)))
    }

    func testReplayDuringRehydrationStillDetectsRestart() {
        let now = Self.defaultNow
        let newStart = now.addingTimeInterval(10 * Self.minute)
        let page = (1 ... 5).map {
            sample($0, newStart.addingTimeInterval(Double($0) * Self.minute))
        }

        XCTAssertEqual(
            restartedAt(
                page,
                lastSeen: now.addingTimeInterval(-Self.minute),
                isRehydrating: true,
                now: newStart.addingTimeInterval(6 * Self.minute)
            ),
            newStart
        )
    }

    // MARK: - Index-1 confirmation

    func testIndexOneOnlyConfirmsWhenLiveAndPastTheFirstRecord() {
        XCTAssertTrue(
            SibionicsSessionPolicy.isConfirmedIndexRestart(
                index: 1, previousNextIndex: 421, isCurrentReading: true, isRehydrating: false
            )
        )
        XCTAssertTrue(
            SibionicsSessionPolicy.isConfirmedIndexRestart(
                index: 0, previousNextIndex: 421, isCurrentReading: true, isRehydrating: false
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.isConfirmedIndexRestart(
                index: 1, previousNextIndex: 421, isCurrentReading: false, isRehydrating: false
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.isConfirmedIndexRestart(
                index: 1, previousNextIndex: 421, isCurrentReading: true, isRehydrating: true
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.isConfirmedIndexRestart(
                index: 1, previousNextIndex: 1, isCurrentReading: true, isRehydrating: false
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.isConfirmedIndexRestart(
                index: 2, previousNextIndex: 421, isCurrentReading: true, isRehydrating: false
            )
        )
    }

    // MARK: - Session start

    func testImpliedStartUsesOneMinuteRecords() {
        let event = Date(timeIntervalSince1970: 1_790_000_000)

        XCTAssertEqual(SibionicsSessionPolicy.impliedStart(index: 0, eventTime: event), event)
        XCTAssertEqual(
            SibionicsSessionPolicy.impliedStart(index: 1440, eventTime: event),
            event.addingTimeInterval(-24 * 60 * 60)
        )
    }

    // MARK: - Fresh-pairing fast-forward

    func testEstimatedCurrentIndexAddsElapsedMinutes() {
        let now = Date(timeIntervalSince1970: 1_790_000_000)

        // Two days of wear behind the page.
        XCTAssertEqual(
            SibionicsSessionPolicy.estimatedCurrentIndex(
                newestIndex: 1440,
                newestEventTime: now.addingTimeInterval(-2 * 24 * 60 * 60),
                now: now
            ),
            1440 + 2 * 24 * 60
        )

        // Five minutes behind.
        XCTAssertEqual(
            SibionicsSessionPolicy.estimatedCurrentIndex(
                newestIndex: 100,
                newestEventTime: now.addingTimeInterval(-5 * 60),
                now: now
            ),
            105
        )

        // A page ahead of the clock never moves the index back.
        XCTAssertEqual(
            SibionicsSessionPolicy.estimatedCurrentIndex(
                newestIndex: 100,
                newestEventTime: now.addingTimeInterval(10 * 60),
                now: now
            ),
            100
        )
    }

    func testStaleBackfillWindowIsThirtyMinutes() {
        let now = Date(timeIntervalSince1970: 1_790_000_000)
        let window = SibionicsSessionPolicy.backfillFreshnessWindow
        XCTAssertEqual(window, 30 * 60)

        XCTAssertFalse(SibionicsSessionPolicy.isStaleBackfill(eventTime: now, now: now))
        XCTAssertFalse(
            SibionicsSessionPolicy.isStaleBackfill(
                eventTime: now.addingTimeInterval(-window),
                now: now
            )
        )
        XCTAssertTrue(
            SibionicsSessionPolicy.isStaleBackfill(
                eventTime: now.addingTimeInterval(-window - 1),
                now: now
            )
        )
    }

    // MARK: - The remaining ported rules

    func testRebaseOnlyBeforeAStartExists() {
        XCTAssertTrue(SibionicsSessionPolicy.shouldRebaseNativeWindow(hadStartTime: false, index: 1))
        XCTAssertFalse(SibionicsSessionPolicy.shouldRebaseNativeWindow(hadStartTime: true, index: 1))
        XCTAssertTrue(SibionicsSessionPolicy.shouldRebaseNativeWindow(hadStartTime: false, index: 42))
        XCTAssertFalse(SibionicsSessionPolicy.shouldRebaseNativeWindow(hadStartTime: false, index: -1))
    }

    func testSetupTimeoutOnlyRecoversAnActivePendingStage() {
        XCTAssertTrue(
            SibionicsSessionPolicy.shouldRecoverSetupTimeout(
                isPending: true, isStopped: false, isPaused: false
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldRecoverSetupTimeout(
                isPending: false, isStopped: false, isPaused: false
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldRecoverSetupTimeout(
                isPending: true, isStopped: true, isPaused: false
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldRecoverSetupTimeout(
                isPending: true, isStopped: false, isPaused: true
            )
        )
    }

    func testConnectCallbackDeadlineStartsAfterRequestedDelay() {
        XCTAssertEqual(
            SibionicsSessionPolicy.connectCallbackTimeoutDelay(
                requestedDelay: 5, callbackTimeout: 20
            ),
            25
        )
        XCTAssertEqual(
            SibionicsSessionPolicy.connectCallbackTimeoutDelay(
                requestedDelay: -1, callbackTimeout: 20
            ),
            20
        )
    }

    func testDeferralCapAndStallBoundaries() {
        XCTAssertTrue(
            SibionicsSessionPolicy.shouldDeferRebuildForHistoryTransfer(
                historyTransferActive: true,
                isRehydrating: false,
                deferredFor: 30,
                maxDeferral: 120
            )
        )
        XCTAssertTrue(
            SibionicsSessionPolicy.shouldDeferRebuildForHistoryTransfer(
                historyTransferActive: false,
                isRehydrating: true,
                deferredFor: 0,
                maxDeferral: 120
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldDeferRebuildForHistoryTransfer(
                historyTransferActive: false,
                isRehydrating: false,
                deferredFor: 0,
                maxDeferral: 120
            )
        )
        XCTAssertTrue(
            SibionicsSessionPolicy.shouldDeferRebuildForHistoryTransfer(
                historyTransferActive: true,
                isRehydrating: true,
                deferredFor: 120,
                maxDeferral: 120
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldDeferRebuildForHistoryTransfer(
                historyTransferActive: true,
                isRehydrating: true,
                deferredFor: 120.001,
                maxDeferral: 120
            )
        )
        XCTAssertTrue(
            SibionicsSessionPolicy.shouldDeferRebuildForHistoryTransfer(
                historyTransferActive: true,
                isRehydrating: false,
                deferredFor: 122,
                maxDeferral: 900,
                sinceLastPage: 3,
                stall: 30
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldDeferRebuildForHistoryTransfer(
                historyTransferActive: true,
                isRehydrating: false,
                deferredFor: 40,
                maxDeferral: 900,
                sinceLastPage: 31,
                stall: 30
            )
        )
    }

    func testUnrequestedPageAttempts() {
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldAbandonExactStateForUnrequestedPages(
                consecutiveUnrequestedConnections: 1, maxAttempts: 3
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldAbandonExactStateForUnrequestedPages(
                consecutiveUnrequestedConnections: 2, maxAttempts: 3
            )
        )
        XCTAssertTrue(
            SibionicsSessionPolicy.shouldAbandonExactStateForUnrequestedPages(
                consecutiveUnrequestedConnections: 3, maxAttempts: 3
            )
        )
    }

    func testDataRequestIndexAlternatesAndIgnoresGapsPastTheCursor() {
        XCTAssertEqual(
            SibionicsSessionPolicy.dataRequestIndex(
                lastIndex: 5558, journalGapIndex: -1, backfillTurn: true
            ),
            5558
        )
        XCTAssertEqual(
            SibionicsSessionPolicy.dataRequestIndex(
                lastIndex: 5558, journalGapIndex: -1, backfillTurn: false
            ),
            5558
        )
        XCTAssertEqual(
            SibionicsSessionPolicy.dataRequestIndex(
                lastIndex: 23_010, journalGapIndex: 1, backfillTurn: true
            ),
            1
        )
        XCTAssertEqual(
            SibionicsSessionPolicy.dataRequestIndex(
                lastIndex: 23_010, journalGapIndex: 1, backfillTurn: false
            ),
            23_010
        )
        XCTAssertEqual(
            SibionicsSessionPolicy.dataRequestIndex(
                lastIndex: 100, journalGapIndex: 100, backfillTurn: true
            ),
            100
        )
        XCTAssertEqual(
            SibionicsSessionPolicy.dataRequestIndex(
                lastIndex: 100, journalGapIndex: 400, backfillTurn: true
            ),
            100
        )
        XCTAssertEqual(
            SibionicsSessionPolicy.dataRequestIndex(
                lastIndex: 0, journalGapIndex: -1, backfillTurn: true
            ),
            0
        )
        XCTAssertEqual(
            SibionicsSessionPolicy.dataRequestIndex(
                lastIndex: -5, journalGapIndex: -1, backfillTurn: true
            ),
            0
        )
    }

    func testAdvertisementRecoveryGuards() {
        XCTAssertTrue(
            SibionicsSessionPolicy.shouldUseAdvertisementRecovery(
                failedDuringConnect: true,
                isStopped: false,
                isPaused: false,
                hasKnownAddress: true,
                recoveryAlreadyActive: false
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldUseAdvertisementRecovery(
                failedDuringConnect: false,
                isStopped: false,
                isPaused: false,
                hasKnownAddress: true,
                recoveryAlreadyActive: false
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldUseAdvertisementRecovery(
                failedDuringConnect: true,
                isStopped: true,
                isPaused: false,
                hasKnownAddress: true,
                recoveryAlreadyActive: false
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldUseAdvertisementRecovery(
                failedDuringConnect: true,
                isStopped: false,
                isPaused: false,
                hasKnownAddress: false,
                recoveryAlreadyActive: false
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldUseAdvertisementRecovery(
                failedDuringConnect: true,
                isStopped: false,
                isPaused: false,
                hasKnownAddress: true,
                recoveryAlreadyActive: true
            )
        )
    }

    // MARK: - History progress

    func testHistoryProgressOnlyWhileRehydratingAndIncomplete() {
        XCTAssertTrue(
            SibionicsSessionPolicy.shouldShowHistoryProgress(
                index: 11, nextIndex: 420, isRehydrating: true
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldShowHistoryProgress(
                index: 11, nextIndex: 420, isRehydrating: false
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldShowHistoryProgress(
                index: 0, nextIndex: 420, isRehydrating: true
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldShowHistoryProgress(
                index: 420, nextIndex: 420, isRehydrating: true
            )
        )
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldShowHistoryProgress(
                index: 500, nextIndex: 420, isRehydrating: true
            )
        )
    }

    func testLiveStreamDoesNotStayLabelledAsPartialHistory() {
        XCTAssertFalse(
            SibionicsSessionPolicy.shouldShowHistoryProgress(
                receivedCount: 11, totalCount: 420, hasReceivedLiveReading: true
            )
        )
        XCTAssertTrue(
            SibionicsSessionPolicy.shouldShowHistoryProgress(
                receivedCount: 11, totalCount: 420, hasReceivedLiveReading: false
            )
        )
    }
}
