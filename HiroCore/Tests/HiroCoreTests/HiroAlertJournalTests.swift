import Foundation
import XCTest
@testable import HiroCore

final class HiroAlertJournalTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func entry(_ date: Date, source: String = "CGM", kind: String = "low") -> JournalAlert {
        JournalAlert(source: source, kind: kind, title: "Original", body: "Private detail", issuedAt: date)
    }

    func testResolutionRetainsOriginalAndNeverBecomesActiveQueue() {
        var journal = AlertJournal()
        let item = entry(now)
        journal.issue(item, now: now)
        journal.acknowledge(source: "CGM", kind: "low", at: now.addingTimeInterval(10))
        journal.resolve(source: "CGM", kind: "low", at: now.addingTimeInterval(20))
        let result = journal.recent(now: now.addingTimeInterval(30))
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.body, "Private detail")
        XCTAssertEqual(result.first?.resolvedAt, now.addingTimeInterval(20))
        XCTAssertEqual(result.first?.acknowledgedAt, now.addingTimeInterval(10))
        // Immediate non-scheduled alert should not be marked as cancelled.
        XCTAssertNil(result.first?.cancelledAt)
    }

    func testRetentionOrderingDuplicatesAndDistinctReissues() {
        var journal = AlertJournal()
        let item = entry(now.addingTimeInterval(-20))
        for row in [entry(now.addingTimeInterval(-86_401)), item, item, entry(now)] {
            journal.issue(row, now: now)
        }
        XCTAssertEqual(journal.recent(now: now).map(\.issuedAt), [now, item.issuedAt])
        journal.prune(now: now.addingTimeInterval(86_401))
        XCTAssertTrue(journal.entries.isEmpty)
    }

    func testLateLifecycleCannotResolveNewerIssueOrDifferentSource() {
        var journal = AlertJournal()
        journal.issue(entry(now), now: now)
        journal.issue(entry(now, source: "Pump"), now: now)
        journal.resolve(source: "CGM", kind: "low", at: now.addingTimeInterval(-1))
        XCTAssertEqual(journal.entries.count, 2)
        XCTAssertTrue(journal.entries.allSatisfy { $0.resolvedAt == nil })
    }

    func testAcknowledgingNewEpisodeDoesNotRewriteClosedOriginal() {
        var journal = AlertJournal()
        let old = entry(now.addingTimeInterval(-20))
        journal.issue(old, now: now)
        journal.resolve(source: "CGM", kind: "low", at: now.addingTimeInterval(-10))
        let current = entry(now)
        journal.issue(current, now: now)
        journal.acknowledge(source: "CGM", kind: "low", at: now)
        XCTAssertNil(journal.entries.first { $0.id == old.id }?.acknowledgedAt)
        XCTAssertEqual(journal.entries.first { $0.id == current.id }?.acknowledgedAt, now)
    }

    func testThreeDayPlanSurvivesPruningUntilDeliveredThenExpiresFromDelivery() {
        var journal = AlertJournal()
        let due = now.addingTimeInterval(3 * 86_400)
        let plan = JournalAlert(source: "pump", kind: "expiry", title: "replacement", body: "",
                                issuedAt: now, scheduledFor: due)
        journal.issue(plan, now: now)
        journal.prune(now: due.addingTimeInterval(-60))
        XCTAssertEqual(journal.entries.map(\.id), [plan.id])
        XCTAssertTrue(journal.triggeredHistory(now: due).isEmpty)
        journal.prune(now: due.addingTimeInterval(10))
        XCTAssertTrue(journal.markTriggered(id: plan.id, at: due, delivered: true))
        XCTAssertEqual(journal.triggeredHistory(now: due.addingTimeInterval(86_399)).map(\.id), [plan.id])
        journal.prune(now: due.addingTimeInterval(86_401))
        XCTAssertTrue(journal.entries.isEmpty)
    }

    func testCancelledFuturePlanExpiresAfterClosure() {
        var journal = AlertJournal()
        let plan = JournalAlert(source: "pump", kind: "expiry", title: "", body: "",
                                issuedAt: now, scheduledFor: now.addingTimeInterval(7 * 86_400))
        journal.issue(plan, now: now)
        journal.resolve(source: plan.source, kind: plan.kind, at: now.addingTimeInterval(60))
        journal.prune(now: now.addingTimeInterval(2 * 86_400))
        XCTAssertTrue(journal.entries.isEmpty)
    }

    func testFuturePlansAndCancelledPlansAreNotTriggeredHistory() {
        var journal = AlertJournal()
        let plan = JournalAlert(source: "trio.aps", kind: "loop.notActive.w1", title: "plan", body: "", issuedAt: now,
                                scheduledFor: now.addingTimeInterval(1200))
        journal.issue(plan, now: now)
        XCTAssertTrue(journal.triggeredHistory(now: now.addingTimeInterval(1300)).isEmpty)
        journal.resolve(source: plan.source, kind: plan.kind, at: now.addingTimeInterval(300))
        XCTAssertEqual(journal.entries.first?.cancelledAt, now.addingTimeInterval(300))
        XCTAssertTrue(journal.triggeredHistory(now: now.addingTimeInterval(1300)).isEmpty)
    }

    func testResolveByIDAndBySourceKindShareCancellationSemantics() {
        var journal = AlertJournal()
        let planned = JournalAlert(source: "trio.aps", kind: "loop.notActive.w1", title: "plan", body: "", issuedAt: now,
                                   scheduledFor: now.addingTimeInterval(1200))
        let immediate = JournalAlert(source: "Trio", kind: "glucose.high", title: "High", body: "", issuedAt: now)
        journal.issue(planned, now: now)
        journal.issue(immediate, now: now)
        journal.resolve(id: planned.id, at: now.addingTimeInterval(10))
        journal.resolve(id: immediate.id, at: now.addingTimeInterval(10))
        XCTAssertEqual(journal.entries.first { $0.id == planned.id }?.cancelledAt, now.addingTimeInterval(10))
        XCTAssertNil(journal.entries.first { $0.id == immediate.id }?.cancelledAt)
    }

    func testObservedTriggerMarksOnlyItsExactOccurrence() {
        var journal = AlertJournal()
        let old = JournalAlert(source: "trio.aps", kind: "same", title: "old", body: "", issuedAt: now)
        let new = JournalAlert(source: "trio.aps", kind: "same", title: "new", body: "", issuedAt: now.addingTimeInterval(1))
        journal.issue(old, now: now)
        journal.issue(new, now: now.addingTimeInterval(1))
        journal.markTriggered(id: old.id, at: now.addingTimeInterval(2))
        XCTAssertEqual(journal.triggeredHistory(now: now.addingTimeInterval(3)).map(\.id), [old.id])
        journal.resolve(source: old.source, kind: old.kind, at: now.addingTimeInterval(4))
        XCTAssertEqual(journal.entries.first?.resolvedAt, now.addingTimeInterval(4))
        XCTAssertNil(journal.entries.first?.cancelledAt)
    }

    func testLateTriggerCannotReviveCancelledPlanOrInventFutureEvent() {
        var journal = AlertJournal()
        let plan = JournalAlert(source: "trio.aps", kind: "later", title: "", body: "", issuedAt: now,
                                scheduledFor: now.addingTimeInterval(1200))
        journal.issue(plan, now: now)
        journal.resolve(source: plan.source, kind: plan.kind, at: now.addingTimeInterval(10))
        journal.markTriggered(id: plan.id, at: now.addingTimeInterval(1200))
        XCTAssertTrue(journal.triggeredHistory(now: now.addingTimeInterval(1300)).isEmpty)
        XCTAssertNil(journal.entries.first?.triggeredAt)
    }

    func testOldRecordsDecodeWithoutClaimingTheyWereTriggered() throws {
        let item = JournalAlert(source: "test", kind: "old", title: "old", body: "", issuedAt: now)
        let data = try JSONEncoder().encode(item)
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        json.removeValue(forKey: "triggeredAt")
        json.removeValue(forKey: "cancelledAt")
        let old = try JSONDecoder().decode(JournalAlert.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(old.triggeredAt)
        var journal = AlertJournal()
        journal.issue(old, now: now)
        XCTAssertTrue(journal.triggeredHistory(now: now).isEmpty)
    }

    func testObservedDeliveryBeforeCancellationCanBeImportedLater() {
        var journal = AlertJournal()
        let plan = JournalAlert(source: "trio.aps", kind: "late-import", title: "", body: "", issuedAt: now,
                                scheduledFor: now.addingTimeInterval(1200))
        journal.issue(plan, now: now)
        journal.resolve(source: plan.source, kind: plan.kind, at: now.addingTimeInterval(1300))
        journal.markTriggered(id: plan.id, at: now.addingTimeInterval(1201))
        XCTAssertEqual(journal.triggeredHistory(now: now.addingTimeInterval(1400)).map(\.id), [plan.id])
        XCTAssertEqual(journal.entries.first?.triggeredAt, now.addingTimeInterval(1201))
        XCTAssertNil(journal.entries.first?.cancelledAt)
    }

    func testExactSystemReceiptAfterRetractionIsPreservedOnceWithoutInventingRecovery() {
        let plan = JournalAlert(source: "test", kind: "same", title: "", body: "", issuedAt: now,
                                scheduledFor: now.addingTimeInterval(60))
        var journal = AlertJournal()
        journal.issue(plan, now: now)
        journal.resolve(source: plan.source, kind: plan.kind, at: now.addingTimeInterval(59))
        XCTAssertTrue(journal.markTriggered(id: plan.id, at: now.addingTimeInterval(61), delivered: true))
        XCTAssertEqual(journal.entries.first?.deliveredAt, now.addingTimeInterval(61))
        XCTAssertFalse(journal.markTriggered(id: plan.id, at: now.addingTimeInterval(61), delivered: true))
        XCTAssertEqual(journal.entries.first?.resolvedAt, now.addingTimeInterval(59))
    }

    func testRepeatedTimerObservationDoesNotEmitAnotherTransition() {
        let item = JournalAlert(source: "test", kind: "now", title: "", body: "", issuedAt: now)
        var journal = AlertJournal()
        journal.issue(item, now: now)
        XCTAssertTrue(journal.markTriggered(id: item.id, at: now))
        XCTAssertFalse(journal.markTriggered(id: item.id, at: now.addingTimeInterval(1)))
    }

    func testWallClockRollbackDoesNotDropRecentAlerts() {
        var journal = AlertJournal()
        let item = entry(now)
        journal.issue(item, now: now)
        journal.prune(now: now.addingTimeInterval(-120))
        XCTAssertEqual(journal.entries.map(\.id), [item.id])
        XCTAssertEqual(journal.recent(now: now.addingTimeInterval(-120)).map(\.id), [item.id])
    }

    func testSQLiteStoreProtectedDataRetryMergesWithoutOverwritingAndMigratesLegacyJSON() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("hiro-journal-sql-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let dbURL = dir.appendingPathComponent("alert-journal.sqlite")
        let legacyURL = dir.appendingPathComponent("alert-journal.json")

        let legacyItem = JournalAlert(source: "pump", kind: "old", title: "legacy", body: "detail", issuedAt: now.addingTimeInterval(-10))
        var legacyJournal = AlertJournal()
        legacyJournal.issue(legacyItem, now: now)
        try JSONEncoder().encode(legacyJournal).write(to: legacyURL)

        var accessible = false
        let store = HiroAlertJournalSQLiteStore(databaseURL: dbURL, legacyJSONURL: legacyURL, canOpenStorage: { accessible })
        XCTAssertTrue(store.isUnavailable)

        let fixedNow = self.now
        let pendingItem = JournalAlert(source: "CGM", kind: "new", title: "new", body: "body", issuedAt: fixedNow)
        store.mutate(now: fixedNow) { $0.issue(pendingItem, now: fixedNow) }
        XCTAssertTrue(store.isUnavailable)

        accessible = true
        store.retry()
        XCTAssertFalse(store.isUnavailable)
        XCTAssertFalse(FileManager.default.fileExists(atPath: legacyURL.path))
        XCTAssertEqual(Set(store.recent(now: now).map(\.id)), Set([legacyItem.id, pendingItem.id]))

        store.flushSync()
        let reopened = HiroAlertJournalSQLiteStore(databaseURL: dbURL)
        XCTAssertEqual(Set(reopened.recent(now: now).map(\.id)), Set([legacyItem.id, pendingItem.id]))
    }
}
