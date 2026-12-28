import Foundation
import LoopKit

enum BolusStatus {
    case noBolus
    case initiating
    case inProgress
    case canceling

    init(_ state: PumpManagerStatus.BolusState) {
        switch state {
        case .initiating: self = .initiating
        case .inProgress: self = .inProgress
        case .canceling: self = .canceling
        case .noBolus: self = .noBolus
        @unknown default: self = .initiating
        }
    }

    var progressTitle: String {
        switch self {
        case .canceling: return String(localized: "Cancel bolus")
        case .inProgress: return String(localized: "Bolusing")
        case .initiating: return String(localized: "Initiating…")
        case .noBolus: return ""
        }
    }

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
