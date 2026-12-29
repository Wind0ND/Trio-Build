import Foundation

public enum PrivacyPalettePreset: String, CaseIterable, Identifiable, Sendable {
    case quiet, clarity, pastel, cinema
    public var id: String { rawValue }

    /// Seven ordered spectrum bands: <3 purple, 3-4 blue, 4-5 cyan, 5-6 green, 6-7 yellow, 7-8 orange, >=8 red.
    public var colors: [PrivacyColor] {
        let values: [UInt32]
        switch self {
        case .quiet:   values = [0x936EC2, 0x5282CC, 0x3AA6AA, 0x4EA36D, 0xCCA94A, 0xD17E43, 0xCC5858]
        case .clarity: values = [0xA855F7, 0x3B82F6, 0x06B6D4, 0x22C55E, 0xEAB308, 0xF97316, 0xEF4444]
        case .pastel:  values = [0xC084FC, 0x60A5FA, 0x22D3EE, 0x4ADE80, 0xFACC15, 0xFB923C, 0xF87171]
        case .cinema:  values = [0x7E649B, 0x516E9E, 0x468086, 0x528264, 0xA69452, 0xA86E48, 0xA35256]
        }
        return values.map(PrivacyColor.init(hex:))
    }

    /// Recommended (saturation, brightness) slider starting points for each preset.
    public var recommendedTuning: (saturation: Double, brightness: Double) {
        switch self {
        case .quiet:   return (0.62, 0.80)
        case .clarity: return (0.95, 0.95)
        case .pastel:  return (0.55, 0.98)
        case .cinema:  return (0.42, 0.64)
        }
    }

    public static func resolved(rawValue: String?) -> Self {
        rawValue.flatMap(Self.init(rawValue:)) ?? .quiet
    }

    public static func stored(in defaults: UserDefaults = .standard) -> Self {
        resolved(rawValue: defaults.string(forKey: PrivacyPreference.paletteKey))
    }
}

public enum PrivacyMeterStyle: String, CaseIterable, Identifiable, Sendable {
    case bars, bandBars, wave, dots
    public var id: String { rawValue }

    public static func resolved(rawValue: String?) -> Self {
        rawValue.flatMap(Self.init(rawValue:)) ?? .bars
    }

    public static func stored(in defaults: UserDefaults = .standard) -> Self {
        resolved(rawValue: defaults.string(forKey: PrivacyPreference.meterStyleKey))
    }
}

public enum PrivacyColorMode: String, CaseIterable, Identifiable, Sendable {
    case perPoint, monochrome
    public var id: String { rawValue }

    public static func resolved(rawValue: String?) -> Self {
        rawValue.flatMap(Self.init(rawValue:)) ?? .perPoint
    }

    public static func stored(in defaults: UserDefaults = .standard) -> Self {
        resolved(rawValue: defaults.string(forKey: PrivacyPreference.colorModeKey))
    }
}

public enum PrivacyCoverPreset: String, CaseIterable, Identifiable, Sendable {
    // 8 matte dark low-key covers
    case vinylDark, duskDark, mistDark, oceanDark, monolithDark, cassetteDark, moonDark, frostDark
    // 8 vivid classic covers
    case vinylVivid, sunsetVivid, auroraVivid, oceanVivid, bauhausVivid, cassetteVivid, moonVivid, frostVivid

    public var id: String { rawValue }

    public static let darkCases: [Self] = [
        .vinylDark, .duskDark, .mistDark, .oceanDark, .monolithDark, .cassetteDark, .moonDark, .frostDark
    ]

    public static let vividCases: [Self] = [
        .vinylVivid, .sunsetVivid, .auroraVivid, .oceanVivid, .bauhausVivid, .cassetteVivid, .moonVivid, .frostVivid
    ]

    public var isDark: Bool {
        switch self {
        case .vinylDark, .duskDark, .mistDark, .oceanDark, .monolithDark, .cassetteDark, .moonDark, .frostDark:
            return true
        case .vinylVivid, .sunsetVivid, .auroraVivid, .oceanVivid, .bauhausVivid, .cassetteVivid, .moonVivid, .frostVivid:
            return false
        }
    }

    public static func resolved(rawValue: String?) -> Self {
        rawValue.flatMap(Self.init(rawValue:)) ?? .vinylDark
    }
}

public enum PrivacyCoverMode: String, CaseIterable, Identifiable, Sendable {
    case preset, randomDark, randomAll, photo
    public var id: String { rawValue }

    public static func resolved(rawValue: String?) -> Self {
        rawValue.flatMap(Self.init(rawValue:)) ?? .preset
    }

    public static func stored(in defaults: UserDefaults = .standard) -> Self {
        if let raw = defaults.string(forKey: PrivacyPreference.coverModeKey) {
            return resolved(rawValue: raw)
        }
        // Preserve an existing custom photo from earlier builds when upgrading.
        if let data = defaults.data(forKey: PrivacyPreference.coverKey), data.count <= 1200 {
            return .photo
        }
        return .preset
    }

    public static func storedPreset(in defaults: UserDefaults = .standard) -> PrivacyCoverPreset {
        PrivacyCoverPreset.resolved(rawValue: defaults.string(forKey: PrivacyPreference.coverPresetKey))
    }

    public static func resolvedPreset(mode: Self, selected: PrivacyCoverPreset, seed: Int) -> PrivacyCoverPreset? {
        let index = seed == Int.min ? 0 : abs(seed)
        switch mode {
        case .preset: return selected
        case .randomDark: return PrivacyCoverPreset.darkCases[index % PrivacyCoverPreset.darkCases.count]
        case .randomAll: return PrivacyCoverPreset.allCases[index % PrivacyCoverPreset.allCases.count]
        case .photo: return nil
        }
    }
}
