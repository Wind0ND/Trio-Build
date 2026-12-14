import Foundation
import Testing
@testable import Trio

@Suite("Watch Usage Mode") struct WatchUsageModeTests {
    @Test("A reduced carb limit blocks the original entry without truncation")
    func reducedCarbLimit() {
        #expect(WatchBolusSteps.permitsCarbs(20, limit: 20))
        #expect(!WatchBolusSteps.permitsCarbs(20, limit: 19))
        #expect(!WatchBolusSteps.permitsCarbs(0, limit: 20))
        #expect(!WatchBolusSteps.permitsCarbs(-1, limit: 20))
    }

    private func decode(_ json: String) throws -> TrioSettings {
        try JSONDecoder().decode(TrioSettings.self, from: Data(json.utf8))
    }

    @Test("Companion allows treatments and adjustments") func companionPermissions() {
        #expect(WatchUsageMode.companion.allowsTreatments)
        #expect(WatchUsageMode.companion.allowsAdjustments)
    }

    @Test("Adjustments allows only overrides and temp targets") func adjustmentsPermissions() {
        #expect(!WatchUsageMode.adjustments.allowsTreatments)
        #expect(WatchUsageMode.adjustments.allowsAdjustments)
    }

    @Test("View allows no actions") func viewPermissions() {
        #expect(!WatchUsageMode.view.allowsTreatments)
        #expect(!WatchUsageMode.view.allowsAdjustments)
    }

    @Test("Missing or unknown value falls back to companion") func fallbackToCompanion() throws {
        #expect(try decode("{}").watchUsageMode == .companion)
        #expect(try decode(#"{"watchUsageMode": "unknown"}"#).watchUsageMode == .companion)
    }

    @Test("Every mode round-trips") func everyModeRoundTrips() throws {
        for mode in WatchUsageMode.allCases {
            var settings = TrioSettings()
            settings.watchUsageMode = mode
            let decoded = try JSONDecoder().decode(TrioSettings.self, from: JSONEncoder().encode(settings))
            #expect(decoded.watchUsageMode == mode)
        }
    }

    @Test("Bundled defaults use companion") func bundledDefaultIsCompanion() throws {
        let defaults = OpenAPS.defaults(for: OpenAPS.Trio.settings)
        let settings = try #require(TrioSettings(from: defaults))
        #expect(settings.watchUsageMode == .companion)
    }

    @Test("A watch without glucose still receives the configured limits and permissions")
    func watchSettingsWithoutReadings() {
        var settings = TrioSettings()
        settings.watchUsageMode = .view
        settings.maxCarbs = 95
        settings.confirmBolusFaster = true
        settings.useCriticalAlertsWatch = true
        let state = BaseWatchManager.configuredWatchState(
            date: Date(), settings: settings, units: .mmolL, maxBolus: 4, increment: 0.1
        )
        let message = BaseWatchManager.watchStateToDictionary(from: state)
        #expect(state.glucoseValues.isEmpty)
        #expect(message[WatchMessageKeys.supportsRequestIDs] as? Bool == true)
        #expect(message[WatchMessageKeys.watchUsageMode] as? String == WatchUsageMode.view.rawValue)
        #expect(message[WatchMessageKeys.units] as? String == GlucoseUnits.mmolL.rawValue)
        #expect(message[WatchMessageKeys.maxBolus] as? Double == 4)
        #expect(message[WatchMessageKeys.bolusIncrement] as? Double == 0.1)
        #expect(state.maxCarbs == 95)
        #expect(state.useCriticalAlertsWatch)
        #expect(state.confirmBolusFaster)
    }

    @Test("Crown ticks match the exact bolus shown and sent")
    func bolusRoundTrip() throws {
        let step = Decimal(5) / 100
        let amount = WatchBolusSteps.units(for: 6, step: step)
        #expect(amount == Decimal(30) / 100)
        #expect(WatchBolusSteps.count(for: amount, step: step) == 6)
        #expect(WatchBolusSteps.count(for: Decimal(29) / 100, step: step) == 5)
        let wire = try #require(WatchBolusSteps.wireValue(amount))
        #expect(wire == 0.3)
        #expect(Decimal(algorithmValue: wire) == amount)
        #expect(WatchBolusSteps.valid(amount, step: step, limit: amount))
        #expect(!WatchBolusSteps.valid(amount, step: step, limit: amount - step))
        #expect(!WatchBolusSteps.valid(amount, step: Decimal(2) / 10, limit: 1))
        #expect(!WatchBolusSteps.valid(amount, step: 0, limit: 1))
        #expect(WatchBolusSteps.wireValue(Decimal.nan) == nil)
    }

    @Test("A meal receipt ignores a separate carb success, stale IDs and duplicate completions")
    func mealReceipt() {
        let message: [String: Any] = [WatchMessageKeys.carbs: 20, WatchMessageKeys.bolus: 0.3]
        var receipt = WatchRequestReceipt(message: message, requiresID: true, id: "current")
        let stale = receipt.accept(id: "previous", code: .comboComplete, success: true)
        let untagged = receipt.accept(id: nil, code: .comboComplete, success: true)
        let mealOnly = receipt.accept(id: "current", code: .carbsLogged, success: true)
        let saving = receipt.accept(id: "current", code: .savingCarbs, success: true)
        #expect(!stale && !untagged && !mealOnly)
        #expect(saving && !receipt.finished && !receipt.mealSaved)
        let enacting = receipt.accept(id: "current", code: .enactingBolus, success: true)
        let oldProgress = receipt.accept(id: "current", code: .savingCarbs, success: true)
        #expect(enacting && !oldProgress && !receipt.finished && receipt.mealSaved)
        let complete = receipt.accept(id: "current", code: .comboComplete, success: true)
        let duplicate = receipt.accept(id: "current", code: .genericFailure, success: false)
        #expect(complete && receipt.finished && !duplicate)
    }

    @Test("A saved meal remains saved when the bolus fails or needs confirmation")
    func mealBolusFailure() {
        let message: [String: Any] = [WatchMessageKeys.carbs: 20, WatchMessageKeys.bolus: 0.3]
        var receipt = WatchRequestReceipt(message: message, requiresID: true, id: "a")
        _ = receipt.accept(id: "a", code: .enactingBolus, success: true)
        let failed = receipt.accept(id: "a", code: .genericFailure, success: false)
        #expect(failed && receipt.finished && receipt.mealSaved)
        var other = WatchRequestReceipt(message: message, requiresID: true, id: "b")
        let blocked = other.accept(id: "b", code: .bolusNeedsOverride, success: false)
        #expect(blocked && other.finished && other.mealSaved)
        #expect(other.amount == Decimal(30) / 100)
    }

    @Test("An older phone can acknowledge only the operation requested")
    func legacyAcknowledgment() {
        var receipt = WatchRequestReceipt(message: [WatchMessageKeys.bolus: 0.3], requiresID: false)
        let wrong = receipt.accept(id: nil, code: .carbsLogged, success: true)
        let correct = receipt.accept(id: nil, code: .genericSuccess, success: true)
        #expect(!wrong && correct && receipt.finished)
    }

    @Test("Recommendations must match the current draft before the deadline")
    func recommendationIdentity() {
        let request = WatchRecommendationRequest(carbs: 20, requiresID: true, deadline: 40)
        let updated = WatchRecommendationRequest(carbs: 20, requiresID: true, deadline: 42)
        #expect(request.accepts(reply: request.id, carbs: 20, uptime: 39))
        #expect(!request.accepts(reply: request.id, carbs: 20, uptime: 40))
        #expect(!request.accepts(reply: request.id, carbs: 21, uptime: 39))
        #expect(!updated.accepts(reply: request.id, carbs: 20, uptime: 39))
        #expect(!updated.accepts(reply: nil, carbs: 20, uptime: 39))
    }
}
