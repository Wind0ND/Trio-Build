import Foundation

enum WatchMessageKeys {
    // Older peers omit these fields. Never treat an uncorrelated reply as a new-protocol response.
    static let supportsRequestIDs = "watchRequestIDs"
    static let requestID = "watchRequestID"

    // Request/Response Keys
    static let date = "date"
    static let units = "units"
    static let requestWatchUpdate = "requestWatchUpdate"
    static let watchState = "watchState"
    static let acknowledged = "acknowledged"
    static let ackCode = "ackCode"
    static let message = "message"

    // Treatment Keys
    static let bolus = "bolus"
    static let carbs = "carbs"
    static let cancelBolus = "cancelBolus"
    static let bolusCanceled = "bolusCanceled"
    static let bolusProgress = "bolusProgress"
    static let activeBolusAmount = "activeBolusAmount"
    static let deliveredAmount = "deliveredAmount"
    static let bolusProgressTimestamp = "bolusProgressTimestamp"
    /// Bolus safety checks (`BolusSafetyCheck` raw values) the user confirmed on the Watch to bolus through
    static let overriddenBolusChecks = "overriddenBolusChecks"
    /// When the phone asked the Watch to confirm a bolus past a safety check, on the phone's clock, sent back unchanged
    static let bolusOverrideIssuedAt = "bolusOverrideIssuedAt"

    // Recommendation Keys
    static let requestBolusRecommendation = "requestBolusRecommendation"
    static let recommendedBolus = "recommendedBolus"

    // Override Keys
    static let cancelOverride = "cancelOverride"
    static let activateOverride = "activateOverride"

    // Temp Target Keys
    static let cancelTempTarget = "cancelTempTarget"
    static let activateTempTarget = "activateTempTarget"

    // Watch State Data Keys
    static let currentGlucose = "currentGlucose"
    static let currentGlucoseColorString = "currentGlucoseColorString"
    static let trend = "trend"
    static let delta = "delta"
    static let iob = "iob"
    static let cob = "cob"
    static let lastLoopTime = "lastLoopTime"
    static let lastLoopDate = "lastLoopDate"
    static let glucoseValues = "glucoseValues"
    static let minYAxisValue = "minYAxisValue"
    static let maxYAxisValue = "maxYAxisValue"
    static let overridePresets = "overridePresets"
    static let tempTargetPresets = "tempTargetPresets"

    // Limits and Settings Keys
    static let maxBolus = "maxBolus"
    static let maxCarbs = "maxCarbs"
    static let maxFat = "maxFat"
    static let maxProtein = "maxProtein"
    static let bolusIncrement = "bolusIncrement"
    static let confirmBolusFaster = "confirmBolusFaster"
    static let watchUsageMode = "watchUsageMode"

    static let lowGlucoseLimit = "lowGlucoseLimit"
    static let highGlucoseLimit = "highGlucoseLimit"

    static let complicationCornerValue = "complicationCornerValue"
    static let complicationSecondaryValue = "complicationSecondaryValue"
    static let complicationStaleMinutes = "complicationStaleMinutes"
    static let complicationColorMode = "complicationColorMode"
    static let complicationRingStops = "complicationRingStops"

    // Notification Actions
    static let snoozeDuration = "snoozeDuration"
    static let snoozeUntilDate = "snoozeUntilDate"

    // Forecast
    static let showForecastWatch = "showForecastWatch"
    /// Whether the watch's own urgent low alarm should use Critical Alerts.
    static let useCriticalAlertsWatch = "useCriticalAlertsWatch"
    /// Latest CGM export for the watch's own sensor link; can be absent while the phone is starting.
    static let watchSensorConfiguration = "watchSensorConfiguration"
    /// The CGM's Read on Apple Watch; independent of whether the phone's CGM manager is loaded yet.
    static let watchReadsSensor = "watchReadsSensor"
    static let watchNightscout = "watchNightscout"
    /// Watch to phone, as application context: the watch's battery for the device status.
    static let watchBattery = "watchBattery"
    /// Phone to watch: Settings › Apple Watch › Watch Battery to Nightscout.
    static let watchBatteryToNightscout = "watchBatteryToNightscout"
    /// mg/dL bounds, target and color scheme the watch colors its own readings by.
    static let glucoseRangeLow = "glucoseRangeLow"
    static let glucoseRangeHigh = "glucoseRangeHigh"
    static let glucoseRangeTarget = "glucoseRangeTarget"
    static let glucoseColorScheme = "glucoseColorScheme"
    /// mg/dL of the phone's glucose alarms that are on, the most cautious of each; 0: none.
    static let glucoseAlarmUrgentLow = "glucoseAlarmUrgentLow"
    static let glucoseAlarmLow = "glucoseAlarmLow"
    static let glucoseAlarmHigh = "glucoseAlarmHigh"
    static let isForecastCone = "isForecastCone"
    static let forecastData = "forecastData"
    static let forecastStartDate = "forecastStartDate"
    static let forecastConeMin = "forecastConeMin"
    static let forecastConeMax = "forecastConeMax"
    static let forecastLines = "forecastLines"
}

enum WatchAcknowledgmentCode: String, Codable {
    case savingCarbs = "saving_carbs"
    case enactingBolus = "enacting_bolus"
    case comboComplete = "combo_complete"
    case carbsLogged = "carbs_logged"
    case overrideStarted = "override_started"
    case overrideStopped = "override_stopped"
    case tempTargetStarted = "temp_target_started"
    case tempTargetStopped = "temp_target_stopped"
    case genericSuccess = "success"
    case genericFailure = "failure"
    /// A bolus failed a safety check the user may confirm to bolus through.
    case bolusNeedsOverride = "bolus_needs_override"
}

/// Decimal arithmetic only. A crown tick is one supported step, even when the increment
/// cannot be represented exactly in binary. Freeze the selected decimal before confirmation.
enum WatchBolusSteps {
    static func permitsCarbs(_ grams: Decimal, limit: Decimal) -> Bool {
        grams.isFinite && limit.isFinite && grams > 0 && grams <= limit
    }

    static func count(for amount: Decimal, step: Decimal) -> Int {
        guard amount.isFinite, amount > 0, step.isFinite, step > 0 else { return 0 }
        var quotient = amount / step
        var whole = Decimal.zero
        NSDecimalRound(&whole, &quotient, 0, .down)
        guard whole.isFinite, whole <= Decimal(Int.max) else { return 0 }
        return NSDecimalNumber(decimal: whole).intValue
    }

    static func units(for steps: Int, step: Decimal) -> Decimal {
        guard steps > 0, step.isFinite, step > 0 else { return 0 }
        return Decimal(steps) * step
    }

    static func valid(_ amount: Decimal, step: Decimal, limit: Decimal) -> Bool {
        amount.isFinite && amount > 0 && amount <= limit && units(for: count(for: amount, step: step), step: step) == amount
    }

    /// Chooses an ergonomic Watch crown step (`>= minimum`, default `0.05 U`) that is always an
    /// exact positive integer multiple of the pump's supported `step` (e.g. `0.02 U -> 0.06 U`,
    /// `0.025 U -> 0.05 U`, `0.01 U -> 0.05 U`), so every Watch bolus selection passes exact-step validation.
    static func crownStep(for step: Decimal, minimum: Decimal = Decimal(string: "0.05")!) -> Decimal {
        guard step.isFinite, step > 0 else { return 0 }
        guard step < minimum else { return step }
        var quotient = minimum / step
        var multiplier = Decimal.zero
        NSDecimalRound(&multiplier, &quotient, 0, .up)
        let steps = max(1, NSDecimalNumber(decimal: multiplier).intValue)
        return Decimal(steps) * step
    }

    static func label(_ amount: Decimal) -> String {
        amount.formatted(.number.grouping(.never).precision(.fractionLength(2 ... 6)))
    }

    static func decimal(_ value: Double) -> Decimal? {
        guard value.isFinite else { return nil }
        return Decimal(string: String(value), locale: Locale(identifier: "en_US_POSIX"))
    }

    /// Property lists carry doubles. Use the decimal representation when crossing that boundary.
    static func wireValue(_ amount: Decimal) -> Double? {
        guard amount.isFinite, amount > 0,
              let value = Double(NSDecimalNumber(decimal: amount).stringValue),
              decimal(value) == amount
        else { return nil }
        return value
    }
}

/// A Watch request has exactly one terminal reply. Progress must not end its timeout.
/// Old phones have no identifier, so constrain their replies to the requested action.
struct WatchRequestReceipt {
    let id: String
    let expected: WatchAcknowledgmentCode
    let requiresID: Bool
    let amount: Decimal?
    private(set) var mealSaved = false
    private(set) var finished = false

    init(message: [String: Any], requiresID: Bool, id: String = UUID().uuidString) {
        self.id = id
        self.requiresID = requiresID
        let value = message[WatchMessageKeys.bolus] as? Double
        amount = value.flatMap(WatchBolusSteps.decimal)
        if message[WatchMessageKeys.carbs] != nil {
            expected = value == nil ? .carbsLogged : .comboComplete
        } else if message[WatchMessageKeys.activateOverride] != nil {
            expected = .overrideStarted
        } else if message[WatchMessageKeys.cancelOverride] != nil {
            expected = .overrideStopped
        } else if message[WatchMessageKeys.activateTempTarget] != nil {
            expected = .tempTargetStarted
        } else if message[WatchMessageKeys.cancelTempTarget] != nil {
            expected = .tempTargetStopped
        } else {
            expected = .genericSuccess
        }
    }

    mutating func accept(id reply: String?, code: WatchAcknowledgmentCode, success: Bool) -> Bool {
        guard !finished, reply == id || (reply == nil && !requiresID) else { return false }
        switch code {
        case .savingCarbs:
            return success && expected == .comboComplete && !mealSaved
        case .enactingBolus:
            guard success && expected == .comboComplete else { return false }
            mealSaved = true
            return true
        case .bolusNeedsOverride:
            guard !success && amount != nil else { return false }
            mealSaved = expected == .comboComplete
        case .genericFailure:
            guard !success else { return false }
        default:
            guard success && code == expected else { return false }
            mealSaved = code == .comboComplete || code == .carbsLogged
        }
        finished = true
        return true
    }
}

/// Reply identity and a monotonic deadline both matter when a suspended Watch resumes.
struct WatchRecommendationRequest {
    let id = UUID().uuidString
    let carbs: Int
    let requiresID: Bool
    let deadline: TimeInterval

    func accepts(reply: String?, carbs current: Int, uptime: TimeInterval) -> Bool {
        current == carbs && uptime < deadline && (reply == id || (!requiresID && reply == nil))
    }
}
