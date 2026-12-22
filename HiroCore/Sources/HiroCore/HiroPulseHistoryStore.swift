import Foundation
import os
import SQLite3

/// WAL-backed basal pulse provenance store with O(1) in-memory lookup cache.
public final class HiroPulseHistoryStore: @unchecked Sendable {
    public static func defaultDatabaseURL() -> URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("HiroCore", isDirectory: true)
            .appendingPathComponent("pulse-history.sqlite")
    }

    private struct CacheState: Sendable {
        var ordered: [UUID]
        var set: Set<UUID>
    }

    private let queue = DispatchQueue(label: "hiro.core.pulseHistory.sqlite", qos: .utility)
    private let databaseURL: URL?
    private let legacyDefaults: UserDefaults?
    private let legacyKey: String
    private var database: HiroSQLiteDatabase?
    private var needsFullSync = false
    private let capacity: Int
    private let cache: OSAllocatedUnfairLock<CacheState>

    public init(
        databaseURL: URL?,
        capacity: Int = 4096,
        legacyDefaults: UserDefaults? = nil,
        legacyKey: String = "hiro.medtrum.basalPulseHistory.commands.v1"
    ) {
        self.databaseURL = databaseURL
        self.legacyDefaults = legacyDefaults
        self.legacyKey = legacyKey
        self.capacity = max(1, capacity)
        let db = Self.openConfiguredDatabase(at: databaseURL)
        self.database = db
        self.needsFullSync = (db == nil && databaseURL != nil)

        var loaded: [UUID] = []
        if let db {
            if let existing = Self.readExistingLocked(from: db) {
                loaded = existing
            }
        }

        var migratedIDs: [UUID] = []
        var hadLegacyValue = false
        if let legacyDefaults, let saved = legacyDefaults.stringArray(forKey: legacyKey) {
            hadLegacyValue = true
            var seen = Set(loaded)
            for raw in saved {
                if let uuid = UUID(uuidString: raw), seen.insert(uuid).inserted {
                    loaded.append(uuid)
                    migratedIDs.append(uuid)
                }
            }
        }

        let retained = Array(loaded.suffix(self.capacity))
        self.cache = OSAllocatedUnfairLock(initialState: CacheState(ordered: retained, set: Set(retained)))

        if let db, hadLegacyValue {
            if migratedIDs.isEmpty || (try? Self.persistLocked(migratedIDs, capacity: self.capacity, in: db)) != nil {
                legacyDefaults?.removeObject(forKey: legacyKey)
            }
        } else if databaseURL == nil, hadLegacyValue {
            legacyDefaults?.removeObject(forKey: legacyKey)
        }
    }

    public func record(_ ids: [UUID]) {
        guard !ids.isEmpty else { return }
        let snapshot: (added: [UUID], ordered: [UUID]) = cache.withLock { state in
            var newlyInserted: [UUID] = []
            for id in ids where state.set.insert(id).inserted {
                state.ordered.append(id)
                newlyInserted.append(id)
            }
            if state.ordered.count > capacity {
                state.ordered.removeFirst(state.ordered.count - capacity)
                state.set = Set(state.ordered)
            }
            return (newlyInserted, state.ordered)
        }
        guard !snapshot.added.isEmpty else { return }
        let cap = capacity
        queue.async { [self] in
            guard let db = ensureDatabaseLocked() else {
                needsFullSync = true
                return
            }
            let toWrite = needsFullSync ? snapshot.ordered : snapshot.added
            if (try? Self.persistLocked(toWrite, capacity: cap, in: db)) != nil {
                if needsFullSync {
                    needsFullSync = false
                    legacyDefaults?.removeObject(forKey: legacyKey)
                }
            }
        }
    }

    public func contains(_ id: UUID?) -> Bool {
        guard let id else { return false }
        return cache.withLock { $0.set.contains(id) }
    }

    public func flush() {
        queue.sync {}
    }

    private func ensureDatabaseLocked() -> HiroSQLiteDatabase? {
        if let database { return database }
        guard let databaseURL else { return nil }
        guard let opened = Self.openConfiguredDatabase(at: databaseURL) else { return nil }
        database = opened
        if let existing = Self.readExistingLocked(from: opened), !existing.isEmpty {
            cache.withLock { state in
                var merged = existing
                var seen = Set(existing)
                for id in state.ordered where seen.insert(id).inserted {
                    merged.append(id)
                }
                let retained = Array(merged.suffix(capacity))
                state.ordered = retained
                state.set = Set(retained)
            }
        }
        return opened
    }

    private static func openConfiguredDatabase(at databaseURL: URL?) -> HiroSQLiteDatabase? {
        guard let db = try? HiroSQLiteDatabase(url: databaseURL) else { return nil }
        do {
            try db.execute("""
                CREATE TABLE IF NOT EXISTS pulse_history (
                    seq INTEGER PRIMARY KEY AUTOINCREMENT,
                    command_id TEXT UNIQUE NOT NULL
                );
            """)
            return db
        } catch {
            return nil
        }
    }

    private static func readExistingLocked(from db: HiroSQLiteDatabase) -> [UUID]? {
        try? db.withStatement("SELECT command_id FROM pulse_history ORDER BY seq ASC;") { stmt -> [UUID] in
            var list: [UUID] = []
            while sqlite3_step(stmt) == SQLITE_ROW {
                if let raw = HiroSQLiteDatabase.columnText(stmt, index: 0), let uuid = UUID(uuidString: raw) {
                    list.append(uuid)
                }
            }
            return list
        }
    }

    private static func persistLocked(_ ids: [UUID], capacity: Int, in database: HiroSQLiteDatabase) throws {
        try database.transaction {
            if !ids.isEmpty {
                try database.withStatement("INSERT OR IGNORE INTO pulse_history(command_id) VALUES (?1);") { stmt in
                    for id in ids {
                        sqlite3_reset(stmt)
                        HiroSQLiteDatabase.bindText(stmt, index: 1, value: id.uuidString)
                        try database.stepDone(stmt)
                    }
                }
            }
            try database.withStatement("""
                DELETE FROM pulse_history
                WHERE seq NOT IN (SELECT seq FROM pulse_history ORDER BY seq DESC LIMIT ?1);
            """) { stmt in
                sqlite3_bind_int64(stmt, 1, Int64(capacity))
                try database.stepDone(stmt)
            }
        }
    }
}
