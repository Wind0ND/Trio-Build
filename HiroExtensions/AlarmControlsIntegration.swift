import Foundation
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
#if canImport(AlarmKit)
import AlarmKit
import AppIntents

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
        await HiroAlertHistoryNavigation.shared.request(occurrence: occurrence.flatMap(UUID.init(uuidString:)))
        return .result()
    }
}
#endif
