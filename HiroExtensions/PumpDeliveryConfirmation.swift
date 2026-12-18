import Foundation
import LoopKit

protocol HiroDeliveryConfirmationResolving: AnyObject {
    func resolveDeliveryConfirmation(pump: String, confirmedAt: Date, deliveryIsUncertain: Bool)
}

enum HiroPumpDeliveryConfirmation {
    static let identifier = Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: "deliveryUncertain")
    static let observedAtKey = "hiro.deliveryConfirmation.observedAt"
    static let resolvedNotification = Notification.Name("hiro.deliveryConfirmation.resolved")

    static func pumpKey(_ pump: PumpManager) -> String? {
        (pump as? HiroPumpCapabilities)?.hiroPumpConfirmationKey
    }

    static func replacingTrigger(_ alert: Alert, deadline: Date, now: Date) -> Alert {
        Alert(
            identifier: alert.identifier,
            foregroundContent: alert.foregroundContent,
            backgroundContent: alert.backgroundContent,
            trigger: deadline > now ? .delayed(interval: deadline.timeIntervalSince(now)) : .immediate,
            interruptionLevel: alert.interruptionLevel,
            sound: alert.sound,
            metadata: alert.metadata,
            categoryIdentifier: alert.categoryIdentifier
        )
    }
}
