import Foundation
import HiroCore
import os

enum TrioLogger {
    private struct State: Sendable {
        var sink: any LogSink
        var installed: Bool
        var capture: (any LogSink)?
        var lastTimestamp = Date.distantPast
        var normalLogs = HiroLogCoalescer()
    }

    private static let earlySink = InMemoryLogSink()
    private static let state = OSAllocatedUnfairLock(initialState: State(sink: earlySink, installed: false))

    static var sink: any LogSink {
        state.withLock { $0.sink }
    }

    static func install(_ sink: any LogSink) {
        state.withLock { state in
            // Replay records logged before the first install so they still reach the real sink.
            if !state.installed {
                earlySink.snapshot().forEach(sink.accept)
            }
            state.sink = sink
            state.installed = true
        }
    }

    // Tests read records here; the test host app's own install can't replace it mid-test
    static func capturing(into sink: any LogSink, _ body: () -> Void) {
        state.withLock { $0.capture = sink }
        defer { state.withLock { $0.capture = nil } }
        body()
    }

    static func log(
        _ level: LogLevel,
        _ category: Logger.Category,
        _ message: String,
        printToConsole: Bool = true,
        file: String,
        function: String,
        line: UInt
    ) {
        let fileName = file.lastPathComponentFast
        let bootTime = HiroClock.bootTime()
        // Strictly increasing within the process, so equal or backward wall clock steps keep call order.
        let emission: (Date, any LogSink, HiroLogCoalescer.Emission?)? = state.withLock { state in
            var coalesced: HiroLogCoalescer.Emission?
            if let stream = HiroLogCoalescer.appStream(
                isDebug: level == .debug, category: category.name, message: message, file: fileName
            ) {
                guard let result = state.normalLogs.record(stream, message: message, at: bootTime) else {
                    return nil
                }
                coalesced = result
            }
            let timestamp = max(Date(), state.lastTimestamp.addingTimeInterval(0.000_001))
            state.lastTimestamp = timestamp
            return (timestamp, state.capture ?? state.sink, coalesced)
        }
        guard let (timestamp, sink, coalesced) = emission else { return }

        if let summary = coalesced?.previousSummary {
            let summaryText = "\(summary.message) [coalesced \(summary.suppressedCount) repeated normal updates]"
            emit(
                timestamp: timestamp.addingTimeInterval(-0.000_000_5),
                level: level,
                category: category,
                message: summaryText,
                fileName: fileName,
                function: function,
                line: line,
                printToConsole: printToConsole,
                sink: sink
            )
        }

        let repeated = coalesced?.repeatedCurrentCount ?? 0
        let output = repeated > 0 ? "\(message) [coalesced \(repeated) repeated normal updates]" : message
        emit(
            timestamp: timestamp,
            level: level,
            category: category,
            message: output,
            fileName: fileName,
            function: function,
            line: line,
            printToConsole: printToConsole,
            sink: sink
        )
    }

    private static func emit(
        timestamp: Date,
        level: LogLevel,
        category: Logger.Category,
        message: String,
        fileName: String,
        function: String,
        line: UInt,
        printToConsole: Bool,
        sink: any LogSink
    ) {
        let record = LogRecord(
            timestamp: timestamp,
            level: level,
            category: category.name,
            message: message,
            file: fileName,
            function: function,
            line: line,
            launchID: LaunchID.current
        )
        if printToConsole {
            category.osLogger.log(
                level: level.osLogType,
                "\(fileName, privacy: .public) - \(function, privacy: .public) - \(line) \(level.linePrefix, privacy: .public)\(message, privacy: .public)"
            )
        }
        sink.accept(record)
    }
}

extension Logger.Category {
    private static let osLoggers: [Logger.Category: os.Logger] = {
        let subsystem = Bundle.main.bundleIdentifier ?? "org.nightscout.Trio"
        return Dictionary(uniqueKeysWithValues: allCases.map { ($0, os.Logger(subsystem: subsystem, category: $0.name)) })
    }()

    var osLogger: os.Logger {
        Self.osLoggers[self] ?? os.Logger()
    }
}

private extension LogLevel {
    var linePrefix: String {
        switch self {
        case .debug: return "DEV: "
        case .info: return "INFO: "
        case .notice: return "NOTICE: "
        case .warning: return "WARN: "
        case .error: return "ERR: "
        case .fault: return "FAULT: "
        }
    }
}

private extension String {
    var lastPathComponentFast: String {
        guard let slash = lastIndex(of: "/") else { return self }
        return String(self[index(after: slash)...])
    }
}
