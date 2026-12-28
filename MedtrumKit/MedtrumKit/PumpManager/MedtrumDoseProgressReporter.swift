import Foundation
import LoopKit

class MedtrumDoseProgressReporter: DoseProgressTimerEstimator {
    override var progress: DoseProgress {
        // Time spent waiting for the command slot is not delivered insulin.
        // Keep the timer for UI updates, but show only progress reported by the patch.
        let confirmed = pumpManager.deliveryLock.withLock { dose.deliveredUnits }
        return DoseProgress(deliveredUnits: confirmed, percentComplete: dose.value > 0 ? min(1, confirmed / dose.value) : 0)
    }

    private let dose: UnfinalizedDose
    private let pumpManager: MedtrumPumpManager

    public init(pumpManager: MedtrumPumpManager, dose: UnfinalizedDose, reportingQueue: DispatchQueue) {
        self.pumpManager = pumpManager
        self.dose = dose

        super.init(reportingQueue: reportingQueue)
    }

    override func timerParameters() -> (delay: TimeInterval, repeating: TimeInterval) {
        let elapsed = max(0, Date().timeIntervalSince(dose.startDate))
        let timeBetweenPulses = TimeInterval.seconds(2)
        let remainder = elapsed.truncatingRemainder(dividingBy: timeBetweenPulses)
        let delayUntilNextPulse = max(0.05, timeBetweenPulses - remainder)

        return (delay: delayUntilNextPulse, repeating: timeBetweenPulses)
    }
}
