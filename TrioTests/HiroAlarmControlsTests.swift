import Foundation
import Combine
import LoopKit
import PrivacyKit
import Testing
import UserNotifications
@testable import Trio

@Suite("Hiro unified alarm controls", .serialized) struct HiroAlarmControlsTests {

    private let sampleStart = Date(timeIntervalSince1970: 1700000000)
    private func replay(duration: Int, cadence: Int = 1, meal: Double? = nil,
                        settings: HiroMealRiseSettings = .init()) -> (Int, HiroMealRisePolicy.Kind)? {
        var policy = HiroMealRisePolicy()
        let entries = meal.map { [HiroMealRisePolicy.Meal(time: sampleStart, grams: $0, isEquivalent: false)] } ?? []
        for minute in stride(from: 0, through: duration, by: cadence) {
            let date = sampleStart.addingTimeInterval(Double(minute * 60))
            let point = HiroMealRisePolicy.Point(time: date, mg: 72 + Double(minute) * 108 / Double(duration))
            let result = policy.ingest(point, source: "A", now: date, interval: Double(cadence * 60), meals: entries, settings: settings)
            if case let .match(signal) = result { return (minute, signal.kind) }
        }
        return nil
    }

    @Test("Meal rise detects slow and fast ramps at both sensor cadences")
    func mealRamps() {
        for cadence in [1, 5] {
            for duration in [60, 120, 180] {
                let result = replay(duration: duration, cadence: cadence)
                #expect(result?.0 == duration * 5 / 12)
                #expect(result?.1 == .missed)
            }
        }
    }

    @Test("Meal rise switches to post-meal after the configured delay without double firing")
    func mealDelay() {
        var settings = HiroMealRiseSettings()
        #expect(replay(duration: 60, meal: 9)?.0 == 25)
        #expect(replay(duration: 60, meal: 10)?.0 == 25)
        #expect(replay(duration: 180, meal: 10)?.1 == .postMeal)
        settings.delay = 35
        #expect(replay(duration: 60, meal: 10, settings: settings)?.0 == 35)
        settings.afterMeal = false
        #expect(replay(duration: 60, meal: 10, settings: settings) == nil)
        settings.mode = .off
        #expect(replay(duration: 60, settings: settings) == nil)
    }

    @Test("Meal rise ignores future, expired, small and equivalent entries and uses actual time")
    func mealEligibility() {
        let t = sampleStart
        let entries = [HiroMealRisePolicy.Meal(time: t, grams: 9, isEquivalent: false),
                       .init(time: t, grams: 30, isEquivalent: true),
                       .init(time: t.addingTimeInterval(1), grams: 40, isEquivalent: false),
                       .init(time: t.addingTimeInterval(-7200), grams: 50, isEquivalent: false)]
        #expect(HiroMealRisePolicy.latestMeal(entries, at: t, settings: .init()) == nil)
        let actual = t.addingTimeInterval(-3600)
        let late = HiroMealRisePolicy.Meal(time: actual, grams: 20, isEquivalent: false)
        #expect(HiroMealRisePolicy.latestMeal(entries + [late], at: t, settings: .init()) == actual)
    }

    @Test("Meal rise rejects gaps, stale or duplicate samples, isolated spikes and low recovery")
    func mealNoise() {
        var policy = HiroMealRisePolicy()
        func feed(_ minute: Int, _ mg: Double, _ source: String = "A", _ age: Double = 0) -> HiroMealRisePolicy.Decision {
            let t = sampleStart.addingTimeInterval(Double(minute * 60))
            return policy.ingest(.init(time: t, mg: mg), source: source, now: t.addingTimeInterval(age),
                interval: 300, meals: [], settings: .init())
        }
        #expect(feed(0, 100) == .clear)
        #expect(feed(5, 101) == .clear)
        #expect(feed(10, 102) == .clear)
        #expect(feed(15, 140) == .clear)
        #expect(feed(15, 150) == .ignore)
        #expect(feed(20, 150, "A", 500) == .ignore)
        #expect(feed(40, 140) == .clear)
        #expect(feed(45, 150, "B") == .clear)
        _ = feed(50, 65, "B")
        for i in 1 ... 5 { #expect(feed(50 + 5 * i, 85 + 12 * Double(i), "B") == .clear) }
        policy.rapidAlarm(at: sampleStart.addingTimeInterval(75 * 60))
        #expect(feed(80, 160, "B") == .clear)
        policy.dismissEpisode()
        #expect(feed(85, 170, "B") == .clear)
        #expect(feed(90, 180, "B") == .clear)
        #expect(feed(95, 190, "B") == .clear)
    }

    @Test("Meal rise privacy and configurable Stop deadline remain isolated")
    func mealPrivacy() throws {
        let key = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: key))
        defer { defaults.removePersistentDomain(forName: key) }
        var settings = HiroMealRiseSettings()
        settings.repeatMinutes = 35
        settings.mode = .silent
        defaults.set(try JSONEncoder().encode(settings), forKey: HiroMealRiseSettings.key)
        #expect(HiroMealRiseSettings.read(defaults) == settings)
        let slug = HiroMealRiseMonitor.slug
        #expect(PrivacyGlucoseAlarm(identifier: slug) == .mealRise)
        #expect(PrivacyGlucoseAlarm.mealRise.color != PrivacyGlucoseAlarm.high.color)
        let controls = HiroAlarmControls(defaults: defaults)
        let now = sampleStart
        controls.pause(manager: "hiro.mealRise", identifier: slug, now: now)
        #expect(controls.pauseUntil(manager: "hiro.mealRise", identifier: slug, now: now) == now.addingTimeInterval(2100))
        #expect(controls.pauseUntil(manager: "Trio", identifier: "glucose.high.primary", now: now) == nil)
    }

    @Test("Meal rise rechecks a late entry and keeps its Stop separate from low alarms")
    func mealCorrection() throws {
        var policy = HiroMealRisePolicy()
        let t = sampleStart
        var decision = HiroMealRisePolicy.Decision.ignore
        for minute in stride(from: 0, through: 25, by: 5) {
            let date = t.addingTimeInterval(Double(minute * 60))
            decision = policy.ingest(.init(time: date, mg: 72 + 1.8 * Double(minute)), source: "A", now: date,
                interval: 300, meals: [], settings: .init())
        }
        if case .match = decision {} else { Issue.record("Missing first reminder") }
        let next = t.addingTimeInterval(1800)
        let meal = HiroMealRisePolicy.Meal(time: t.addingTimeInterval(600), grams: 30, isEquivalent: false)
        let after = policy.ingest(.init(time: next, mg: 126), source: "A", now: next, interval: 300,
            meals: [meal], settings: .init())
        if case let .match(signal) = after { #expect(signal.kind == .postMeal) }
        else { Issue.record("Logging a meal must not erase ongoing glucose evidence") }
        let id = UUID()
        let content = UNMutableNotificationContent()
        content.userInfo = [AlertUserInfoKey.managerIdentifier.rawValue: HiroMealRiseMonitor.source,
            AlertUserInfoKey.alertIdentifier.rawValue: HiroMealRiseMonitor.slug,
            AlertUserInfoKey.occurrence.rawValue: id.uuidString]
        let stop = try #require(AlertNotificationSnooze(content: content, action: .configuredStop, at: next))
        #expect(stop.until(currentOccurrence: id, isCritical: true, now: next, mealRiseInterval: 1200) == next.addingTimeInterval(1200))
        #expect(stop.until(currentOccurrence: UUID(), isCritical: true, now: next, mealRiseInterval: 1200) == nil)
    }

    @Test("Meal rise has no trigger if all windows are disabled")
    func mealWindows() {
        var s = HiroMealRiseSettings()
        for i in s.windows.indices { s.windows[i].enabled = false }
        #expect(replay(duration: 180, settings: s) == nil)
        s.windows[1] = .init(minutes: 20, rise: 10)
        s.floor = 70
        #expect(replay(duration: 60, settings: s)?.0 == 30)
    }

    @MainActor @Test("Meal rise opens treatment without changing normal history routing")
    func mealRoute() {
        let route = HiroAlertHistoryNavigation()
        route.request(occurrence: UUID(), treatment: true)
        #expect(route.openTreatment)
        route.request(occurrence: UUID())
        #expect(!route.openTreatment)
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
    private func legacyWindow(_ defaults: UserDefaults, anchor: Date, deadline: Date, critical: Bool = false) throws -> HiroLoopReminderWindow {
        let data = try JSONSerialization.data(withJSONObject: [
            "manualActive": false,
            "resumeAnchor": anchor.timeIntervalSinceReferenceDate,
            "repeatPlan": ["anchor": anchor.timeIntervalSinceReferenceDate,
                           "deadline": deadline.timeIntervalSinceReferenceDate,
                           "critical": critical] as [String: Any]
        ] as [String: Any])
        defaults.set(data, forKey: "hiro.loopTimeoutRecoveryWindow.v1")
        return HiroLoopReminderWindow(defaults: defaults)
    }

    // Restore the persisted build 56 plan before reconciling, then simulate another launch.
    @Test("custom loop repeat survives foreground reconciliation and is cancelled after restart recovery") func loopRepeatOwner() throws {
        let suite = "loop-repeat." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let anchor = Date(timeIntervalSinceReferenceDate: 100000), deadline = anchor.addingTimeInterval(80 * 60)
        let window = try legacyWindow(defaults, anchor: anchor, deadline: deadline)
        let spy = SpyAlertManager()
        let monitor = NotLoopingMonitor(loopDates: Empty().eraseToAnyPublisher(), trioAlertManager: spy,
            window: window, now: { anchor.addingTimeInterval(25 * 60) }, initialLoopDate: anchor.addingTimeInterval(-3600))
        let repeatID = Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: "loop.notActive.repeat")
        let count = spy.issuedAlerts.count
        monitor.reconcileReminders(pending: [repeatID.value: deadline,
            Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: "loop.notActive").value: anchor.addingTimeInterval(120 * 60)],
            journal: [], expectedAnchor: anchor)
        #expect(spy.issuedAlerts.count == count)
        let restored = HiroLoopReminderWindow(defaults: defaults)
        #expect(restored.repeatPlan(lastSuccess: anchor.addingTimeInterval(-3600))?.deadline == deadline)
        let dates = PassthroughSubject<Date, Never>(), nextSpy = SpyAlertManager()
        let next = NotLoopingMonitor(loopDates: dates.eraseToAnyPublisher(), trioAlertManager: nextSpy,
            window: restored, now: { anchor.addingTimeInterval(25 * 60) }, initialLoopDate: anchor.addingTimeInterval(-3600))
        dates.send(anchor.addingTimeInterval(25 * 60))
        #expect(nextSpy.retractedIdentifiers.contains(repeatID))
        #expect(restored.repeatPlan(lastSuccess: anchor.addingTimeInterval(25 * 60)) == nil)
        #expect(nextSpy.issuedAlerts.count == 6)
        _ = next
    }

    @MainActor @Test("global snooze only shifts a legacy warning, never the critical escalation")
    func loopRepeatGlobalSnooze() throws {
        let suite = "loop-snooze." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let anchor = Date(timeIntervalSinceReferenceDate: 100000), spy = SpyAlertManager()
        let window = try legacyWindow(defaults, anchor: anchor, deadline: anchor.addingTimeInterval(80 * 60))
        let monitor = NotLoopingMonitor(loopDates: Empty().eraseToAnyPublisher(), trioAlertManager: spy,
            window: window, now: { anchor.addingTimeInterval(25 * 60) }, initialLoopDate: anchor.addingTimeInterval(-3600))
        let count = spy.issuedAlerts.count
        monitor.snoozeDidChange(anchor.addingTimeInterval(30 * 60))
        #expect(spy.issuedAlerts.count == count + 1)
        #expect(spy.issuedAlerts.last?.identifier.alertIdentifier == "loop.notActive.repeat")
        monitor.snoozeDidChange(anchor.addingTimeInterval(90 * 60))
        #expect(window.repeatPlan(lastSuccess: anchor.addingTimeInterval(-3600))?.deadline == anchor.addingTimeInterval(90 * 60))
    }

    @MainActor @Test("a new snooze never creates a repeat, a legacy critical cannot be delayed")
    func onlyLegacyWarningsCanMove() throws {
        let suite = "loop-critical." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let anchor = Date(timeIntervalSinceReferenceDate: 100000)
        let deadline = anchor.addingTimeInterval(120 * 60)
        let fresh = HiroLoopReminderWindow(defaults: defaults)
        fresh.beginRecovery(at: anchor)
        fresh.extendLegacyWarning(until: deadline, lastSuccess: anchor)
        #expect(fresh.repeatPlan(lastSuccess: anchor) == nil)
        let legacy = try legacyWindow(defaults, anchor: anchor, deadline: deadline, critical: true)
        legacy.extendLegacyWarning(until: deadline.addingTimeInterval(900), lastSuccess: anchor)
        #expect(legacy.repeatPlan(lastSuccess: anchor)?.deadline == deadline)
    }
}
