import Foundation

/// Pure session-identity decisions: when the tracked session started, when the
/// transmitter's index restarted (here or in another app), and whether history
/// has to be downloaded again from the first minute.
///
/// Ported from `SibionicsSessionPolicy.kt`. Indices are one-minute sensor
/// records (`SibionicsConstants.READING_INTERVAL_MS`), so every time rule is
/// expressed in whole seconds and all clocks are parameters: the policy never
/// reads the current date.
public enum SibionicsSessionPolicy {
    /// Historical source samples still warm/rebuild the pipeline, but stale or
    /// future timestamps cannot become a live glucose value.
    public static func isPublishableTimestamp(_ eventTime: Date, now: Date, maximumAge: TimeInterval) -> Bool {
        let age = now.timeIntervalSince(eventTime)
        return age >= 0 && age <= maximumAge
    }

    /// One incoming sample, as far as session identity is concerned.
    ///
    /// `eventTime` keeps the wire's own event time. `live` marks the current
    /// reading, as opposed to a historical record.
    public struct Sample: Equatable, Sendable {
        public let index: Int
        public let eventTime: Date
        public let live: Bool

        public init(index: Int, eventTime: Date, live: Bool) {
            self.index = index
            self.eventTime = eventTime
            self.live = live
        }
    }

    /// One index is one minute of sensor history.
    public static let readingInterval: TimeInterval = 60

    /// A page whose newest minute is older than this is the wear's backfill, not
    /// a current reading. A fresh pairing asks from index 0 and would otherwise
    /// drain the whole wear before reaching "now".
    public static let backfillFreshnessWindow: TimeInterval = 30 * 60

    /// A session that starts less than this after the known one is not a new
    /// session. Sensor clock drift over a full wear is a minute or two.
    public static let minimumSessionShift: TimeInterval = 60 * 60

    /// Slack between the last sample we saw and a later session's start.
    public static let lastSeenSlack: TimeInterval = 30 * 60

    /// A start later than this is a clock that has not synced, not a session.
    private static let maximumFutureStart: TimeInterval = 5 * 60

    /// 2000-01-01: anything earlier is an unset clock.
    private static let minimumReasonableStart: TimeInterval = 946_684_800

    /// The session start a sample implies: indices are one-minute sensor records.
    public static func impliedStart(index: Int, eventTime: Date) -> Date {
        eventTime.addingTimeInterval(-Double(index) * readingInterval)
    }

    /// Whether a page's newest event time is old enough to be the wear's
    /// backfill rather than a current reading.
    public static func isStaleBackfill(eventTime: Date, now: Date) -> Bool {
        now.timeIntervalSince(eventTime) > backfillFreshnessWindow
    }

    /// The index that corresponds to `now` for a page whose newest record is
    /// `newestIndex` at `newestEventTime`: one index is one minute, so the
    /// elapsed minutes are added. A page at or ahead of `now` contributes
    /// nothing - the input index is the best estimate there is.
    public static func estimatedCurrentIndex(
        newestIndex: Int,
        newestEventTime: Date,
        now: Date
    ) -> Int {
        let elapsed = now.timeIntervalSince(newestEventTime)
        guard elapsed.isFinite, elapsed > 0 else { return newestIndex }
        return newestIndex + Int(elapsed / readingInterval)
    }

    /// Whether a sample is the physical restart a probe is waiting for.
    ///
    /// `previousNextIndex` is the index the driver would have requested, so it
    /// is greater than 1 once the tracked session has a record. A historical
    /// page can re-serve `idx=1` without restarting anything; a current reading
    /// at `idx<=1` cannot belong to a session that is already past its first
    /// record.
    public static func isConfirmedIndexRestart(
        index: Int,
        previousNextIndex: Int,
        isCurrentReading: Bool,
        isRehydrating: Bool
    ) -> Bool {
        !isRehydrating && isCurrentReading && index <= 1 && previousNextIndex > 1
    }

    /// The start of a new sensor session that `samples` prove, or nil when they
    /// are consistent with the session the driver already tracks.
    ///
    /// A reset - ours or another app's - restarts the transmitter's index. Asked
    /// for the old cursor, a restarted sensor answers with its current record
    /// (`idx=1024` against cursor 23437 in the 2026-09-24 20:04 capture), so a
    /// restart is recognised by where a sample places its session's start:
    /// - a live `idx<=1` (the only rule 1.2.1 had);
    /// - a sample behind the cursor whose session began no earlier than the last
    ///   sample already held. A sample of the tracked session cannot do that: it
    ///   was recorded before that last sample, so its index would have to be under
    ///   half an hour.
    ///
    /// The last sample's time is the later of `lastSeen` and what the cursor
    /// implies, so an index the sensor skipped cannot make an old sample look new.
    /// A nil `knownStart` (never seen a sample) leaves only the live-index rule.
    ///
    /// Samples may arrive in any order, including a descending live page; the
    /// decision is made on the page sorted by index, never on wire order. A page
    /// that repeats an index (a history record and the live record of the same
    /// minute) is ordered by event time as well, so the choice of start is the
    /// same whichever order the page arrived in.
    ///
    /// - Parameters:
    ///   - knownStart: the tracked session's start, nil when none is known.
    ///   - lastSeen: the event time of the last reading already held, nil when
    ///     there is none.
    ///   - previousNextIndex: the next index the driver would request
    ///     (`knownCursor` in Kotlin).
    ///   - isRehydrating: the algorithm is replaying a transfer, so a historical
    ///     `idx=1` is not a probe answer.
    ///   - now: the caller's clock.
    public static func restartedSessionStart(
        samples: [Sample],
        knownStart: Date?,
        lastSeen: Date?,
        previousNextIndex: Int,
        isRehydrating: Bool,
        now: Date
    ) -> Date? {
        for sample in samples.sorted(by: {
            $0.index != $1.index ? $0.index < $1.index : $0.eventTime < $1.eventTime
        }) {
            if sample.index < 0 { continue }
            if isConfirmedIndexRestart(
                index: sample.index,
                previousNextIndex: previousNextIndex,
                isCurrentReading: sample.live,
                isRehydrating: isRehydrating
            ) {
                return sample.eventTime.timeIntervalSince1970 > 0
                    ? impliedStart(index: sample.index, eventTime: sample.eventTime)
                    : now
            }
            guard sample.eventTime.timeIntervalSince1970 > 0,
                  let knownStart,
                  previousNextIndex > 1
            else { continue }
            if sample.index >= previousNextIndex { continue }

            let implied = impliedStart(index: sample.index, eventTime: sample.eventTime)
            let impliedSeconds = implied.timeIntervalSince1970
            if impliedSeconds > now.timeIntervalSince1970 + maximumFutureStart { continue }
            if impliedSeconds < minimumReasonableStart { continue }
            if implied.timeIntervalSince(knownStart) < minimumSessionShift { continue }

            let cursorImplied = knownStart.addingTimeInterval(
                Double(previousNextIndex - 1) * readingInterval
            )
            let lastHeld = max(lastSeen ?? .distantPast, cursorImplied)
            if implied >= lastHeld.addingTimeInterval(-lastSeenSlack) { return implied }
        }
        return nil
    }

    /// Whether a page that proved a restart must be set aside so the new session
    /// can be downloaded from its first minute, the way a newly added sensor is.
    ///
    /// True when the page starts mid-session: a stale cursor is answered with
    /// the sensor's current record, and processing that on a fresh algorithm
    /// would leave every earlier minute of the session out of history.
    public static func shouldDownloadRestartedSessionFromStart(samples: [Sample]) -> Bool {
        !samples.isEmpty && samples.allSatisfy { $0.index > 1 }
    }

    /// Whether the native algorithm window must be rebased onto this index.
    /// Only before a start time exists, so a new reset cycle is rebased at its
    /// beginning and a running one is not moved again.
    public static func shouldRebaseNativeWindow(hadStartTime: Bool, index: Int) -> Bool {
        !hadStartTime && index >= 0
    }

    /// Whether history is still incomplete and should be labelled as such.
    ///
    /// The brief's manager-facing form: true while a transfer is rehydrating,
    /// has records, and has not reached the next index. The count form below is
    /// the Kotlin contract this must agree with.
    public static func shouldShowHistoryProgress(
        index: Int,
        nextIndex: Int,
        isRehydrating: Bool
    ) -> Bool {
        isRehydrating
            && shouldShowHistoryProgress(
                receivedCount: index,
                totalCount: nextIndex,
                hasReceivedLiveReading: false
            )
    }

    /// Kotlin's form: true while pages are still arriving and no live reading
    /// has been seen yet.
    public static func shouldShowHistoryProgress(
        receivedCount: Int,
        totalCount: Int,
        hasReceivedLiveReading: Bool
    ) -> Bool {
        !hasReceivedLiveReading && receivedCount > 0 && totalCount > receivedCount
    }

    public static func shouldRecoverSetupTimeout(
        isPending: Bool,
        isStopped: Bool,
        isPaused: Bool
    ) -> Bool {
        isPending && !isStopped && !isPaused
    }

    /// Deadline for the connect callback, measured from after the requested
    /// delay. Negative inputs contribute nothing.
    public static func connectCallbackTimeoutDelay(
        requestedDelay: TimeInterval,
        callbackTimeout: TimeInterval
    ) -> TimeInterval {
        max(requestedDelay, 0) + max(callbackTimeout, 0)
    }

    /// Whether a queued full-algorithm rebuild should wait for the history
    /// transfer to finish. A rebuild replays the whole DSP and re-mirrors every
    /// reading, so running one mid-backlog costs the full history and buys
    /// nothing - nothing displays the result until the transfer ends.
    ///
    /// Note this deliberately does *not* key off "has a live reading been seen"
    /// or "is the algorithm rehydrating" alone: a committed rebuild sets the live
    /// index and clears the rehydration flag, so every rebuild after the first
    /// would run anyway. In the 2026-08-24 capture that produced three commits of
    /// 128, 1504 and 4867 samples inside one transfer, with no rehydration at all.
    ///
    /// `deferredFor` is capped so a sensor that streams backlog without ever
    /// delivering a current sample cannot postpone the rebuild forever. Within
    /// the cap, a transfer that has stopped delivering pages for `stall` is
    /// not in progress any more. A fixed two-minute cap alone fired in the middle
    /// of an ordinary full-wear fetch (23 000 samples, ~150 s), and the rebuild
    /// it started was invalidated by the very next page.
    public static func shouldDeferRebuildForHistoryTransfer(
        historyTransferActive: Bool,
        isRehydrating: Bool,
        deferredFor: TimeInterval,
        maxDeferral: TimeInterval,
        sinceLastPage: TimeInterval = 0,
        stall: TimeInterval = .infinity
    ) -> Bool {
        (historyTransferActive || isRehydrating)
            && deferredFor <= maxDeferral
            && sinceLastPage <= stall
    }

    /// The sensor answered with a page we did not ask for - a data-request write
    /// that never left the phone leaves it streaming from its own cursor. The
    /// exact algorithm state behind the cursor is untouched by that, so the page
    /// is dropped and the same index is asked for again. Only a sensor that keeps
    /// refusing the index for `maxAttempts` consecutive connections justifies
    /// throwing the state away and replaying from the beginning.
    ///
    /// 2026-09-19 trace: a data-request write refused as busy left the sensor
    /// streaming from its own cursor (idx 14983 against an exact cursor of 5558);
    /// treating that as lost state restarted a 23 000-sample replay every time.
    public static func shouldAbandonExactStateForUnrequestedPages(
        consecutiveUnrequestedConnections: Int,
        maxAttempts: Int
    ) -> Bool {
        consecutiveUnrequestedConnections >= maxAttempts
    }

    /// Index to put in the next data request. While the source journal is being
    /// backfilled behind a live algorithm, connections alternate between the
    /// journal gap and the live cursor so readings keep flowing during the
    /// transfer; a gap at or past the live cursor is not a gap.
    public static func dataRequestIndex(
        lastIndex: Int,
        journalGapIndex: Int,
        backfillTurn: Bool
    ) -> Int {
        if backfillTurn && journalGapIndex >= 1 && journalGapIndex < lastIndex {
            return journalGapIndex
        }
        return max(lastIndex, 0)
    }

    public static func shouldUseAdvertisementRecovery(
        failedDuringConnect: Bool,
        isStopped: Bool,
        isPaused: Bool,
        hasKnownAddress: Bool,
        recoveryAlreadyActive: Bool
    ) -> Bool {
        failedDuringConnect
            && !isStopped
            && !isPaused
            && hasKnownAddress
            && !recoveryAlreadyActive
    }
}
