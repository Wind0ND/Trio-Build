import Foundation

/// Output-layer coalescer for repetitive routine logs. Never used to skip device or storage work.
public struct HiroLogCoalescer: Sendable {
    public enum Stream: Hashable, Sendable {
        case pumpPersistence, cgmPersistence, pumpStatus, medtrumNormalState
    }

    public struct Summary: Equatable, Sendable {
        public let message: String
        public let suppressedCount: Int

        public init(message: String, suppressedCount: Int) {
            self.message = message
            self.suppressedCount = suppressedCount
        }
    }

    public struct Emission: Equatable, Sendable {
        public let previousSummary: Summary?
        public let repeatedCurrentCount: Int

        public init(previousSummary: Summary?, repeatedCurrentCount: Int) {
            self.previousSummary = previousSummary
            self.repeatedCurrentCount = repeatedCurrentCount
        }
    }

    private struct Entry: Sendable {
        var message: String
        var emittedAt: TimeInterval
        var suppressed: Int
    }

    private static let windowDuration: TimeInterval = 300
    private var entries: [Stream: Entry] = [:]

    public init() {}

    /// Returns `nil` when `message` repeats within the coalescing window.
    /// Otherwise returns the emission descriptor so callers attribute suppressed counts to the actual repeated message.
    public mutating func record(_ stream: Stream, message: String, at bootTime: TimeInterval) -> Emission? {
        if var previous = entries[stream] {
            if previous.message == message {
                if bootTime >= previous.emittedAt, bootTime - previous.emittedAt < Self.windowDuration {
                    previous.suppressed += 1
                    entries[stream] = previous
                    return nil
                }
                let repeated = previous.suppressed
                entries[stream] = Entry(message: message, emittedAt: bootTime, suppressed: 0)
                return Emission(previousSummary: nil, repeatedCurrentCount: repeated)
            }
            let summary = previous.suppressed > 0 ? Summary(message: previous.message, suppressedCount: previous.suppressed) : nil
            entries[stream] = Entry(message: message, emittedAt: bootTime, suppressed: 0)
            return Emission(previousSummary: summary, repeatedCurrentCount: 0)
        }
        entries[stream] = Entry(message: message, emittedAt: bootTime, suppressed: 0)
        return Emission(previousSummary: nil, repeatedCurrentCount: 0)
    }

    public mutating func flush(_ stream: Stream) -> Summary? {
        guard let previous = entries.removeValue(forKey: stream), previous.suppressed > 0 else { return nil }
        return Summary(message: previous.message, suppressedCount: previous.suppressed)
    }

    public static func appStream(isDebug: Bool, category: String, message: String, file: String) -> Stream? {
        guard isDebug else { return nil }
        if category == "Storage", file == "PersistedProperty.swift" {
            if message == "Saved persisted value 'PumpManagerState'" { return .pumpPersistence }
            if message == "Saved persisted value 'CGMManagerState'" { return .cgmPersistence }
        }
        if category == "Pump", file == "DeviceDataManager.swift", message.hasPrefix("Pump status: ") {
            return .pumpStatus
        }
        return nil
    }

    public static func isRoutineMedtrumState(managerIdentifier: String, message: String) -> Bool {
        guard managerIdentifier == "Medtrum",
              message.hasPrefix("[INFO] PeripheralManager.swift - parseStateUpdate("),
              message.contains("\"state\":32"),
              let marker = message.range(of: "State update: "),
              let data = String(message[marker.upperBound...]).data(using: .utf8),
              let packet = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              Set(packet.keys) == Set(["state", "activeAlarms", "invalidPayload", "truncated"]),
              let state = packet["state"] as? NSNumber, state.doubleValue == 32,
              let alarms = packet["activeAlarms"] as? [Any], alarms.isEmpty,
              let invalid = packet["invalidPayload"] as? Bool, !invalid,
              let truncated = packet["truncated"] as? Bool, !truncated
        else { return false }
        return true
    }
}
