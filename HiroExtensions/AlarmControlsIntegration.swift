import Foundation
import LoopKit
import PrivacyKit

extension HiroAlarmControls {
    func isSilent(_ id: Alert.Identifier) -> Bool {
        ringDuration(manager: id.managerIdentifier, identifier: id.alertIdentifier) == 0
    }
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
    static func open(occurrence: UUID?, presentedIdentifier: Alert.Identifier? = nil) async {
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
