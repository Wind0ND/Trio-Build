import Foundation
import UserNotifications

enum AlertUserInfoKey: String {
    case managerIdentifier = "trio.alert.managerIdentifier"
    case alertIdentifier = "trio.alert.alertIdentifier"
    case occurrence = "hiro.alert.occurrence"
}

enum NotificationCategoryIdentifier: String {
    case trioAlert = "Trio.alert"
    case quickSnoozeOnly = "Trio.alert.quickSnoozeOnly"
    case currentLow = "Trio.alert.currentLow"

    static func alert(isCritical: Bool, slug: String, managerIdentifier: String = "Trio") -> Self {
        if HiroLowGlucoseAlarmPolicy.isCurrentLow(managerIdentifier: managerIdentifier, alertIdentifier: slug) { return .currentLow }
        return isCritical || slug.split(separator: ".").prefix(2).elementsEqual(["glucose", "urgentLow"])
            ? .quickSnoozeOnly : .trioAlert
    }

    func limitSnooze(_ duration: TimeInterval) -> TimeInterval {
        self != .trioAlert ? min(duration, NotificationResponseAction.snooze15.duration) : duration
    }
}

enum NotificationResponseAction: String, CaseIterable, Codable {
    case configuredStop = "hiro.alarm.stop"
    case snooze15 = "Trio.snooze15"
    case snooze1hr = "Trio.snooze1hr"
    case snooze3hr = "Trio.snooze3hr"
    case snooze6hr = "Trio.snooze6hr"

    var duration: TimeInterval {
        TimeInterval(minutes) * 60
    }

    var minutes: Int {
        switch self {
        case .configuredStop, .snooze15:
            return 15
        case .snooze1hr:
            return 60
        case .snooze3hr:
            return 180
        case .snooze6hr:
            return 360
        }
    }

    var localizedTitle: String {
        switch self {
        case .configuredStop: return String(localized: "Stop")
        case .snooze15:
            return String(localized: "Snooze 15 min", comment: "Snooze glucose alerts for 15 minutes")
        case .snooze1hr:
            return String(localized: "Snooze 1 hr", comment: "Snooze glucose alerts for 1 hour")
        case .snooze3hr:
            return String(localized: "Snooze 3 hrs", comment: "Snooze glucose alerts for 3 hours")
        case .snooze6hr:
            return String(localized: "Snooze 6 hrs", comment: "Snooze glucose alerts for 6 hours")
        }
    }
}

/// Phone and mirrored watch actions identify the original occurrence and tap
/// time, including when the watch delivers its message after reconnecting.
struct AlertNotificationSnooze: Codable {
    static let messageKey = "watchAlertSnooze"
    let managerIdentifier: String
    let alertIdentifier: String
    let mealPlanID: UUID?
    private let occurrence: UUID
    private let action: NotificationResponseAction
    private let requestedAt: Date

    init?(content: UNNotificationContent, action: NotificationResponseAction, at date: Date) {
        guard let manager = content.userInfo[AlertUserInfoKey.managerIdentifier.rawValue] as? String,
              let slug = content.userInfo[AlertUserInfoKey.alertIdentifier.rawValue] as? String,
              let raw = content.userInfo[AlertUserInfoKey.occurrence.rawValue] as? String,
              let id = UUID(uuidString: raw) else { return nil }
        managerIdentifier = manager
        alertIdentifier = slug
        occurrence = id
        mealPlanID = (content.userInfo["hiroMealPlan"] as? String).flatMap(UUID.init(uuidString:))
        let category = NotificationCategoryIdentifier.alert(isCritical: content.interruptionLevel == .critical, slug: slug, managerIdentifier: manager)
        self.action = action == .configuredStop ? action : (category != .trioAlert ? .snooze15 : action)
        requestedAt = date
    }

    func until(currentOccurrence: UUID?, isCritical: Bool, now: Date) -> Date? {
        guard currentOccurrence == occurrence, requestedAt.timeIntervalSince(now) <= 30 else { return nil }
        let category = NotificationCategoryIdentifier.alert(isCritical: isCritical, slug: alertIdentifier, managerIdentifier: managerIdentifier)
        let duration: TimeInterval
        if action == .configuredStop {
            #if os(watchOS)
                duration = action.duration // The phone resolves the actual saved profile after decoding.
            #else
                duration = HiroAlarmControls.shared.repeatInterval(manager: managerIdentifier,
                    identifier: alertIdentifier, fallback: action.duration)
            #endif
        } else { duration = category.limitSnooze(action.duration) }
        let deadline = min(requestedAt, now).addingTimeInterval(duration)
        return deadline > now ? deadline : nil
    }
}

// MARK: - NotificationCategoryFactory

enum NotificationCategoryFactory {
    static func makeCategory(_ category: NotificationCategoryIdentifier) -> UNNotificationCategory {
        let actions: [NotificationResponseAction] = [.configuredStop]
        let snoozeActions = actions.map { action in
            UNNotificationAction(
                identifier: action.rawValue,
                title: category == .currentLow ? String(localized: "Stop") : action.localizedTitle,
                options: []
            )
        }

        // `.customDismissAction` — otherwise iOS swallows swipes silently and
        // the in-app banner outlives the notification.
        return UNNotificationCategory(
            identifier: category.rawValue,
            actions: snoozeActions,
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
    }
}
