import Foundation

protocol DayNightDisplayable {
    var displayName: String { get }
}

enum ActiveOption: String, CaseIterable, Codable, Identifiable, DayNightDisplayable {
    case always
    case day
    case night

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .always: return String(localized: "Day & Night")
        case .day: return String(localized: "Day only")
        case .night: return String(localized: "Night only")
        }
    }
}

struct TimeOfDay: Codable, Equatable, Hashable {
    var hour: Int
    var minute: Int

    init(hour: Int, minute: Int) {
        self.hour = max(0, min(23, hour))
        self.minute = max(0, min(59, minute))
    }

    var minutesSinceMidnight: Int { hour * 60 + minute }
}
