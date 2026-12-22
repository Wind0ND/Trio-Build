import Foundation
import SQLite3

/// In-memory snapshot + asynchronous WAL SQLite store for the 24-hour alert journal.
/// Never performs synchronous disk I/O during reads or while holding `stateLock`.
public final class HiroAlertJournalSQLiteStore: @unchecked Sendable {
    public static func defaultDatabaseURL() -> URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("HiroCore", isDirectory: true)
            .appendingPathComponent("alert-journal.sqlite")
    }

    public static func defaultLegacyJSONURL() -> URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("HiroExtensions", isDirectory: true)
            .appendingPathComponent("alert-journal.json")
    }

    private let stateLock = NSLock()
    private let ioQueue = DispatchQueue(label: "hiro.core.alertJournal.sqlite", qos: .utility)
    private let databaseURL: URL?
    private let legacyJSONURL: URL?
    private let retention: TimeInterval
    private let canOpenStorage: () -> Bool

    private var database: HiroSQLiteDatabase?
    private var journal = AlertJournal()
    private var loaded = false
    private var unavailable = false
    private var pendingMutations: [(inout AlertJournal) -> Void] = []

    public var isUnavailable: Bool {
        stateLock.withLock { () -> Bool in
            unavailable
        }
    }

    public init(
        databaseURL: URL?,
        legacyJSONURL: URL? = nil,
        retention: TimeInterval = AlertJournal.defaultRetention,
        canOpenStorage: @escaping () -> Bool = { true }
    ) {
        self.databaseURL = databaseURL
        self.legacyJSONURL = legacyJSONURL
        self.retention = retention
        self.canOpenStorage = canOpenStorage
        retry()
    }

    public func retry() {
        let alreadyLoaded: Bool = stateLock.withLock { () -> Bool in
            loaded
        }
        guard !alreadyLoaded else { return }

        guard canOpenStorage() else {
            stateLock.withLock {
                unavailable = true
            }
            return
        }

        ioQueue.sync {
            if stateLock.withLock({ loaded }) { return }
            let opened: HiroSQLiteDatabase
            do {
                opened = try ensureDatabaseLocked()
            } catch {
                stateLock.withLock {
                    unavailable = true
                }
                return
            }

            let existingRows = (try? Self.loadAllRowsLocked(from: opened)) ?? []
            let migratedRows = migrateLegacyJSONIfNeededLocked(into: opened, existing: existingRows)
            let combinedRows = Self.mergeRows(existing: existingRows, migrated: migratedRows)

            let pendingResult: (hadPending: Bool, snapshot: AlertJournal, previousIDs: Set<UUID>) = stateLock.withLock {
                var merged = AlertJournal(entries: combinedRows)
                let hadPending = !pendingMutations.isEmpty
                for mutation in pendingMutations {
                    mutation(&merged)
                }
                pendingMutations.removeAll()
                journal = merged
                loaded = true
                unavailable = false
                return (hadPending, merged, Set(combinedRows.map(\.id)))
            }

            if pendingResult.hadPending {
                let currentIDs = Set(pendingResult.snapshot.entries.map(\.id))
                let deletedIDs = Array(pendingResult.previousIDs.subtracting(currentIDs))
                try? Self.persistDeltaLocked(
                    upserts: pendingResult.snapshot.entries,
                    deletions: deletedIDs,
                    into: opened
                )
            }
        }
    }

    public func mutate(now: Date = Date(), _ change: @escaping (inout AlertJournal) -> Void) {
        let retention = self.retention
        let transition: (applied: Bool, upserts: [JournalAlert], deletions: [UUID]) = stateLock.withLock {
            if !loaded {
                pendingMutations.append { journal in
                    change(&journal)
                    journal.prune(now: now, retention: retention)
                }
                return (false, [], [])
            }

            let before = Dictionary(uniqueKeysWithValues: journal.entries.map { ($0.id, $0) })
            change(&journal)
            journal.prune(now: now, retention: retention)
            let after = journal.entries
            let afterIDs = Set(after.map(\.id))

            let upserts = after.filter { before[$0.id] != $0 }
            let deletions = before.keys.filter { !afterIDs.contains($0) }
            return (true, upserts, deletions)
        }

        if !transition.applied {
            retry()
            return
        }

        guard !transition.upserts.isEmpty || !transition.deletions.isEmpty else { return }
        ioQueue.async { [self] in
            guard let database = try? ensureDatabaseLocked() else { return }
            try? Self.persistDeltaLocked(upserts: transition.upserts, deletions: transition.deletions, into: database)
        }
    }

    public func upsert(_ entry: JournalAlert) {
        let shouldEnqueue: Bool = stateLock.withLock { () -> Bool in
            guard loaded else {
                pendingMutations.append { journal in
                    journal.upsertPreservingLifecycle(entry)
                }
                return false
            }
            journal.upsertPreservingLifecycle(entry)
            return true
        }

        guard shouldEnqueue else {
            retry()
            return
        }

        ioQueue.async { [self] in
            guard let database = try? ensureDatabaseLocked() else { return }
            try? Self.persistDeltaLocked(upserts: [entry], deletions: [], into: database)
        }
    }

    public func recent(now: Date = Date()) -> [JournalAlert] {
        let retention = self.retention
        return stateLock.withLock { () -> [JournalAlert] in
            journal.recent(now: now, retention: retention)
        }
    }

    public func pruneSync(now: Date = Date()) {
        let retention = self.retention
        let cutoff = now.addingTimeInterval(-retention).timeIntervalSince1970
        let pruneOutcome: (loaded: Bool, deletedIDs: [UUID]) = stateLock.withLock {
            guard loaded else { return (false, []) }
            let beforeIDs = Set(journal.entries.map(\.id))
            journal.prune(now: now, retention: retention)
            let afterIDs = Set(journal.entries.map(\.id))
            return (true, Array(beforeIDs.subtracting(afterIDs)))
        }
        guard pruneOutcome.loaded else { return }
        ioQueue.sync {
            guard let database else { return }
            if !pruneOutcome.deletedIDs.isEmpty {
                try? Self.persistDeltaLocked(upserts: [], deletions: pruneOutcome.deletedIDs, into: database)
            }
            _ = try? database.withStatement("""
                DELETE FROM alert_journal
                WHERE COALESCE(
                    triggered_at,
                    CASE
                        WHEN acknowledged_at IS NOT NULL OR cancelled_at IS NOT NULL OR resolved_at IS NOT NULL
                        THEN MIN(
                            COALESCE(acknowledged_at, 9e18),
                            COALESCE(cancelled_at, 9e18),
                            COALESCE(resolved_at, 9e18)
                        )
                        ELSE NULL
                    END,
                    scheduled_for,
                    issued_at
                ) < ?1;
            """) { stmt in
                sqlite3_bind_double(stmt, 1, cutoff)
                try database.stepDone(stmt)
            }
        }
    }

    public func flushSync() {
        ioQueue.sync {}
    }

    // MARK: - SQLite Helpers (ioQueue only)

    private func ensureDatabaseLocked() throws -> HiroSQLiteDatabase {
        if let database { return database }
        let opened = try HiroSQLiteDatabase(url: databaseURL)
        if let databaseURL {
            try? FileManager.default.setAttributes(
                [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication],
                ofItemAtPath: databaseURL.path
            )
        }
        try opened.execute("""
            CREATE TABLE IF NOT EXISTS alert_journal (
                id TEXT PRIMARY KEY,
                source TEXT NOT NULL,
                kind TEXT NOT NULL,
                title TEXT NOT NULL,
                body TEXT NOT NULL,
                issued_at REAL NOT NULL,
                scheduled_for REAL,
                system_scheduled_at REAL,
                triggered_at REAL,
                delivered_at REAL,
                acknowledged_at REAL,
                cancelled_at REAL,
                resolved_at REAL
            );
            CREATE INDEX IF NOT EXISTS idx_alert_journal_issued ON alert_journal(issued_at);
        """)
        database = opened
        return opened
    }

    private func migrateLegacyJSONIfNeededLocked(into database: HiroSQLiteDatabase, existing: [JournalAlert]) -> [JournalAlert] {
        guard let legacyJSONURL,
              FileManager.default.fileExists(atPath: legacyJSONURL.path),
              let data = try? Data(contentsOf: legacyJSONURL),
              let legacy = try? JSONDecoder().decode(AlertJournal.self, from: data) else {
            return []
        }
        let existingIDs = Set(existing.map(\.id))
        let toInsert = legacy.entries.filter { !existingIDs.contains($0.id) }
        do {
            if !toInsert.isEmpty {
                try Self.persistDeltaLocked(upserts: toInsert, deletions: [], into: database)
            }
            try? FileManager.default.removeItem(at: legacyJSONURL)
            return toInsert
        } catch {
            return []
        }
    }

    private static func mergeRows(existing: [JournalAlert], migrated: [JournalAlert]) -> [JournalAlert] {
        guard !migrated.isEmpty else { return existing }
        let existingIDs = Set(existing.map(\.id))
        return existing + migrated.filter { !existingIDs.contains($0.id) }
    }

    private static func loadAllRowsLocked(from database: HiroSQLiteDatabase) throws -> [JournalAlert] {
        try database.withStatement("""
            SELECT id, source, kind, title, body, issued_at, scheduled_for,
                   system_scheduled_at, triggered_at, delivered_at, acknowledged_at, cancelled_at, resolved_at
            FROM alert_journal;
        """) { stmt -> [JournalAlert] in
            var rows: [JournalAlert] = []
            while sqlite3_step(stmt) == SQLITE_ROW {
                guard let idStr = HiroSQLiteDatabase.columnText(stmt, index: 0),
                      let id = UUID(uuidString: idStr),
                      let source = HiroSQLiteDatabase.columnText(stmt, index: 1),
                      let kind = HiroSQLiteDatabase.columnText(stmt, index: 2)
                else { continue }
                rows.append(JournalAlert(
                    id: id,
                    source: source,
                    kind: kind,
                    title: HiroSQLiteDatabase.columnText(stmt, index: 3) ?? "",
                    body: HiroSQLiteDatabase.columnText(stmt, index: 4) ?? "",
                    issuedAt: Date(timeIntervalSince1970: sqlite3_column_double(stmt, 5)),
                    scheduledFor: HiroSQLiteDatabase.columnDouble(stmt, index: 6).map(Date.init(timeIntervalSince1970:)),
                    systemScheduledAt: HiroSQLiteDatabase.columnDouble(stmt, index: 7).map(Date.init(timeIntervalSince1970:)),
                    triggeredAt: HiroSQLiteDatabase.columnDouble(stmt, index: 8).map(Date.init(timeIntervalSince1970:)),
                    deliveredAt: HiroSQLiteDatabase.columnDouble(stmt, index: 9).map(Date.init(timeIntervalSince1970:)),
                    acknowledgedAt: HiroSQLiteDatabase.columnDouble(stmt, index: 10).map(Date.init(timeIntervalSince1970:)),
                    cancelledAt: HiroSQLiteDatabase.columnDouble(stmt, index: 11).map(Date.init(timeIntervalSince1970:)),
                    resolvedAt: HiroSQLiteDatabase.columnDouble(stmt, index: 12).map(Date.init(timeIntervalSince1970:))
                ))
            }
            return rows
        }
    }

    private static func persistDeltaLocked(
        upserts: [JournalAlert],
        deletions: [UUID],
        into database: HiroSQLiteDatabase
    ) throws {
        try database.transaction {
            if !upserts.isEmpty {
                try database.withStatement("""
                    INSERT INTO alert_journal(
                        id, source, kind, title, body, issued_at, scheduled_for,
                        system_scheduled_at, triggered_at, delivered_at, acknowledged_at, cancelled_at, resolved_at
                    ) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13)
                    ON CONFLICT(id) DO UPDATE SET
                        title = excluded.title,
                        body = excluded.body,
                        scheduled_for = excluded.scheduled_for,
                        system_scheduled_at = COALESCE(excluded.system_scheduled_at, alert_journal.system_scheduled_at),
                        triggered_at = COALESCE(excluded.triggered_at, alert_journal.triggered_at),
                        delivered_at = COALESCE(excluded.delivered_at, alert_journal.delivered_at),
                        acknowledged_at = COALESCE(excluded.acknowledged_at, alert_journal.acknowledged_at),
                        cancelled_at = excluded.cancelled_at,
                        resolved_at = COALESCE(excluded.resolved_at, alert_journal.resolved_at);
                """) { stmt in
                    for entry in upserts {
                        sqlite3_reset(stmt)
                        sqlite3_clear_bindings(stmt)
                        HiroSQLiteDatabase.bindText(stmt, index: 1, value: entry.id.uuidString)
                        HiroSQLiteDatabase.bindText(stmt, index: 2, value: entry.source)
                        HiroSQLiteDatabase.bindText(stmt, index: 3, value: entry.kind)
                        HiroSQLiteDatabase.bindText(stmt, index: 4, value: entry.title)
                        HiroSQLiteDatabase.bindText(stmt, index: 5, value: entry.body)
                        sqlite3_bind_double(stmt, 6, entry.issuedAt.timeIntervalSince1970)
                        HiroSQLiteDatabase.bindDouble(stmt, index: 7, value: entry.scheduledFor?.timeIntervalSince1970)
                        HiroSQLiteDatabase.bindDouble(stmt, index: 8, value: entry.systemScheduledAt?.timeIntervalSince1970)
                        HiroSQLiteDatabase.bindDouble(stmt, index: 9, value: entry.triggeredAt?.timeIntervalSince1970)
                        HiroSQLiteDatabase.bindDouble(stmt, index: 10, value: entry.deliveredAt?.timeIntervalSince1970)
                        HiroSQLiteDatabase.bindDouble(stmt, index: 11, value: entry.acknowledgedAt?.timeIntervalSince1970)
                        HiroSQLiteDatabase.bindDouble(stmt, index: 12, value: entry.cancelledAt?.timeIntervalSince1970)
                        HiroSQLiteDatabase.bindDouble(stmt, index: 13, value: entry.resolvedAt?.timeIntervalSince1970)
                        try database.stepDone(stmt)
                    }
                }
            }
            if !deletions.isEmpty {
                try database.withStatement("DELETE FROM alert_journal WHERE id = ?1;") { stmt in
                    for id in deletions {
                        sqlite3_reset(stmt)
                        sqlite3_clear_bindings(stmt)
                        HiroSQLiteDatabase.bindText(stmt, index: 1, value: id.uuidString)
                        try database.stepDone(stmt)
                    }
                }
            }
        }
    }
}
