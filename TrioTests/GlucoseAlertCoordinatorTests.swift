import Foundation
import Testing
import Swinject
import LoopKit
import UserNotifications

@testable import Trio

@Suite("Trio Alerts: GlucoseAlertCoordinator breach/retract") struct GlucoseAlertCoordinatorTests {
    @Test("A sensor fault cannot fire or retract a level or rate alarm")
    func ignoreSensorFaults() {
        let now = Date(timeIntervalSince1970: 100_000)
        let older: [GlucoseAlertCoordinator.AlertReading] = [
            (now - 300, 140, false, 1), (now - 600, 120, false, 1), (now - 900, 100, false, 1)
        ]
        for fault: GlucoseAlertCoordinator.AlertReading in [(now, 38, false, 4), (now, 250, false, 3)] {
            let input = GlucoseAlertCoordinator.readingInput([fault] + older, at: now)
            #expect(input == nil)
        }
        let low = GlucoseAlertCoordinator.readingInput([(now, 39, false, 1)] + older, at: now)
        #expect(low?.level == 39)
        let slightFutureSkew = GlucoseAlertCoordinator.readingInput([(now + 90, 52, false, 1)] + older, at: now)
        #expect(slightFutureSkew?.level == 52)
        let excessiveFutureSkew = GlucoseAlertCoordinator.readingInput([(now + 121, 52, false, 1)] + older, at: now)
        #expect(excessiveFutureSkew == nil)
        let stale = GlucoseAlertCoordinator.readingInput([(now - 721, 39, false, 1)], at: now)
        #expect(stale == nil)
    }

    @Test("Manual values do not renew a sensor trend or supply its glucose limit")
    func independentManualAndSensorClocks() {
        let now = Date(timeIntervalSince1970: 100_000)
        let trend: [GlucoseAlertCoordinator.AlertReading] = [
            (now - 721, 140, false, 1), (now - 1021, 120, false, 2), (now - 1321, 100, false, 1)
        ]
        let valid = GlucoseAlertCoordinator.readingInput(trend, at: now - 721)
        #expect(valid?.rate == 20)
        #expect(valid?.evaluateRate == true)
        let manual = GlucoseAlertCoordinator.readingInput([(now, 240, true, 0)] + trend, at: now)
        #expect(manual?.level == 240)
        #expect(manual?.evaluateRate == false)
        #expect(manual?.rate == nil)
        let interrupted = GlucoseAlertCoordinator.readingInput([
            (now, 140, false, 2), (now - 300, 38, false, 4),
            (now - 600, 100, false, 1), (now - 900, 80, false, 1)
        ], at: now)
        #expect(interrupted?.evaluateRate == false)
        #expect(interrupted?.rate == nil)
    }

    @Test("The algorithm snapshot needs three usable readings in the same hour")
    func algorithmGlucoseQuality() {
        let now = Date(timeIntervalSince1970: 100_000)
        func sample(_ age: TimeInterval, _ noise: Int) -> BloodGlucose {
            BloodGlucose(sgv: 140, date: 0, dateString: now - age, noise: noise)
        }
        let current = sample(0, 1)
        let fault = sample(300, 3)
        let older = sample(600, 2)
        #expect(!BaseAPSManager.hasRequiredGlucose([current, fault, older], now: now))
        #expect(!BaseAPSManager.hasRequiredGlucose([current, older, sample(3601, 1)], now: now))
        #expect(BaseAPSManager.hasRequiredGlucose([current, older, sample(3600, 1)], now: now))
        #expect(!BaseAPSManager.hasRequiredGlucose([sample(721, 1), sample(900, 1), sample(1200, 1)], now: now))
        #expect(!BaseAPSManager.hasRequiredGlucose([sample(-301, 1), current, older], now: now))
        // Raw-row validation remains mandatory before entering the explicit error branch.
        #expect(BaseAPSManager.hasRequiredGlucose([fault, older], now: now))
    }

    @Test("A Libre calibration needs the original value of the latest accepted reading")
    func rawCalibrationReference() throws {
        let now = Date(timeIntervalSince1970: 100_000)
        let sample = BloodGlucose(sgv: 117, date: 0, dateString: now, unfiltered: 100, glucose: 117)
        let reference = try #require(LibreCalibrationReference(sample))
        let point = try #require(reference.point(meter: 110, matching: now, now: now))
        #expect(point.x == 100)
        #expect(point.y == 110)
        #expect(reference.point(meter: 110, matching: now + 1, now: now) == nil)
        #expect(reference.point(meter: 110, matching: now, now: now + 1201) == nil)
        #expect(reference.point(meter: 110, matching: now, now: now - 1) == nil)
        #expect(reference.point(meter: .nan, matching: now, now: now) == nil)
        #expect(LibreCalibrationReference(BloodGlucose(sgv: 117, date: 0, dateString: now)) == nil)
        let noisy = BloodGlucose(sgv: 117, date: 0, dateString: now, unfiltered: 100, noise: 3, glucose: 117)
        let manual = BloodGlucose(sgv: 117, mbg: 117, date: 0, dateString: now, unfiltered: 100, glucose: 117)
        #expect(LibreCalibrationReference(noisy) == nil)
        #expect(LibreCalibrationReference(manual) == nil)
    }

    @Test("Legacy zero-variance calibration retains one offset and never produces a NaN")
    func calibrationFit() {
        let first = Calibration(x: 100, y: 120)
        let duplicate = BaseCalibrationService.coefficients([first, Calibration(x: 100, y: 130)])
        #expect(duplicate.slope == 1)
        #expect(duplicate.intercept == 20)
        let normal = BaseCalibrationService.coefficients([first, Calibration(x: 120, y: 130)])
        #expect(abs(normal.slope - 0.8) < 0.0001)
        #expect(abs(normal.intercept - 37) < 0.0001)
    }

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

    @Test(
        "type priority order: urgentLow < low < fallingFast < forecastedLow < high < risingFast < carbsRequired"
    ) func priorityOrder() {
        #expect(GlucoseAlertType.urgentLow.priority == 0)
        #expect(GlucoseAlertType.low.priority == 1)
        #expect(GlucoseAlertType.fallingFast.priority == 2)
        #expect(GlucoseAlertType.forecastedLow.priority == 3)
        #expect(GlucoseAlertType.high.priority == 4)
        #expect(GlucoseAlertType.risingFast.priority == 5)
        #expect(GlucoseAlertType.carbsRequired.priority == 6)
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

    @MainActor @Test("the command result closes the treatment without a determination", arguments: [0, 42])
    func finishWithoutDetermination(grams: Int) {
        let state = Treatments.StateModel()
        let router = BaseRouter(resolver: Container())
        state.router = router
        state.isActive = true
        state.carbs = Decimal(grams)
        state.amount = 1
        router.mainModalScreen.send(.treatmentView)
        #expect(state.beginSubmission())
        #expect(!state.beginSubmission())
        #expect(state.isSubmitting)
        let result = BolusEnactmentResult.enacted(message: "accepted")
        state.finishSubmission(message: Treatments.StateModel.pumpMessage(result), mealRecorded: grams > 0)
        #expect(router.mainModalScreen.value == nil)
        #expect(!state.isSubmitting)
        #expect(!state.showDeterminationFailureAlert)
        router.mainModalScreen.send(.settings)
        state.finishSubmission()
        #expect(router.mainModalScreen.value == .settings)
    }

    @MainActor @Test("a saved meal remains distinct from uncertainty and failed refresh")
    func savedMealAndFailure() {
        let state = Treatments.StateModel()
        state.isActive = true
        #expect(state.beginSubmission())
        let error = NSError(domain: "fixture", code: 1)
        let uncertain = BolusEnactmentResult.uncertainDelivery(message: "unknown", error: error)
        state.finishSubmission(message: Treatments.StateModel.pumpMessage(uncertain), mealRecorded: true)
        #expect(state.showDeterminationFailureAlert)
        #expect(!state.isSubmitting)
        #expect(!state.beginSubmission())
        #expect(state.determinationFailureMessage.contains(String(localized: "Meal recorded.")))
        #expect(Treatments.StateModel.pumpMessage(.failed(message: "declined", error: nil)) == "declined")
    }

    @MainActor @Test("a dismissed editor cannot dismiss a new sheet")
    func dismissedEditor() {
        let state = Treatments.StateModel()
        state.isActive = true
        #expect(state.beginSubmission())
        state.isActive = false
        state.finishSubmission()
        #expect(!state.isSubmitting)
        #expect(!state.beginSubmission())
    }

    @Test("pump state remains visible without progress and ignores a late zero")
    func pumpStatusProgress() {
        #expect(BolusStatus.initiating.isActive)
        #expect(BolusStatus.inProgress.isActive)
        #expect(BolusStatus.inProgress.fraction(nil) == nil)
        #expect(BolusStatus.inProgress.currentTotal(nil) == nil)
        #expect(BolusStatus.inProgress.fraction(0.4) == 0.4)
        #expect(BolusStatus.inProgress.fraction(1.1) == nil)
        #expect(!BolusStatus.noBolus.isActive)
        #expect(BolusStatus.noBolus.fraction(0) == nil)
    }

    @Test("legacy rate titles localize without renaming custom alarms")
    func localizedRateTitles() {
        var rate = GlucoseAlert(type: .fallingFast)
        rate.name = "Falling Fast"
        #expect(rate.displayName == GlucoseAlertType.fallingFast.displayName)
        rate.name = "My own name"
        #expect(rate.displayName == rate.name)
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

    // MARK: - Falling / Rising Fast rate

    private static func readings(_ values: [Decimal], every minutes: Double) -> [(date: Date, glucose: Decimal)] {
        let now = Date()
        return values.enumerated().map { index, value in
            (date: now.addingTimeInterval(-Double(index) * minutes * 60), glucose: value)
        }
    }

    @Test("5-min readings: 45 mg/dL over 15 min is -15 mg/dL per 5 min") func rateFiveMinuteCadence() {
        let rate = GlucoseAlertCoordinator.rateMgDLPer5Minutes(readings: Self.readings([100, 115, 130, 145], every: 5))
        #expect(rate == -15)
    }

    @Test("1-min readings use the oldest reading within 15 min") func rateOneMinuteCadence() {
        let values = (0 ... 20).map { Decimal(100 + 2 * $0) }
        let rate = GlucoseAlertCoordinator.rateMgDLPer5Minutes(readings: Self.readings(values, every: 1))
        #expect(rate == -10)
    }

    @Test("Fewer than 3 readings or a span under 10 min gives no rate") func rateNeedsEnoughData() {
        #expect(GlucoseAlertCoordinator.rateMgDLPer5Minutes(readings: Self.readings([100, 130], every: 10)) == nil)
        #expect(GlucoseAlertCoordinator.rateMgDLPer5Minutes(readings: Self.readings([100, 110, 120], every: 4)) == nil)
        #expect(GlucoseAlertCoordinator.rateMgDLPer5Minutes(readings: []) == nil)
    }

    @Test("5-min readings: rising 30 mg/dL over 15 min is +10 mg/dL per 5 min") func rateRising() {
        let rate = GlucoseAlertCoordinator.rateMgDLPer5Minutes(readings: Self.readings([160, 150, 140, 130], every: 5))
        #expect(rate == 10)
    }

    @Test("No rate once a rise levels off") func rateNilAfterPeaking() {
        #expect(GlucoseAlertCoordinator.rateMgDLPer5Minutes(readings: Self.readings([155, 160, 140, 130], every: 5)) == nil)
    }

    @Test("No rate once the latest reading stops falling") func rateNilAfterBottomingOut() {
        #expect(GlucoseAlertCoordinator.rateMgDLPer5Minutes(readings: Self.readings([105, 100, 130, 145], every: 5)) == nil)
        #expect(GlucoseAlertCoordinator.rateMgDLPer5Minutes(readings: Self.readings([100, 100, 130, 145], every: 5)) == nil)
    }

    @Test("Gap: readings past the 15-min window are ignored") func rateIgnoresOldReadings() {
        let now = Date()
        let readings: [(date: Date, glucose: Decimal)] = [
            (now, 100), (now.addingTimeInterval(-5 * 60), 110), (now.addingTimeInterval(-10 * 60), 120),
            (now.addingTimeInterval(-25 * 60), 250)
        ]
        #expect(GlucoseAlertCoordinator.rateMgDLPer5Minutes(readings: readings) == -10)
    }

    private static func rateBreached(
        _ type: GlucoseAlertType,
        rate: Decimal?,
        threshold: Decimal = 10,
        latest: Decimal = 120,
        limit: Decimal? = 140
    ) -> Bool {
        GlucoseAlertCoordinator.rateBreached(
            type: type,
            rateMgDLPer5Minutes: rate,
            thresholdMgDLPer5Minutes: threshold,
            latestMgDL: latest,
            glucoseLimitMgDL: limit
        )
    }

    @Test("Falling Fast breaches at or faster than the selected rate") func fallingFastBreach() {
        #expect(Self.rateBreached(.fallingFast, rate: -10))
        #expect(!Self.rateBreached(.fallingFast, rate: -9.9))
        #expect(!Self.rateBreached(.fallingFast, rate: 10))
        #expect(!Self.rateBreached(.fallingFast, rate: nil))
    }

    @Test("Falling Fast fires only at or below its glucose limit") func fallingFastGlucoseLimit() {
        #expect(Self.rateBreached(.fallingFast, rate: -15, latest: 140, limit: 140))
        #expect(!Self.rateBreached(.fallingFast, rate: -15, latest: 141, limit: 140))
        #expect(Self.rateBreached(.fallingFast, rate: -15, latest: 250, limit: nil))
    }

    @Test("Rising Fast breaches at or faster than the selected rate") func risingFastBreach() {
        #expect(Self.rateBreached(.risingFast, rate: 10, latest: 160))
        #expect(!Self.rateBreached(.risingFast, rate: 9.9, latest: 160))
        #expect(!Self.rateBreached(.risingFast, rate: -15, latest: 160))
    }

    @Test("Rising Fast fires only at or above its glucose limit") func risingFastGlucoseLimit() {
        #expect(Self.rateBreached(.risingFast, rate: 15, latest: 140, limit: 140))
        #expect(!Self.rateBreached(.risingFast, rate: 15, latest: 139, limit: 140))
        #expect(Self.rateBreached(.risingFast, rate: 15, latest: 80, limit: nil))
    }

    @Test("Level types never breach on rate") func levelTypesIgnoreRate() {
        #expect(!Self.rateBreached(.low, rate: -50, threshold: 70, latest: 60))
        #expect(!Self.rateBreached(.high, rate: 50, threshold: 270, latest: 300))
    }

    @Test("Falling Fast retracts once the fall slows by 5 mg/dL per 5 min or the rate is unknown") func fallingFastRetract() {
        #expect(
            !GlucoseAlertCoordinator
                .rateShouldRetract(type: .fallingFast, rateMgDLPer5Minutes: -5, thresholdMgDLPer5Minutes: 10)
        )
        #expect(
            GlucoseAlertCoordinator
                .rateShouldRetract(type: .fallingFast, rateMgDLPer5Minutes: -4.9, thresholdMgDLPer5Minutes: 10)
        )
        #expect(
            GlucoseAlertCoordinator
                .rateShouldRetract(type: .fallingFast, rateMgDLPer5Minutes: nil, thresholdMgDLPer5Minutes: 10)
        )
    }

    @Test("Rising Fast retracts once the rise slows by 5 mg/dL per 5 min or the rate is unknown") func risingFastRetract() {
        #expect(
            !GlucoseAlertCoordinator
                .rateShouldRetract(type: .risingFast, rateMgDLPer5Minutes: 5, thresholdMgDLPer5Minutes: 10)
        )
        #expect(
            GlucoseAlertCoordinator
                .rateShouldRetract(type: .risingFast, rateMgDLPer5Minutes: 4.9, thresholdMgDLPer5Minutes: 10)
        )
        #expect(
            GlucoseAlertCoordinator
                .rateShouldRetract(type: .risingFast, rateMgDLPer5Minutes: nil, thresholdMgDLPer5Minutes: 10)
        )
    }

    @Test("Rate alarms never breach or retract via the mg/dL predicates") func rateTypesIgnoreLevelPredicates() {
        for type in [GlucoseAlertType.fallingFast, .risingFast] {
            #expect(!GlucoseAlertCoordinator.breached(type: type, latestMgDL: 40, thresholdMgDL: 3))
            #expect(!GlucoseAlertCoordinator.breached(type: type, latestMgDL: 400, thresholdMgDL: 3))
            #expect(!GlucoseAlertCoordinator.shouldRetract(type: type, latestMgDL: 400, thresholdMgDL: 3))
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

    @Test("Only high/low/urgentLow/fallingFast/risingFast are reading-driven") func readingDrivenSetIsExact() {
        let readingDriven = Set(GlucoseAlertType.allCases.filter(\.isReadingDriven))
        #expect(readingDriven == [.high, .low, .urgentLow, .fallingFast, .risingFast])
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
