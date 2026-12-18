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
    private let database: HiroSQLiteDatabase?
    private let capacity: Int
    private let cache: OSAllocatedUnfairLock<CacheState>

    public init(
        databaseURL: URL?,
        capacity: Int = 4096,
        legacyDefaults: UserDefaults? = nil,
        legacyKey: String = "hiro.medtrum.basalPulseHistory.commands.v1"
    ) {
        self.capacity = max(1, capacity)
        let db = try? HiroSQLiteDatabase(url: databaseURL)
        self.database = db

        var loaded: [UUID] = []
        if let db {
            try? db.execute("""
                CREATE TABLE IF NOT EXISTS pulse_history (
                    seq INTEGER PRIMARY KEY AUTOINCREMENT,
                    command_id TEXT UNIQUE NOT NULL
                );
            """)
            let existing: [UUID]? = try? db.withStatement("SELECT command_id FROM pulse_history ORDER BY seq ASC;") { stmt -> [UUID] in
                var list: [UUID] = []
                while sqlite3_step(stmt) == SQLITE_ROW {
                    if let raw = HiroSQLiteDatabase.columnText(stmt, index: 0), let uuid = UUID(uuidString: raw) {
                        list.append(uuid)
                    }
                }
                return list
            }
            if let existing {
                loaded = existing
            }
        }

        var migratedIDs: [UUID] = []
        if let legacyDefaults, let saved = legacyDefaults.stringArray(forKey: legacyKey) {
            let existingSet = Set(loaded)
            for raw in saved {
                if let uuid = UUID(uuidString: raw), !existingSet.contains(uuid) {
                    loaded.append(uuid)
                    migratedIDs.append(uuid)
                }
            }
            legacyDefaults.removeObject(forKey: legacyKey)
        }

        let retained = Array(loaded.suffix(self.capacity))
        self.cache = OSAllocatedUnfairLock(initialState: CacheState(ordered: retained, set: Set(retained)))

        if let db, !migratedIDs.isEmpty {
            let cap = self.capacity
            queue.async {
                Self.persistLocked(migratedIDs, capacity: cap, in: db)
            }
        }
    }

    public func record(_ ids: [UUID]) {
        guard !ids.isEmpty else { return }
        let added: [UUID] = cache.withLock { state in
            var newlyInserted: [UUID] = []
            for id in ids where state.set.insert(id).inserted {
                state.ordered.append(id)
                newlyInserted.append(id)
            }
            if state.ordered.count > capacity {
                state.ordered.removeFirst(state.ordered.count - capacity)
                state.set = Set(state.ordered)
            }
            return newlyInserted
        }
        guard !added.isEmpty, let database else { return }
        let cap = capacity
        queue.async {
            Self.persistLocked(added, capacity: cap, in: database)
        }
    }

    public func contains(_ id: UUID?) -> Bool {
        guard let id else { return false }
        return cache.withLock { $0.set.contains(id) }
    }

    public func flush() {
        queue.sync {}
    }

    private static func persistLocked(_ ids: [UUID], capacity: Int, in database: HiroSQLiteDatabase) {
        try? database.transaction {
            try database.withStatement("INSERT OR IGNORE INTO pulse_history(command_id) VALUES (?1);") { stmt in
                for id in ids {
                    sqlite3_reset(stmt)
                    HiroSQLiteDatabase.bindText(stmt, index: 1, value: id.uuidString)
                    _ = sqlite3_step(stmt)
                }
            }
            try database.withStatement("""
                DELETE FROM pulse_history
                WHERE seq NOT IN (SELECT seq FROM pulse_history ORDER BY seq DESC LIMIT ?1);
            """) { stmt in
                sqlite3_bind_int64(stmt, 1, Int64(capacity))
                _ = sqlite3_step(stmt)
            }
        }
    }
}
