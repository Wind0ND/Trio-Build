import Foundation

public enum SibionicsVariant: String, CaseIterable, Codable, Sendable {
    case eu, hematonix, chinese, sibionics2, gs3
}

/// Opt-in local wear window, not a sensor lifetime command or hardware claim.
public enum SibionicsGS1WearExtension {
    public static let enabledKey = "hiroSibionicsGS1WearExtensionEnabled"

    public static func isEnabled(in defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: enabledKey)
    }

    public static func applies(to variant: SibionicsVariant) -> Bool {
        variant == .eu || variant == .hematonix || variant == .chinese
    }

    public static func lifetime(for variant: SibionicsVariant, enabled: Bool) -> TimeInterval {
        applies(to: variant) && !enabled ? variant.officialLifetime : variant.expectedLifetime
    }

    public static func nextWearDeadline(variant: SibionicsVariant, start: Date?, enabled: Bool, now: Date) -> Date? {
        guard applies(to: variant), let start else { return nil }
        let deadline = start.addingTimeInterval(lifetime(for: variant, enabled: enabled))
        return deadline > now ? deadline : nil
    }

    public static func permitsPublication(variant: SibionicsVariant, start: Date?, enabled: Bool,
                                         eventTime: Date, now: Date, maximumAge: TimeInterval) -> Bool {
        guard SibionicsSessionPolicy.isPublishableTimestamp(eventTime, now: now, maximumAge: maximumAge) else { return false }
        // Other models retain their existing publication policy; their reset
        // and session windows are not controlled by the GS1 switch.
        guard applies(to: variant), let start else { return true }
        return now.timeIntervalSince(start) < lifetime(for: variant, enabled: enabled)
    }
}

public extension SibionicsVariant {
    private static let day: TimeInterval = 24 * 60 * 60
    private static let defaultLifetime: TimeInterval = 14 * day
    private static let extendedLifetime: TimeInterval = 572 * 60 * 60 - 19 * 60
    private static let sibionics2OfficialLifetime: TimeInterval = 22 * day
    private static let sibionics2ExpectedLifetime: TimeInterval = 23 * day
    private static let gs3ExpectedLifetime: TimeInterval = defaultLifetime + 36 * 60 * 60

    /// This legacy AA55/V120 port does not implement GS3 V2/V3 authentication.
    static var supportedVariants: [SibionicsVariant] { [.eu, .hematonix, .chinese, .sibionics2] }

    var isSupportedByHiro: Bool { Self.supportedVariants.contains(self) }

    var displayName: String {
        switch self {
        case .eu: return "Sibionics GS1 EU"
        case .hematonix: return "Hematonix"
        case .chinese: return "Sibionics GS1 CN"
        case .sibionics2: return "Sibionics 2"
        case .gs3: return "Sibionics GS3 (unsupported legacy protocol)"
        }
    }

    var appID: String {
        switch self {
        case .eu: return "com.sisensing.sijoy"
        case .hematonix: return "com.sisensing.rusibionics"
        case .chinese: return "com.sisensing.sisensingcgm"
        case .sibionics2: return "com.sisensing.eco"
        case .gs3: return "com.sisensing.gs3"
        }
    }

    var registrationKeyHex: String {
        switch self {
        case .eu:
            return "56CE249349040C94F8B4B2375A8752D5CBE7A17814B502D9132489C0BFDFC99F0CAC670E8CBB085AF1C780B3D282E3"
        case .hematonix:
            return "60B05FEB7C0A148DEED2B3375A8754D9D0E6A5751BCE02D9132489C0BFDFC99F0CAC670E8DA7115CEACF87B7DE8FD4612E1B7638C2"
        case .chinese:
            return "4E8E1CAF43051F97EEC9C1475A8752D5C387D17A65B002D9132489C0BFDFC99F0CAC670E8CBB1150E6D581B7D08FC03404052C57AD58"
        case .sibionics2:
            return "068449FA5C1B1F97EEC9C1475A8752D5C387D17A65B002D9132489C0BFDFC99F0CAC670E9AB10D62FDE0B2B1E7"
        case .gs3:
            return "46C04E9267430C94F8B4B2375A8752D5CBE7A17814B502D9132489C0BFDFC99F0CAC670E98A1510AEA9186FAC6"
        }
    }

    var fallbackShortCode: String {
        switch self {
        case .eu: return "YMWD016F"
        case .hematonix: return "YEZ1450H"
        case .chinese: return "GEPD802J"
        case .sibionics2: return "0316015A"
        case .gs3: return "YEZ1450H"
        }
    }

    var prefersChineseProbe: Bool {
        self == .chinese
    }

    var usesV116A: Bool {
        self == .eu || self == .hematonix || self == .sibionics2
    }

    var officialLifetime: TimeInterval {
        switch self {
        case .sibionics2: return Self.sibionics2OfficialLifetime
        default: return Self.defaultLifetime
        }
    }

    var expectedLifetime: TimeInterval {
        switch self {
        case .sibionics2: return Self.sibionics2ExpectedLifetime
        case .gs3: return Self.gs3ExpectedLifetime
        default: return Self.extendedLifetime
        }
    }

    var isHardwareVerified: Bool {
        false
    }

    static func fromID(_ raw: String?) -> SibionicsVariant {
        let normalized = raw?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        return SibionicsVariant.allCases.first { $0.rawValue == normalized } ?? .eu
    }
}
