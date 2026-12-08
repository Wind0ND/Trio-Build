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
    private let lock = NSRecursiveLock()
    enum StorageError: Error { case invalidEpisode, couldNotSave }
    init(defaults: UserDefaults = .standard) { self.defaults = defaults }
    func current() throws -> Episode? {
        lock.lock(); defer { lock.unlock() }
        guard let stored = defaults.object(forKey: key) else { return nil }
        guard let data = stored as? Data else { throw StorageError.invalidEpisode }
        let episode = try JSONDecoder().decode(Episode.self, from: data)
        guard !episode.pump.isEmpty, episode.deadline >= episode.startedAt,
              episode.deadline <= episode.startedAt.addingTimeInterval(Self.duration) else { throw StorageError.invalidEpisode }
        return episode
    }
    func begin(pump: String, now: Date) throws -> Episode {
        lock.lock(); defer { lock.unlock() }
        if let existing = try current(), existing.pump == pump { return existing }
        let episode = Episode(pump: pump, startedAt: now, deadline: now.addingTimeInterval(Self.duration))
        try save(episode)
        return episode
    }
    func endWaiting(pump: String, now: Date) throws {
        lock.lock(); defer { lock.unlock() }
        guard let existing = try current(), existing.pump == pump else { return }
        try save(Episode(pump: pump, startedAt: existing.startedAt,
            deadline: max(existing.startedAt, min(existing.deadline, now))))
    }
    func resolve(pump: String, confirmedAt: Date, deliveryIsUncertain: Bool) throws -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard let existing = try current(), existing.pump == pump,
              !deliveryIsUncertain, confirmedAt >= existing.startedAt else { return false }
        defaults.removeObject(forKey: key)
        guard defaults.object(forKey: key) == nil else { throw StorageError.couldNotSave }
        return true
    }
    private func save(_ episode: Episode) throws {
        let data = try JSONEncoder().encode(episode)
        defaults.set(data, forKey: key)
        guard defaults.data(forKey: key) == data else { throw StorageError.couldNotSave }
    }
}
