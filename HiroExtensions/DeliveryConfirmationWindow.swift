import Foundation

final class HiroDeliveryConfirmationWindow {
    struct Episode: Codable, Equatable {
        let pump: String
        let startedAt: Date
        let deadline: Date
    }
    static let shared = HiroDeliveryConfirmationWindow()
    private let defaults: UserDefaults
    private let key = "hiro.deliveryConfirmation.episode.v1"
    init(defaults: UserDefaults = .standard) { self.defaults = defaults }
    func current() throws -> Episode? { nil }
    func begin(pump: String, now: Date) throws -> Episode {
        Episode(pump: pump, startedAt: now, deadline: now)
    }
    func resolve(pump: String, confirmedAt: Date, deliveryIsUncertain: Bool) throws -> Bool { false }
}
