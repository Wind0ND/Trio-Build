import Foundation
import HiroCore
import UIKit
import UserNotifications

/// Private on-device 24-hour alert audit backed by `HiroAlertJournalSQLiteStore`.
/// Reads are lock-bounded in-memory snapshots with zero disk I/O; mutations persist asynchronously in WAL SQLite.
final class HiroAlertJournal: @unchecked Sendable {
    static let shared = HiroAlertJournal()
    static let changed = Notification.Name("com.hiro.alertJournal.changed")
    static let occurrenceKey = AlertUserInfoKey.occurrence.rawValue

    private let store: HiroAlertJournalSQLiteStore
    private let diagnosticRecorder: (String, String, String) -> Void
    private var observers: [NSObjectProtocol] = []
    private static let protectionLock = NSLock()
    private static var protectedDataAvailable = true

    private static func isProtectedDataAccessible() -> Bool {
        protectionLock.withLock { protectedDataAvailable }
    }

    private static func setProtectedDataAccessible(_ value: Bool) {
        protectionLock.withLock { protectedDataAvailable = value }
    }

    var unavailable: Bool { store.isUnavailable }

    init(
        store: HiroAlertJournalSQLiteStore,
        diagnosticRecorder: @escaping (String, String, String) -> Void = {
            DiagnosticEventStore.shared.record(feature: $0, stage: $1, outcome: $2)
        }
    ) {
        self.store = store
        self.diagnosticRecorder = diagnosticRecorder
    }

    private convenience init() {
        if Thread.isMainThread {
            let initial = MainActor.assumeIsolated { UIApplication.shared.isProtectedDataAvailable }
            Self.setProtectedDataAccessible(initial)
        }
        self.init(store: HiroAlertJournalSQLiteStore(
            databaseURL: HiroAlertJournalSQLiteStore.defaultDatabaseURL(),
            legacyJSONURL: HiroAlertJournalSQLiteStore.defaultLegacyJSONURL(),
            canOpenStorage: { Self.isProtectedDataAccessible() }
        ))
        let center = Foundation.NotificationCenter.default
        observers.append(center.addObserver(
            forName: UIApplication.protectedDataDidBecomeAvailableNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Self.setProtectedDataAccessible(true)
            self?.store.retry()
            self?.notify()
        })
        observers.append(center.addObserver(
            forName: UIApplication.protectedDataWillBecomeUnavailableNotification,
            object: nil,
            queue: .main
        ) { _ in
            Self.setProtectedDataAccessible(false)
        })
    }

    deinit {
        for observer in observers {
            Foundation.NotificationCenter.default.removeObserver(observer)
        }
    }

    func recent() -> [JournalAlert] {
        store.recent(now: Date())
    }

    func issue(_ entry: JournalAlert) {
        let now = Date()
        update(now: now) { journal in
            let existed = journal.entries.contains { $0.id == entry.id }
            journal.issue(entry, now: now)
            if !existed && journal.entries.contains(where: { $0.id == entry.id }) {
                self.recordDiagnostic(feature: "alerts", stage: "plan", outcome: "scheduled")
            }
        }
    }

    func systemScheduled(id: UUID, at date: Date = Date()) {
        update { $0.markSystemScheduled(id: id, at: date) }
    }

    func triggered(id: UUID, at date: Date = Date(), delivered: Bool = false) {
        update { journal in
            if journal.markTriggered(id: id, at: date, delivered: delivered) {
                self.recordDiagnostic(
                    feature: "alerts",
                    stage: delivered ? "delivery" : "trigger",
                    outcome: delivered ? "delivered" : "fired"
                )
            }
        }
    }

    func observedNotification(_ note: UNNotification) {
        if note.request.identifier == "background-keep-alive-stall" {
            let seconds = note.request.content.userInfo["deadline"] as? TimeInterval
            dataInterruption(deadline: seconds.map(Date.init(timeIntervalSince1970:)) ?? note.date, deliveredAt: note.date)
        } else if let raw = note.request.content.userInfo[Self.occurrenceKey] as? String,
                  let id = UUID(uuidString: raw) {
            triggered(id: id, at: note.date, delivered: true)
        }
    }

    func acknowledge(source: String, kind: String) {
        let now = Date()
        update(now: now) { $0.acknowledge(source: source, kind: kind, at: now) }
    }

    func resolve(source: String, kind: String) {
        let now = Date()
        update(now: now) { journal in
            let before = journal.entries
            journal.resolve(source: source, kind: kind, at: now)
            if before != journal.entries {
                self.recordDiagnostic(feature: "alerts", stage: "cancel", outcome: "cancelled")
            }
        }
    }

    func acknowledge(id: UUID) {
        let now = Date()
        update(now: now) { $0.acknowledge(id: id, at: now) }
    }

    func resolve(id: UUID) {
        let now = Date()
        update(now: now) { $0.resolve(id: id, at: now) }
    }

    func dataInterruption(deadline: Date?, deliveredAt: Date? = nil) {
        guard let deadline else {
            resolve(source: "hiro", kind: "data-interrupted")
            return
        }
        let now = Date()
        update(now: now) { journal in
            let exact = journal.entries.first {
                $0.source == "hiro" && $0.kind == "data-interrupted" && abs($0.issuedAt.timeIntervalSince(deadline)) < 1
            }
            if let exact {
                if let deliveredAt, journal.markTriggered(id: exact.id, at: deliveredAt, delivered: true) {
                    self.recordDiagnostic(feature: "alerts", stage: "delivery", outcome: "delivered")
                }
                return
            }
            // A stale check is condition evidence only. OS delivery is tracked separately.
            if deliveredAt == nil && journal.entries.contains(where: {
                $0.source == "hiro" && $0.kind == "data-interrupted" && $0.resolvedAt == nil
            }) {
                return
            }
            let entry = JournalAlert(
                source: "hiro",
                kind: "data-interrupted",
                title: String(localized: "Glucose Data Interrupted"),
                body: String(localized: "No new glucose readings for 6 minutes. Open Trio and check the CGM connection."),
                issuedAt: deadline
            )
            journal.issue(entry, now: now)
            if let deliveredAt, journal.markTriggered(id: entry.id, at: deliveredAt, delivered: true) {
                self.recordDiagnostic(feature: "alerts", stage: "delivery", outcome: "delivered")
            }
        }
    }

    @MainActor func importDeliveredWatchdog() async {
        for note in await UNUserNotificationCenter.current().deliveredNotifications() {
            observedNotification(note)
        }
    }

    private func update(now: Date = Date(), _ change: @escaping (inout AlertJournal) -> Void) {
        store.mutate(now: now, change)
        if store.isUnavailable {
            DiagnosticEventStore.shared.record(feature: "privacy", stage: "journal", outcome: "failed")
        }
        notify()
    }

    private func notify() {
        DispatchQueue.main.async {
            Foundation.NotificationCenter.default.post(name: Self.changed, object: nil)
        }
    }

    private func recordDiagnostic(feature: String, stage: String, outcome: String) {
        // Dispatch asynchronously so diagnostic callbacks always run after store locks are released.
        DispatchQueue.main.async {
            self.diagnosticRecorder(feature, stage, outcome)
        }
    }
}
