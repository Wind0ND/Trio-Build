import Foundation

/// Immutable-identity audit record for a single alert occurrence.
/// Retained for 24 hours on device independently of active banner/UN queues.
public struct JournalAlert: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public let source: String
    public let kind: String
    public var title: String
    public var body: String
    public let issuedAt: Date
    public var scheduledFor: Date?
    public var systemScheduledAt: Date?
    public var triggeredAt: Date?
    public var deliveredAt: Date?
    public var acknowledgedAt: Date?
    public var cancelledAt: Date?
    public var resolvedAt: Date?

    public init(
        id: UUID = UUID(),
        source: String,
        kind: String,
        title: String,
        body: String,
        issuedAt: Date,
        scheduledFor: Date? = nil,
        systemScheduledAt: Date? = nil,
        triggeredAt: Date? = nil,
        deliveredAt: Date? = nil,
        acknowledgedAt: Date? = nil,
        cancelledAt: Date? = nil,
        resolvedAt: Date? = nil
    ) {
        self.id = id
        self.source = source
        self.kind = kind
        self.title = title
        self.body = body
        self.issuedAt = issuedAt
        self.scheduledFor = scheduledFor
        self.systemScheduledAt = systemScheduledAt
        self.triggeredAt = triggeredAt
        self.deliveredAt = deliveredAt
        self.acknowledgedAt = acknowledgedAt
        self.cancelledAt = cancelledAt
        self.resolvedAt = resolvedAt
    }
}

public typealias HiroJournalAlertRecord = JournalAlert

public struct AlertJournal: Codable, Sendable {
    public static let defaultRetention: TimeInterval = 24 * 3600
    private static let clockSkewTolerance: TimeInterval = 300

    public private(set) var entries: [JournalAlert] = []

    public init(entries: [JournalAlert] = []) {
        self.entries = entries
    }

    /// Records an observed trigger or OS notification delivery. Never inferred from schedule deadlines alone.
    @discardableResult
    public mutating func markTriggered(id: UUID, at date: Date, delivered: Bool = false) -> Bool {
        guard let index = entries.firstIndex(where: { $0.id == id }),
              date >= entries[index].issuedAt else { return false }
        let previous = entries[index]
        if !delivered, let planned = previous.scheduledFor, planned.timeIntervalSince(date) > 1 { return false }
        let closed = [previous.cancelledAt, previous.resolvedAt, previous.acknowledgedAt].compactMap { $0 }.min()
        if !delivered, let closed, date > closed { return false }
        entries[index].triggeredAt = min(previous.triggeredAt ?? date, date)
        if delivered {
            entries[index].deliveredAt = min(previous.deliveredAt ?? date, date)
        }
        // Delivery observed after a local cancel still represents a real user-visible alert.
        entries[index].cancelledAt = nil
        return entries[index] != previous
    }

    /// Records confirmation that iOS (AlarmKit / UN) accepted scheduling this occurrence.
    public mutating func markSystemScheduled(id: UUID, at date: Date) {
        guard let index = entries.firstIndex(where: { $0.id == id }),
              entries[index].issuedAt <= date,
              entries[index].acknowledgedAt == nil,
              entries[index].resolvedAt == nil,
              entries[index].cancelledAt == nil else { return }
        entries[index].systemScheduledAt = date
    }

    public func triggeredHistory(now: Date, retention: TimeInterval = defaultRetention) -> [JournalAlert] {
        recent(now: now, retention: retention).filter { entry in
            entry.triggeredAt.map { $0 <= now.addingTimeInterval(Self.clockSkewTolerance) } == true
        }
    }

    public mutating func issue(_ entry: JournalAlert, now: Date, retention: TimeInterval = defaultRetention) {
        prune(now: now, retention: retention)
        guard entry.issuedAt <= now.addingTimeInterval(Self.clockSkewTolerance),
              entry.issuedAt >= now.addingTimeInterval(-retention),
              !entries.contains(where: { $0.id == entry.id }) else { return }
        entries.append(entry)
    }

    public mutating func upsertUnchecked(_ entry: JournalAlert) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index] = entry
        } else {
            entries.append(entry)
        }
    }

    public mutating func upsertPreservingLifecycle(_ entry: JournalAlert) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            var merged = entry
            let existing = entries[index]
            merged.systemScheduledAt = entry.systemScheduledAt ?? existing.systemScheduledAt
            merged.triggeredAt = entry.triggeredAt ?? existing.triggeredAt
            merged.deliveredAt = entry.deliveredAt ?? existing.deliveredAt
            merged.acknowledgedAt = entry.acknowledgedAt ?? existing.acknowledgedAt
            merged.resolvedAt = entry.resolvedAt ?? existing.resolvedAt
            entries[index] = merged
        } else {
            entries.append(entry)
        }
    }

    public mutating func acknowledge(source: String, kind: String, at date: Date) {
        for index in entries.indices where entries[index].source == source && entries[index].kind == kind {
            acknowledgeEntry(at: index, date: date)
        }
    }

    public mutating func acknowledge(id: UUID, at date: Date) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        acknowledgeEntry(at: index, date: date)
    }

    public mutating func resolve(source: String, kind: String, at date: Date) {
        for index in entries.indices where entries[index].source == source && entries[index].kind == kind {
            resolveEntry(at: index, date: date)
        }
    }

    public mutating func resolve(id: UUID, at date: Date) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        resolveEntry(at: index, date: date)
    }

    public mutating func prune(now: Date, retention: TimeInterval = defaultRetention) {
        let cutoff = now.addingTimeInterval(-retention)
        entries.removeAll { !Self.isRetained($0, cutoff: cutoff) }
    }

    public func recent(now: Date, retention: TimeInterval = defaultRetention) -> [JournalAlert] {
        let cutoff = now.addingTimeInterval(-retention)
        let upperBound = now.addingTimeInterval(Self.clockSkewTolerance)
        return entries
            .filter { entry in
                guard entry.issuedAt <= upperBound else { return false }
                if let triggered = entry.triggeredAt, triggered > upperBound { return false }
                return Self.isRetained(entry, cutoff: cutoff)
            }
            .sorted { ($0.triggeredAt ?? $0.issuedAt) > ($1.triggeredAt ?? $1.issuedAt) }
    }

    private mutating func acknowledgeEntry(at index: Int, date: Date) {
        guard entries[index].issuedAt <= date,
              entries[index].acknowledgedAt == nil,
              entries[index].resolvedAt == nil else { return }
        entries[index].acknowledgedAt = date
    }

    private mutating func resolveEntry(at index: Int, date: Date) {
        guard entries[index].issuedAt <= date,
              entries[index].resolvedAt == nil else { return }
        entries[index].resolvedAt = date
        if entries[index].scheduledFor != nil, entries[index].triggeredAt == nil {
            entries[index].cancelledAt = date
        }
    }

    private static func isRetained(_ entry: JournalAlert, cutoff: Date) -> Bool {
        if let triggered = entry.triggeredAt {
            return triggered >= cutoff
        }
        let closed = [entry.acknowledgedAt, entry.cancelledAt, entry.resolvedAt].compactMap { $0 }.min()
        // Future plans keep their occurrence ID alive until their scheduled deadline expires.
        return (closed ?? entry.scheduledFor ?? entry.issuedAt) >= cutoff
    }
}
