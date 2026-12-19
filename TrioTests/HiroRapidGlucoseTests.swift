import Foundation
import HiroCore
import LoopKit
import PrivacyKit
import Testing
@testable import Trio

@MainActor @Suite("rapid glucose and private recent alert integration") struct HiroRapidGlucoseTests {
    let origin = Date(timeIntervalSince1970: 100_000)
    func sample(_ mgDL: Int, _ seconds: Double, noise: Int? = nil) -> BloodGlucose {
        let date = origin.addingTimeInterval(seconds)
        return BloodGlucose(sgv: mgDL, date: Decimal(date.timeIntervalSince1970 * 1000), dateString: date, noise: noise, glucose: mgDL)
    }
    func fixtureDefaults() -> (UserDefaults, String) {
        let suite = "rapid-integration." + UUID().uuidString
        return (UserDefaults(suiteName: suite)!, suite)
    }
    @Test("One missed minute and slight clock lead still trigger rapid change alerts")
    func missedMinuteAndClockLead() {
        let (defaults, suite) = fixtureDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        var issued: [Alert.Identifier] = []
        let alarms = HiroRapidGlucoseAlarms(defaults: defaults, issue: { issued.append($0.identifier) }, retract: { _ in })
        // Gaps: 60s, 120s (1 missed minute), 60s; last sample 15s ahead of `now`.
        let points: [(Int, Double)] = [(120, 0), (125, 60), (135, 180), (141, 240)]
        for (idx, item) in points.enumerated() {
            let point = sample(item.0, item.1)
            let now = idx == points.count - 1 ? point.dateString.addingTimeInterval(-15) : point.dateString
            alarms.consume([point], source: "a", units: .mmolL, expectedInterval: 60, now: now)
        }
        #expect(issued == [HiroRapidGlucosePreferences.identifier(.rise)])
    }

    @Test("original minute callbacks alert before selected-store cadence and acknowledge pauses only that direction") func liveRate() {
        let (defaults, suite) = fixtureDefaults(); defer { defaults.removePersistentDomain(forName: suite) }
        var issued: [Alert] = []; var retracted: [Alert.Identifier] = []
        let alarms = HiroRapidGlucoseAlarms(defaults: defaults, issue: { issued.append($0) }, retract: { retracted.append($0) })
        for (i, value) in [122, 124, 130, 135].enumerated() {
            let point = sample(value, Double(i)*60)
            alarms.consume([point], source: "a", units: .mmolL, expectedInterval: 60, now: point.dateString)
        }
        #expect(issued.count == 1 && issued[0].identifier == HiroRapidGlucosePreferences.identifier(.rise))
        #expect(issued[0].interruptionLevel == .critical && issued[0].sound != nil)
        let controls = HiroAlarmControls(defaults: defaults)
        let id = issued[0].identifier
        controls.pause(manager: id.managerIdentifier, identifier: id.alertIdentifier, now: origin.addingTimeInterval(180))
        let point = sample(140, 240)
        alarms.consume([point], source: "a", units: .mmolL, expectedInterval: 60, now: point.dateString)
        #expect(issued.count == 1 && retracted == [HiroRapidGlucosePreferences.identifier(.rise)])
        let fall = HiroRapidGlucosePreferences.identifier(.fall)
        #expect(controls.pauseUntil(manager: fall.managerIdentifier, identifier: fall.alertIdentifier, now: point.dateString) == nil)
        for (i, value) in [160, 165, 170, 175].enumerated() {
            let point = sample(value, 1200 + Double(i)*60)
            alarms.consume([point], source: "a", units: .mmolL, expectedInterval: 60, now: point.dateString)
        }
        #expect(issued.count == 2)
    }
    @Test("a declined rate alert retries on fresh evidence without a second producer timer")
    func retryAfterRejection() {
        let (defaults, suite) = fixtureDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        var clock = origin
        var accepted: [Date] = []
        var throttle = HiroAlertThrottle(controls: HiroAlarmControls(defaults: defaults))
        let firstEligible = origin.addingTimeInterval(240)
        let alarms = HiroRapidGlucoseAlarms(defaults: defaults, issue: { alert in
            guard clock >= firstEligible else { return }
            let id = alert.identifier
            if throttle.admit(manager: id.managerIdentifier, identifier: id.alertIdentifier, now: clock) {
                accepted.append(clock)
            }
        }, retract: { _ in })
        for i in 0 ... 22 {
            let point = sample(110 + i * 5, Double(i) * 60)
            clock = point.dateString
            alarms.consume([point], source: "a", units: .mmolL, expectedInterval: 60, now: clock)
        }
        #expect(accepted == [firstEligible, firstEligible.addingTimeInterval(1020)])
    }

    @Test("current glucose limits are applied to live rapid-change alarms")
    func glucoseLimits() {
        let (defaults, suite) = fixtureDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(7.5, forKey: HiroRapidGlucosePreferences.glucoseLimitKey(.rise))
        defaults.set(7.0, forKey: HiroRapidGlucosePreferences.glucoseLimitKey(.fall))
        var issued: [Alert.Identifier] = []
        let alarms = HiroRapidGlucoseAlarms(defaults: defaults, issue: { issued.append($0.identifier) }, retract: { _ in })
        for (i, value) in [119, 124, 130, 135, 141].enumerated() {
            let point = sample(value, Double(i) * 60)
            alarms.consume([point], source: "a", units: .mmolL, expectedInterval: 60, now: point.dateString)
            if i < 4 { #expect(issued.isEmpty) }
        }
        #expect(issued == [HiroRapidGlucosePreferences.identifier(.rise)])
        for (i, value) in [143, 137, 131, 126, 121].enumerated() {
            let point = sample(value, 600 + Double(i) * 60)
            alarms.consume([point], source: "b", units: .mmolL, expectedInterval: 60, now: point.dateString)
            if i < 4 { #expect(issued.count == 1) }
        }
        #expect(issued == [HiroRapidGlucosePreferences.identifier(.rise), HiroRapidGlucosePreferences.identifier(.fall)])
    }

    @Test("A batch ending in a sensor fault neither replays an old rise nor retracts a live alarm")
    func faultAtBatchHead() {
        let (defaults, suite) = fixtureDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        var issued = 0
        var retracted = 0
        let alarms = HiroRapidGlucoseAlarms(defaults: defaults, issue: { _ in issued += 1 }, retract: { _ in retracted += 1 })
        for (i, value) in [122, 124, 130].enumerated() {
            let point = sample(value, Double(i) * 60)
            alarms.consume([point], source: "a", units: .mmolL, expectedInterval: 60, now: point.dateString)
        }
        let fault = sample(38, 181, noise: 4)
        alarms.consume([fault, sample(135, 180)], source: "a", units: .mmolL, expectedInterval: 60, now: fault.dateString)
        #expect(issued == 0)
        alarms.consume([sample(135, 180)], source: "a", units: .mmolL, expectedInterval: 60, now: fault.dateString)
        #expect(issued == 1)
        let noisy = sample(150, 241, noise: 3)
        alarms.consume([sample(110, 240), noisy], source: "a", units: .mmolL, expectedInterval: 60, now: noisy.dateString)
        #expect(retracted == 0)
    }

    @Test("a backfill batch cannot manufacture three minutes of live evidence") func batch() {
        let (defaults, suite) = fixtureDefaults(); defer { defaults.removePersistentDomain(forName: suite) }
        var issued = 0
        let alarms = HiroRapidGlucoseAlarms(defaults: defaults, issue: { _ in issued += 1 }, retract: { _ in })
        alarms.consume([sample(122,0), sample(124,60), sample(130,120), sample(135,180)], source: "a",
            units: .mmolL, expectedInterval: 60, now: origin.addingTimeInterval(180))
        #expect(issued == 0)
        for (i, value) in [140, 145, 150].enumerated() {
            let point = sample(value, 240 + Double(i)*60)
            alarms.consume([point], source: "a", units: .mmolL, expectedInterval: 60, now: point.dateString)
        }
        #expect(issued == 1)
    }
    @Test("rate switches and source replacement cannot reuse another sensor trend") func settingsAndSource() {
        let (defaults, suite) = fixtureDefaults(); defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(false, forKey: HiroRapidGlucosePreferences.enabledKey(.rise))
        var issued: [Alert] = []
        let alarms = HiroRapidGlucoseAlarms(defaults: defaults, issue: { issued.append($0) }, retract: { _ in })
        for (i, value) in [122,124,130,135].enumerated() {
            let point = sample(value,Double(i)*60)
            alarms.consume([point], source: "a", units: .mmolL, expectedInterval: 60, now: point.dateString)
        }
        #expect(issued.isEmpty)
        for (i, value) in [200,198,192,187].enumerated() {
            let point = sample(value,240+Double(i)*60)
            alarms.consume([point], source: "b", units: .mmolL, expectedInterval: 60, now: point.dateString)
            if i < 3 { #expect(issued.isEmpty) }
        }
        #expect(issued.count == 1 && issued[0].identifier == HiroRapidGlucosePreferences.identifier(.fall))
    }
    @Test("same source sensor-session replacement clears earlier minute evidence") func sessionReplacement() {
        let (defaults, suite) = fixtureDefaults(); defer { defaults.removePersistentDomain(forName: suite) }
        var issued = 0
        let alarms = HiroRapidGlucoseAlarms(defaults: defaults, issue: { _ in issued += 1 }, retract: { _ in })
        for (i, value) in [122,124,130,135,140,145,150].enumerated() {
            var point = sample(value,Double(i)*60)
            point.sessionStartDate = i < 3 ? origin.addingTimeInterval(-10000) : origin.addingTimeInterval(120)
            alarms.consume([point], source: "same-manager", units: .mmolL, expectedInterval: 60, now: point.dateString)
            if i < 6 { #expect(issued == 0) }
        }
        #expect(issued == 1)
    }
    @Test("remote sources without a declared cadence use their real sample interval") func remoteCadence() {
        let (defaults, suite) = fixtureDefaults(); defer { defaults.removePersistentDomain(forName: suite) }
        var issued = 0
        let alarms = HiroRapidGlucoseAlarms(defaults: defaults, issue: { _ in issued += 1 }, retract: { _ in })
        for (i, value) in [108,126,144,162].enumerated() {
            let point = sample(value,Double(i)*300)
            alarms.consume([point], source: "remote", units: .mmolL, expectedInterval: nil, now: point.dateString)
        }
        #expect(issued == 1)
    }
    @Test("rate alarms hide names values and speed externally but reveal after viewing unlock") func privacy() throws {
        for direction in HiroGlucoseRatePolicy.Direction.allCases {
            let content = Alert.Content(title: "Rate private", body: "Glucose 7.4 rate +0.20", acknowledgeActionButtonLabel: "OK")
            let alert = Alert(identifier: HiroRapidGlucosePreferences.identifier(direction), foregroundContent: content,
                backgroundContent: content, trigger: .immediate)
            let hidden = try #require(TrioPrivacyAlert.content(content, for: alert, enabled: true))
            #expect(hidden.title == PrivacyText.attention && hidden.body.isEmpty)
            #expect(TrioPrivacyAlert.content(content, for: alert, enabled: false) == content)
            #expect(TrioPrivacyAlert.inAppContent(content, for: alert, isActive: true, isLocked: false, enabled: true) == content)
            #expect(TrioPrivacyAlert.inAppContent(content, for: alert, isActive: false, isLocked: false, enabled: true) == hidden)
            #expect(TrioPrivacyAlert.inAppContent(content, for: alert, isActive: true, isLocked: true, enabled: true) == hidden)
            #expect(TrioPrivacyAlert.kind(alert, enabled: true) == (direction == .rise ? .rapidRise : .rapidFall))
        }
        #expect(PrivacyGlucoseAlarm.rapidRise.color == PrivacyGlucoseAlarm.high.color)
        #expect(PrivacyGlucoseAlarm.rapidFall.color == PrivacyGlucoseAlarm.low.color)
    }
    @Test("system scheduling receipts preserve legacy journals without claiming delivery") func receipt() throws {
        let entry = JournalAlert(source: "Trio", kind: "glucose.high.fixture", title: "High", body: "Private", issuedAt: origin)
        var journal = AlertJournal(); journal.issue(entry, now: origin)
        journal.markSystemScheduled(id: entry.id, at: origin)
        #expect(journal.entries[0].systemScheduledAt == origin && journal.entries[0].triggeredAt == nil)
        var json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(journal.entries[0])) as? [String: Any])
        json.removeValue(forKey: "systemScheduledAt")
        let restored = try JSONDecoder().decode(JournalAlert.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(restored.id == entry.id && restored.systemScheduledAt == nil)
    }
    @Test("foreground replay never restores a banner for the same system-owned occurrence") func replayReceipt() {
        var row = JournalAlert(source: "Trio", kind: "glucose.high.fixture", title: "High", body: "", issuedAt: origin)
        row.systemScheduledAt = origin
        let content = Alert.Content(title: "High", body: "", acknowledgeActionButtonLabel: "OK")
        func alert(_ occurrence: UUID) -> Alert {
            Alert(identifier: .init(managerIdentifier: row.source, alertIdentifier: row.kind), foregroundContent: content,
                backgroundContent: content, trigger: .immediate,
                metadata: [HiroAlertJournal.occurrenceKey: .init(occurrence.uuidString)])
        }
        #expect(HiroSystemAlarmObservation.ownsReplay(alert(row.id), rows: [row]))
        #expect(!HiroSystemAlarmObservation.ownsReplay(alert(UUID()), rows: [row]))
        row.systemScheduledAt = nil
        #expect(!HiroSystemAlarmObservation.ownsReplay(alert(row.id), rows: [row]))
    }
    @Test("recent row retains stopped or recovered alarms and hides in background or viewing lock") func recent() {
        var observed = JournalAlert(source: "Trio", kind: "glucose.high.fixture", title: "High", body: "Private", issuedAt: origin)
        observed.triggeredAt = origin; observed.acknowledgedAt = origin.addingTimeInterval(10)
        observed.resolvedAt = origin.addingTimeInterval(20)
        let plan = JournalAlert(source: "Trio", kind: "planned", title: "Future", body: "", issuedAt: origin.addingTimeInterval(30), scheduledFor: origin.addingTimeInterval(90))
        #expect(HiroRecentAlertRow.latestObserved([plan, observed], isActive: true, isLocked: false) == observed)
        #expect(HiroRecentAlertRow.latestObserved([plan, observed], isActive: false, isLocked: false) == nil)
        #expect(HiroRecentAlertRow.latestObserved([plan, observed], isActive: true, isLocked: true) == nil)
    }
}
