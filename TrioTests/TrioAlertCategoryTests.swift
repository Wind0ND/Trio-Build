import Foundation
import LoopKit
import Testing

@testable import Trio

/// Pins the severity + immediacy mapping for every `TrioAlertCategory` case.
/// A re-bucketing of any case (or an added/removed case) fails these tables.
@Suite("Trio Alerts: TrioAlertCategory") struct TrioAlertCategoryTests {
    @Test("interruptionLevel maps each category to its severity tier", arguments: [
        // .critical
        (TrioAlertCategory.batteryEmpty, Alert.InterruptionLevel.critical),
        (.deliveryUncertain, .critical),
        (.glucoseUrgentLow, .critical),
        (.hardwareFault, .critical),
        (.notLooping, .critical),
        (.occlusion, .critical),
        (.reservoirEmpty, .critical),
        (.sensorFailure, .critical),
        // .timeSensitive
        (.batteryLow, .timeSensitive),
        (.bolusFailed, .timeSensitive),
        (.deviceExpired, .timeSensitive),
        (.glucoseDataStale, .timeSensitive),
        (.glucoseForecastedLow, .timeSensitive),
        (.glucoseHigh, .timeSensitive),
        (.glucoseLow, .timeSensitive),
        (.manualTempBasalActive, .timeSensitive),
        (.podShutdownImminent, .timeSensitive),
        (.reservoirLow, .timeSensitive),
        (.suspendTimeExpired, .timeSensitive),
        // .active
        (.algorithmError, .active),
        (.commsTransient, .active),
        (.deviceExpirationReminder, .active),
        (.manualBolusActive, .active),
        (.other("x"), .active)
    ]) func interruptionLevelMapping(category: TrioAlertCategory, expected: Alert.InterruptionLevel) {
        #expect(category.interruptionLevel == expected)
    }

    @Test("shouldFireImmediately is true for every category except commsTransient", arguments: [
        (TrioAlertCategory.algorithmError, true),
        (.batteryEmpty, true),
        (.batteryLow, true),
        (.bolusFailed, true),
        (.deliveryUncertain, true),
        (.deviceExpirationReminder, true),
        (.deviceExpired, true),
        (.glucoseDataStale, true),
        (.glucoseForecastedLow, true),
        (.glucoseHigh, true),
        (.glucoseLow, true),
        (.glucoseUrgentLow, true),
        (.hardwareFault, true),
        (.manualBolusActive, true),
        (.manualTempBasalActive, true),
        (.notLooping, true),
        (.occlusion, true),
        (.other("x"), true),
        (.podShutdownImminent, true),
        (.reservoirEmpty, true),
        (.reservoirLow, true),
        (.sensorFailure, true),
        (.suspendTimeExpired, true),
        (.commsTransient, false)
    ]) func shouldFireImmediatelyMapping(category: TrioAlertCategory, expected: Bool) {
        #expect(category.shouldFireImmediately == expected)
    }

    @Test("commsTransient is dwell-suppressed") func commsTransientDoesNotFireImmediately() {
        #expect(TrioAlertCategory.commsTransient.shouldFireImmediately == false)
    }

    @Test("only a confirmed active manual bolus uses the manual bolus alert", arguments: [
        (false as Bool?, true),
        (true as Bool?, false),
        (nil as Bool?, false)
    ]) func manualBolusClassification(automatic: Bool?, isManual: Bool) {
        let dose = DoseEntry(
            type: .bolus, startDate: Date(), value: 5, unit: .units,
            decisionId: nil, automatic: automatic, isMutable: true
        )
        let error = APSError.forActiveBolus(.inProgress(dose))
        let category = TrioAlertClassifier.categorize(error: error)
        #expect(category == (isManual ? .manualBolusActive : .hardwareFault))
        #expect(category.interruptionLevel == (isManual ? .active : .critical))
        #expect(TrioAlertClassifier.categorize(error: APSError.forActiveBolus(.canceling)) == .hardwareFault)
        #expect(TrioAlertClassifier.categorize(error: PumpManagerError.uncertainDelivery) == .deliveryUncertain)
    }
}
