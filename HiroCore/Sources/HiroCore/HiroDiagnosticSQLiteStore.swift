import Foundation
import SQLite3

public struct HiroDiagnosticRecord: Codable, Equatable, Sendable {
    public let timestamp: Date
    public let feature: String
    public let stage: String
    public let outcome: String
    public let attempt: Int?
    public let count: Int?

    public init(
        timestamp: Date,
        feature: String,
        stage: String,
        outcome: String,
        attempt: Int? = nil,
        count: Int? = nil
    ) {
        self.timestamp = timestamp
        self.feature = feature
        self.stage = stage
        self.outcome = outcome
        self.attempt = attempt
        self.count = count
    }
}

/// Asynchronous WAL-backed diagnostic event store. Never writes on caller threads.
public final class HiroDiagnosticSQLiteStore: @unchecked Sendable {
    public static func defaultDatabaseURL() -> URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("HiroCore", isDirectory: true)
            .appendingPathComponent("diagnostics.sqlite")
    }

    private let queue = DispatchQueue(label: "hiro.core.diagnostics.sqlite", qos: .utility)
    private let databaseURL: URL?
    private var database: HiroSQLiteDatabase?
    private let retention: TimeInterval
    private let maxEvents: Int
    private let now: @Sendable () -> Date
    private var insertsSincePrune = 0
    private var cachedRowCount = 0
    private static let pruneInterval = 64

    public init(
        databaseURL: URL?,
        retention: TimeInterval = 7 * 86_400,
        maxEvents: Int = 4000,
        now: @escaping @Sendable () -> Date = Date.init
    ) {
        self.databaseURL = databaseURL
        self.retention = retention
        self.maxEvents = maxEvents
        self.now = now
        self.database = Self.openConfiguredDatabase(at: databaseURL)
        if database != nil {
            pruneLocked(at: now())
        }
    }

    private func ensureDatabaseLocked() -> HiroSQLiteDatabase? {
        if let database { return database }
        guard let databaseURL else { return nil }
        let opened = Self.openConfiguredDatabase(at: databaseURL)
        database = opened
        return opened
    }

    private static func openConfiguredDatabase(at databaseURL: URL?) -> HiroSQLiteDatabase? {
        guard let db = try? HiroSQLiteDatabase(url: databaseURL) else { return nil }
        do {
            try db.execute("""
                CREATE TABLE IF NOT EXISTS diagnostic_events (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    timestamp REAL NOT NULL,
                    feature TEXT NOT NULL,
                    stage TEXT NOT NULL,
                    outcome TEXT NOT NULL,
                    attempt INTEGER,
                    count INTEGER
                );
                CREATE INDEX IF NOT EXISTS idx_diag_ts ON diagnostic_events(timestamp);
            """)
            return db
        } catch {
            return nil
        }
    }

    public func enqueue(_ record: HiroDiagnosticRecord) {
        queue.async { [self] in
            guard ensureDatabaseLocked() != nil else { return }
            insertLocked(record)
            cachedRowCount += 1
            insertsSincePrune += 1
            if cachedRowCount > maxEvents || insertsSincePrune >= Self.pruneInterval {
                insertsSincePrune = 0
                pruneLocked(at: now())
            }
        }
    }

    public func insertBatchSync(_ records: [HiroDiagnosticRecord]) {
        guard !records.isEmpty else { return }
        queue.sync {
            guard let database = ensureDatabaseLocked() else { return }
            try? database.transaction {
                for record in records {
                    insertLocked(record)
                }
            }
            pruneLocked(at: now())
        }
    }

    public func query(in window: DateInterval?) -> [HiroDiagnosticRecord] {
        queue.sync { () -> [HiroDiagnosticRecord] in
            guard let database = ensureDatabaseLocked() else { return [] }
            let cutoff = now().addingTimeInterval(-retention).timeIntervalSince1970
            let lower = window.map { max(cutoff, $0.start.timeIntervalSince1970) } ?? cutoff
            let upper = window?.end.timeIntervalSince1970
            let sql = upper == nil
                ? "SELECT timestamp, feature, stage, outcome, attempt, count FROM diagnostic_events WHERE timestamp >= ?1 ORDER BY timestamp ASC, id ASC;"
                : "SELECT timestamp, feature, stage, outcome, attempt, count FROM diagnostic_events WHERE timestamp >= ?1 AND timestamp <= ?2 ORDER BY timestamp ASC, id ASC;"
            let result: [HiroDiagnosticRecord]? = try? database.withStatement(sql) { stmt -> [HiroDiagnosticRecord] in
                sqlite3_bind_double(stmt, 1, lower)
                if let upper { sqlite3_bind_double(stmt, 2, upper) }
                var rows: [HiroDiagnosticRecord] = []
                while sqlite3_step(stmt) == SQLITE_ROW {
                    guard let feature = HiroSQLiteDatabase.columnText(stmt, index: 1),
                          let stage = HiroSQLiteDatabase.columnText(stmt, index: 2),
                          let outcome = HiroSQLiteDatabase.columnText(stmt, index: 3)
                    else { continue }
                    let ts = sqlite3_column_double(stmt, 0)
                    rows.append(HiroDiagnosticRecord(
                        timestamp: Date(timeIntervalSince1970: ts),
                        feature: feature,
                        stage: stage,
                        outcome: outcome,
                        attempt: HiroSQLiteDatabase.columnInt(stmt, index: 4),
                        count: HiroSQLiteDatabase.columnInt(stmt, index: 5)
                    ))
                }
                return rows
            }
            return result ?? []
        }
    }

    public func pruneSync(at date: Date) {
        queue.sync {
            pruneLocked(at: date)
        }
    }

    public func removeAllSync() {
        queue.sync {
            try? database?.execute("DELETE FROM diagnostic_events;")
            cachedRowCount = 0
            insertsSincePrune = 0
        }
    }

    public func flush() {
        queue.sync {}
    }

    private func insertLocked(_ record: HiroDiagnosticRecord) {
        guard let database = ensureDatabaseLocked() else { return }
        _ = try? database.withStatement("""
            INSERT INTO diagnostic_events(timestamp, feature, stage, outcome, attempt, count)
            VALUES (?1, ?2, ?3, ?4, ?5, ?6);
        """) { stmt in
            sqlite3_bind_double(stmt, 1, record.timestamp.timeIntervalSince1970)
            HiroSQLiteDatabase.bindText(stmt, index: 2, value: record.feature)
            HiroSQLiteDatabase.bindText(stmt, index: 3, value: record.stage)
            HiroSQLiteDatabase.bindText(stmt, index: 4, value: record.outcome)
            HiroSQLiteDatabase.bindInt(stmt, index: 5, value: record.attempt)
            HiroSQLiteDatabase.bindInt(stmt, index: 6, value: record.count)
            try database.stepDone(stmt)
        }
    }

    private func pruneLocked(at date: Date) {
        guard let database = ensureDatabaseLocked() else { return }
        let cutoff = date.addingTimeInterval(-retention).timeIntervalSince1970
        _ = try? database.withStatement("DELETE FROM diagnostic_events WHERE timestamp < ?1;") { stmt in
            sqlite3_bind_double(stmt, 1, cutoff)
            try database.stepDone(stmt)
        }

        let total: Int = (try? database.withStatement("SELECT COUNT(*) FROM diagnostic_events;") { stmt -> Int in
            sqlite3_step(stmt) == SQLITE_ROW ? Int(sqlite3_column_int64(stmt, 0)) : 0
        }) ?? 0
        cachedRowCount = total
        guard total > maxEvents else { return }

        // Preserve recent failures (up to 256) and lifecycle/alert evidence (up to 1000) independently of high-volume transport.
        var protectedIDs = Set<Int64>()
        let criticalSQL = """
            SELECT id FROM diagnostic_events
            WHERE outcome IN ('failed', 'timed_out', 'mismatch')
               OR feature IN ('app', 'branding')
               OR (feature = 'activity' AND outcome != 'updated')
            ORDER BY id DESC LIMIT 256;
        """
        if let ids = try? queryIDs(database: database, sql: criticalSQL) {
            protectedIDs.formUnion(ids)
        }
        let evidenceSQL = """
            SELECT id FROM diagnostic_events
            WHERE feature = 'alerts'
               OR stage = 'recovery'
               OR (feature = 'keep_alive' AND stage IN ('audio', 'reminder', 'lifecycle'))
            ORDER BY id DESC LIMIT 1000;
        """
        if let ids = try? queryIDs(database: database, sql: evidenceSQL) {
            protectedIDs.formUnion(ids)
        }

        var excess = total - maxEvents
        guard excess > 0 else { return }
        let allIDs = (try? queryIDs(database: database, sql: "SELECT id FROM diagnostic_events ORDER BY id ASC;")) ?? []
        var toDelete: [Int64] = []
        toDelete.reserveCapacity(excess)
        for id in allIDs where excess > 0 && !protectedIDs.contains(id) {
            toDelete.append(id)
            excess -= 1
        }
        if excess > 0 {
            for id in allIDs where excess > 0 && protectedIDs.contains(id) {
                toDelete.append(id)
                excess -= 1
            }
        }
        guard !toDelete.isEmpty else { return }
        try? database.transaction {
            try database.withStatement("DELETE FROM diagnostic_events WHERE id = ?1;") { stmt in
                for id in toDelete {
                    sqlite3_reset(stmt)
                    sqlite3_bind_int64(stmt, 1, id)
                    try database.stepDone(stmt)
                }
            }
        }
        cachedRowCount = max(0, total - toDelete.count)
    }

    private func queryIDs(database: HiroSQLiteDatabase, sql: String) throws -> [Int64] {
        try database.withStatement(sql) { stmt in
            var result: [Int64] = []
            while sqlite3_step(stmt) == SQLITE_ROW {
                result.append(sqlite3_column_int64(stmt, 0))
            }
            return result
        }
    }
}
