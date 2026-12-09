import Foundation
import Testing
import LoopKit
import UserNotifications

@testable import Trio

@Suite("Trio Alerts: GlucoseAlertCoordinator breach/retract") struct GlucoseAlertCoordinatorTests {
    @Test("both current-low severities cap acknowledgement pauses at fifteen minutes", arguments: [GlucoseAlertType.low, .urgentLow])
    func currentLowPauseLimit(type: GlucoseAlertType) {
        let now = Date(timeIntervalSince1970: 100_000)
        var alarm = GlucoseAlert(type: type)
        alarm.overridesSilenceAndDND = false
        #expect(alarm.snoozeEnd(now.addingTimeInterval(21_600), now: now) == now.addingTimeInterval(900))
        #expect(NotificationCategoryIdentifier.alert(isCritical: false, slug: "glucose.\(type.rawValue).test")
            .limitSnooze(21_600) == 900)
    }

    @Test("extension menu and search share the same custom routes") func extensionRoutes() {
        let routes = HiroExtensionCatalog.navigationItems.map(\.view)
        #expect(Set(routes).count == routes.count)
        #expect(routes.contains(.hiroLowGlucoseAlarms))
        #expect(routes.contains(.hiroDosingExtensions))
        #expect(routes.contains(.cgm))
        #expect(routes.contains(.deviceLifetimeExtensions))
        #expect(SettingItems.extensionItems.map(\.id) == HiroExtensionCatalog.searchItems.map(\.id))
    }

    @Test("all notification categories offer configured Stop while legacy fixed actions remain compatible")
    func currentLowStopAction() {
        let currentLow = NotificationCategoryIdentifier.alert(isCritical: true, slug: "glucose.urgentLow.test")
        #expect(currentLow.rawValue == "Trio.alert.currentLow")
        for category in [currentLow, .quickSnoozeOnly, .trioAlert] {
            let actions = NotificationCategoryFactory.makeCategory(category).actions
            #expect(actions.count == 1)
            #expect(actions.first?.title == String(localized: "Stop"))
            #expect(actions.first?.identifier == NotificationResponseAction.configuredStop.rawValue)
        }
        #expect(NotificationResponseAction(rawValue: "Trio.snooze15") == .snooze15)
        #expect(NotificationResponseAction.snooze15.duration == 900)
        #expect(NotificationCategoryIdentifier.alert(isCritical: true, slug: "hardwareFault") == .quickSnoozeOnly)
        #expect(NotificationCategoryIdentifier.alert(isCritical: false, slug: "glucose.high.test") == .trioAlert)
    }

    @Test("a delayed low confirmation preserves occurrence and original fifteen-minute expiry")
    func delayedLowConfirmation() throws {
        let now = Date(timeIntervalSince1970: 100_000)
        let occurrence = UUID()
        let content = UNMutableNotificationContent()
        content.userInfo = [AlertUserInfoKey.managerIdentifier.rawValue: "Trio", AlertUserInfoKey.alertIdentifier.rawValue: "glucose.low.test",
                            AlertUserInfoKey.occurrence.rawValue: occurrence.uuidString]
        let response = try #require(AlertNotificationSnooze(content: content, action: .snooze6hr, at: now))
        #expect(response.until(currentOccurrence: occurrence, isCritical: false, now: now.addingTimeInterval(600)) == now.addingTimeInterval(900))
        #expect(response.until(currentOccurrence: UUID(), isCritical: false, now: now.addingTimeInterval(600)) == nil)
        #expect(response.until(currentOccurrence: occurrence, isCritical: false, now: now.addingTimeInterval(900)) == nil)
    }

    @Test("legacy long low snoozes are capped and persisted without extending on reload")
    func migratedLowPause() throws {
        let name = "hiro-low-migration.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        var low = GlucoseAlert(type: .low)
        low.overridesSilenceAndDND = false
        let now = Date()
        low.snoozedUntil = now.addingTimeInterval(21_600)
        defaults.set(try JSONEncoder().encode([low]), forKey: "alerts")
        let loaded = GlucoseAlertsStore(defaults: defaults, alertsKey: "alerts", configKey: "config")
        let deadline = try #require(loaded.alerts.first(where: { $0.id == low.id })?.snoozedUntil)
        #expect(deadline <= Date().addingTimeInterval(900))
        #expect(deadline > now.addingTimeInterval(890))
        let saved = try JSONDecoder().decode([GlucoseAlert].self, from: #require(defaults.data(forKey: "alerts")))
        #expect(saved.first(where: { $0.id == low.id })?.snoozedUntil == deadline)
        let reloaded = GlucoseAlertsStore(defaults: defaults, alertsKey: "alerts", configKey: "config")
        #expect(reloaded.alerts.first(where: { $0.id == low.id })?.snoozedUntil == deadline)
    }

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

    @Test("carb alarms retain their own name and never impersonate forecast alerts")
    func carbAlarmTitle() {
        var alarm = GlucoseAlert(type: .carbsRequired)
        #expect(GlucoseAlertCoordinator.notificationTitle(for: alarm) == GlucoseAlertType.carbsRequired.displayName)
        alarm.name = "Custom carbs alarm"
        #expect(GlucoseAlertCoordinator.notificationTitle(for: alarm) == alarm.name)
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

    @Test("recorded meal carbs reduce the upstream additional carb requirement", arguments: [
        (0, 3), (10, 3), (20, -7), (40, -27)
    ]) func mealCarbsAreIncluded(cob: Int, expected: Int) {
        let meal = ComputedCarbs(
            carbs: 40, mealCOB: Decimal(cob), currentDeviation: nil, maxDeviation: 0, minDeviation: 0,
            slopeFromMaxDeviation: 0, slopeFromMinDeviation: 0, allDeviations: [], lastCarbTime: 0
        )
        let result = DosingEngine.calculateCarbsRequired(
            mealData: meal, naiveEventualGlucose: 60, minGuardGlucose: 55,
            threshold: 72, iobForecast: [80, 60], cobForecast: [80, 60], carbImpact: 1,
            remainingCarbImpactPeak: 0, currentBasal: 0, overrideFactor: 1, adjustedSensitivity: 40,
            adjustedCarbRatio: 10
        )
        #expect(result.carbs == Decimal(expected))
        #expect(result.displayGrams == result.carbs)
    }

    @Test("upstream carb amounts remain numeric for negative model projections")
    func preservesUpstreamCarbAmount() {
        let meal = ComputedCarbs(
            carbs: 0, mealCOB: 0, currentDeviation: nil, maxDeviation: 0, minDeviation: 0,
            slopeFromMaxDeviation: 0, slopeFromMinDeviation: 0, allDeviations: [], lastCarbTime: 0
        )
        let result = DosingEngine.calculateCarbsRequired(
            mealData: meal, naiveEventualGlucose: -561, minGuardGlucose: -1805,
            threshold: 72, iobForecast: [110, 105, 90, 79, 65], cobForecast: [], carbImpact: 0,
            remainingCarbImpactPeak: 0, currentBasal: 1.2, overrideFactor: 1, adjustedSensitivity: 64,
            adjustedCarbRatio: 10
        )
        #expect(result.carbs == 289)
        #expect(result.displayGrams == result.carbs)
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
