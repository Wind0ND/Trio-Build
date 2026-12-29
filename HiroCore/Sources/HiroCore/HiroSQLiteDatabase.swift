import Dispatch
import Foundation
import SQLite3

private let SQLITE_TRANSIENT = unsafeBitCast(OpaquePointer(bitPattern: -1), to: sqlite3_destructor_type.self)

public enum HiroSQLiteError: Error, LocalizedError {
    case openFailed(code: Int32, message: String)
    case prepareFailed(code: Int32, message: String)
    case stepFailed(code: Int32, message: String)
    case corruptDatabase

    public var isDatabaseCorruption: Bool {
        switch self {
        case .corruptDatabase:
            return true
        case let .openFailed(code, _), let .prepareFailed(code, _), let .stepFailed(code, _):
            let base = code & 0xFF
            return base == SQLITE_CORRUPT || base == SQLITE_NOTADB
        }
    }

    public var errorDescription: String? {
        switch self {
        case let .openFailed(code, message):
            return "SQLite open failed (\(code)): \(message)"
        case let .prepareFailed(code, message):
            return "SQLite prepare failed (\(code)): \(message)"
        case let .stepFailed(code, message):
            return "SQLite step failed (\(code)): \(message)"
        case .corruptDatabase:
            return "SQLite quick_check failed"
        }
    }
}

/// Lightweight thread-safe SQLite3 wrapper with WAL mode and corruption self-healing.
public final class HiroSQLiteDatabase: @unchecked Sendable {
    private let queue = DispatchQueue(label: "com.hiro.sqlite.database")
    private let queueKey = DispatchSpecificKey<Void>()
    private var handle: OpaquePointer?
    private var savepointDepth = 0
    public let url: URL?

    public init(url: URL?) throws {
        self.url = url
        queue.setSpecific(key: queueKey, value: ())
        do {
            try openAndConfigure()
        } catch let sqlError as HiroSQLiteError where sqlError.isDatabaseCorruption {
            guard let url else { throw sqlError }
            close()
            Self.moveCorruptAside(url: url)
            try openAndConfigure()
        } catch {
            close()
            throw error
        }
    }

    deinit {
        close()
    }

    private func serialized<T>(_ body: () throws -> T) rethrows -> T {
        if DispatchQueue.getSpecific(key: queueKey) != nil {
            return try body()
        }
        return try queue.sync(execute: body)
    }

    private func openAndConfigure() throws {
        try serialized {
            let path: String
            let isNewFile: Bool
            if let url {
                var folder = url.deletingLastPathComponent()
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                var folderValues = URLResourceValues()
                folderValues.isExcludedFromBackup = true
                try? folder.setResourceValues(folderValues)
                try? FileManager.default.setAttributes(
                    [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication],
                    ofItemAtPath: folder.path
                )
                isNewFile = !FileManager.default.fileExists(atPath: url.path)
                path = url.path
            } else {
                isNewFile = false
                path = ":memory:"
            }

            var db: OpaquePointer?
            let flags = SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_FULLMUTEX
            let rc = sqlite3_open_v2(path, &db, flags, nil)
            guard rc == SQLITE_OK, let db else {
                let message = db.flatMap { sqlite3_errmsg($0) }.map { String(cString: $0) } ?? "unknown"
                if let db { sqlite3_close_v2(db) }
                throw HiroSQLiteError.openFailed(code: rc, message: message)
            }
            handle = db

            if isNewFile, var target = url {
                var values = URLResourceValues()
                values.isExcludedFromBackup = true
                try? target.setResourceValues(values)
            }

            try execute("PRAGMA journal_mode=WAL; PRAGMA synchronous=NORMAL; PRAGMA busy_timeout=5000;")
            if let url {
                for suffix in ["", "-wal", "-shm"] {
                    let candidatePath = url.path + suffix
                    if FileManager.default.fileExists(atPath: candidatePath) {
                        try? FileManager.default.setAttributes(
                            [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication],
                            ofItemAtPath: candidatePath
                        )
                    }
                }
            }
            let checkResult: String? = try withStatement("PRAGMA quick_check;") { stmt in
                guard sqlite3_step(stmt) == SQLITE_ROW else { return nil }
                return Self.columnText(stmt, index: 0)
            }
            guard checkResult?.lowercased() == "ok" else {
                throw HiroSQLiteError.corruptDatabase
            }
        }
    }

    private func close() {
        serialized {
            if let handle {
                sqlite3_close_v2(handle)
                self.handle = nil
            }
        }
    }

    private static func moveCorruptAside(url: URL) {
        let stamp = Int(Date().timeIntervalSince1970)
        let uniqueSuffix = ".corrupt-\(stamp)-\(UUID().uuidString.prefix(8))"
        for suffix in ["", "-wal", "-shm"] {
            let source = URL(fileURLWithPath: url.path + suffix)
            guard FileManager.default.fileExists(atPath: source.path) else { continue }
            var destination = URL(fileURLWithPath: source.path + uniqueSuffix)
            try? FileManager.default.moveItem(at: source, to: destination)
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try? destination.setResourceValues(values)
        }
        let folder = url.deletingLastPathComponent()
        let prefix = url.lastPathComponent
        if let siblings = try? FileManager.default.contentsOfDirectory(atPath: folder.path) {
            let corruptFiles = siblings
                .filter { $0.hasPrefix(prefix) && $0.contains(".corrupt-") }
                .sorted()
            if corruptFiles.count > 6 {
                for stale in corruptFiles.dropLast(6) {
                    try? FileManager.default.removeItem(at: folder.appendingPathComponent(stale))
                }
            }
        }
    }

    public func execute(_ sql: String) throws {
        try serialized {
            guard let handle else {
                throw HiroSQLiteError.openFailed(code: SQLITE_MISUSE, message: "Database closed")
            }
            var errMsg: UnsafeMutablePointer<CChar>?
            let rc = sqlite3_exec(handle, sql, nil, nil, &errMsg)
            if rc != SQLITE_OK {
                let message = errMsg.map { String(cString: $0) } ?? String(cString: sqlite3_errmsg(handle))
                if let errMsg { sqlite3_free(errMsg) }
                throw HiroSQLiteError.stepFailed(code: rc, message: message)
            }
        }
    }

    public func withStatement<T>(_ sql: String, _ body: (OpaquePointer) throws -> T) throws -> T {
        try serialized {
            guard let handle else {
                throw HiroSQLiteError.openFailed(code: SQLITE_MISUSE, message: "Database closed")
            }
            var stmt: OpaquePointer?
            let rc = sqlite3_prepare_v2(handle, sql, -1, &stmt, nil)
            guard rc == SQLITE_OK, let stmt else {
                throw HiroSQLiteError.prepareFailed(code: rc, message: String(cString: sqlite3_errmsg(handle)))
            }
            defer { sqlite3_finalize(stmt) }
            return try body(stmt)
        }
    }

    public func stepDone(_ stmt: OpaquePointer) throws {
        try serialized {
            let rc = sqlite3_step(stmt)
            guard rc == SQLITE_DONE || rc == SQLITE_ROW else {
                throw HiroSQLiteError.stepFailed(code: rc, message: lastErrorMessage())
            }
        }
    }

    public func transaction<T>(_ body: () throws -> T) throws -> T {
        try serialized {
            if savepointDepth > 0 {
                let depth = savepointDepth
                let name = "hiro_sp_\(depth)"
                try execute("SAVEPOINT \(name);")
                savepointDepth += 1
                do {
                    let value = try body()
                    try execute("RELEASE SAVEPOINT \(name);")
                    savepointDepth -= 1
                    return value
                } catch {
                    try? execute("ROLLBACK TO SAVEPOINT \(name); RELEASE SAVEPOINT \(name);")
                    savepointDepth -= 1
                    throw error
                }
            }
            try execute("BEGIN IMMEDIATE;")
            savepointDepth = 1
            do {
                let value = try body()
                try execute("COMMIT;")
                savepointDepth = 0
                return value
            } catch {
                try? execute("ROLLBACK;")
                savepointDepth = 0
                throw error
            }
        }
    }

    // MARK: - Bind & Column Helpers

    public func lastErrorMessage() -> String {
        serialized {
            guard let handle else { return "Database closed" }
            return String(cString: sqlite3_errmsg(handle))
        }
    }

    public static func bindText(_ stmt: OpaquePointer, index: Int32, value: String?) {
        if let value {
            value.withCString { cStr in
                _ = sqlite3_bind_text(stmt, index, cStr, -1, SQLITE_TRANSIENT)
            }
        } else {
            sqlite3_bind_null(stmt, index)
        }
    }

    public static func bindDouble(_ stmt: OpaquePointer, index: Int32, value: Double?) {
        if let value {
            sqlite3_bind_double(stmt, index, value)
        } else {
            sqlite3_bind_null(stmt, index)
        }
    }

    public static func bindInt(_ stmt: OpaquePointer, index: Int32, value: Int?) {
        if let value {
            sqlite3_bind_int64(stmt, index, Int64(value))
        } else {
            sqlite3_bind_null(stmt, index)
        }
    }

    public static func columnText(_ stmt: OpaquePointer, index: Int32) -> String? {
        guard sqlite3_column_type(stmt, index) != SQLITE_NULL,
              let cStr = sqlite3_column_text(stmt, index)
        else { return nil }
        return String(cString: cStr)
    }

    public static func columnDouble(_ stmt: OpaquePointer, index: Int32) -> Double? {
        guard sqlite3_column_type(stmt, index) != SQLITE_NULL else { return nil }
        return sqlite3_column_double(stmt, index)
    }

    public static func columnInt(_ stmt: OpaquePointer, index: Int32) -> Int? {
        guard sqlite3_column_type(stmt, index) != SQLITE_NULL else { return nil }
        return Int(sqlite3_column_int64(stmt, index))
    }
}
