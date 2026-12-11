import Foundation
import Testing
@testable import HiroExtensionPolicy

@Suite("configurable alarm timing") struct AlarmControlsTests {
    func fixture(_ body: (HiroAlarmControls, UserDefaults) throws -> Void) rethrows {
        let suite = "alarm-controls." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        try body(HiroAlarmControls(defaults: defaults), defaults)
    }
    @Test("every alarm source has an independent extension timing family") func families() {
        #expect(HiroAlarmControls.family(manager: "Trio",identifier: "glucose.low.a") == .low)
        #expect(HiroAlarmControls.family(manager: "hiro.rate",identifier: "glucose.rapidFall.primary") == .rapidFall)
        #expect(HiroAlarmControls.family(manager: "Trio.mealTimeReminder",identifier: "eatReminder") == .meal)
        #expect(HiroAlarmControls.family(manager: "Medtrum",identifier: "com.nightscout.medtrumkit.short-temp-cancel.command.ticket") == .pumpDelivery)
        #expect(HiroAlarmControls.family(manager: "trio.aps",identifier: "notLooping") == .loop)
        #expect(HiroAlarmControls.family(manager: "AiDEX",identifier: "sensorFailure") == .cgm)
        #expect(HiroAlarmControls.family(manager: "hiro",identifier: "background-keep-alive-stall") == .data)
    }
    @Test("timed and sustained overrides are isolated from another alarm family") func overrides() throws {
        fixture { controls,defaults in
            defaults.set(1,forKey:HiroAlarmControls.key(.high,"ringMode"))
            defaults.set(45.0,forKey:HiroAlarmControls.key(.high,"seconds"))
            #expect(controls.ringDuration(manager:"Trio",identifier:"glucose.high.a") == 45)
            #expect(controls.repeatInterval(manager:"Trio",identifier:"glucose.low.a",fallback:900) == 900)
            defaults.set(2,forKey:HiroAlarmControls.key(.high,"ringMode"))
            #expect(controls.ringDuration(manager:"Trio",identifier:"glucose.high.a") == nil)
        }
    }
    @Test("a glucose cooldown survives restart and stays attached to its alert")
    func cooldown() {
        fixture { controls, defaults in
            let stopped = Date(timeIntervalSince1970: 100000)
            controls.pause(manager: "Trio", identifier: "glucose.high.a", now: stopped)
            let restored = HiroAlarmControls(defaults: defaults)
            #expect(restored.pauseUntil(manager: "Trio", identifier: "glucose.high.a", now: stopped) == stopped.addingTimeInterval(900))
            #expect(restored.pauseUntil(manager: "Trio", identifier: "glucose.high.b", now: stopped) == nil)
            #expect(restored.pauseUntil(manager: "Trio", identifier: "glucose.high.a", now: stopped.addingTimeInterval(900)) == nil)
        }
    }
    @Test("every available alarm defaults to two minutes and only glucose gets the extension repeat")
    func defaults57() {
        fixture { controls, defaults in
            defaults.set(15.0, forKey: HiroAlarmControls.key(.pumpState, "repeatMinutes"))
            #expect(controls.ringDuration(manager: "Trio", identifier: "glucose.low.primary") == 120)
            #expect(controls.ringDuration(manager: "Medtrum", identifier: "pumpError") == 120)
            #expect(controls.repeatInterval(manager: "Trio", identifier: "glucose.high.primary", fallback: 0) == 900)
            #expect(controls.repeatInterval(manager: "Medtrum", identifier: "pumpError", fallback: 60) == 60)
        }
    }

    @Test("foreground banner preference only controls the visible surface") func banners() throws {
        try fixture { controls,defaults in
            #expect(!controls.foregroundBanners)
            defaults.set(true,forKey:HiroAlarmControls.bannersKey)
            #expect(controls.foregroundBanners)
        }
    }
    @Test("viewing a completed ring keeps its original repeat deadline")
    func stopTimeIsStable() {
        fixture { controls, _ in
            let issued = Date(timeIntervalSince1970: 100000)
            let stopped = issued.addingTimeInterval(120)
            controls.pause(manager: "Trio", identifier: "glucose.high.primary", now: stopped)
            controls.pause(manager: "Trio", identifier: "glucose.high.primary",
                now: issued.addingTimeInterval(900), preservingStopAfter: issued)
            #expect(controls.repeatDue(manager: "Trio", identifier: "glucose.high.primary", last: issued,
                now: issued.addingTimeInterval(1020)))
        }
    }

    @Test("pending short-temp protection retains sustained defaults and respects explicit duration")
    func protectedDuration() {
        fixture { controls, defaults in
            let identifier = "com.nightscout.medtrumkit.short-temp-cancel.command.ticket"
            #expect(controls.ringDuration(manager: "Medtrum", identifier: identifier, retainsProtection: true) == nil)
            defaults.set(1, forKey: HiroAlarmControls.key(.pumpDelivery, "ringMode"))
            defaults.set(65.0, forKey: HiroAlarmControls.key(.pumpDelivery, "seconds"))
            #expect(controls.ringDuration(manager: "Medtrum", identifier: identifier, retainsProtection: true) == 65)
        }
    }

    @Test("ending a low ring leaves a fresh urgent-low available")
    func timedLowScope() {
        fixture { controls, defaults in
            let now = Date(timeIntervalSince1970: 100000)
            controls.pause(manager: "Trio", identifier: "glucose.low.primary", now: now)
            #expect(controls.pauseUntil(manager: "Trio", identifier: "glucose.low.primary", now: now) == now.addingTimeInterval(900))
            #expect(controls.pauseUntil(manager: "Trio", identifier: "glucose.low.other", now: now) == nil)
            #expect(controls.pauseUntil(manager: "Trio", identifier: "glucose.urgentLow.primary", now: now) == nil)
            #expect(!HiroLowGlucoseAlarmPolicy(defaults: defaults).isPaused(at: now))
        }
    }

    @Test("the four grouped sections and two individual entries cover each alarm once")
    func groupMembership() {
        let rows = HiroAlarmControls.originalGlucoseFamilies + HiroAlarmControls.rapidGlucoseFamilies +
            HiroAlarmControls.deviceFamilies + HiroAlarmControls.backgroundFamilies + [.meal, .other]
        #expect(rows.count == 15)
        #expect(Set(rows) == Set(HiroAlarmControls.Family.allCases))
    }

    @Test("a sustained ring never restarts itself before Stop and the repeat clock starts at Stop") func stopClock() throws {
        try fixture { controls,defaults in
            let now = Date(timeIntervalSince1970: 100000)
            defaults.set(2, forKey: HiroAlarmControls.key(.rapidRise, "ringMode"))
            #expect(!controls.repeatDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(400)))
            controls.pause(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", now: now.addingTimeInterval(200))
            #expect(!controls.repeatDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(1099)))
            #expect(controls.repeatDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(1100)))
        }
    }
    @Test("a long timed ring completes before the configured repeat interval begins") func longTimedRing() throws {
        try fixture { controls,defaults in
            let now = Date(timeIntervalSince1970: 100000)
            defaults.set(1, forKey: HiroAlarmControls.key(.rapidRise, "ringMode"))
            defaults.set(600.0, forKey: HiroAlarmControls.key(.rapidRise, "seconds"))
            #expect(!controls.repeatDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(400)))
            #expect(!controls.repeatDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(1499)))
            #expect(controls.repeatDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(1500)))
        }
    }

}
