import CoreData
import Foundation
import LoopKit
import PrivacyKit

extension HiroAlarmControls {
    func isSilent(_ id: Alert.Identifier) -> Bool {
        ringDuration(manager: id.managerIdentifier, identifier: id.alertIdentifier) == 0
    }
}

// A catalog slug is stable across successive alarms. The numeric end of a
// Tandem identifier and Omni's formatted fault message are occurrence data.
extension AlertCatalogRegistry {
    static func focusID(for entry: Alert.CatalogEntry) -> String {
        let id = entry.identifier
        if let template = tandemTemplate(for: id) { return template.id }
        if id.managerIdentifier == "Omni:pumpFault" {
            return "Omni:pumpFault." + String(describing: entry.concept)
        }
        return entry.id
    }

    static let focusEntries: [Alert.CatalogEntry] = {
        let faults = ["14", "18", "1C", "00"].compactMap {
            lookup(Alert.Identifier(managerIdentifier: "Omni:pumpFault", alertIdentifier: "Fault Event Code 0x" + $0))
        }
        let steps = NotLoopingMonitor.focusSteps.compactMap { lookup($0.id) }
        var seen = Set<String>()
        return (steps + entries + faults).filter { seen.insert(focusID(for: $0)).inserted }
    }()
}

extension Alert {
    // Keep the alert's medical severity, app snooze and device acknowledgement
    // independent of the user's choice of audible channel.
    static let hiroFocusKey = "hiro.overrideFocus"
    var hiroOverridesFocus: Bool {
        (metadata?[Self.hiroFocusKey]?.wrapped as? Bool) ?? (interruptionLevel == .critical)
    }
    var hiroUsesAlarm: Bool { hiroOverridesFocus && sound?.filename != nil }
}

#if canImport(AlarmKit)
import AlarmKit
import AppIntents
#endif
/// Stop can arrive before service restoration; retain only its ID/time, never resolve APS here.
enum HiroMealAlarmActions {
    static let changed = Notification.Name("hiro.mealAlarm.stopped")
    static let key = "hiro.mealAlarm.stop.v1"
    static func stopped(id: UUID, at date: Date = Date()) {
        UserDefaults.standard.set(["id": id.uuidString, "at": date], forKey: key)
        Foundation.NotificationCenter.default.post(name: changed, object: nil)
    }
    static func take(for id: UUID, now: Date = Date()) -> Date? {
        guard let saved = UserDefaults.standard.dictionary(forKey: key), saved["id"] as? String == id.uuidString,
              let date = saved["at"] as? Date else { return nil }
        UserDefaults.standard.removeObject(forKey: key)
        return date <= now.addingTimeInterval(30) && now.timeIntervalSince(date) < 360 * 60 ? min(date, now) : nil
    }
}
/// A tap on a live presentation acts on that occurrence only. Opening the
/// journal from Home or the extensions menu remains a read-only operation.
@MainActor enum HiroAlertBannerAction {
    // A foreground transition alone is never a tap. For an untargeted Live Activity
    // continuation require exactly one alarm and a matching, still-open occurrence.
    static func ringingOccurrence(ids: Set<UUID>, records: [JournalAlert]) -> UUID? {
        guard ids.count == 1, let id = ids.first else { return nil }
        let matches = records.filter { row in
            guard row.systemScheduledAt != nil,
                  activeRecord(row.id, in: records) != nil else { return false }
            let identifier = Alert.Identifier(managerIdentifier: row.source, alertIdentifier: row.kind)
            if identifier == .mealTimeReminderEat { return row.id == id }
            return CriticalAlertAlarmScheduler.alarmID(for: identifier) == id
        }
        return matches.count == 1 ? matches.first?.id : nil
    }

    static func openRingingAlarm() async {
        #if canImport(AlarmKit)
        guard #available(iOS 26, *), let alarms = try? AlarmManager.shared.alarms else { return }
        let ids = Set(alarms.filter { $0.state == .alerting }.map(\.id))
        guard ids.count == 1, let id = ids.first else { return }
        if id == HiroDataAlarm.currentID {
            await open(occurrence: id)
        } else if let occurrence = ringingOccurrence(ids: ids, records: HiroAlertJournal.shared.recent()) {
            await open(occurrence: occurrence)
        }
        #endif
    }

    static func open(occurrence: UUID?, presentedIdentifier: Alert.Identifier? = nil) async {
        #if canImport(AlarmKit)
        if #available(iOS 26, *), let id = occurrence, id == HiroDataAlarm.currentID {
            guard (try? AlarmManager.shared.alarms.contains { $0.id == id && $0.state == .alerting }) == true else { return }
            do { try AlarmManager.shared.stop(id: id) }
            catch { warning(.alerts, "Stopping the data alarm failed", error: error); return }
            HiroAlertHistoryNavigation.shared.request(occurrence: HiroDataAlarm.observed(id, stopped: true))
            return
        }
        #endif
        await open(occurrence: occurrence, navigation: .shared) { await stop($0, presentedIdentifier: presentedIdentifier) }
    }

    static func open(occurrence: UUID?, navigation: HiroAlertHistoryNavigation,
                     stop: (UUID) async -> Void) async {
        if let occurrence { await stop(occurrence) }
        navigation.request(occurrence: occurrence)
    }

    static func activeRecord(_ occurrence: UUID, in records: [JournalAlert]) -> JournalAlert? {
        guard let record = records.first(where: { $0.id == occurrence }),
              record.acknowledgedAt == nil, record.cancelledAt == nil, record.resolvedAt == nil,
              !records.contains(where: { $0.id != occurrence && $0.source == record.source &&
                  $0.kind == record.kind && $0.issuedAt >= record.issuedAt })
        else { return nil }
        return record
    }

    private static func stop(_ occurrence: UUID, presentedIdentifier: Alert.Identifier?) async {
        let record = activeRecord(occurrence, in: HiroAlertJournal.shared.recent())
        let recordedIdentifier = record.map { Alert.Identifier(managerIdentifier: $0.source, alertIdentifier: $0.kind) }
        guard let identifier = recordedIdentifier ?? presentedIdentifier else { return }
        #if canImport(AlarmKit)
        if #available(iOS 26, *), record?.systemScheduledAt != nil {
            let directMeal = identifier == .mealTimeReminderEat
            let id = directMeal ? occurrence : CriticalAlertAlarmScheduler.alarmID(for: identifier)
            do {
                guard try AlarmManager.shared.alarms.contains(where: { $0.id == id && $0.state == .alerting }) else { return }
                try AlarmManager.shared.stop(id: id)
            } catch {
                warning(.alerts, "Stopping the alarm opened from its banner failed", error: error)
                return
            }
            HiroAlertJournal.shared.triggered(id: occurrence)
            if directMeal {
                HiroAlertJournal.shared.acknowledge(id: occurrence)
                HiroMealAlarmActions.stopped(id: occurrence)
                return
            }
            if CriticalAlertAlarmScheduler.isProtectedShortTemp(identifier),
               await HiroBasalPulseAlarms.shared.stopped(identifier) {
                HiroAlertJournal.shared.acknowledge(id: occurrence)
                return
            }
        }
        #endif
        let manager = TrioApp.resolver.resolve(TrioAlertManager.self) as? BaseTrioAlertManager
        manager?.stopFromHiroBanner(identifier: identifier, occurrence: occurrence, issuedAt: record?.issuedAt)
    }
}

#if canImport(AlarmKit)
@available(iOS 26, *) struct StopMealReminderIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Stop Meal Reminder"
    static var isDiscoverable: Bool = false
    @Parameter(title: "Alarm") var alarm: String
    init() {}
    init(id: UUID) { alarm = id.uuidString }
    func perform() async throws -> some IntentResult {
        if let id = UUID(uuidString: alarm) {
            HiroAlertJournal.shared.triggered(id: id)
            HiroAlertJournal.shared.acknowledge(id: id)
            HiroMealAlarmActions.stopped(id: id)
        }
        return .result()
    }
}

@available(iOS 26, *) struct OpenAlertHistoryIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "View Alert History"
    static var isDiscoverable: Bool = false
    static var openAppWhenRun: Bool = true
    @Parameter(title: "Occurrence") var occurrence: String?
    init() {}
    init(occurrence: String?) { self.occurrence = occurrence }
    func perform() async throws -> some IntentResult {
        await HiroAlertBannerAction.open(occurrence: occurrence.flatMap(UUID.init(uuidString:)))
        return .result()
    }
}
#endif

extension HiroHighRepeatPolicy {
    // PumpHistoryStorage writes both manual pump and external doses as non-SMB boluses.
    // Read completed doses only. A backdated entry uses the injection timestamp, never its save time.
    static func confirmedBolusDate(_ event: PumpEventStored) -> Date? {
        guard event.type == PumpEventStored.EventType.bolus.rawValue, !event.isMutable,
              event.isSimulated?.boolValue == false, let bolus = event.bolus, !bolus.isSMB,
              let amount = bolus.amount, amount.decimalValue > 0 else { return nil }
        return event.timestamp
    }

    static func observingIDs(
        alarms: [GlucoseAlert], level: Decimal, now: Date, simulated: Bool,
        stack: CoreDataStack = .shared, defaults: UserDefaults = .standard
    ) async -> Set<UUID> {
        var windows = [UUID: Window]()
        for alarm in alarms where alarm.type == .high {
            if simulated || !alarm.shouldEvaluate || GlucoseAlertCoordinator.shouldRetract(
                type: .high, latestMgDL: level, thresholdMgDL: alarm.thresholdMgDL
            ) {
                clear(alarm.id, defaults: defaults)
            } else if level >= alarm.thresholdMgDL {
                windows[alarm.id] = window(for: alarm.id, at: now, defaults: defaults)
            }
        }
        guard let start = windows.values.map(\.issued).min(), let end = windows.values.map(\.through).max() else { return [] }
        let context = stack.newTaskContext()
        do {
            let doses = try await context.perform { () throws -> [Date] in
                let request = NSFetchRequest<PumpEventStored>(entityName: "PumpEventStored")
                request.predicate = NSPredicate(format: "type == %@ AND timestamp >= %@ AND timestamp <= %@",
                    PumpEventStored.EventType.bolus.rawValue, start as NSDate, min(now, end) as NSDate)
                request.relationshipKeyPathsForPrefetching = ["bolus"]
                return try context.fetch(request).compactMap { confirmedBolusDate($0) }
            }
            return Set(windows.compactMap { id, window in window.observing(doses, at: now) ? id : nil })
        } catch {
            warning(.alerts, "Could not verify manual bolus for high alert repeat", error: error)
            return []
        }
    }
}
