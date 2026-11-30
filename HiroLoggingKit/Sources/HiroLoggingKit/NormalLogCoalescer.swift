import Foundation

/// Only for diagnostic output. Never use this decision to skip a device or storage operation.
public struct NormalLogCoalescer: Sendable {
    public enum Stream: Hashable, Sendable {
        case pumpPersistence, cgmPersistence, pumpStatus, medtrumNormalState
    }

    private struct Entry: Sendable {
        var message: String
        var emittedAt: TimeInterval
        var suppressed: Int
    }

    private var entries: [Stream: Entry] = [:]

    public init() {}

    /// nil suppresses a repeat; a count emits the original record and summarizes skipped repeats.
    public mutating func record(_ stream: Stream, message: String, at uptime: TimeInterval) -> Int? {
        if var previous = entries[stream], previous.message == message,
           uptime >= previous.emittedAt, uptime - previous.emittedAt < 300 {
            previous.suppressed += 1
            entries[stream] = previous
            return nil
        }
        let count = entries[stream]?.suppressed ?? 0
        entries[stream] = Entry(message: message, emittedAt: uptime, suppressed: 0)
        return count
    }

    public mutating func reset(_ stream: Stream) { entries.removeValue(forKey: stream) }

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
