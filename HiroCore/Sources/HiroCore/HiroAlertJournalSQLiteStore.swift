import Foundation
import SQLite3

public struct HiroJournalAlertRecord: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public let source: String
    public let kind: String
    public var title: String
    public var body: String
    public let issuedAt: Date
    public var scheduledFor: Date?
    public var systemScheduledAt: Date?
    public var triggeredAt: Date?
    public var deliveredAt: Date?
    public var acknowledgedAt: Date?
    public var cancelledAt: Date?
    public var resolvedAt: Date?

    public init(
        id: UUID = UUID(),
        source: String,
        kind: String,
        title: String,
        body: String,
        issuedAt: Date,
        scheduledFor: Date? = nil,
        systemScheduledAt: Date? = nil,
        triggeredAt: Date? = nil,
        deliveredAt: Date? = nil,
        acknowledgedAt: Date? = nil,
        cancelledAt: Date? = nil,
        resolvedAt: Date? = nil
    ) {
        self.id = id
        self.source = source
        self.kind = kind
        self.title = title
        self.body = body
        self.issuedAt = issuedAt
        self.scheduledFor = scheduledFor
        self.systemScheduledAt = systemScheduledAt
        self.triggeredAt = triggeredAt
        self.deliveredAt = deliveredAt
        self.acknowledgedAt = acknowledgedAt
        self.cancelledAt = cancelledAt
        self.resolvedAt = resolvedAt
    }
}

/// SQLite-backed store foundation for the 24-hour alert journal.
public final class HiroAlertJournalSQLiteStore: @unchecked Sendable {
    public static func defaultDatabaseURL() -> URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("HiroCore", isDirectory: true)
            .appendingPathComponent("alert-journal.sqlite")
    }

    private let queue = DispatchQueue(label: "hiro.core.alertJournal.sqlite", qos: .utility)
    private let database: HiroSQLiteDatabase?
    private let retention: TimeInterval

    public init(databaseURL: URL?, retention: TimeInterval = 24 * 3600) {
        self.retention = retention
        let db = try? HiroSQLiteDatabase(url: databaseURL)
        self.database = db
        if let db {
            try? db.execute("""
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
        }
    }

    public func upsert(_ entry: HiroJournalAlertRecord) {
        queue.async { [self] in
            guard let database else { return }
            _ = try? database.withStatement("""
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
                    cancelled_at = COALESCE(excluded.cancelled_at, alert_journal.cancelled_at),
                    resolved_at = COALESCE(excluded.resolved_at, alert_journal.resolved_at);
            """) { stmt in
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
                _ = sqlite3_step(stmt)
            }
        }
    }

    public func recent(now: Date = Date()) -> [HiroJournalAlertRecord] {
        queue.sync { () -> [HiroJournalAlertRecord] in
            guard let database else { return [] }
            let cutoff = now.addingTimeInterval(-retention).timeIntervalSince1970
            let result: [HiroJournalAlertRecord]? = try? database.withStatement("""
                SELECT id, source, kind, title, body, issued_at, scheduled_for,
                       system_scheduled_at, triggered_at, delivered_at, acknowledged_at, cancelled_at, resolved_at
                FROM alert_journal
                WHERE issued_at >= ?1
                ORDER BY COALESCE(triggered_at, issued_at) DESC;
            """) { stmt -> [HiroJournalAlertRecord] in
                sqlite3_bind_double(stmt, 1, cutoff)
                var rows: [HiroJournalAlertRecord] = []
                while sqlite3_step(stmt) == SQLITE_ROW {
                    guard let idStr = HiroSQLiteDatabase.columnText(stmt, index: 0),
                          let id = UUID(uuidString: idStr),
                          let source = HiroSQLiteDatabase.columnText(stmt, index: 1),
                          let kind = HiroSQLiteDatabase.columnText(stmt, index: 2)
                    else { continue }
                    rows.append(HiroJournalAlertRecord(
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
            return result ?? []
        }
    }

    public func pruneSync(now: Date = Date()) {
        queue.sync {
            guard let database else { return }
            let cutoff = now.addingTimeInterval(-retention).timeIntervalSince1970
            _ = try? database.withStatement("DELETE FROM alert_journal WHERE issued_at < ?1;") { stmt in
                sqlite3_bind_double(stmt, 1, cutoff)
                _ = sqlite3_step(stmt)
            }
        }
    }
}
