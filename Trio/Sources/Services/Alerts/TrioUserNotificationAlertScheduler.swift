import Foundation
import LoopKit
import UserNotifications

protocol TrioUserNotificationAlertResponder: AnyObject {
    func handleAcknowledgement(identifier: Alert.Identifier)
}

final class TrioUserNotificationAlertScheduler {
    weak var responder: TrioUserNotificationAlertResponder?

    private let notificationCenter: UNUserNotificationCenter
    private let confirmationWindow: HiroDeliveryConfirmationWindow

    init(notificationCenter: UNUserNotificationCenter, confirmationWindow: HiroDeliveryConfirmationWindow = .shared) {
        self.notificationCenter = notificationCenter
        self.confirmationWindow = confirmationWindow
    }

    /// `silenced` posts the notification without any sound. Used when another
    /// channel (AlarmKit) is already sounding this alert, so the two don't
    /// overlap into one very loud alarm.
    func schedule(_ alert: Alert, soundURL: URL?, silenced: Bool = false, onFailure: (() -> Void)? = nil, completion: ((UInt64) -> Void)? = nil) {
        let request = makeRequest(alert: alert, soundURL: soundURL, silenced: silenced)
        PrivacyNotificationLifecycle.schedule(request, center: notificationCenter) { error, revision in
            if let error = error {
                DiagnosticEventStore.shared.record(feature: "alerts", stage: "plan", outcome: "failed")
                warning(.alerts, "Scheduling alert notification \(alert.identifier.value) failed", error: error)
                if let onFailure { onFailure(); return }
            }
            completion?(revision)
        }
    }

    func unschedule(identifier: Alert.Identifier) {
        PrivacyNotificationLifecycle.cancel([identifier.value], center: notificationCenter)
    }

    func makeRequest(alert: Alert, soundURL: URL?, silenced: Bool) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        let presentation = TrioPrivacyAlert.content(alert.backgroundContent, for: alert) ?? alert.backgroundContent
        content.title = presentation.title
        content.body = presentation.body
        content.threadIdentifier = alert.identifier.managerIdentifier
        content.userInfo = [
            AlertUserInfoKey.managerIdentifier.rawValue: alert.identifier.managerIdentifier,
            AlertUserInfoKey.alertIdentifier.rawValue: alert.identifier.alertIdentifier
        ]
        content.interruptionLevel = alert.interruptionLevel.unNotificationLevel
        if let occurrence = alert.metadata?[HiroAlertJournal.occurrenceKey]?.wrapped as? String {
            content.userInfo[HiroAlertJournal.occurrenceKey] = occurrence
        }
        if let plan = alert.metadata?["hiroMealPlan"]?.wrapped as? String { content.userInfo["hiroMealPlan"] = plan }
        content.sound = silenced ? nil : sound(for: alert, soundURL: soundURL)
        content.categoryIdentifier = NotificationCategoryIdentifier.alert(isCritical: alert.interruptionLevel == .critical,
            slug: alert.identifier.alertIdentifier, managerIdentifier: alert.identifier.managerIdentifier).rawValue

        var trigger = alert.trigger.unTrigger
        if case .delayed = alert.trigger,
           alert.identifier == HiroPumpDeliveryConfirmation.identifier,
           let pump = alert.metadata?[HiroDeliveryConfirmationWindow.markerKey]?.wrapped as? String,
           let episode = try? confirmationWindow.current(), episode.pump == pump {
            if episode.deadline > Date() {
                var components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: episode.deadline)
                components.timeZone = .current
                trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            } else {
                trigger = nil
            }
        }
        return UNNotificationRequest(
            identifier: alert.identifier.value,
            content: content,
            trigger: trigger
        )
    }

    private func sound(for alert: Alert, soundURL: URL?) -> UNNotificationSound? {
        let isCritical = alert.interruptionLevel == .critical
        switch alert.sound {
        case .none,
             .vibrate:
            return isCritical ? .defaultCriticalSound(withAudioVolume: 0) : nil
        case let .sound(name):
            if let filename = soundURL?.lastPathComponent {
                let unName = UNNotificationSoundName(rawValue: filename)
                return isCritical ? .criticalSoundNamed(unName) : UNNotificationSound(named: unName)
            }
            let unName = UNNotificationSoundName(name)
            return isCritical ? .criticalSoundNamed(unName) : UNNotificationSound(named: unName)
        }
    }
}

private extension Alert.InterruptionLevel {
    var unNotificationLevel: UNNotificationInterruptionLevel {
        switch self {
        case .active: return .active
        case .timeSensitive: return .timeSensitive
        case .critical: return .critical
        }
    }
}

private extension Alert.Trigger {
    var unTrigger: UNNotificationTrigger? {
        switch self {
        case .immediate:
            return nil
        case let .delayed(interval):
            return UNTimeIntervalNotificationTrigger(timeInterval: max(interval, 1), repeats: false)
        case let .repeating(interval):
            return UNTimeIntervalNotificationTrigger(timeInterval: max(interval, 60), repeats: true)
        }
    }
}
