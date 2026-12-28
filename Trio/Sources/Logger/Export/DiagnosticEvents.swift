import Foundation
import HiroCore

// MARK: - Common event contract

/// The cross-feature diagnostic event contract.
///
/// A feature posts `notificationName` with this `userInfo`:
///
///     schema: 1            (Int, must match `schemaVersion`)
///     feature: "ottai"     (String, must be registered below)
///     stage: "nfc"         (String, must be registered for that feature)
///     outcome: "started"   (String, must be registered for that feature)
///     attempt: 1           (optional Int, bounded)
///     count: 3             (optional Int, bounded)
enum DiagnosticEventContract {
    static let notificationName = Notification.Name("com.trio.diagnostics.event")
    static let schemaVersion = 1

    static let exportSchema = "trio.export.diagnostics"
    static let exportSchemaVersion = 1

    enum FeatureRule {
        case cartesian(stages: Set<String>, outcomes: Set<String>)
        case pairs([String: Set<String>])

        func accepts(stage: String, outcome: String) -> Bool {
            switch self {
            case let .cartesian(stages, outcomes):
                return stages.contains(stage) && outcomes.contains(outcome)
            case let .pairs(pairs):
                return pairs[stage]?.contains(outcome) ?? false
            }
        }
    }

    /// Add a feature here, not in `LogExport`.
    static let features: [String: FeatureRule] = [
        "medtrum": .cartesian(
            stages: ["automatic_mode", "delivery_guard", "short_temp", "basal_recovery"],
            outcomes: [
                "available", "basal_only", "age_unknown", "no_active_session", "invalidated",
                "started", "cancelled", "failed", "recovered", "checkpoint_failed", "blocked",
                "history_progress", "history_failed", "history_inconclusive", "history_verified",
                "history_store_failed", "user_override"
            ]
        ),
        "ottai": .cartesian(
            stages: [
                "nfc", "ble_match", "ble_non_match", "activation", "binding",
                "completion", "first_reading", "reconnect_grid", "transport", "forwarding"
            ],
            outcomes: [
                "started", "succeeded", "tag_detected", "failed", "cancelled",
                "unavailable", "matched", "not_matched", "present", "absent",
                "retried", "timed_out", "received", "submitted"
            ]
        ),
        "aidex": .pairs([
            "scan": ["started", "unavailable", "cancelled", "timed_out"],
            "match": ["matched", "not_matched", "absent"],
            "reading": ["present", "unsupported_frame", "checksum_mismatch", "reading_unavailable"],
            "connection": ["connecting", "connected", "disconnected", "unavailable", "unsupported_frame", "cancelled"],
            "authentication": ["started", "succeeded", "failed"],
            "clock": ["succeeded", "rejected"],
            "forwarding": ["submitted"]
        ]),
        "sibionics": .cartesian(
            stages: ["scan", "match", "connection", "service", "characteristic"],
            outcomes: ["started", "matched", "succeeded", "unavailable", "timed_out", "failed", "stopped"]
        ),
        "privacy": .cartesian(
            stages: ["settings", "cover", "authentication", "lock", "activity", "journal", "recovery"],
            outcomes: ["changed", "succeeded", "failed", "reset", "enabled", "disabled", "published", "requested", "completed", "invoked"]
        ),
        "keep_alive": .cartesian(
            stages: ["audio", "reminder", "data", "source", "lifecycle", "recovery", "audio_minutes", "audio_starts", "cycle_delay_seconds", "missed_windows"],
            outcomes: ["started", "stopped", "failed", "interrupted", "scheduled", "recovered", "received", "stored", "background", "foreground", "requested", "completed", "timed_out", "reset", "overdue", "sampled"]
        ),
        "activity": .cartesian(
            stages: ["state", "lifecycle", "handoff"],
            outcomes: ["active", "stale", "ended", "dismissed", "unknown", "created", "updated", "deferred", "failed", "scheduled"]
        ),
        "alerts": .cartesian(
            stages: ["plan", "trigger", "delivery", "cancel", "alarm"],
            outcomes: ["scheduled", "fired", "delivered", "cancelled", "stopped", "failed"]
        ),
        "loop": .cartesian(
            stages: ["request", "reminder", "execution"],
            outcomes: ["deferred", "retried", "cancelled", "paused", "resumed", "expired"]
        ),
        "branding": .cartesian(stages: ["bundle"], outcomes: ["consistent", "mismatch"]),
        "app": .cartesian(stages: ["launch"], outcomes: ["started"])
    ]

    static var allowedFeatures: [String] { features.keys.sorted() }

    static func accepts(feature: String, stage: String, outcome: String) -> Bool {
        features[feature]?.accepts(stage: stage, outcome: outcome) ?? false
    }
}

/// One persisted event. Every field is bounded and allowlisted; there is no
/// free-form message field by design.
struct DiagnosticEvent: Codable, Equatable, Sendable {
    let timestamp: Date
    let feature: String
    let stage: String
    let outcome: String
    let attempt: Int?
    let count: Int?

    static let maximumAttempt = 999
    static let maximumCount = 9_999

    var isValid: Bool {
        guard DiagnosticEventContract.accepts(feature: feature, stage: stage, outcome: outcome) else {
            return false
        }
        if let attempt, !(0 ... Self.maximumAttempt).contains(attempt) { return false }
        if let count, !(0 ... Self.maximumCount).contains(count) { return false }
        return true
    }

    static func makeExportEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        return encoder
    }

    func jsonLine(using encoder: JSONEncoder = makeExportEncoder()) -> String {
        let data = (try? encoder.encode(self)) ?? Data()
        return String(decoding: data, as: UTF8.self)
    }

    fileprivate init(record: HiroDiagnosticRecord) {
        timestamp = record.timestamp
        feature = record.feature
        stage = record.stage
        outcome = record.outcome
        attempt = record.attempt
        count = record.count
    }

    init(timestamp: Date, feature: String, stage: String, outcome: String, attempt: Int?, count: Int?) {
        self.timestamp = timestamp
        self.feature = feature
        self.stage = stage
        self.outcome = outcome
        self.attempt = attempt
        self.count = count
    }

    fileprivate var record: HiroDiagnosticRecord {
        HiroDiagnosticRecord(
            timestamp: timestamp,
            feature: feature,
            stage: stage,
            outcome: outcome,
            attempt: attempt,
            count: count
        )
    }
}

// MARK: - Bounded persistent store (SQLite WAL)

/// Persists bounded allowlisted diagnostic events in SQLite off the caller thread.
final class DiagnosticEventStore: @unchecked Sendable {
    static let shared = DiagnosticEventStore(
        databaseURL: HiroDiagnosticSQLiteStore.defaultDatabaseURL(),
        legacyDefaults: .standard
    )

    static let defaultsKey = "Trio.DiagnosticEvents.v1"
    static let maximumEvents = 4000
    static let retention: TimeInterval = 7 * 24 * 60 * 60

    private static let tailKey = defaultsKey + ".tail"

    private struct LegacyPage: Codable {
        let generation: UUID?
        let events: [DiagnosticEvent]
    }

    private let observerLock = NSLock()
    private let store: HiroDiagnosticSQLiteStore
    private let notificationCenter: Foundation.NotificationCenter
    private let now: @Sendable () -> Date
    private var observer: NSObjectProtocol?

    init(
        databaseURL: URL? = nil,
        legacyDefaults: UserDefaults? = nil,
        now: @escaping @Sendable () -> Date = Date.init,
        notificationCenter: Foundation.NotificationCenter = .default
    ) {
        self.now = now
        self.notificationCenter = notificationCenter
        self.store = HiroDiagnosticSQLiteStore(
            databaseURL: databaseURL,
            retention: Self.retention,
            maxEvents: Self.maximumEvents,
            now: now
        )
        if let legacyDefaults {
            Self.migrateLegacyDefaults(legacyDefaults, into: store, now: now())
        }
    }

    deinit {
        if let observer { notificationCenter.removeObserver(observer) }
    }

    func startObserving() {
        observerLock.lock()
        defer { observerLock.unlock() }
        guard observer == nil else { return }
        observer = notificationCenter.addObserver(
            forName: DiagnosticEventContract.notificationName,
            object: nil,
            queue: nil
        ) { [weak self] notification in
            self?.accept(notification.userInfo)
        }
    }

    func stopObserving() {
        observerLock.lock()
        defer { observerLock.unlock() }
        guard let observer else { return }
        notificationCenter.removeObserver(observer)
        self.observer = nil
    }

    @discardableResult
    func record(
        feature: String,
        stage: String,
        outcome: String,
        attempt: Int? = nil,
        count: Int? = nil,
        timestamp: Date? = nil
    ) -> Bool {
        guard DiagnosticEventContract.accepts(feature: feature, stage: stage, outcome: outcome) else {
            return false
        }
        let at = timestamp ?? now()
        let currentDate = now()
        guard at >= currentDate.addingTimeInterval(-Self.retention) else { return true }
        let record = HiroDiagnosticRecord(
            timestamp: at,
            feature: feature,
            stage: stage,
            outcome: outcome,
            attempt: attempt.map { min(max($0, 0), DiagnosticEvent.maximumAttempt) },
            count: count.map { min(max($0, 0), DiagnosticEvent.maximumCount) }
        )
        store.enqueue(record)
        return true
    }

    func events(in window: DateInterval) -> [DiagnosticEvent] {
        store.query(in: window).map(DiagnosticEvent.init(record:))
    }

    var allEvents: [DiagnosticEvent] {
        store.query(in: nil).map(DiagnosticEvent.init(record:))
    }

    func removeAll() {
        store.removeAllSync()
    }

    func flush() {
        store.flush()
    }

    private func accept(_ userInfo: [AnyHashable: Any]?) {
        guard let userInfo,
              let schema = userInfo["schema"] as? Int,
              schema == DiagnosticEventContract.schemaVersion,
              let feature = userInfo["feature"] as? String,
              let stage = userInfo["stage"] as? String,
              let outcome = userInfo["outcome"] as? String
        else { return }
        record(
            feature: feature,
            stage: stage,
            outcome: outcome,
            attempt: userInfo["attempt"] as? Int,
            count: userInfo["count"] as? Int
        )
    }

    private static func migrateLegacyDefaults(_ defaults: UserDefaults, into store: HiroDiagnosticSQLiteStore, now: Date) {
        let hasCheckpoint = defaults.object(forKey: defaultsKey) != nil
        let hasTail = defaults.object(forKey: tailKey) != nil
        guard hasCheckpoint || hasTail else { return }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        var legacyEvents: [DiagnosticEvent] = []
        if let data = defaults.data(forKey: defaultsKey) {
            if let page = try? decoder.decode(LegacyPage.self, from: data) {
                legacyEvents.append(contentsOf: page.events)
            } else if let direct = try? decoder.decode([DiagnosticEvent].self, from: data) {
                legacyEvents.append(contentsOf: direct)
            }
        }
        if let tailData = defaults.data(forKey: tailKey),
           let tailPage = try? decoder.decode(LegacyPage.self, from: tailData) {
            legacyEvents.append(contentsOf: tailPage.events)
        }

        let cutoff = now.addingTimeInterval(-retention)
        let validRecords = legacyEvents
            .filter { $0.isValid && $0.timestamp >= cutoff }
            .map(\.record)
        store.insertBatchSync(validRecords)
        defaults.removeObject(forKey: defaultsKey)
        defaults.removeObject(forKey: tailKey)
    }
}
