import Combine
import CoreData
import Foundation
import HiroCore
import LoopKit
import PrivacyKit
import Testing
import UserNotifications
@testable import Trio

@Suite("Hiro unified alarm controls", .serialized) struct HiroAlarmControlsTests {
    @Test("global default ringing duration controls inherit mode while preserving short-temp nil")
    func globalDefaultRingDuration() {
        let suite = "global-ring." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let controls = HiroAlarmControls(defaults: defaults)
        #expect(controls.ringDuration(manager: "Trio", identifier: "glucose.high.1") == 120)
        defaults.set(HiroAlarmControls.RingMode.timed.rawValue, forKey: HiroAlarmControls.defaultRingModeKey)
        defaults.set(60.0, forKey: HiroAlarmControls.defaultRingSecondsKey)
        #expect(controls.ringDuration(manager: "Trio", identifier: "glucose.high.1") == 60)
        defaults.set(HiroAlarmControls.RingMode.untilStopped.rawValue, forKey: HiroAlarmControls.defaultRingModeKey)
        #expect(controls.ringDuration(manager: "Trio", identifier: "glucose.high.1") == nil)
        defaults.set(HiroAlarmControls.RingMode.timed.rawValue, forKey: HiroAlarmControls.defaultRingModeKey)
        defaults.set(30.0, forKey: HiroAlarmControls.defaultRingSecondsKey)
        #expect(controls.ringDuration(manager: "Trio", identifier: "glucose.high.1") == 30)
        #expect(controls.ringDuration(manager: "Medtrum", identifier: "com.nightscout.medtrumkit.short-temp-cancel.1") == nil)
    }

    @Test("Unreadable AlarmKit state never retires a protected alarm")
    func shortTempAlarmReadFailure() {
        let id = UUID()
        #expect(!HiroBasalPulseAlarms.confirmedMissing(id, in: nil))
        #expect(!HiroBasalPulseAlarms.confirmedMissing(id, in: [id]))
        #expect(HiroBasalPulseAlarms.confirmedMissing(id, in: []))
    }

    @Test("legacy glucose flags survive while night-only Focus leaves daytime evaluation on")
    func glucoseFocusWindow() throws {
        var alarm = GlucoseAlert(type: .high)
        for enabled in [false, true] {
            alarm.overridesSilenceAndDND = enabled
            let legacy = try JSONEncoder().encode(alarm)
            let decoded = try JSONDecoder().decode(GlucoseAlert.self, from: legacy)
            #expect(decoded.focusWindow == (enabled ? HiroFocusWindow.always : HiroFocusWindow.off))
        }
        alarm.focusWindow = .night
        let data = try JSONEncoder().encode(alarm)
        let restored = try JSONDecoder().decode(GlucoseAlert.self, from: data)
        #expect(restored.shouldEvaluate)
        #expect(restored.activeOption == .always)
        #expect(!restored.focusWindow.applies(isNight: false))
        #expect(restored.focusWindow.applies(isNight: true))
        #expect(restored.id == alarm.id)
        #expect(restored.thresholdMgDL == alarm.thresholdMgDL)
        #expect(restored.playsSound == alarm.playsSound)
    }

    @Test("scheduled alerts select the window at their fire time, including midnight")
    func scheduledFocusBoundaries() {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(secondsFromGMT: 0)!
        let configuration = GlucoseAlertConfiguration(dayStart: TimeOfDay(hour: 7, minute: 30),
                                                      nightStart: TimeOfDay(hour: 21, minute: 15))
        func check(_ hour: Int, _ minute: Int) -> Bool {
            let fire = Date(timeIntervalSince1970: Double(hour * 3600 + minute * 60))
            return HiroFocusWindow.night.applies(isNight: configuration.isNight(at: fire, calendar: utc))
        }
        #expect(!check(21, 14))
        #expect(check(21, 15))
        #expect(check(0, 0))
        #expect(check(7, 29))
        #expect(!check(7, 30))
    }

    @MainActor @Test("only a unique ringing and scheduled alarm matches a Live Activity tap")
    func ringingActivity() {
        let identifier = Alert.Identifier(managerIdentifier: "Trio", alertIdentifier: "glucose.high.fixture")
        let id = CriticalAlertAlarmScheduler.alarmID(for: identifier)
        var row = JournalAlert(source: identifier.managerIdentifier, kind: identifier.alertIdentifier,
                               title: "Fixture", body: "", issuedAt: Date())
        #expect(HiroAlertBannerAction.ringingOccurrence(ids: [id], records: [row]) == nil)
        row.systemScheduledAt = Date()
        #expect(HiroAlertBannerAction.ringingOccurrence(ids: [id], records: [row]) == row.id)
        #expect(HiroAlertBannerAction.ringingOccurrence(ids: [id, UUID()], records: [row]) == nil)
        #expect(HiroAlertBannerAction.ringingOccurrence(ids: [UUID()], records: [row]) == nil)
        row.acknowledgedAt = Date()
        #expect(HiroAlertBannerAction.ringingOccurrence(ids: [id], records: [row]) == nil)
    }

    @Test("event preferences use a stable catalog token across occurrences")
    func stableEventKeys() throws {
        let keys = AlertCatalogRegistry.focusEntries.map { AlertCatalogRegistry.focusID(for: $0) }
        #expect(Set(keys).count == keys.count)
        for step in NotLoopingMonitor.focusSteps {
            #expect(keys.contains(step.id.value))
        }
        let identifier = Alert.Identifier(managerIdentifier: "TandemPumpManager", alertIdentifier: "alarm.occlusion.34")
        let event = try #require(AlertCatalogRegistry.lookup(identifier))
        let template = try #require(AlertCatalogRegistry.tandemTemplate(for: identifier))
        #expect(AlertCatalogRegistry.focusID(for: event) == template.id)
        #expect(keys.contains(template.id))
    }

    @Test("an explicit Focus choice preserves severity and never restores a muted tone")
    func focusAndSeverity() {
        let content = Alert.Content(title: "Test", body: "Fixture", acknowledgeActionButtonLabel: "OK")
        func make(_ level: Alert.InterruptionLevel, focus: Bool, muted: Bool = false) -> Alert {
            Alert(identifier: Alert.Identifier(managerIdentifier: "fixture", alertIdentifier: "event"),
                  foregroundContent: content, backgroundContent: content, trigger: .immediate,
                  interruptionLevel: level, sound: muted ? nil : .sound(name: "test.caf"),
                  metadata: [Alert.hiroFocusKey: .init(focus)])
        }
        #expect(!make(.critical, focus: false).hiroUsesAlarm)
        #expect(make(.critical, focus: false).interruptionLevel == .critical)
        #expect(make(.timeSensitive, focus: true).hiroUsesAlarm)
        #expect(!make(.timeSensitive, focus: true, muted: true).hiroUsesAlarm)
    }

    @Test("configured Stop preserves occurrence and uses the glucose pause") func stopPayload() throws {
        let now = Date(), id = UUID()
        let content = UNMutableNotificationContent()
        content.interruptionLevel = .critical
        content.userInfo = [AlertUserInfoKey.managerIdentifier.rawValue: "Trio",
            AlertUserInfoKey.alertIdentifier.rawValue: "glucose.high.fixture",
            AlertUserInfoKey.occurrence.rawValue: id.uuidString]
        let stop = try #require(AlertNotificationSnooze(content: content, action: .configuredStop, at: now))
        #expect(stop.until(currentOccurrence: id, isCritical: true, now: now) == now.addingTimeInterval(900))
        #expect(stop.until(currentOccurrence: UUID(), isCritical: true, now: now) == nil)
        #expect(stop.until(currentOccurrence: id, isCritical: true, now: now.addingTimeInterval(901)) == nil)
        #expect(NotificationCategoryFactory.makeCategory(.currentLow).actions.map(\.identifier) == [NotificationResponseAction.configuredStop.rawValue])
    }
    @MainActor @Test("the history router opens the requested occurrence") func historyRoute() async {
        let id = UUID(), owner = UUID()
        let navigation = HiroAlertHistoryNavigation()
        var opens = 0
        navigation.request(occurrence: id)
        navigation.attach(owner: owner) { opens += 1 }
        try? await Task.sleep(for: .milliseconds(25))
        #expect(opens == 1 && navigation.focusedOccurrence == id)
        let info: [AnyHashable: Any] = [AlertUserInfoKey.occurrence.rawValue: id.uuidString]
        #expect(HiroAlertHistoryNavigation.shouldOpenHistory(actionIdentifier: UNNotificationDefaultActionIdentifier,
            requestIdentifier: "fixture", userInfo: info))
        #expect(!HiroAlertHistoryNavigation.shouldOpenHistory(actionIdentifier: NotificationResponseAction.configuredStop.rawValue,
            requestIdentifier: "fixture", userInfo: info))
        navigation.detach(owner: owner)
    }
    @MainActor @Test("opening a banner stops only its matching occurrence before routing")
    func stopAndOpenHistory() async {
        let occurrence = UUID(), navigation = HiroAlertHistoryNavigation()
        var stopped: [UUID] = []
        await HiroAlertBannerAction.open(occurrence: occurrence, navigation: navigation, stop: {
            stopped.append($0)
            #expect(navigation.focusedOccurrence == nil)
        })
        #expect(stopped == [occurrence])
        #expect(navigation.focusedOccurrence == occurrence)
    }

    @MainActor @Test("an obsolete banner cannot stop a replacement alert")
    func activeBannerOccurrence() {
        let now = Date()
        let old = JournalAlert(source: "Trio", kind: "glucose.high.a", title: "Old", body: "", issuedAt: now)
        let current = JournalAlert(source: old.source, kind: old.kind, title: "New", body: "", issuedAt: now.addingTimeInterval(1))
        #expect(HiroAlertBannerAction.activeRecord(old.id, in: [old, current]) == nil)
        #expect(HiroAlertBannerAction.activeRecord(current.id, in: [old, current])?.id == current.id)
    }

    @Test("closing an old direct alarm occurrence leaves the replacement open") func exactJournal() {
        let now = Date()
        let old = JournalAlert(source: "Trio.mealTimeReminder", kind: "eatReminder", title: "Eat", body: "", issuedAt: now)
        let new = JournalAlert(source: old.source, kind: old.kind, title: "Eat later", body: "", issuedAt: now)
        var journal = AlertJournal()
        journal.issue(old, now: now); journal.issue(new, now: now)
        journal.acknowledge(id: old.id, at: now)
        journal.resolve(id: old.id, at: now)
        #expect(journal.entries[0].acknowledgedAt == now)
        #expect(journal.entries[1].resolvedAt == nil && journal.entries[1].acknowledgedAt == nil)
    }
    @Test("meal Stop handoff cannot consume a replacement alarm or replay an expired tap") func mealHandoff() {
        let now = Date(), id = UUID()
        defer { UserDefaults.standard.removeObject(forKey: HiroMealAlarmActions.key) }
        HiroMealAlarmActions.stopped(id: id, at: now)
        #expect(HiroMealAlarmActions.take(for: UUID(), now: now) == nil)
        #expect(HiroMealAlarmActions.take(for: id, now: now) == now)
        #expect(HiroMealAlarmActions.take(for: id, now: now) == nil)
        HiroMealAlarmActions.stopped(id: id, at: now.addingTimeInterval(-22000))
        #expect(HiroMealAlarmActions.take(for: id, now: now) == nil)
    }
    @MainActor @Test("global snooze re-arms only warning steps and leaves critical escalation intact")
    func loopGlobalSnoozeWithoutLegacyRepeat() throws {
        let suite = "loop-snooze." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let anchor = Date(timeIntervalSinceReferenceDate: 100_000)
        let window = HiroLoopReminderWindow(defaults: defaults)
        window.beginRecovery(at: anchor)
        let spy = SpyAlertManager()
        let monitor = NotLoopingMonitor(
            loopDates: Empty().eraseToAnyPublisher(),
            trioAlertManager: spy,
            window: window,
            now: { anchor.addingTimeInterval(25 * 60) },
            initialLoopDate: anchor.addingTimeInterval(-3600)
        )
        monitor.snoozeDidChange(anchor.addingTimeInterval(30 * 60))
        #expect(spy.issuedAlerts.count == 4)
        #expect(spy.issuedAlerts.allSatisfy { $0.identifier.alertIdentifier.hasPrefix("loop.notActive.w") })
    }

    @MainActor @Test("burst-stop registry isolates superseded tasks and occurrence map consumes tracked UUID once")
    func burstStopAndOccurrenceMap() async {
        var registry = HiroBurstStopRegistry()
        let alarmID = UUID()
        let token1 = UUID()
        let token2 = UUID()
        let task1 = Task<Void, Never> { _ = try? await Task.sleep(for: .seconds(60)) }
        let task2 = Task<Void, Never> { _ = try? await Task.sleep(for: .seconds(60)) }
        registry.register(id: alarmID, token: token1, task: task1)
        registry.register(id: alarmID, token: token2, task: task2)
        #expect(!registry.isCurrent(id: alarmID, token: token1))
        #expect(registry.isCurrent(id: alarmID, token: token2))
        registry.clear(id: alarmID, token: token1)
        #expect(registry.isCurrent(id: alarmID, token: token2))
        registry.cancel(id: alarmID)
        #expect(!registry.isCurrent(id: alarmID, token: token2))

        var map = HiroScheduledOccurrenceMap()
        let occurrence = UUID()
        map.record(alarmID: alarmID, occurrence: occurrence)
        #expect(map.take(alarmID: alarmID) == occurrence)
        #expect(map.take(alarmID: alarmID) == nil)
    }

    @Test("bounded high-repeat dictionary migrates legacy per-UUID key and prunes old entries")
    func highRepeatBoundedStorage() {
        let suite = "HighRepeatMigration." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let legacyID = UUID()
        let oldID = UUID()
        defaults.set(now.addingTimeInterval(-100), forKey: "hiro.highRepeat.issued." + legacyID.uuidString)
        let restored = HiroHighRepeatPolicy.window(for: legacyID, at: now, defaults: defaults)
        #expect(restored != nil)
        #expect(defaults.object(forKey: "hiro.highRepeat.issued." + legacyID.uuidString) == nil)
        HiroHighRepeatPolicy.accepted("glucose.high." + oldID.uuidString, at: now.addingTimeInterval(-(HiroHighRepeatPolicy.fallingExcursionRetention + 600)), defaults: defaults)
        let freshID = UUID()
        HiroHighRepeatPolicy.accepted("glucose.high." + freshID.uuidString, at: now, defaults: defaults)
        let stored = defaults.dictionary(forKey: HiroHighRepeatPolicy.dictionaryKey) as? [String: Date]
        #expect(stored?[freshID.uuidString] == now)
        #expect(stored?[oldID.uuidString] == nil)
    }
}

@Suite("High glucose repeat observation", .serialized)
struct HiroHighRepeatTests {
    typealias Policy = HiroHighRepeatPolicy
    private let start = Date(timeIntervalSince1970: 1700000000)
    private let id = UUID()
    private let suite = "HighRepeatTests." + UUID().uuidString
    private var preferences: UserDefaults { UserDefaults(suiteName: suite)! }
    private func at(_ minutes: Int) -> Date { start.addingTimeInterval(TimeInterval(minutes * 60)) }
    private func accepted() {
        Policy.accepted("glucose.high." + id.uuidString, at: start, defaults: preferences)
    }
    private func reset() { preferences.removePersistentDomain(forName: suite) }

    @Test("High repeat never delays a first high or another alarm")
    func initial() {
        defer { reset() }
        Policy.accepted("glucose.low." + id.uuidString, at: start, defaults: preferences)
        #expect(Policy.window(for: id, at: at(1), defaults: preferences) == nil)
        accepted()
        #expect(Policy.window(for: UUID(), at: at(1), defaults: preferences) == nil)
    }

    @Test("High repeat accepts the 15 minute boundary and expires 30 minutes from injection")
    func boundary() throws {
        defer { reset() }
        accepted()
        let window = try #require(Policy.window(for: id, at: at(17), defaults: preferences))
        #expect(window.observing([at(15)], at: at(44)))
        #expect(!window.observing([at(15)], at: at(45)))
        #expect(!window.observing([at(15).addingTimeInterval(1)], at: at(17)))
        #expect(Policy.window(for: id, at: at(45), defaults: preferences) == nil)
    }

    @Test("High repeat ignores pre-alert future and missing doses")
    func outside() throws {
        defer { reset() }
        accepted()
        let window = try #require(Policy.window(for: id, at: at(5), defaults: preferences))
        #expect(!window.observing([at(-1), at(6)], at: at(5)))
        #expect(!window.observing([], at: at(5)))
        #expect(Policy.window(for: id, at: at(-1), defaults: preferences) == nil)
    }

    @Test("High repeat cannot slide on later doses")
    func firstOnly() throws {
        defer { reset() }
        accepted()
        let window = try #require(Policy.window(for: id, at: at(32), defaults: preferences))
        #expect(!window.observing([at(12), at(2), at(12)], at: at(32)))
        #expect(window.observing([at(12), at(2)], at: at(31)))
    }

    @Test("High repeat respects both configured durations and disabling")
    func adjustable() throws {
        defer { reset() }
        preferences.set(10, forKey: Policy.matchKey)
        preferences.set(45, forKey: Policy.observeKey)
        accepted()
        let window = try #require(Policy.window(for: id, at: at(46), defaults: preferences))
        #expect(window.observing([at(9)], at: at(53)))
        #expect(!window.observing([at(11)], at: at(46)))
        #expect(!window.observing([at(9)], at: at(54)))
        preferences.set(false, forKey: Policy.enabledKey)
        #expect(Policy.window(for: id, at: at(12), defaults: preferences) == nil)
    }

    @Test("High repeat resets on replacement or recovery and fails open on corrupt settings")
    func replacement() throws {
        defer { reset() }
        accepted()
        Policy.accepted("glucose.high." + id.uuidString, at: at(18), defaults: preferences)
        let window = try #require(Policy.window(for: id, at: at(19), defaults: preferences))
        #expect(!window.observing([at(3)], at: at(19)))
        preferences.set(10000, forKey: Policy.observeKey)
        #expect(Policy.window(for: id, at: at(19), defaults: preferences) == nil)
        preferences.removeObject(forKey: Policy.observeKey)
        Policy.clear(id, defaults: preferences)
        #expect(Policy.window(for: id, at: at(19), defaults: preferences) == nil)
    }

    @Test("High repeat rejects SMB simulated unfinished and zero records")
    func rejected() async throws {
        let stack = try await CoreDataStack.createForTests()
        let context = stack.newTaskContext()
        await context.perform {
            let event = PumpEventStored(context: context)
            event.timestamp = self.at(2)
            event.type = PumpEventStored.EventType.bolus.rawValue
            event.isSimulated = false
            let bolus = BolusStored(context: context)
            bolus.pumpEvent = event
            bolus.amount = NSDecimalNumber(value: 1)
            bolus.isSMB = true
            #expect(Policy.confirmedBolusDate(event) == nil)
            bolus.isSMB = false
            event.isMutable = true
            #expect(Policy.confirmedBolusDate(event) == nil)
            event.isMutable = false
            event.isSimulated = true
            #expect(Policy.confirmedBolusDate(event) == nil)
            event.isSimulated = false
            bolus.amount = NSDecimalNumber(value: 0)
            #expect(Policy.confirmedBolusDate(event) == nil)
        }
    }

    @Test("High repeat reads saved manual pump and external doses and clears on recovery")
    func saved() async throws {
        defer { reset() }
        for external in [false, true] {
            let stack = try await CoreDataStack.createForTests()
            let context = stack.newTaskContext()
            let high = GlucoseAlert(type: .high)
            let alarms = [high, GlucoseAlert(type: .risingFast), GlucoseAlert(type: .low)]
            Policy.accepted("glucose.high." + high.id.uuidString, at: start, defaults: preferences)
            try await context.perform {
                let event = PumpEventStored(context: context)
                event.id = UUID().uuidString
                event.timestamp = self.at(6)
                event.type = PumpEventStored.EventType.bolus.rawValue
                event.isSimulated = false
                event.isMutable = false
                let bolus = BolusStored(context: context)
                bolus.pumpEvent = event
                bolus.amount = NSDecimalNumber(value: 1)
                bolus.isExternal = external
                bolus.isSMB = false
                try context.save()
            }
            func observed(_ minute: Int, _ delta: Decimal) async -> Set<UUID> {
                await Policy.observingIDs(alarms: alarms, level: high.thresholdMgDL + delta, now: at(minute),
                                          simulated: false, stack: stack, defaults: preferences)
            }
            let during = await observed(17, 0)
            #expect(during == Set([high.id]))
            let recovered = await observed(20, -5)
            #expect(recovered.isEmpty)
            let newHigh = await observed(22, 10)
            #expect(newHigh.isEmpty)
        }
    }

    @Test("Home glass bar reserves only missing clearance and leaves side rails unchanged")
    func barClearance() {
        #expect(HiroCompactChartPolicy.missingBarInset(viewBottom: 910, screenBottom: 910) == 84)
        #expect(HiroCompactChartPolicy.missingBarInset(viewBottom: 876, screenBottom: 910) == 50)
        #expect(HiroCompactChartPolicy.missingBarInset(viewBottom: 816, screenBottom: 910) == 0)
        #expect(HiroCompactChartPolicy.missingBarInset(viewBottom: 910, screenBottom: nil) == 0)
    }

    @Test("Rolling loop escalations reuse distant scheduled alarms without losing first-step precision")
    func loopAlarmReschedulePolicy() {
        let now = Date()
        let w1 = Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: "loop.notActive.w1")
        let w2 = Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: "loop.notActive.w2")
        let critical = Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: "loop.notActive")

        #expect(!HiroAlarmReschedulePolicy.isRollingLoopEscalation(w1))
        #expect(HiroAlarmReschedulePolicy.isRollingLoopEscalation(w2))
        #expect(HiroAlarmReschedulePolicy.isRollingLoopEscalation(critical))

        // First step (20m) is always re-armed precisely.
        #expect(!HiroAlarmReschedulePolicy.shouldReuseScheduledLoopAlarm(
            identifier: w1,
            existingFireDate: now.addingTimeInterval(35 * 60),
            newFireDate: now.addingTimeInterval(40 * 60),
            now: now
        ))

        // Distant escalation with <15m forward drift reuses the live alarm.
        #expect(HiroAlarmReschedulePolicy.shouldReuseScheduledLoopAlarm(
            identifier: w2,
            existingFireDate: now.addingTimeInterval(35 * 60),
            newFireDate: now.addingTimeInterval(40 * 60),
            now: now
        ))

        // Drift >= 15m or remaining <= 25m or moving earlier must reschedule.
        #expect(!HiroAlarmReschedulePolicy.shouldReuseScheduledLoopAlarm(
            identifier: w2,
            existingFireDate: now.addingTimeInterval(35 * 60),
            newFireDate: now.addingTimeInterval(50 * 60),
            now: now
        ))
        #expect(!HiroAlarmReschedulePolicy.shouldReuseScheduledLoopAlarm(
            identifier: w2,
            existingFireDate: now.addingTimeInterval(25 * 60),
            newFireDate: now.addingTimeInterval(30 * 60),
            now: now
        ))
        #expect(!HiroAlarmReschedulePolicy.shouldReuseScheduledLoopAlarm(
            identifier: critical,
            existingFireDate: now.addingTimeInterval(110 * 60),
            newFireDate: now.addingTimeInterval(105 * 60),
            now: now
        ))
    }

    @Test("Falling high-glucose suppression quiets downward repeats and resumes immediately on plateau or rebound")
    func fallingHighGlucoseSuppression() {
        defer { reset() }
        func series(_ values: [Decimal], everyMinutes step: Double) -> [(date: Date, glucose: Decimal)] {
            values.enumerated().map { idx, mgDL in
                (date: start.addingTimeInterval(-Double(idx) * step * 60), glucose: mgDL)
            }
        }

        // 5-min CGM smoothly falling: suppressed.
        #expect(Policy.isFallingHighTrend(readings: series([167, 175, 182, 189], everyMinutes: 5)))
        // 5-min CGM rebounding on latest tick: immediately alerts.
        #expect(!Policy.isFallingHighTrend(readings: series([171, 166, 176, 189], everyMinutes: 5)))
        // 5-min CGM stalled flat or sub-0.1 mmol/L plateau (-1 mg/dL): alerts normally.
        #expect(!Policy.isFallingHighTrend(readings: series([169, 169, 176, 189], everyMinutes: 5)))
        #expect(!Policy.isFallingHighTrend(readings: series([174, 175, 182, 189], everyMinutes: 5)))
        // Insufficient span (<10m) or insufficient drop (<3 mg/dL): fails open.
        #expect(!Policy.isFallingHighTrend(readings: series([167, 175], everyMinutes: 5)))
        #expect(!Policy.isFallingHighTrend(readings: series([187, 188, 189, 189], everyMinutes: 5)))

        // 1-min CGM smoothly falling with 1 mg/dL single-tick jitter stays suppressed.
        #expect(Policy.isFallingHighTrend(readings: series([172, 171, 173, 174, 175, 177, 179, 180, 181, 183, 185], everyMinutes: 1)))
        // 1-min CGM flat/plateau after earlier drop immediately alerts.
        #expect(!Policy.isFallingHighTrend(readings: series([172, 172, 172, 172, 172, 174, 176, 178, 180, 182, 184], everyMinutes: 1)))
        // 1-min CGM rebounding > 1 mg/dL above recent trough immediately alerts.
        #expect(!Policy.isFallingHighTrend(readings: series([173, 172, 171, 172, 175, 178, 180, 182, 184, 186, 188], everyMinutes: 1)))

        // Preference defaults on and persists excursion tracking even when post-bolus delay is turned off.
        #expect(Policy.suppressWhileFallingEnabled(defaults: preferences))
        preferences.set(false, forKey: Policy.enabledKey)
        accepted()
        #expect(Policy.hasAcceptedExcursion(for: id, at: at(25), defaults: preferences))
        preferences.set(false, forKey: Policy.suppressWhileFallingKey)
        #expect(!Policy.suppressWhileFallingEnabled(defaults: preferences))
        accepted()
        #expect(!Policy.hasAcceptedExcursion(for: id, at: at(25), defaults: preferences))
    }
}
