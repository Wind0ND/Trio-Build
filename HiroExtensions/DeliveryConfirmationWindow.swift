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
    static let maxEpisodeAge: TimeInterval = 15 * 60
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
            if let existing = try currentLocked(),
               existing.pump == pump,
               now >= existing.startedAt,
               now.timeIntervalSince(existing.startedAt) <= Self.maxEpisodeAge
            {
                return existing
            }
            let episode = Episode(pump: pump, startedAt: now, deadline: now.addingTimeInterval(Self.duration))
            try saveLocked(episode)
            return episode
        }
    }

    func clear(pump: String? = nil) {
        lock.withLock {
            if let pump {
                guard let existing = try? currentLocked(), existing.pump == pump else { return }
            }
            defaults.removeObject(forKey: key)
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
        guard let data = stored as? Data,
              let episode = try? JSONDecoder().decode(Episode.self, from: data),
              !episode.pump.isEmpty,
              episode.deadline >= episode.startedAt,
              episode.deadline <= episode.startedAt.addingTimeInterval(Self.duration)
        else {
            defaults.removeObject(forKey: key)
            return nil
        }
        return episode
    }

    private func saveLocked(_ episode: Episode) throws {
        let data = try JSONEncoder().encode(episode)
        defaults.set(data, forKey: key)
    }
}
