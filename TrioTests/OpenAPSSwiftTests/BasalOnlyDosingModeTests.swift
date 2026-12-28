import Foundation
import Testing
@testable import Trio
#if !TRIO_ALGORITHM_PACKAGE
    @testable import MedtrumKit
#endif

@Suite("Basal-only closed-loop mode") struct BasalOnlyDosingModeTests {
    @Test("JS reference vectors for noise adjustment and the high-noise protection branch")
    func algorithmNoisePropagation() throws {
        let now = Date(timeIntervalSince1970: 100_000)
        let variables = TrioCustomOrefVariables(
            average_total_data: 0, weightedAverage: 0, currentTDD: 0, past2hoursAverage: 0,
            date: now, overridePercentage: 100, useOverride: false, duration: 0, unlimited: false,
            overrideTarget: 0, smbIsOff: false, advancedSettings: false, isfAndCr: false, isf: false,
            cr: false, smbIsScheduledOff: false, start: 0, end: 0, smbMinutes: 30, uamMinutes: 30
        )
        var profile = Profile()
        profile.currentBasal = 1
        profile.thresholdSetting = 60
        let cases: [(Int, Decimal, Decimal, Decimal, Decimal)] = [
            (1, 100, 1.3, 100, 70), (2, 100, 1.3, 130, 85), (2, 100, 1, 110, 75), (2, 180, 1.3, 200, 120)
        ]
        for (noise, target, multiplier, expected, threshold) in cases {
            let reading = BloodGlucose(sgv: 140, date: 0, dateString: now, noise: noise)
            let status = try #require(try DeterminationGenerator.getGlucoseStatus(glucoseReadings: [reading]))
            profile.minBg = target
            profile.maxBg = target
            profile.noisyCGMTargetMultiplier = multiplier
            let adjusted = DeterminationGenerator.adjustGlucoseTargets(
                profile: profile, autosens: nil, trioCustomOrefVariables: variables, temptargetSet: false,
                targetGlucose: target, minGlucose: target, maxGlucose: target, glucoseStatus: status
            )
            #expect(adjusted.targets.targetGlucose == expected)
            #expect(adjusted.threshold == threshold)
        }
        let fault = BloodGlucose(sgv: 140, date: 0, dateString: now, noise: 3)
        let status = try #require(try DeterminationGenerator.getGlucoseStatus(glucoseReadings: [fault]))
        let protection = try DeterminationGenerator.handleTempBasalCases(
            glucoseStatus: status, profile: profile,
            currentTemp: TempBasal(duration: 20, rate: 2, temp: .absolute, timestamp: now),
            currentTime: now, trioCustomOrefVariables: variables
        )
        #expect(protection?.rate == profile.currentBasal)
        #expect(protection?.units == nil)
    }

    @Test("Only Closed Loop uses pulses when the extended patch window is available")
    func extendedWindowOnlyChangesClosedSelection() {
        #expect(DosingMode.closed.effectiveForDevice(basalOnly: true, pulseAvailable: true) == .basalPulse)
        #expect(DosingMode.closed.effectiveForDevice(basalOnly: false, pulseAvailable: true) == .closed)
        #expect(DosingMode.closed.effectiveForDevice(basalOnly: true, pulseAvailable: false) == .basalOnly)
        for mode in DosingMode.allCases where mode != .closed {
            #expect(mode.effectiveForDevice(basalOnly: true, pulseAvailable: true) == mode)
            #expect(mode.effectiveForDevice(basalOnly: false, pulseAvailable: true) == mode)
        }
        let selected = DosingMode.closed
        #expect(!selected.effectiveForDevice(basalOnly: true, pulseAvailable: true).allowsAutomaticSMB)
        #expect(selected == .closed)
        #expect(selected.effectiveForDevice(basalOnly: false) == .closed)
    }

    #if !TRIO_ALGORITHM_PACKAGE
        @Test("The actual pump adapter routes day-five Closed Loop and resets for a new patch")
        func extendedPumpRoutesOnlyClosedAndResetsOnReplacement() throws {
            for (hours, expected) in [(119.0, DosingMode.closed), (120.01, .basalPulse),
                                      (127.99, .basalPulse), (128, .basalOnly), (128.01, .basalOnly)] {
                let state = MedtrumPumpState(nil)
                state.pumpSN = Data([18, 187, 192, 52])
                state.patchId = Data([1, 0, 0, 0])
                state.patchActivatedAt = Date().addingTimeInterval(-hours * 3600)
                state.patchActivationIsProvisional = false
                state.patchSessionEnded = false
                state.pumpState = .active
                state.expiryMode = .extended
                let pump = MedtrumPumpManager(state: state, bluetooth: nil)
                let selection = DosingMode.closed
                #expect(selection.effectiveForPump(pump) == expected)
                #expect(pump.supportsAutomaticBasalPulse == (hours < 128))
                #expect(state.patchExpiresAt == state.patchActivatedAt?.addingTimeInterval(460_800))
                #expect(DosingMode.basalPulse.effectiveForPump(pump) == (hours < 128 ? .basalPulse : .basalOnly))
                #expect(selection == .closed)
                for mode in DosingMode.allCases where mode != .closed {
                    let effective = mode == .basalPulse && hours >= 128 ? DosingMode.basalOnly : mode
                    #expect(mode.effectiveForPump(pump) == effective)
                }
                state.patchId = Data([2, 0, 0, 0])
                state.patchActivatedAt = Date()
                #expect(selection.effectiveForPump(pump) == .closed)
            }
        }

        @Test("Unsupported actuator selection falls back to native basal-only, never physical SMB")
        func unsupportedPumpKeepsBasalPath() {
            #expect(DosingMode.basalPulse.effectiveForPump(nil) == .basalOnly)
            #expect(!DosingMode.basalPulse.effectiveForPump(nil).allowsAutomaticSMB)
        }
    #endif
    @Test("Pulse mode is opt-in full automation but cannot send physical SMB")
    func pulseModeCannotSendBolus() throws {
        let mode = try #require(DosingMode(rawValue: "basalPulse"))
        #expect(mode.automation == .full)
        #expect(!mode.allowsAutomaticSMB)
        #expect(mode.allowsSMBDecision(automaticBolusAllowed: false))
        #expect(mode.allowsSMBDecision(automaticBolusAllowed: true))
        #expect(!DosingMode.basalOnly.allowsSMBDecision(automaticBolusAllowed: true))
        #expect(!DosingMode.closed.allowsSMBDecision(automaticBolusAllowed: false))
        #expect(DosingMode.userSelectable.contains(mode))
        #expect(mode.effectiveForDevice(basalOnly: true) == mode)
        let preferences = Preferences()
        #expect(preferences.clamped(for: mode) == preferences)
    }

    @Test("Basal-only mode is an automated mode and preserves basal, IOB and sensitivity limits")
    func manualModeIsAvailable() throws {
        let mode = try #require(DosingMode(rawValue: "basalOnly"))
        #expect(mode.automation == .full)
        #expect(!mode.allowsAutomaticSMB)
        #expect(DosingMode.closed.allowsAutomaticSMB)
        #expect(DosingMode.closed.effectiveForDevice(basalOnly: true) == mode)
        #expect(DosingMode.closed.effectiveForDevice(basalOnly: false) == .closed)
        #expect(mode.effectiveForDevice(basalOnly: false) == mode)
        #expect(DosingMode.open.effectiveForDevice(basalOnly: true) == .open)
        var preferences = Preferences()
        preferences.maxIOB = 6
        preferences.autosensMin = 0.7
        preferences.autosensMax = 1.2
        #expect(preferences.clamped(for: mode) == preferences)
        #expect(DosingMode.userSelectable.contains(mode))
        #expect(try JSONDecoder().decode(DosingMode.self, from: JSONEncoder().encode(mode)) == mode)
    }
}
