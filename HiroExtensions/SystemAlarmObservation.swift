import Foundation
import LoopKit
import PrivacyKit

/// Record real AlarmKit alerting/Stop evidence, never infer delivery from a deadline alone.
enum HiroSystemAlarmObservation {
    static func ownsReplay(_ alert: Alert, rows: [JournalAlert]) -> Bool {
        guard let raw = alert.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String,
              let id = UUID(uuidString: raw) else { return false }
        return rows.contains {
            $0.source == alert.identifier.managerIdentifier && $0.kind == alert.identifier.alertIdentifier
                && $0.id == id && $0.systemScheduledAt != nil
        }
    }
    static func observe(alertingIDs: Set<UUID>, now: Date = Date()) {
        let rows = HiroAlertJournal.shared.recent()
        var seen = Set<String>()
        for row in rows {
            let identifier = Alert.Identifier(managerIdentifier: row.source, alertIdentifier: row.kind)
            guard seen.insert(identifier.value).inserted,
                  alertingIDs.contains(row.source == "Trio.mealTimeReminder" ? row.id : CriticalAlertAlarmScheduler.alarmID(for: identifier)),
                  row.triggeredAt == nil, row.acknowledgedAt == nil, row.resolvedAt == nil, row.cancelledAt == nil else { continue }
            HiroAlertJournal.shared.triggered(id: row.id, at: now)
        }
    }
    static func stopped(identifier: Alert.Identifier, occurrence: String?, now: Date = Date()) {
        guard let occurrence, let id = UUID(uuidString: occurrence),
              let row = HiroAlertJournal.shared.recent().first(where: { $0.source == identifier.managerIdentifier && $0.kind == identifier.alertIdentifier }),
              row.id == id, row.resolvedAt == nil, row.cancelledAt == nil else { return }
        HiroAlertJournal.shared.triggered(id: id, at: now)
    }
}
