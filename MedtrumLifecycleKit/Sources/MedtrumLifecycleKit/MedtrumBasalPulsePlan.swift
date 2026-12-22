import Foundation

public enum MedtrumBasalPulseError: LocalizedError {
    case alarmUnavailable
    case cannotRepresent
    public var errorDescription: String? {
        switch self {
        case .alarmUnavailable: return String(localized: "System alarm protection is unavailable for this temporary delivery.")
        case .cannotRepresent: return String(localized: "SMB plan cannot be represented within the saved basal limit")
        }
    }
}

/// Transport plan only. The native dosing algorithm supplies the insulin budget.
public struct MedtrumBasalPulsePlan: Codable, Equatable {
    public static func permitsProtectiveInterruption(rate: Double, duration: TimeInterval,
                                                     scheduledRate: Double, pulseRate: Double) -> Bool {
        guard rate.isFinite, duration.isFinite, scheduledRate.isFinite, pulseRate.isFinite,
              rate >= 0, duration >= 0 else { return false }
        return duration == 0 || rate <= min(scheduledRate, pulseRate)
    }
    public let requestedUnits: Double
    public let rate: Double
    public let minutes: Int
    public let companionRate: Double
    public let companionMinutes: Int
    public var companionEnd: Date?
    public var extraUnits: Double { (rate - companionRate) * Double(minutes) / 60 }

    public static func make(units: Double, companionRate: Double, companionMinutes: Int,
                            supportedRates: [Double], maximumRate: Double) -> Self? {
        guard units.isFinite, units > 0, companionRate.isFinite, companionRate >= 0,
              (0 ... 120).contains(companionMinutes), maximumRate.isFinite,
              maximumRate > companionRate, maximumRate <= 30 else { return nil }
        let rates = supportedRates.filter { $0.isFinite && $0 >= 0 && $0 <= maximumRate }.sorted()
        let tolerance = 0.000000001
        guard let hardwareCompanion = rates.last(where: { $0 <= companionRate + tolerance }) else { return nil }
        for minutes in MedtrumShortTempBasal.supportedMinutes {
            guard companionMinutes == 0 || minutes < companionMinutes else { continue }
            let required = hardwareCompanion + units * 60 / Double(minutes)
            guard required.isFinite, required <= maximumRate + tolerance else { continue }
            // A rate-table entry may have a binary rounding tail. Never exceed the insulin budget.
            guard let rate = rates.last(where: {
                $0 <= required + tolerance &&
                    ($0 - hardwareCompanion) * Double(minutes) / 60 <= units + tolerance
            }), rate > hardwareCompanion else { continue }
            return Self(requestedUnits: units, rate: rate, minutes: minutes,
                        companionRate: hardwareCompanion, companionMinutes: companionMinutes)
        }
        return nil
    }
}
