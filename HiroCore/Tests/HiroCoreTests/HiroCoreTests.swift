import Foundation
import SQLite3
import XCTest
@testable import HiroCore

final class HiroCoreTests: XCTestCase {
    func testClockBootTimeIsPositiveAndNonDecreasing() {
        let first = HiroClock.bootTime()
        let second = HiroClock.bootTime()
        XCTAssertGreaterThan(first, 0)
        XCTAssertGreaterThanOrEqual(second, first)
        XCTAssertGreaterThan(HiroClock.uptime(), 0)
    }

    func testSQLiteDatabaseRecoversFromCorruptFile() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("hiro-db-test-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let dbURL = dir.appendingPathComponent("corrupt.sqlite")
        try Data("not a sqlite file".utf8).write(to: dbURL)

        let db = try HiroSQLiteDatabase(url: dbURL)
        try db.execute("CREATE TABLE t(id INTEGER PRIMARY KEY); INSERT INTO t(id) VALUES (42);")
        let count = try db.withStatement("SELECT COUNT(*) FROM t;") { stmt in
            XCTAssertEqual(sqlite3_step(stmt), SQLITE_ROW)
            return Int(sqlite3_column_int64(stmt, 0))
        }
        XCTAssertEqual(count, 1)
        let files = try FileManager.default.contentsOfDirectory(atPath: dir.path)
        XCTAssertTrue(files.contains { $0.contains(".corrupt-") })
    }

    func testDiagnosticSQLiteStoreQueryFloodAndPrune() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("hiro-diag-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let dbURL = dir.appendingPathComponent("diag.sqlite")
        let start = Date(timeIntervalSince1970: 1_800_000_000)

        let store = HiroDiagnosticSQLiteStore(databaseURL: dbURL, maxEvents: 4000, now: { start })
        var batch: [HiroDiagnosticRecord] = [
            HiroDiagnosticRecord(timestamp: start.addingTimeInterval(-1600), feature: "privacy", stage: "recovery", outcome: "failed")
        ]
        for idx in 0 ..< 5000 {
            batch.append(HiroDiagnosticRecord(
                timestamp: start.addingTimeInterval(-1500 + Double(idx) * 0.2),
                feature: "ottai",
                stage: "transport",
                outcome: "received",
                count: idx
            ))
        }
        store.insertBatchSync(batch)

        let rows = store.query(in: nil)
        XCTAssertLessThanOrEqual(rows.count, 4000)
        XCTAssertTrue(rows.contains { $0.feature == "privacy" && $0.stage == "recovery" && $0.outcome == "failed" })

        let window = DateInterval(start: start.addingTimeInterval(-1600), end: start.addingTimeInterval(-1550))
        let windowed = store.query(in: window)
        XCTAssertEqual(windowed.count, 1)
        XCTAssertEqual(windowed.first?.outcome, "failed")
    }

    func testPulseHistoryStoreCapacityReloadAndLegacyMigration() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("hiro-pulse-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let dbURL = dir.appendingPathComponent("pulse.sqlite")
        let suite = "hiro-pulse-legacy-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let legacyID = UUID()
        let legacyKey = "hiro.medtrum.basalPulseHistory.commands.v1"
        defaults.set([legacyID.uuidString], forKey: legacyKey)

        let store = HiroPulseHistoryStore(databaseURL: dbURL, capacity: 3, legacyDefaults: defaults, legacyKey: legacyKey)
        XCTAssertTrue(store.contains(legacyID))
        XCTAssertNil(defaults.object(forKey: legacyKey))

        let extra1 = UUID()
        let extra2 = UUID()
        let extra3 = UUID()
        store.record([extra1, extra2, extra3])
        store.flush()

        let reopened = HiroPulseHistoryStore(databaseURL: dbURL, capacity: 3)
        XCTAssertFalse(reopened.contains(legacyID))
        XCTAssertTrue(reopened.contains(extra1))
        XCTAssertTrue(reopened.contains(extra2))
        XCTAssertTrue(reopened.contains(extra3))
    }

    func testAlertJournalSQLiteStoreUpsertAndRecent() throws {
        let store = HiroAlertJournalSQLiteStore(databaseURL: nil)
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let id = UUID()
        store.upsert(HiroJournalAlertRecord(id: id, source: "Trio", kind: "glucose.low", title: "Low", body: "3.5", issuedAt: now))
        let rows = store.recent(now: now.addingTimeInterval(60))
        XCTAssertEqual(rows.count, 1)
        XCTAssertEqual(rows.first?.id, id)
    }

    func testLogCoalescerAttributesCountsToPreviousMessageAndFlushes() {
        var coalescer = HiroLogCoalescer()
        let first = coalescer.record(.pumpStatus, message: "Pump status: idle", at: 10)
        XCTAssertEqual(first, HiroLogCoalescer.Emission(previousSummary: nil, repeatedCurrentCount: 0))

        for offset in 1 ... 15 {
            XCTAssertNil(coalescer.record(.pumpStatus, message: "Pump status: idle", at: 10 + Double(offset)))
        }

        let changed = coalescer.record(.pumpStatus, message: "Pump status: bolusing", at: 30)
        XCTAssertEqual(
            changed,
            HiroLogCoalescer.Emission(
                previousSummary: HiroLogCoalescer.Summary(message: "Pump status: idle", suppressedCount: 15),
                repeatedCurrentCount: 0
            )
        )

        XCTAssertNil(coalescer.record(.pumpStatus, message: "Pump status: bolusing", at: 31))
        let expired = coalescer.record(.pumpStatus, message: "Pump status: bolusing", at: 400)
        XCTAssertEqual(expired, HiroLogCoalescer.Emission(previousSummary: nil, repeatedCurrentCount: 1))

        XCTAssertNil(coalescer.record(.pumpStatus, message: "Pump status: bolusing", at: 401))
        let flushed = coalescer.flush(.pumpStatus)
        XCTAssertEqual(flushed, HiroLogCoalescer.Summary(message: "Pump status: bolusing", suppressedCount: 1))
        XCTAssertNil(coalescer.flush(.pumpStatus))
    }

    func testNestedTransactionsAndEnqueueImmediateCapPrune() throws {
        let db = try HiroSQLiteDatabase(url: nil)
        try db.execute("CREATE TABLE items(val INTEGER NOT NULL);")
        try db.transaction {
            try db.execute("INSERT INTO items(val) VALUES (1);")
            try db.transaction {
                try db.execute("INSERT INTO items(val) VALUES (2);")
            }
        }
        let itemCount = try db.withStatement("SELECT COUNT(*) FROM items;") { stmt in
            XCTAssertEqual(sqlite3_step(stmt), SQLITE_ROW)
            return Int(sqlite3_column_int64(stmt, 0))
        }
        XCTAssertEqual(itemCount, 2)

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let store = HiroDiagnosticSQLiteStore(databaseURL: nil, maxEvents: 10, now: { now })
        for idx in 0 ..< 15 {
            store.enqueue(HiroDiagnosticRecord(
                timestamp: now.addingTimeInterval(Double(idx)),
                feature: "ottai",
                stage: "nfc",
                outcome: "started",
                count: idx
            ))
        }
        store.flush()
        let rows = store.query(in: nil)
        XCTAssertEqual(rows.count, 10)
        XCTAssertEqual(rows.first?.count, 5)
        XCTAssertEqual(rows.last?.count, 14)
    }

    func testNonCorruptionOpenErrorDoesNotRenameDirectoryOrValidDatabase() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("hiro-db-noncorrupt-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        // Passing a directory path forces SQLITE_CANTOPEN (non-corruption); it must NOT be renamed to .corrupt-*.
        let invalidTarget = dir.appendingPathComponent("subdir", isDirectory: true)
        try FileManager.default.createDirectory(at: invalidTarget, withIntermediateDirectories: true)
        XCTAssertThrowsError(try HiroSQLiteDatabase(url: invalidTarget))
        XCTAssertTrue(FileManager.default.fileExists(atPath: invalidTarget.path))
        let files = try FileManager.default.contentsOfDirectory(atPath: dir.path)
        XCTAssertFalse(files.contains { $0.contains(".corrupt-") })
    }

    func testSQLitePruneSyncMatchesInMemoryCancelledPlanAndResolvedRetention() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("hiro-prune-sync-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let dbURL = dir.appendingPathComponent("journal.sqlite")
        let t0 = Date(timeIntervalSince1970: 1_800_000_000)

        let store = HiroAlertJournalSQLiteStore(databaseURL: dbURL)
        let cancelledFuturePlan = JournalAlert(
            source: "pump",
            kind: "expiry",
            title: "Plan",
            body: "",
            issuedAt: t0,
            scheduledFor: t0.addingTimeInterval(7 * 86_400)
        )
        store.mutate(now: t0) { journal in
            journal.issue(cancelledFuturePlan, now: t0)
            journal.resolve(id: cancelledFuturePlan.id, at: t0.addingTimeInterval(60))
        }
        store.flushSync()

        // 2 days after cancellation, pruneSync must delete the cancelled 7-day plan from SQLite too.
        let t2d = t0.addingTimeInterval(2 * 86_400)
        store.pruneSync(now: t2d)
        let reopened = HiroAlertJournalSQLiteStore(databaseURL: dbURL)
        XCTAssertTrue(reopened.recent(now: t2d).isEmpty)
    }
}
