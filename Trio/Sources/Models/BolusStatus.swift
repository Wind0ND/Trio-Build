import Foundation
import LoopKit

enum BolusStatus {
    case noBolus
    case initiating
    case inProgress

    // The pump may start before the first progress report, or finish before
    // the command's completion handler publishes its initial zero.
    var isActive: Bool { self != .noBolus }

    func fraction(_ value: Decimal?) -> Decimal? {
        guard self == .inProgress, let value, (0 ... 1).contains(value) else { return nil }
        return value
    }

    // A historical entry can be from the preceding bolus.
    func currentTotal(_ state: PumpManagerStatus.BolusState?) -> Decimal? {
        guard self == .inProgress, case let .inProgress(dose)? = state, dose.programmedUnits.isFinite,
              dose.programmedUnits > 0 else { return nil }
        return Decimal(dose.programmedUnits)
    }
}
