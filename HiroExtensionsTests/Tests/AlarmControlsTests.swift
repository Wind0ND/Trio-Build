import Foundation
import Testing
@testable import HiroExtensionPolicy

@Suite("configurable alarm timing") struct AlarmControlsTests {
    func fixture(_ body: (HiroAlarmControls, UserDefaults) -> Void) {
        let suite = "alarm-controls." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        body(HiroAlarmControls(defaults: defaults), defaults)
    }
    @Test("Focus windows are independent of tone and preserve default channels") func focus() {
        fixture { controls, defaults in
            for night in [false, true] {
                #expect(controls.useSystemAlarm(.rapidRise, isNight: night))
                #expect(controls.useSystemAlarm(.rapidFall, isNight: night))
                #expect(controls.useSystemAlarm(.meal, isNight: night))
                #expect(!controls.useSystemAlarm(.data, isNight: night))
                #expect(controls.focusOverride(event: "one", isNight: night) == nil)
            }
            for mode in HiroFocusWindow.allCases {
                defaults.set(mode.rawValue, forKey: HiroAlarmControls.focusKey(.rapidFall))
                defaults.set(mode.rawValue, forKey: HiroAlarmControls.eventKey("one"))
                for night in [false, true] {
                    let expected = mode == .always || (night ? mode == .night : mode == .day)
                    #expect(controls.useSystemAlarm(.rapidFall, isNight: night) == expected)
                    #expect(controls.useSystemAlarm(.rapidRise, isNight: night))
                    #expect(controls.focusOverride(event: "one", isNight: night) == expected)
                    #expect(controls.focusOverride(event: "two", isNight: night) == nil)
                }
            }
            defaults.set("", forKey: HiroAlarmControls.eventKey("one"))
            #expect(controls.focusOverride(event: "one", isNight: false) == nil)
            defaults.set("night", forKey: HiroAlarmControls.focusKey(.data))
            #expect(!controls.useSystemAlarm(.data, isNight: false))
            #expect(controls.useSystemAlarm(.data, isNight: true))
            defaults.set(HiroAlarmControls.RingMode.off.rawValue, forKey: HiroAlarmControls.key(.data, "ringMode"))
            #expect(!controls.useSystemAlarm(.data, isNight: true))
        }
    }

    @Test("every alarm source has an independent extension timing family") func families() {
        #expect(HiroAlarmControls.family(manager: "Trio",identifier: "glucose.low.a") == .low)
        #expect(HiroAlarmControls.family(manager: "Trio.glucose", identifier: "glucose.fallingFast.a") == .rapidFall)
        #expect(HiroAlarmControls.family(manager: "Trio.glucose", identifier: "glucose.risingFast.b") == .rapidRise)
        #expect(HiroAlarmControls.family(manager: "hiro.rate",identifier: "glucose.rapidFall.primary") == .rapidFall)
        #expect(HiroAlarmControls.family(manager: "Trio.mealTimeReminder",identifier: "eatReminder") == .meal)
        #expect(HiroAlarmControls.family(manager: "Medtrum",identifier: "com.nightscout.medtrumkit.short-temp-cancel.command.ticket") == .pumpDelivery)
        #expect(HiroAlarmControls.family(manager: "trio.aps",identifier: "notLooping") == .loop)
        #expect(HiroAlarmControls.family(manager: "AiDEX",identifier: "sensorFailure") == .cgm)
        #expect(HiroAlarmControls.family(manager: "hiro",identifier: "background-keep-alive-stall") == .data)
        #expect(HiroAlarmControls.family(manager: "CustomPlugin", identifier: "log.g6.note") == .other)
        #expect(HiroAlarmControls.family(manager: "trio.aps", identifier: "deliveryUncertain") == .pumpDelivery)
        #expect(HiroAlarmControls.family(manager: "trio.aps", identifier: "reservoirEmpty") == .pumpState)
    }
    @Test("timed and sustained overrides are isolated from another alarm family") func overrides() {
        fixture { controls,defaults in
            defaults.set(1,forKey:HiroAlarmControls.key(.high,"ringMode"))
            defaults.set(45.0,forKey:HiroAlarmControls.key(.high,"seconds"))
            #expect(controls.ringDuration(manager:"Trio",identifier:"glucose.high.a") == 45)
            #expect(controls.ringDuration(manager:"Trio",identifier:"glucose.low.a") == 120)
            defaults.set(2,forKey:HiroAlarmControls.key(.high,"ringMode"))
            #expect(controls.ringDuration(manager:"Trio",identifier:"glucose.high.a") == nil)

            // Timed mode with unset seconds key uses defaultRingDuration (120s) even when global default is Until Stopped.
            defaults.set(HiroAlarmControls.RingMode.untilStopped.rawValue, forKey: HiroAlarmControls.defaultRingModeKey)
            defaults.set(HiroAlarmControls.RingMode.timed.rawValue, forKey: HiroAlarmControls.key(.carbs, "ringMode"))
            #expect(controls.ringDuration(manager: "Trio", identifier: "glucose.carbsRequired.a") == 120)
        }
    }
    @Test("Off preserves visual occurrences and repeat timing, including after relaunch")
    func silentAlerts() {
        fixture { controls, defaults in
            let key = HiroAlarmControls.key(.high, "ringMode")
            #expect(HiroAlarmControls.RingMode.off.rawValue == 3)
            defaults.set(3, forKey: key)
            let restored = HiroAlarmControls(defaults: defaults)
            #expect(restored.isSilent(.high))
            #expect(!controls.isSilent(.urgentLow))
            #expect(restored.ringDuration(manager: "Trio", identifier: "glucose.high.a") == 0)
            var throttle = HiroAlertThrottle(controls: restored)
            let now = Date()
            func admit(at date: Date) -> Bool {
                throttle.admit(manager: "Trio", identifier: "glucose.high.a", now: date)
            }
            #expect(admit(at: now))
            #expect(!admit(at: now + 899))
            #expect(admit(at: now + 900))
            defaults.set(99, forKey: key)
            #expect(!restored.isSilent(.high))
            #expect(restored.ringDuration(manager: "Trio", identifier: "glucose.high.a") == 120)
        }
    }
    @Test("Data, meal and device alarms can be silenced independently")
    func silentFamilies() {
        fixture { controls, defaults in
            for family in HiroAlarmControls.Family.allCases {
                let key = HiroAlarmControls.key(family, "ringMode")
                defaults.set(HiroAlarmControls.RingMode.off.rawValue, forKey: key)
                #expect(HiroAlarmControls.Family.allCases.filter { controls.isSilent($0) } == [family])
                defaults.removeObject(forKey: key)
            }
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
    @Test("ordinary alarms default to two minutes and only glucose gets the extension repeat")
    func defaults57() {
        fixture { controls, defaults in
            defaults.set(15.0, forKey: HiroAlarmControls.key(.pumpState, "repeatMinutes"))
            #expect(controls.ringDuration(manager: "Trio", identifier: "glucose.low.primary") == 120)
            #expect(controls.ringDuration(manager: "Medtrum", identifier: "pumpError") == 120)
            #expect(HiroAlarmControls.glucoseRepeatInterval == 900)
            #expect(HiroAlarmControls.isGlucose(manager: "Trio", identifier: "glucose.high.primary"))
            #expect(!HiroAlarmControls.isGlucose(manager: "Medtrum", identifier: "pumpError"))
            #expect(!HiroAlarmControls.isGlucose(manager: "Trio.mealTimeReminder", identifier: "eatReminder"))
            #expect(!HiroAlarmControls.isGlucose(manager: "trio.aps", identifier: "loop.notActive"))
        }
    }

    @Test("foreground banner preference only controls the visible surface") func banners() {
        fixture { controls,defaults in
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
            #expect(controls.glucoseDue(manager: "Trio", identifier: "glucose.high.primary", last: issued,
                now: issued.addingTimeInterval(1020)))
        }
    }

    @Test("pending short-temp protection retains sustained defaults and respects explicit duration")
    func protectedDuration() {
        fixture { controls, defaults in
            let identifier = "com.nightscout.medtrumkit.short-temp-cancel.command.ticket"
            #expect(controls.ringDuration(manager: "Medtrum", identifier: identifier) == nil)
            #expect(controls.ringDuration(manager: "Medtrum", identifier: "com.nightscout.medtrumkit.short-temp-cancel.command.notice") == nil)
            #expect(controls.ringDuration(manager: "Other", identifier: identifier) == 120)
            #expect(controls.ringDuration(manager: "Medtrum", identifier: "deliveryUncertain") == 120)
            defaults.set(1, forKey: HiroAlarmControls.key(.pumpDelivery, "ringMode"))
            defaults.set(65.0, forKey: HiroAlarmControls.key(.pumpDelivery, "seconds"))
            #expect(controls.ringDuration(manager: "Medtrum", identifier: identifier) == 65)
            defaults.set(3, forKey: HiroAlarmControls.key(.pumpDelivery, "ringMode"))
            #expect(controls.ringDuration(manager: "Medtrum", identifier: identifier) == nil)
            #expect(controls.ringDuration(manager: "Medtrum", identifier: "deliveryUncertain") == 0)
        }
    }

    @Test("a rejected system schedule hands off the protected default exactly once")
    func protectedFallback() {
        fixture { controls, _ in
            var durations: [TimeInterval?] = []
            HiroAlarmHandoff.start(schedule: { _, reject in
                reject()
                return false
            }, isCurrent: { true }, confirmed: {
                Issue.record("unexpected system acceptance")
            }, fallback: {
                durations.append(controls.ringDuration(manager: "Medtrum",
                    identifier: "com.nightscout.medtrumkit.short-temp-cancel.command.notice"))
            })
            #expect(durations == [nil])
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

    @Test("a sustained ring never restarts itself before Stop and the repeat clock starts at Stop") func stopClock() {
        fixture { controls,defaults in
            let now = Date(timeIntervalSince1970: 100000)
            defaults.set(2, forKey: HiroAlarmControls.key(.rapidRise, "ringMode"))
            #expect(!controls.glucoseDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(400)))
            controls.pause(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", now: now.addingTimeInterval(200))
            #expect(!controls.glucoseDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(1099)))
            #expect(controls.glucoseDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(1100)))
        }
    }
    @Test("a long timed ring completes before the configured repeat interval begins") func longTimedRing() {
        fixture { controls,defaults in
            let now = Date(timeIntervalSince1970: 100000)
            defaults.set(1, forKey: HiroAlarmControls.key(.rapidRise, "ringMode"))
            defaults.set(600.0, forKey: HiroAlarmControls.key(.rapidRise, "seconds"))
            #expect(!controls.glucoseDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(400)))
            #expect(!controls.glucoseDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(1499)))
            #expect(controls.glucoseDue(manager: "hiro.rate", identifier: "glucose.rapidRise.primary", last: now, now: now.addingTimeInterval(1500)))
        }
    }

    @Test("rejected glucose readings never postpone the next repeat, even without a journal")
    func acceptedClock() {
        fixture { controls, _ in
            var throttle = HiroAlertThrottle(controls: controls)
            let start = Date(timeIntervalSince1970: 100000)
            let id = "glucose.high.fixture"
            func offer(_ elapsed: Double) -> Bool {
                throttle.admit(manager: "Trio", identifier: id, now: start.addingTimeInterval(elapsed))
            }
            #expect(offer(0))
            #expect(!offer(900))
            #expect(!offer(1019))
            #expect(offer(1020))
            #expect(!offer(1020))
            #expect(offer(2040))
            throttle.reset(manager: "Trio", identifier: id)
            #expect(offer(2041))
        }
    }

    @Test("rapid glucose uses the same clock and an actual Stop wins over sustained ringing")
    func rapidAndPause() {
        fixture { controls, defaults in
            let start = Date(timeIntervalSince1970: 100000)
            let id = "glucose.rapidRise.primary"
            var throttle = HiroAlertThrottle(controls: controls)
            func offer(_ elapsed: Double) -> Bool {
                throttle.admit(manager: "hiro.rate", identifier: id, now: start.addingTimeInterval(elapsed))
            }
            #expect(offer(0))
            #expect(!offer(1019))
            #expect(offer(1020))
            defaults.set(2, forKey: HiroAlarmControls.key(.rapidRise, "ringMode"))
            #expect(!offer(3000))
            controls.pause(manager: "hiro.rate", identifier: id, now: start.addingTimeInterval(3000))
            #expect(!offer(3899))
            #expect(offer(3900))
            #expect(!offer(3901))
        }
    }

    @Test("a persisted stop gates a fresh process, non-glucose alerts keep their own throttle")
    func restoredPauseAndOtherAlerts() {
        fixture { controls, defaults in
            let now = Date(timeIntervalSince1970: 100000)
            controls.pause(manager: "Trio", identifier: "glucose.low.a", now: now)
            var throttle = HiroAlertThrottle(controls: HiroAlarmControls(defaults: defaults))
            func offer(manager: String, identifier: String, now: Date) -> Bool {
                throttle.admit(manager: manager, identifier: identifier, now: now)
            }
            #expect(!offer(manager: "Trio", identifier: "glucose.low.a", now: now))
            #expect(offer(manager: "Trio", identifier: "glucose.urgentLow.a", now: now))
            #expect(offer(manager: "Trio", identifier: "glucose.low.a", now: now.addingTimeInterval(900)))
            for id in ["loop.notActive", "deliveryUncertain"] {
                #expect(offer(manager: "trio.aps", identifier: id, now: now))
                #expect(!offer(manager: "trio.aps", identifier: id, now: now.addingTimeInterval(299)))
                #expect(offer(manager: "trio.aps", identifier: id, now: now.addingTimeInterval(300)))
            }
        }
    }

    @Test("AlarmKit gate keeps loop watchdogs off AlarmKit and routine alerts opt-in while preserving protected alarms")
    func alarmKitChannelGate() {
        fixture { controls, defaults in
            #expect(!controls.alarmKitEnabledForAlerts)
            #expect(controls.allowsAlarmKit(manager: "Medtrum", identifier: "com.nightscout.medtrumkit.short-temp-cancel.1"))
            #expect(controls.allowsAlarmKit(manager: "Trio.mealTimeReminder", identifier: "eatReminder"))
            #expect(!controls.allowsAlarmKit(manager: "trio.aps", identifier: "loop.notActive"))
            #expect(!controls.allowsAlarmKit(manager: "trio.aps", identifier: "loop.notActive.w1"))
            #expect(!controls.allowsAlarmKit(manager: "Trio", identifier: "glucose.high.1"))
            #expect(!controls.allowsAlarmKit(manager: "hiro", identifier: "background-keep-alive-stall"))

            defaults.set(true, forKey: HiroAlarmControls.alarmKitEnabledKey)
            #expect(controls.alarmKitEnabledForAlerts)
            #expect(controls.allowsAlarmKit(manager: "Trio", identifier: "glucose.high.1"))
            #expect(controls.allowsAlarmKit(manager: "hiro", identifier: "background-keep-alive-stall"))
            #expect(!controls.allowsAlarmKit(manager: "trio.aps", identifier: "loop.notActive"))
            #expect(!controls.allowsAlarmKit(manager: "trio.aps", identifier: "loop.notActive.w5"))
        }
    }

    @Test("Emergency Quiet Mode caps duration, silences critical alerts, and preserves short-temp safety")
    func quietModePolicy() {
        let suite = "quiet-mode-policy." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let quiet = HiroQuietMode(defaults: defaults)
        let now = Date(timeIntervalSince1970: 1_800_000_000)

        let deadline = quiet.activate(for: 12 * 3600, now: now)
        #expect(deadline == now.addingTimeInterval(HiroQuietMode.maxDuration))
        #expect(quiet.silences(manager: "Trio", identifier: "glucose.urgentLow.a", at: now.addingTimeInterval(30)))
        #expect(quiet.silences(manager: "trio.aps", identifier: "hardwareFault", at: now.addingTimeInterval(30)))
        #expect(!quiet.silences(manager: "Medtrum", identifier: "com.nightscout.medtrumkit.short-temp-cancel.a", at: now.addingTimeInterval(30)))
        #expect(!quiet.isActive(at: deadline))
    }

    @Test("Falling high-glucose suppression requires active drop and immediately alerts on plateau or rebound")
    func fallingHighTrendPolicy() {
        let anchor = Date(timeIntervalSince1970: 1_800_000_000)
        func series(_ values: [Decimal], everyMinutes step: Double) -> [(date: Date, glucose: Decimal)] {
            values.enumerated().map { idx, mgDL in
                (date: anchor.addingTimeInterval(-Double(idx) * step * 60), glucose: mgDL)
            }
        }

        // 5-min CGM: active fall vs plateau (0 or -1 mg/dL) vs rebound.
        #expect(HiroHighRepeatPolicy.isFallingHighTrend(readings: series([168, 174, 181, 188], everyMinutes: 5)))
        #expect(!HiroHighRepeatPolicy.isFallingHighTrend(readings: series([174, 174, 181, 188], everyMinutes: 5)))
        #expect(!HiroHighRepeatPolicy.isFallingHighTrend(readings: series([173, 174, 181, 188], everyMinutes: 5)))
        #expect(!HiroHighRepeatPolicy.isFallingHighTrend(readings: series([176, 174, 181, 188], everyMinutes: 5)))

        // 1-min CGM: active fall vs 4-min plateau vs rebound.
        #expect(HiroHighRepeatPolicy.isFallingHighTrend(readings: series([170, 171, 172, 174, 175, 177, 179, 180, 182, 184, 186], everyMinutes: 1)))
        #expect(!HiroHighRepeatPolicy.isFallingHighTrend(readings: series([172, 172, 172, 172, 172, 174, 176, 178, 180, 182, 184], everyMinutes: 1)))
        #expect(!HiroHighRepeatPolicy.isFallingHighTrend(readings: series([173, 171, 171, 173, 175, 177, 179, 181, 183, 185, 187], everyMinutes: 1)))
    }
}
