import Foundation
import Testing
import XCTest
import PrivacyKit

@testable import Trio

@Suite("Alert journal lock ordering", .serialized) struct HiroAlertJournalConcurrencyTests {
    private final class DiagnosticProbe: @unchecked Sendable {
        let repository: AlertJournalRepository
        let expectation: XCTestExpectation
        private let lock = NSLock()
        private var captured: [(String, Bool)] = []
        init(repository: AlertJournalRepository, expectedCount: Int) {
            self.repository = repository
            expectation = XCTestExpectation(description: "Journal diagnostics emitted")
            expectation.expectedFulfillmentCount = expectedCount
        }
        func record(feature: String, stage: String, outcome: String) {
            // Model SwiftUI's callback reading the journal on another thread.
            // A timeout breaks the old lock cycle so the regression test itself cannot hang.
            let readFinished = DispatchSemaphore(value: 0)
            DispatchQueue.global().async {
                _ = self.repository.unavailable
                readFinished.signal()
            }
            let unlocked = readFinished.wait(timeout: .now() + 0.5) == .success
            lock.lock(); captured.append(("\(feature).\(stage).\(outcome)", unlocked)); lock.unlock()
            expectation.fulfill()
        }
        var events: [(String, Bool)] { lock.lock(); defer { lock.unlock() }; return captured }
    }

    @MainActor @Test("Diagnostic callbacks can read the journal without waiting on its mutation lock")
    func diagnosticLockOrder() async {
        let repository = AlertJournalRepository(read: { nil }, write: { _ in })
        let probe = DiagnosticProbe(repository: repository, expectedCount: 3)
        let journal = HiroAlertJournal(repository: repository, diagnosticRecorder: probe.record)
        let entry = JournalAlert(source: "test", kind: "lock-order", title: "", body: "", issuedAt: Date())
        await Task.detached {
            journal.issue(entry)
            journal.issue(entry) // Existing occurrence must not duplicate its diagnostic.
            journal.triggered(id: entry.id)
            journal.resolve(source: entry.source, kind: entry.kind)
        }.value
        #expect(await XCTWaiter.fulfillment(of: [probe.expectation], timeout: 5) == .completed)
        #expect(probe.events.map { $0.0 } == ["alerts.plan.scheduled", "alerts.trigger.fired", "alerts.cancel.cancelled"])
        #expect(probe.events.allSatisfy { $0.1 }, "Diagnostic emission must not hold the journal lock")
        #expect(journal.recent().first?.resolvedAt != nil)
    }

    @MainActor @Test("Protected-data retry preserves queued alerts and emits their diagnostics outside the lock")
    func protectedDataRetry() async {
        var accessible = false
        let repository = AlertJournalRepository(read: {
            guard accessible else { throw CocoaError(.fileReadNoPermission) }
            return nil
        }, write: { _ in })
        let probe = DiagnosticProbe(repository: repository, expectedCount: 1)
        let journal = HiroAlertJournal(repository: repository, diagnosticRecorder: probe.record)
        let entry = JournalAlert(source: "test", kind: "retry", title: "", body: "", issuedAt: Date())
        journal.issue(entry)
        #expect(probe.events.isEmpty)
        accessible = true
        repository.retry()
        #expect(await XCTWaiter.fulfillment(of: [probe.expectation], timeout: 5) == .completed)
        #expect(probe.events.map { $0.0 } == ["alerts.plan.scheduled"])
        #expect(probe.events.allSatisfy { $0.1 }, "Retry must not emit diagnostics under the journal lock")
        #expect(journal.recent().contains { $0.id == entry.id })
    }
}

@Suite("Diagnostic Event Tests", .serialized) struct DiagnosticEventTests {
    private static func defaults() -> UserDefaults {
        let name = "DiagnosticEventTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    private static let start = Date(timeIntervalSince1970: 1_800_000_000)

    @Test("Activity and alert evidence export without raw content") func activityEvidenceContract() {
        let store = DiagnosticEventStore(defaults: Self.defaults(), now: { Self.start })
        for (feature, stage, outcome) in [
            ("activity", "state", "ended"), ("activity", "lifecycle", "created"),
            ("activity", "lifecycle", "deferred"), ("alerts", "plan", "scheduled"),
            ("alerts", "trigger", "fired"), ("alerts", "delivery", "delivered"),
            ("alerts", "cancel", "cancelled"), ("branding", "bundle", "consistent"),
            ("app", "launch", "started")
        ] { #expect(store.record(feature: feature, stage: stage, outcome: outcome)) }
        #expect(!store.record(feature: "activity", stage: "state", outcome: "raw-error-or-identifier"))
    }

    @Test("A transport flood cannot erase the only recovery failure") func evidenceSurvivesTransportFlood() throws {
        let defaults = Self.defaults()
        var input = [DiagnosticEvent(timestamp: Self.start.addingTimeInterval(-1600), feature: "privacy", stage: "recovery",
                                    outcome: "failed", attempt: nil, count: nil)]
        for index in 0 ..< 5000 {
            input.append(DiagnosticEvent(timestamp: Self.start.addingTimeInterval(-1500 + Double(index) * 0.2),
                                         feature: "ottai", stage: "transport", outcome: "received", attempt: nil, count: nil))
        }
        let encoder = JSONEncoder(); encoder.dateEncodingStrategy = .iso8601
        defaults.set(try encoder.encode(input), forKey: DiagnosticEventStore.defaultsKey)
        let store = DiagnosticEventStore(defaults: defaults, now: { Self.start })
        #expect(store.allEvents.contains { $0.feature == "privacy" && $0.stage == "recovery" && $0.outcome == "failed" })
        #expect(store.allEvents.count <= DiagnosticEventStore.maximumEvents)
        #expect(store.allEvents.contains { $0.timestamp >= Self.start.addingTimeInterval(-501) })
    }

    @Test("Background pipeline phases export through the common bounded contract") func backgroundPipelineEvents() {
        let store = DiagnosticEventStore(defaults: Self.defaults(), now: { Self.start })
        for (feature, stage, outcome) in [
            ("ottai", "transport", "received"), ("ottai", "forwarding", "submitted"),
            ("keep_alive", "data", "stored"), ("keep_alive", "data", "overdue"),
            ("keep_alive", "recovery", "requested"), ("keep_alive", "recovery", "timed_out"),
            ("privacy", "activity", "published")
        ] { #expect(store.record(feature: feature, stage: stage, outcome: outcome)) }
        #expect(store.allEvents.count == 7)
        #expect(!store.record(feature: "keep_alive", stage: "data", outcome: "4.6 mmol/L"))
    }

    @Test("Only registered feature/stage/outcome triples are accepted") func allowlist() {
        let store = DiagnosticEventStore(defaults: Self.defaults(), now: { Self.start })
        #expect(!store.record(feature: "ottai", stage: "nfc", outcome: "raw-error"))
        #expect(!store.record(feature: "unknown", stage: "nfc", outcome: "started"))
        #expect(!store.record(feature: "ottai", stage: "unknown", outcome: "started"))
        #expect(store.record(feature: "ottai", stage: "nfc", outcome: "started"))
        #expect(store.allEvents.count == 1)
    }

    @Test("The AiDEX feature accepts only its finite protocol and forwarding events") func aidexAllowlist() {
        let accepted: [(String, String)] = [
            ("scan", "started"),
            ("scan", "unavailable"),
            ("scan", "cancelled"),
            ("scan", "timed_out"),
            ("match", "matched"),
            ("match", "not_matched"),
            ("match", "absent"),
            ("reading", "present"),
            ("reading", "unsupported_frame"),
            ("reading", "checksum_mismatch"),
            ("reading", "reading_unavailable"),
            ("connection", "connecting"), ("connection", "disconnected"),
            ("authentication", "started"), ("authentication", "succeeded"), ("authentication", "failed"),
            ("clock", "succeeded"), ("clock", "rejected"), ("forwarding", "submitted")
        ]
        for (stage, outcome) in accepted {
            #expect(DiagnosticEventContract.accepts(feature: "aidex", stage: stage, outcome: outcome))
        }
        #expect(!DiagnosticEventContract.accepts(feature: "aidex", stage: "nfc", outcome: "started"))
        #expect(!DiagnosticEventContract.accepts(feature: "aidex", stage: "scan", outcome: "succeeded"))
        #expect(!DiagnosticEventContract.accepts(feature: "aidex", stage: "reading", outcome: "succeeded"))

        let store = DiagnosticEventStore(defaults: Self.defaults(), now: { Self.start })
        #expect(store.record(feature: "aidex", stage: "scan", outcome: "started"))
        #expect(store.record(feature: "aidex", stage: "reading", outcome: "present", count: 99_999))
        #expect(store.allEvents.count == 2)
        #expect(store.allEvents.last?.count == DiagnosticEvent.maximumCount)
    }

    @Test("GS1 connection results can enter the diagnostic store") func sibionicsDiagnostics() {
        let store = DiagnosticEventStore(defaults: Self.defaults(), now: { Self.start })
        #expect(store.record(feature: "sibionics", stage: "connection", outcome: "timed_out"))
        #expect(store.record(feature: "sibionics", stage: "service", outcome: "succeeded"))
        #expect(store.record(feature: "sibionics", stage: "characteristic", outcome: "failed"))
        #expect(!store.record(feature: "sibionics", stage: "reading", outcome: "started"))
        #expect(store.allEvents.count == 3)
    }

    @Test("Keep-alive diagnostic transitions are allowed") func keepAliveDiagnostics() {
        let store = DiagnosticEventStore(defaults: Self.defaults(), now: { Self.start })
        #expect(store.record(feature: "keep_alive", stage: "audio", outcome: "interrupted"))
        #expect(store.record(feature: "keep_alive", stage: "reminder", outcome: "scheduled"))
        #expect(!store.record(feature: "keep_alive", stage: "audio", outcome: "raw error"))
        #expect(store.allEvents.count == 2)
    }

    @Test("Bounded counters are clamped and free-form payloads cannot enter") func boundedCounters() {
        let store = DiagnosticEventStore(defaults: Self.defaults(), now: { Self.start })
        #expect(store.record(feature: "ottai", stage: "nfc", outcome: "started", attempt: -9, count: 1_000_000))
        let event = store.allEvents.first
        #expect(event?.attempt == 0)
        #expect(event?.count == DiagnosticEvent.maximumCount)
    }

    @Test("The store keeps the newest events and drops events older than seven days") func pruning() {
        let store = DiagnosticEventStore(defaults: Self.defaults(), now: { Self.start })
        store.record(
            feature: "ottai",
            stage: "nfc",
            outcome: "failed",
            timestamp: Self.start.addingTimeInterval(-DiagnosticEventStore.retention - 1)
        )
        #expect(store.allEvents.isEmpty)

        for index in 0 ..< (DiagnosticEventStore.maximumEvents + 5) {
            store.record(
                feature: "ottai",
                stage: "nfc",
                outcome: "started",
                count: index,
                timestamp: Self.start.addingTimeInterval(Double(index))
            )
        }
        #expect(store.allEvents.count == DiagnosticEventStore.maximumEvents)
        #expect(store.allEvents.first?.count == 5)
        #expect(store.allEvents.last?.count == DiagnosticEventStore.maximumEvents + 4)
    }

    @Test("Appending a small burst preserves the stored checkpoint and survives relaunch")
    func boundedPersistenceWrites() throws {
        let defaults = Self.defaults()
        let seeded = Array(repeating: DiagnosticEvent(timestamp: Self.start, feature: "activity",
            stage: "lifecycle", outcome: "created", attempt: nil, count: nil), count: 512)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        defaults.set(try encoder.encode(seeded), forKey: DiagnosticEventStore.defaultsKey)
        let store = DiagnosticEventStore(defaults: defaults, now: { Self.start })
        let checkpoint = defaults.data(forKey: DiagnosticEventStore.defaultsKey)
        for _ in 0..<4 {
            #expect(store.record(feature: "alerts", stage: "delivery", outcome: "delivered"))
        }
        #expect(defaults.data(forKey: DiagnosticEventStore.defaultsKey) == checkpoint)
        let reopened = DiagnosticEventStore(defaults: defaults, now: { Self.start })
        #expect(reopened.allEvents.count == 516)
        #expect(reopened.allEvents.suffix(4).allSatisfy { $0.stage == "delivery" })
        reopened.removeAll()
        #expect(DiagnosticEventStore(defaults: defaults, now: { Self.start }).allEvents.isEmpty)
    }

    @Test("Events persist across store instances so pre-registration pairing survives a relaunch") func persistence() {
        let defaults = Self.defaults()
        let first = DiagnosticEventStore(defaults: defaults, now: { Self.start })
        #expect(first.record(feature: "ottai", stage: "activation", outcome: "started", attempt: 1))
        #expect(first.record(feature: "ottai", stage: "first_reading", outcome: "present"))

        let relaunched = DiagnosticEventStore(defaults: defaults, now: { Self.start.addingTimeInterval(60) })
        #expect(relaunched.allEvents == first.allEvents)
        #expect(relaunched.allEvents.map(\.stage) == ["activation", "first_reading"])
    }

    @Test("Compaction and relaunch never duplicate committed events")
    func checkpointReplay() {
        let defaults = Self.defaults()
        let store = DiagnosticEventStore(defaults: defaults, now: { Self.start })
        for count in 0..<145 {
            _ = store.record(feature: "alerts", stage: "delivery", outcome: "delivered", count: count)
        }
        let reopened = DiagnosticEventStore(defaults: defaults, now: { Self.start })
        #expect(reopened.allEvents.compactMap(\.count) == Array(0..<145))
    }

    @Test("Cold start physically removes expired events from both persistence pages")
    func prunesExpiredPersistence() throws {
        let defaults = Self.defaults()
        let first = DiagnosticEventStore(defaults: defaults, now: { Self.start })
        for _ in 0..<65 {
            _ = first.record(feature: "ottai", stage: "nfc", outcome: "started")
        }
        let reopened = DiagnosticEventStore(defaults: defaults, now: {
            Self.start.addingTimeInterval(DiagnosticEventStore.retention + 1)
        })
        #expect(reopened.allEvents.isEmpty)
        let data = try #require(defaults.data(forKey: DiagnosticEventStore.defaultsKey))
        let page = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let events = try #require(page["events"] as? [[String: Any]])
        #expect(events.isEmpty)
        #expect(defaults.data(forKey: DiagnosticEventStore.defaultsKey + ".tail") == nil)
    }

    @Test("The notification contract is validated before persistence") func notificationContract() {
        // Isolated center: the app's shared store must not see test events.
        let center = Foundation.NotificationCenter()
        let store = DiagnosticEventStore(
            defaults: Self.defaults(),
            now: { Self.start },
            notificationCenter: center
        )
        store.startObserving()
        defer { store.stopObserving() }

        center.post(
            name: DiagnosticEventContract.notificationName,
            object: nil,
            userInfo: [
                "schema": 1,
                "feature": "ottai",
                "stage": "nfc",
                "outcome": "started",
                "attempt": 2
            ]
        )
        #expect(store.allEvents.count == 1)
        #expect(store.allEvents.first?.attempt == 2)

        center.post(
            name: DiagnosticEventContract.notificationName,
            object: nil,
            userInfo: [
                "schema": 1,
                "feature": "ottai",
                "stage": "nfc",
                "outcome": "sensor at AA:BB:CC says nope"
            ]
        )
        #expect(store.allEvents.count == 1)

        center.post(
            name: DiagnosticEventContract.notificationName,
            object: nil,
            userInfo: [
                "schema": 2,
                "feature": "ottai",
                "stage": "nfc",
                "outcome": "started"
            ]
        )
        #expect(store.allEvents.count == 1)
    }

    @Test("Window filtering is inclusive and exported in time order") func windowFiltering() {
        let store = DiagnosticEventStore(defaults: Self.defaults(), now: { Self.start })
        store.record(feature: "ottai", stage: "nfc", outcome: "started", timestamp: Self.start.addingTimeInterval(-120))
        store.record(feature: "ottai", stage: "nfc", outcome: "succeeded", timestamp: Self.start.addingTimeInterval(-60))
        store.record(feature: "ottai", stage: "nfc", outcome: "failed", timestamp: Self.start.addingTimeInterval(-10))

        let window = DateInterval(start: Self.start.addingTimeInterval(-90), end: Self.start)
        #expect(store.events(in: window).map(\.outcome) == ["succeeded", "failed"])
    }

    @Test("Restored stores reject malformed fields and unexpected strings") func restoredValidation() {
        let defaults = Self.defaults()
        let valid = DiagnosticEvent(
            timestamp: Self.start.addingTimeInterval(-60),
            feature: "ottai",
            stage: "nfc",
            outcome: "started",
            attempt: 1,
            count: nil
        )
        let malformed = [
            DiagnosticEvent(
                timestamp: Self.start.addingTimeInterval(-50),
                feature: "unexpected-feature",
                stage: "nfc",
                outcome: "started",
                attempt: nil,
                count: nil
            ),
            DiagnosticEvent(
                timestamp: Self.start.addingTimeInterval(-40),
                feature: "ottai",
                stage: "made_up_stage",
                outcome: "started",
                attempt: nil,
                count: nil
            ),
            DiagnosticEvent(
                timestamp: Self.start.addingTimeInterval(-30),
                feature: "ottai",
                stage: "nfc",
                outcome: "sensor at AA:BB:CC says nope",
                attempt: nil,
                count: nil
            ),
            DiagnosticEvent(
                timestamp: Self.start.addingTimeInterval(-20),
                feature: "ottai",
                stage: "nfc",
                outcome: "started",
                attempt: 1_000,
                count: nil
            ),
            DiagnosticEvent(
                timestamp: Self.start.addingTimeInterval(-10),
                feature: "ottai",
                stage: "nfc",
                outcome: "started",
                attempt: nil,
                count: -1
            ),
            DiagnosticEvent(
                timestamp: Self.start.addingTimeInterval(-DiagnosticEventStore.retention - 1),
                feature: "ottai",
                stage: "nfc",
                outcome: "started",
                attempt: nil,
                count: nil
            )
        ]
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        defaults.set(try? encoder.encode([valid] + malformed), forKey: DiagnosticEventStore.defaultsKey)

        let restored = DiagnosticEventStore(defaults: defaults, now: { Self.start })
        #expect(restored.allEvents == [valid])
        #expect(restored.allEvents.allSatisfy { $0.isValid })
        #expect(restored.events(in: DateInterval(start: Self.start.addingTimeInterval(-120), end: Self.start)) == [valid])
    }
}
