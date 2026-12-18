import Foundation

final class HiroDeliveryConfirmationWindow {
    struct Episode: Codable, Equatable {
        let pump: String
        let startedAt: Date
        let deadline: Date
    }
    static let shared = HiroDeliveryConfirmationWindow()
    static let markerKey = "hiro.deliveryConfirmation.pump"
    static let duration: TimeInterval = 10
    private let defaults: UserDefaults
    private let key = "hiro.deliveryConfirmation.episode.v1"
    private let lock = NSLock()
    enum StorageError: Error { case invalidEpisode }

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    func current() throws -> Episode? {
        try lock.withLock { try currentLocked() }
    }

    func begin(pump: String, now: Date) throws -> Episode {
        try lock.withLock {
            if let existing = try currentLocked(), existing.pump == pump { return existing }
            let episode = Episode(pump: pump, startedAt: now, deadline: now.addingTimeInterval(Self.duration))
            try saveLocked(episode)
            return episode
        }
    }

    func endWaiting(pump: String, now: Date) throws {
        try lock.withLock {
            guard let existing = try currentLocked(), existing.pump == pump else { return }
            try saveLocked(Episode(
                pump: pump,
                startedAt: existing.startedAt,
                deadline: max(existing.startedAt, min(existing.deadline, now))
            ))
        }
    }

    func resolve(pump: String, confirmedAt: Date, deliveryIsUncertain: Bool) throws -> Bool {
        try lock.withLock {
            guard let existing = try currentLocked(), existing.pump == pump,
                  !deliveryIsUncertain, confirmedAt >= existing.startedAt else { return false }
            defaults.removeObject(forKey: key)
            return true
        }
    }

    private func currentLocked() throws -> Episode? {
        guard let stored = defaults.object(forKey: key) else { return nil }
        guard let data = stored as? Data else { throw StorageError.invalidEpisode }
        let episode = try JSONDecoder().decode(Episode.self, from: data)
        guard !episode.pump.isEmpty, episode.deadline >= episode.startedAt,
              episode.deadline <= episode.startedAt.addingTimeInterval(Self.duration) else {
            throw StorageError.invalidEpisode
        }
        return episode
    }

    private func saveLocked(_ episode: Episode) throws {
        let data = try JSONEncoder().encode(episode)
        defaults.set(data, forKey: key)
    }
}
