import Foundation
import Testing

@testable import Trio

@Suite("Trio Alerts: GlucoseAlertCoordinator breach/retract") struct GlucoseAlertCoordinatorTests {
    @Test("low breaches at or below threshold 70") func lowBreach() {
        #expect(GlucoseAlertCoordinator.breached(type: .low, latestMgDL: 70, thresholdMgDL: 70))
        #expect(!GlucoseAlertCoordinator.breached(type: .low, latestMgDL: 71, thresholdMgDL: 70))
    }

    @Test("low retracts only at threshold + margin (70 + 5)") func lowRetract() {
        #expect(!GlucoseAlertCoordinator.shouldRetract(
            type: .low, latestMgDL: 74, thresholdMgDL: 70, recoveryMarginMgDL: 5
        ))
        #expect(GlucoseAlertCoordinator.shouldRetract(
            type: .low, latestMgDL: 75, thresholdMgDL: 70, recoveryMarginMgDL: 5
        ))
    }

    @Test("urgentLow breaches at or below threshold 54") func urgentLowBreach() {
        #expect(GlucoseAlertCoordinator.breached(type: .urgentLow, latestMgDL: 54, thresholdMgDL: 54))
        #expect(!GlucoseAlertCoordinator.breached(type: .urgentLow, latestMgDL: 55, thresholdMgDL: 54))
    }

    @Test("high breaches at or above threshold 270") func highBreach() {
        #expect(GlucoseAlertCoordinator.breached(type: .high, latestMgDL: 270, thresholdMgDL: 270))
        #expect(!GlucoseAlertCoordinator.breached(type: .high, latestMgDL: 269, thresholdMgDL: 270))
    }

    @Test("high retracts only at threshold - margin (270 - 5)") func highRetract() {
        #expect(!GlucoseAlertCoordinator.shouldRetract(
            type: .high, latestMgDL: 266, thresholdMgDL: 270, recoveryMarginMgDL: 5
        ))
        #expect(GlucoseAlertCoordinator.shouldRetract(
            type: .high, latestMgDL: 265, thresholdMgDL: 270, recoveryMarginMgDL: 5
        ))
    }

    @Test("type priority order: urgentLow < low < forecastedLow < high < carbsRequired") func priorityOrder() {
        #expect(GlucoseAlertType.urgentLow.priority == 0)
        #expect(GlucoseAlertType.low.priority == 1)
        #expect(GlucoseAlertType.forecastedLow.priority == 2)
        #expect(GlucoseAlertType.high.priority == 3)
        #expect(GlucoseAlertType.carbsRequired.priority == 4)
        #expect(GlucoseAlertType.urgentLow.priority < GlucoseAlertType.low.priority)
    }

    @Test("shouldRetract uses the default 5 mg/dL margin when omitted") func defaultMarginWiring() {
        #expect(GlucoseAlertCoordinator.shouldRetract(type: .low, latestMgDL: 75, thresholdMgDL: 70))
        #expect(!GlucoseAlertCoordinator.shouldRetract(type: .low, latestMgDL: 74, thresholdMgDL: 70))
    }

    // MARK: - Carbs Required predicates (mg/dL-based gates are no-ops)

    /// Carbs Required is determination-driven (`evaluateCarbsRequired(_:)`),
    /// not reading-driven. The shared mg/dL `breached` predicate must never
    /// return true for it, regardless of value / threshold combination.
    @Test("carbsRequired never breaches via the mg/dL predicate") func carbsRequiredNeverBreaches() {
        #expect(!GlucoseAlertCoordinator.breached(type: .carbsRequired, latestMgDL: 0, thresholdMgDL: 0))
        #expect(!GlucoseAlertCoordinator.breached(type: .carbsRequired, latestMgDL: 200, thresholdMgDL: 10))
        #expect(!GlucoseAlertCoordinator.breached(type: .carbsRequired, latestMgDL: 10, thresholdMgDL: 200))
    }

    @Test("carbsRequired never retracts via the mg/dL predicate") func carbsRequiredNeverRetractsViaMgDL() {
        #expect(!GlucoseAlertCoordinator.shouldRetract(
            type: .carbsRequired, latestMgDL: 100, thresholdMgDL: 10, recoveryMarginMgDL: 5
        ))
        #expect(!GlucoseAlertCoordinator.shouldRetract(
            type: .carbsRequired, latestMgDL: 0, thresholdMgDL: 50, recoveryMarginMgDL: 5
        ))
    }

    @Test("unquantified carb forecast presents a low glucose title") func unquantifiedCarbForecastTitle() {
        var alarm = GlucoseAlert(type: .carbsRequired)
        alarm.name = "Custom carbs alarm"
        #expect(GlucoseAlertCoordinator.notificationTitle(for: alarm, valueMgDL: nil) == GlucoseAlertType.forecastedLow.displayName)
        #expect(GlucoseAlertCoordinator.notificationTitle(for: alarm, valueMgDL: 15) == alarm.name)
        alarm.name = ""
        #expect(GlucoseAlertCoordinator.notificationTitle(for: alarm, valueMgDL: 15) == GlucoseAlertType.carbsRequired.displayName)
    }

    @Test("unquantified carb prompts wait while recorded carbs remain", arguments: [
        (nil as Decimal?, true),
        (0 as Decimal?, true),
        (33 as Decimal?, false)
    ]) func existingMealSuppressesUnquantifiedPrompt(cob: Decimal?, shouldPrompt: Bool) {
        #expect(GlucoseAlertCoordinator.shouldPromptForUnquantifiedCarbs(cob: cob) == shouldPrompt)
    }

    @MainActor @Test("a treatment draft requires its own forecast") func mealDraftForecastSelection() {
        let state = Treatments.StateModel()
        #expect(!state.requiresDraftForecast)
        state.carbs = 50
        state.amount = 5.15
        #expect(state.requiresDraftForecast)
        state.amount = 0
        #expect(state.requiresDraftForecast)
        state.carbs = 0
        state.amount = 5.15
        #expect(state.requiresDraftForecast)
    }

    @Test("an impossible glucose projection has no user-facing carb amount", arguments: [
        (-561, -1805, false),
        (0, 20, false),
        (35, 30, true),
        (42, -1805, true)
    ]) func validatesGlucoseUsedForCarbs(
        naiveGlucose: Int, guardGlucose: Int, allowsAmount: Bool
    ) {
        let meal = ComputedCarbs(
            carbs: 0, mealCOB: 0, currentDeviation: nil, maxDeviation: 0, minDeviation: 0,
            slopeFromMaxDeviation: 0, slopeFromMinDeviation: 0, allDeviations: [], lastCarbTime: 0
        )
        let result = DosingEngine.calculateCarbsRequired(
            mealData: meal, naiveEventualGlucose: Decimal(naiveGlucose), minGuardGlucose: Decimal(guardGlucose),
            threshold: 72, iobForecast: [110, 105, 90, 79, 65], cobForecast: [], carbImpact: 0,
            remainingCarbImpactPeak: 0, currentBasal: 1.2, overrideFactor: 1, adjustedSensitivity: 64,
            adjustedCarbRatio: 10
        )
        #expect(result.minutes == 20)
        #expect(result.carbs > 0)
        #expect(result.displayGrams == (allowsAmount ? result.carbs : nil))
        if naiveGlucose == -561 {
            #expect(result.carbs > 250)
        }
    }
}

/// Guards the #1428 invariant: "Use CGM App Alerts" suppression applies to
/// reading-driven alarms only. A CGM app can alarm on the current reading,
/// but it cannot compute Trio's oref forecast or carbsReq, so those alarms
/// must stay armed — which is also what the settings screen shows the user,
/// since only reading-driven types move into the "Handled by CGM App" section.
@Suite("Trio Alerts: CGM-ownership suppression scope") struct CGMOwnershipSuppressionScopeTests {
    @Test("Forecast and carbs-required alarms are not reading-driven") func determinationDrivenTypes() {
        #expect(!GlucoseAlertType.forecastedLow.isReadingDriven)
        #expect(!GlucoseAlertType.carbsRequired.isReadingDriven)
    }

    @Test("Only high/low/urgentLow are reading-driven") func readingDrivenSetIsExact() {
        let readingDriven = Set(GlucoseAlertType.allCases.filter(\.isReadingDriven))
        #expect(readingDriven == [.high, .low, .urgentLow])
    }

    @Test("CGM-owned retraction keeps determination-driven alarms firing") func retractsOnlyReadingDrivenAlarms() {
        let urgentLow = GlucoseAlert(type: .urgentLow)
        let low = GlucoseAlert(type: .low)
        let forecastedLow = GlucoseAlert(type: .forecastedLow)
        let high = GlucoseAlert(type: .high)
        let carbsRequired = GlucoseAlert(type: .carbsRequired)
        let alarms = [urgentLow, low, forecastedLow, high, carbsRequired]
        let firing = Set(alarms.map(\.id))

        let result = GlucoseAlertCoordinator.alarmsToRetractWhenCGMOwnsAlerts(firing: firing, in: alarms)

        #expect(result.map(\.id) == [urgentLow.id, low.id, high.id])
        #expect(!result.contains(forecastedLow))
        #expect(!result.contains(carbsRequired))
    }

    @Test("CGM-owned retraction skips reading-driven alarms that are not firing") func skipsNonFiringReadingDrivenAlarms() {
        let low = GlucoseAlert(type: .low)
        let high = GlucoseAlert(type: .high)

        let result = GlucoseAlertCoordinator.alarmsToRetractWhenCGMOwnsAlerts(firing: [high.id], in: [low, high])

        #expect(result == [high])
    }

    @Test("CGM-owned retraction with empty firing set returns nothing") func emptyFiringSetReturnsNothing() {
        let alarms = [GlucoseAlert(type: .urgentLow), GlucoseAlert(type: .low), GlucoseAlert(type: .high)]

        let result = GlucoseAlertCoordinator.alarmsToRetractWhenCGMOwnsAlerts(firing: [], in: alarms)

        #expect(result.isEmpty)
    }
}
