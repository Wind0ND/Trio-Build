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
    @Test("untouched timing preserves legacy bursts sustained alarms and pause intervals") func inherit() throws {
        try fixture { controls,_ in
            #expect(controls.ringDuration(manager: "Trio",identifier: "glucose.high.a",fallback: 12) == 12)
            #expect(controls.ringDuration(manager: "Trio",identifier: "glucose.low.a",fallback: nil) == nil)
            #expect(controls.repeatInterval(manager: "Medtrum",identifier: "pumpError",fallback: 60) == 60)
        }
    }
    @Test("timed and sustained overrides are isolated from another alarm family") func overrides() throws {
        try fixture { controls,defaults in
            defaults.set(1,forKey:HiroAlarmControls.key(.high,"ringMode"))
            defaults.set(45.0,forKey:HiroAlarmControls.key(.high,"seconds"))
            defaults.set(30.0,forKey:HiroAlarmControls.key(.high,"repeatMinutes"))
            #expect(controls.ringDuration(manager:"Trio",identifier:"glucose.high.a",fallback:6) == 45)
            #expect(controls.repeatInterval(manager:"Trio",identifier:"glucose.high.a",fallback:900) == 1800)
            #expect(controls.repeatInterval(manager:"Trio",identifier:"glucose.low.a",fallback:900) == 900)
            defaults.set(2,forKey:HiroAlarmControls.key(.high,"ringMode"))
            #expect(controls.ringDuration(manager:"Trio",identifier:"glucose.high.a",fallback:6) == nil)
        }
    }
    @Test("custom cooldowns persist and cannot suppress a different fault or expire by replay") func cooldown() throws {
        try fixture { controls,defaults in
            let now=Date(timeIntervalSince1970:100000)
            defaults.set(20.0,forKey:HiroAlarmControls.key(.pumpState,"repeatMinutes"))
            controls.pause(manager:"Medtrum",identifier:"pumpError",now:now)
            let restored=HiroAlarmControls(defaults:defaults)
            #expect(restored.pauseUntil(manager:"Medtrum",identifier:"pumpError",now:now) == now.addingTimeInterval(1200))
            #expect(restored.pauseUntil(manager:"Medtrum",identifier:"occlusion",now:now) == nil)
            #expect(restored.pauseUntil(manager:"Medtrum",identifier:"pumpError",now:now.addingTimeInterval(1201)) == nil)
        }
    }
    @Test("every available alarm defaults to two minutes and only glucose gets the extension repeat")
    func defaults57() {
        fixture { controls, defaults in
            defaults.set(15.0, forKey: HiroAlarmControls.key(.pumpState, "repeatMinutes"))
            #expect(controls.ringDuration(manager: "Trio", identifier: "glucose.low.primary", fallback: nil) == 120)
            #expect(controls.ringDuration(manager: "Medtrum", identifier: "pumpError", fallback: 6) == 120)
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
    @Test("a configured repeat requires elapsed time and fresh producer evaluation") func repeatClock() throws {
        try fixture { controls,defaults in
            let now=Date(timeIntervalSince1970:100000)
            #expect(!controls.repeatDue(manager:"hiro.rate",identifier:"glucose.rapidRise.primary",last:now,now:now.addingTimeInterval(1000)))
            defaults.set(5.0,forKey:HiroAlarmControls.key(.rapidRise,"repeatMinutes"))
            #expect(!controls.repeatDue(manager:"hiro.rate",identifier:"glucose.rapidRise.primary",last:now,now:now.addingTimeInterval(299)))
            #expect(controls.repeatDue(manager:"hiro.rate",identifier:"glucose.rapidRise.primary",last:now,now:now.addingTimeInterval(300)))
        }
    }
    @Test("custom long low pause remains shared and durable without changing default limits") func sharedLow() throws {
        try fixture { controls,defaults in
            let now = Date(timeIntervalSince1970: 100000)
            defaults.set(45.0, forKey: HiroAlarmControls.key(.low, "repeatMinutes"))
            let low = HiroLowGlucoseAlarmPolicy(defaults: defaults)
            low.pause(until: now.addingTimeInterval(2700), now: now, limit: controls.sharedLowPauseLimit)
            #expect(HiroLowGlucoseAlarmPolicy(defaults: defaults).isPaused(at: now.addingTimeInterval(2699)))
            #expect(!low.isPaused(at: now.addingTimeInterval(2700)))
        }
    }

    @Test("a sustained ring never restarts itself before Stop and the repeat clock starts at Stop") func stopClock() throws {
        try fixture { controls,defaults in
            let now = Date(timeIntervalSince1970: 100000)
            defaults.set(5.0, forKey: HiroAlarmControls.key(.rapidRise, "repeatMinutes"))
            defaults.set(2, forKey: HiroAlarmControls.key(.rapidRise, "ringMode"))
            #expect(!controls.repeatDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(400)))
            controls.pause(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", now: now.addingTimeInterval(200))
            #expect(!controls.repeatDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(499)))
            #expect(controls.repeatDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(500)))
        }
    }
    @Test("a long timed ring completes before the configured repeat interval begins") func longTimedRing() throws {
        try fixture { controls,defaults in
            let now = Date(timeIntervalSince1970: 100000)
            defaults.set(5.0, forKey: HiroAlarmControls.key(.rapidRise, "repeatMinutes"))
            defaults.set(1, forKey: HiroAlarmControls.key(.rapidRise, "ringMode"))
            defaults.set(600.0, forKey: HiroAlarmControls.key(.rapidRise, "seconds"))
            #expect(!controls.repeatDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(400)))
            #expect(!controls.repeatDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(899)))
            #expect(controls.repeatDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(900)))
        }
    }

}
