//
//  OSLog.swift
//  OttaiKit
//
//  Copyright (c) 2026 Nightscout Foundation.
//  Licensed under the MIT License. See LICENSE in the project root.
//

import Combine
import OSLog

public final class OttaiLogger: @unchecked Sendable {
    private static let ioQueue = DispatchQueue(label: "org.loopkit.OttaiKit.fileLogger", qos: .utility)
    private static let sharedFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        return formatter
    }()

    private let logger: Logger

    public init(category: String) {
        logger = Logger(subsystem: "org.loopkit.OttaiKit", category: category)
    }

    public func debug(_ msg: String, file: String = #file, _ function: String = #function, _ line: Int = #line) {
        let message = "\(file.file) - \(function)#\(line): \(msg)"
        logger.debug("\(message, privacy: .private)")
        writeToFile(message, .debug)
    }

    public func info(_ msg: String, file: String = #file, _ function: String = #function, _ line: Int = #line) {
        let message = "\(file.file) - \(function)#\(line): \(msg)"
        logger.info("\(message, privacy: .private)")
        writeToFile(message, .info)
    }

    public func warning(_ msg: String, file: String = #file, _ function: String = #function, _ line: Int = #line) {
        let message = "\(file.file) - \(function)#\(line): \(msg)"
        logger.warning("\(message, privacy: .private)")
        writeToFile(message, .notice)
    }

    public func error(_ msg: String, file: String = #file, _ function: String = #function, _ line: Int = #line) {
        let message = "\(file.file) - \(function)#\(line): \(msg)"
        logger.error("\(message, privacy: .private)")
        writeToFile(message, .error)
    }

    private func writeToFile(_ msg: String, _ type: OSLogEntryLog.Level) {
        let levelText = getLevel(type)
        let now = Date.now
        Self.ioQueue.async {
            let fm = FileManager.default
            let dirURL = Self.logDirectoryURL()
            let fileURL = dirURL.appendingPathComponent("ottai_log.txt")
            let prevURL = dirURL.appendingPathComponent("ottai_log_prev.txt")
            let dayStart = Calendar.current.startOfDay(for: now)

            if !fm.fileExists(atPath: dirURL.path) {
                try? fm.createDirectory(at: dirURL, withIntermediateDirectories: true)
                var target = dirURL
                var values = URLResourceValues()
                values.isExcludedFromBackup = true
                try? target.setResourceValues(values)
                try? fm.setAttributes(
                    [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication],
                    ofItemAtPath: dirURL.path
                )
            }

            if !fm.fileExists(atPath: fileURL.path) {
                fm.createFile(
                    atPath: fileURL.path,
                    contents: nil,
                    attributes: [
                        .creationDate: dayStart,
                        .protectionKey: FileProtectionType.completeUntilFirstUserAuthentication
                    ]
                )
            } else if let attributes = try? fm.attributesOfItem(atPath: fileURL.path),
                      let creationDate = attributes[.creationDate] as? Date,
                      creationDate < dayStart
            {
                try? fm.removeItem(atPath: prevURL.path)
                try? fm.moveItem(atPath: fileURL.path, toPath: prevURL.path)
                fm.createFile(
                    atPath: fileURL.path,
                    contents: nil,
                    attributes: [
                        .creationDate: dayStart,
                        .protectionKey: FileProtectionType.completeUntilFirstUserAuthentication
                    ]
                )
            }

            let timestamp = Self.sharedFormatter.string(from: now)
            let logEntry = "[\(timestamp) \(levelText)] \(msg)\n"
            if let data = logEntry.data(using: .utf8) {
                try? data.append(fileURL: fileURL)
            }
        }
    }

    private static func logDirectoryURL() -> URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ottai", isDirectory: true)
    }

    private static func legacyDocumentsLogDirectoryURL() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ottai", isDirectory: true)
    }

    public func getDebugLogs() -> [URL] {
        Self.ioQueue.sync {
            let fm = FileManager.default
            var items: [URL] = []
            for base in [Self.logDirectoryURL(), Self.legacyDocumentsLogDirectoryURL()] {
                for name in ["ottai_log.txt", "ottai_log_prev.txt"] {
                    let candidate = base.appendingPathComponent(name)
                    if fm.fileExists(atPath: candidate.path), !items.contains(where: { $0.path == candidate.path }) {
                        items.append(candidate)
                    }
                }
            }
            return items
        }
    }

    private func getLevel(_ type: OSLogEntryLog.Level) -> String {
        switch type {
        case .info:
            return "INFO"
        case .notice:
            return "WARNING"
        case .error:
            return "ERROR"
        case .fault:
            return "FAULT"
        case .debug:
            return "DEBUG"
        default:
            return "UNKNOWN"
        }
    }
}

private extension Data {
    func append(fileURL: URL) throws {
        if let fileHandle = FileHandle(forWritingAtPath: fileURL.path) {
            defer {
                fileHandle.closeFile()
            }
            fileHandle.seekToEndOfFile()
            fileHandle.write(self)
        } else {
            try write(to: fileURL, options: .atomic)
        }
    }
}

private extension String {
    var file: String { components(separatedBy: "/").last ?? "" }
}

/// Ring buffer of the most recent CN wire exchanges, rendered on screen so a failing
/// sign-in can be diagnosed without exporting `ottai_log.txt`.
public final class OttaiWireTrace: @unchecked Sendable {
    public static let shared = OttaiWireTrace()
    private let lock = NSLock()
    private var lines: [String] = []
    private let limit = 80

    public func append(_ text: String) {
        lock.lock()
        defer { lock.unlock() }
        lines.append(text)
        if lines.count > limit {
            lines.removeFirst(lines.count - limit)
        }
    }

    public var snapshot: [String] {
        lock.lock()
        defer { lock.unlock() }
        return lines
    }

    public func clear() {
        lock.lock()
        lines.removeAll()
        lock.unlock()
    }
}

