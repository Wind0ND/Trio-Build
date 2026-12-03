import Foundation
import Testing
@testable import HiroExtensionPolicy

@Suite("hiro current-low alarm policy") struct LowGlucoseAlarmPolicyTests {
    private let start = Date(timeIntervalSince1970: 100_000)

    private func withDefaults(_ body: (UserDefaults) throws -> Void) rethrows {
        let name = "hiro-low-tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defer { defaults.removePersistentDomain(forName: name) }
        try body(defaults)
    }

    @Test("sustained sound is scoped to Trio current-low identifiers") func scope() {
        for kind in ["glucose.low.a", "glucose.urgentLow.a"] {
            #expect(HiroLowGlucoseAlarmPolicy.isCurrentLow(managerIdentifier: "Trio", alertIdentifier: kind))
            #expect(!HiroLowGlucoseAlarmPolicy.isCurrentLow(managerIdentifier: "Medtrum", alertIdentifier: kind))
        }
        for kind in ["glucose.high.a", "glucose.forecastedLow.a", "glucose.carbsRequired.a", "loop.notActive", "glucose.lowish.a", "glucose.low"] {
            #expect(!HiroLowGlucoseAlarmPolicy.isCurrentLow(managerIdentifier: "Trio", alertIdentifier: kind))
        }
    }

    @Test("a confirmed low pauses the family until exactly fifteen minutes") func expiry() {
        withDefaults { defaults in
            let policy = HiroLowGlucoseAlarmPolicy(defaults: defaults)
            #expect(!policy.isPaused(at: start))
            policy.pause(until: start.addingTimeInterval(900), now: start)
            #expect(policy.isPaused(at: start.addingTimeInterval(300)))
            #expect(policy.isPaused(at: start.addingTimeInterval(899)))
            #expect(!policy.isPaused(at: start.addingTimeInterval(900)))
        }
    }

    @Test("restarting cannot clear a confirmed family pause") func restart() {
        withDefaults { defaults in
            HiroLowGlucoseAlarmPolicy(defaults: defaults).pause(until: start.addingTimeInterval(900), now: start)
            let restored = HiroLowGlucoseAlarmPolicy(defaults: defaults)
            #expect(restored.isPaused(at: start.addingTimeInterval(300)))
            #expect(!restored.isPaused(at: start.addingTimeInterval(901)))
        }
    }

    @Test("ordinary low and urgent low use the same persisted deadline") func commonFamily() {
        withDefaults { defaults in
            let ordinaryLow = HiroLowGlucoseAlarmPolicy(defaults: defaults)
            let urgentLow = HiroLowGlucoseAlarmPolicy(defaults: defaults)
            ordinaryLow.pause(until: start.addingTimeInterval(900), now: start)
            #expect(urgentLow.isPaused(at: start.addingTimeInterval(300)))
            #expect(!urgentLow.isPaused(at: start.addingTimeInterval(900)))
        }
    }

    @Test("new readings and repeated evaluations never extend the deadline") func fixedDeadline() {
        withDefaults { defaults in
            let policy = HiroLowGlucoseAlarmPolicy(defaults: defaults)
            policy.pause(until: start.addingTimeInterval(900), now: start)
            for minute in 1 ... 14 { #expect(policy.isPaused(at: start.addingTimeInterval(Double(minute * 60)))) }
            #expect(!policy.isPaused(at: start.addingTimeInterval(900)))
        }
    }

    @Test("delayed Watch confirmation retains its original absolute expiry") func delayedConfirmation() {
        withDefaults { defaults in
            let policy = HiroLowGlucoseAlarmPolicy(defaults: defaults)
            policy.pause(until: start.addingTimeInterval(900), now: start.addingTimeInterval(600))
            #expect(policy.isPaused(at: start.addingTimeInterval(899)))
            #expect(!policy.isPaused(at: start.addingTimeInterval(900)))
        }
    }

    @Test("an older confirmation cannot shorten a newer manual pause") func ordering() {
        withDefaults { defaults in
            let policy = HiroLowGlucoseAlarmPolicy(defaults: defaults)
            policy.pause(until: start.addingTimeInterval(1200), now: start.addingTimeInterval(300))
            policy.pause(until: start.addingTimeInterval(900), now: start.addingTimeInterval(600))
            #expect(policy.isPaused(at: start.addingTimeInterval(1199)))
            #expect(!policy.isPaused(at: start.addingTimeInterval(1200)))
        }
    }

    @Test("old long snoozes cannot silence current-low alarms past fifteen minutes") func longPauseCap() {
        withDefaults { defaults in
            let policy = HiroLowGlucoseAlarmPolicy(defaults: defaults)
            policy.pause(until: start.addingTimeInterval(21_600), now: start)
            #expect(policy.isPaused(at: start.addingTimeInterval(899)))
            #expect(!policy.isPaused(at: start.addingTimeInterval(900)))
        }
    }

    @Test("expired confirmations do not create a fresh pause") func expiredConfirmation() {
        withDefaults { defaults in
            let policy = HiroLowGlucoseAlarmPolicy(defaults: defaults)
            policy.pause(until: start.addingTimeInterval(900), now: start.addingTimeInterval(1000))
            #expect(!policy.isPaused(at: start.addingTimeInterval(1000)))
        }
    }

    @Test("a Stop intent must identify the current occurrence") func stopOccurrence() {
        let current = UUID()
        #expect(HiroLowGlucoseAlarmPolicy.acceptsStop(occurrence: current.uuidString, current: current))
        #expect(!HiroLowGlucoseAlarmPolicy.acceptsStop(occurrence: UUID().uuidString, current: current))
        #expect(!HiroLowGlucoseAlarmPolicy.acceptsStop(occurrence: nil, current: current))
        #expect(!HiroLowGlucoseAlarmPolicy.acceptsStop(occurrence: current.uuidString, current: nil))
        #expect(!HiroLowGlucoseAlarmPolicy.acceptsStop(occurrence: "invalid", current: current))
    }

    @Test("opening or dismissing a low notification is not a Stop") func explicitStopOnly() {
        let token = UUID().uuidString
        for kind in ["glucose.low.a", "glucose.urgentLow.a"] {
            #expect(!HiroLowGlucoseAlarmPolicy.acceptsNotificationResponse(managerIdentifier: "Trio", alertIdentifier: kind,
                explicitAction: false, occurrence: token))
            #expect(!HiroLowGlucoseAlarmPolicy.acceptsNotificationResponse(managerIdentifier: "Trio", alertIdentifier: kind,
                explicitAction: true, occurrence: nil))
            #expect(HiroLowGlucoseAlarmPolicy.acceptsNotificationResponse(managerIdentifier: "Trio", alertIdentifier: kind,
                explicitAction: true, occurrence: token))
        }
        #expect(HiroLowGlucoseAlarmPolicy.acceptsNotificationResponse(managerIdentifier: "Trio", alertIdentifier: "glucose.high.a",
            explicitAction: false, occurrence: nil))
    }

    private func audio(_ kind: String) -> HiroLowGlucoseAudioRecovery.Occurrence {
        .init(managerIdentifier: "Trio", alertIdentifier: kind, token: UUID())
    }

    @Test("a bounded device alert resumes the interrupted low without dropping either") func interruptedLowAudio() {
        var playback = HiroLowGlucoseAudioRecovery()
        let low = audio("glucose.low.a")
        let device = audio("hardwareFault")
        playback.willPlay(low)
        playback.willPlay(device)
        #expect(playback.current == device)
        #expect(playback.finished() == low)
        #expect(playback.finished() == nil)
    }

    @Test("the latest low replaces old interruption state and ordinary audio cannot revive it") func latestLowAudio() {
        var playback = HiroLowGlucoseAudioRecovery()
        let low = audio("glucose.low.a")
        let urgent = audio("glucose.urgentLow.b")
        playback.willPlay(low)
        playback.willPlay(audio("hardwareFault"))
        playback.willPlay(urgent)
        #expect(playback.finished() == nil)
        playback.willPlay(urgent)
        playback.willPlay(audio("hardwareFault"))
        playback.willPlay(audio("reservoirEmpty"))
        #expect(playback.finished() == urgent)
    }
}
