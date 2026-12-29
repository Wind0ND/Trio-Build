import Foundation

public enum PrivacyPreference {
    public static let changed = Notification.Name("com.trio.privacy.changed")
    public static let displayKey = "privacy.waveform.enabled"
    public static let alertsKey = "privacy.alerts.enabled"
    public static let boundariesKey = "privacy.color.boundaries"
    public static let coverKey = "privacy.cover.thumbnail"
    public static let biometricsKey = "privacy.lock.biometrics"
    public static let patternTraceKey = "privacy.lock.patternTrace"
    public static let paletteKey = "privacy.display.palette"
    public static let saturationKey = "privacy.display.saturation"
    public static let brightnessKey = "privacy.display.brightness"
    public static let meterStyleKey = "privacy.display.meterStyle"
    public static let colorModeKey = "privacy.display.colorMode"
    public static let showBaselineKey = "privacy.display.showBaseline"
    public static let coverModeKey = "privacy.cover.mode"
    public static let coverPresetKey = "privacy.cover.preset"
    public static let coverSeedKey = "privacy.cover.seed"
    public static let coverBrightnessKey = "privacy.cover.brightness"

    public static let saturationRange: ClosedRange<Double> = 0.30 ... 1.00
    public static let brightnessRange: ClosedRange<Double> = 0.45 ... 1.00
    public static let coverBrightnessRange: ClosedRange<Double> = 0.35 ... 1.00

    public static func clampedSaturation(_ value: Double) -> Double {
        guard value.isFinite else { return PrivacyPalettePreset.quiet.recommendedTuning.saturation }
        return min(saturationRange.upperBound, max(saturationRange.lowerBound, value))
    }

    public static func clampedBrightness(_ value: Double) -> Double {
        guard value.isFinite else { return PrivacyPalettePreset.quiet.recommendedTuning.brightness }
        return min(brightnessRange.upperBound, max(brightnessRange.lowerBound, value))
    }

    public static func clampedCoverBrightness(_ value: Double) -> Double {
        guard value.isFinite else { return 1.0 }
        return min(coverBrightnessRange.upperBound, max(coverBrightnessRange.lowerBound, value))
    }

    public static func storedSaturation(in defaults: UserDefaults = .standard) -> Double? {
        guard defaults.object(forKey: saturationKey) != nil else { return nil }
        return clampedSaturation(defaults.double(forKey: saturationKey))
    }

    public static func storedBrightness(in defaults: UserDefaults = .standard) -> Double? {
        guard defaults.object(forKey: brightnessKey) != nil else { return nil }
        return clampedBrightness(defaults.double(forKey: brightnessKey))
    }

    public static func storedCoverBrightness(in defaults: UserDefaults = .standard) -> Double {
        guard defaults.object(forKey: coverBrightnessKey) != nil else { return 1.0 }
        return clampedCoverBrightness(defaults.double(forKey: coverBrightnessKey))
    }

    public static var displayEnabled: Bool { UserDefaults.standard.bool(forKey: displayKey) }
    public static var alertsEnabled: Bool { UserDefaults.standard.bool(forKey: alertsKey) }
    public static var showBaseline: Bool {
        guard UserDefaults.standard.object(forKey: showBaselineKey) != nil else { return true }
        return UserDefaults.standard.bool(forKey: showBaselineKey)
    }

    public static func notifyChanged() {
        NotificationCenter.default.post(name: changed, object: nil)
    }

    public static func record(stage: String, outcome: String) {
        NotificationCenter.default.post(
            name: Notification.Name("com.trio.diagnostics.event"), object: nil,
            userInfo: ["schema": 1, "feature": "privacy", "stage": stage, "outcome": outcome]
        )
    }
}

public struct PrivacyColor: Codable, Hashable, Sendable {
    public let red: Double
    public let green: Double
    public let blue: Double

    public init(hex: UInt32) {
        red = Double((hex >> 16) & 255) / 255
        green = Double((hex >> 8) & 255) / 255
        blue = Double(hex & 255) / 255
    }

    private init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    public var hexValue: UInt32 {
        let r = UInt32(min(255, max(0, (red * 255).rounded())))
        let g = UInt32(min(255, max(0, (green * 255).rounded())))
        let b = UInt32(min(255, max(0, (blue * 255).rounded())))
        return (r << 16) | (g << 8) | b
    }

    /// Cool-low to warm-high seven-band alarm palette (<3 purple, 3-4 blue, 4-5 cyan, 5-6 green, 6-7 yellow, 7-8 orange, >=8 red).
    public static let palette: [Self] = [0x7C3AED, 0x3B82F6, 0x06B6D4, 0x22C55E, 0xEAB308, 0xF97316, 0xEF4444]
        .map(Self.init(hex:))
    // Public activity presentation uses its own quieter default palette; alarm accents stay distinct.
    public static let displayPalette = PrivacyPalettePreset.quiet.colors
    public static let unknown = Self(hex: 0x9CA3AF)

    public func blended(with other: Self, amount: Double) -> Self {
        let amount = min(1, max(0, amount))
        return Self(
            red: red + (other.red - red) * amount,
            green: green + (other.green - green) * amount,
            blue: blue + (other.blue - blue) * amount
        )
    }

    /// Preserves hue while applying absolute HSB saturation and brightness within safe readability bounds.
    public func tuned(saturation: Double, brightness: Double) -> Self {
        let maxC = max(red, green, blue)
        let minC = min(red, green, blue)
        let delta = maxC - minC
        var hue: Double = 0
        if delta > 1e-6 {
            if maxC == red {
                hue = ((green - blue) / delta).truncatingRemainder(dividingBy: 6)
                if hue < 0 { hue += 6 }
            } else if maxC == green {
                hue = (blue - red) / delta + 2
            } else {
                hue = (red - green) / delta + 4
            }
            hue /= 6
        }
        let s = PrivacyPreference.clampedSaturation(saturation)
        let v = PrivacyPreference.clampedBrightness(brightness)
        let c = v * s
        let h6 = hue * 6
        let x = c * (1 - abs(h6.truncatingRemainder(dividingBy: 2) - 1))
        let m = v - c
        let (r1, g1, b1): (Double, Double, Double)
        switch h6 {
        case 0 ..< 1: (r1, g1, b1) = (c, x, 0)
        case 1 ..< 2: (r1, g1, b1) = (x, c, 0)
        case 2 ..< 3: (r1, g1, b1) = (0, c, x)
        case 3 ..< 4: (r1, g1, b1) = (0, x, c)
        case 4 ..< 5: (r1, g1, b1) = (x, 0, c)
        default:      (r1, g1, b1) = (c, 0, x)
        }
        return Self(
            red: min(1, max(0, r1 + m)),
            green: min(1, max(0, g1 + m)),
            blue: min(1, max(0, b1 + m))
        )
    }
}

public struct PrivacyPalette: Sendable {
    public static let defaultBoundaries: [Double] = [3, 4, 5, 6, 7, 8]
    public let boundaries: [Double]
    public let preset: PrivacyPalettePreset
    public let saturation: Double?
    public let brightness: Double?

    public init(
        boundaries: [Double] = defaultBoundaries,
        preset: PrivacyPalettePreset = .quiet,
        saturation: Double? = nil,
        brightness: Double? = nil
    ) {
        self.boundaries = Self.isValid(boundaries) ? boundaries : Self.defaultBoundaries
        self.preset = preset
        self.saturation = saturation.map(PrivacyPreference.clampedSaturation)
        self.brightness = brightness.map(PrivacyPreference.clampedBrightness)
    }

    public var resolvedColors: [PrivacyColor] {
        guard saturation != nil || brightness != nil else { return preset.colors }
        let base = preset.recommendedTuning
        let s = saturation ?? base.saturation
        let b = brightness ?? base.brightness
        return PrivacyPalettePreset.clarity.colors.map { $0.tuned(saturation: s, brightness: b) }
    }

    public static func isValid(_ values: [Double]) -> Bool {
        values.count == 6 && values.allSatisfy { $0.isFinite && (1 ... 30).contains($0) }
            && zip(values, values.dropFirst()).allSatisfy { pair in pair.1 - pair.0 >= 0.5 }
    }

    public static func stored(in defaults: UserDefaults = .standard) -> Self {
        Self(
            boundaries: defaults.array(forKey: PrivacyPreference.boundariesKey) as? [Double] ?? defaultBoundaries,
            preset: PrivacyPalettePreset.resolved(rawValue: defaults.string(forKey: PrivacyPreference.paletteKey)),
            saturation: PrivacyPreference.storedSaturation(in: defaults),
            brightness: PrivacyPreference.storedBrightness(in: defaults)
        )
    }

    public func color(mgDL: Double?) -> PrivacyColor {
        guard let mgDL, mgDL.isFinite, mgDL > 0 else { return .unknown }
        let value = mgDL / 18
        let colors = resolvedColors
        let halfWidth = 0.12
        for (index, boundary) in boundaries.enumerated() {
            if abs(value - boundary) < halfWidth {
                return colors[index].blended(
                    with: colors[index + 1],
                    amount: (value - boundary + halfWidth) / (2 * halfWidth)
                )
            }
            if value < boundary { return colors[index] }
        }
        return colors[6]
    }

    /// Hard-cut pure band color without boundary blending, so adjacent band jumps stay unmistakable.
    public func bandColor(mgDL: Double?) -> PrivacyColor {
        guard let mgDL, mgDL.isFinite, mgDL > 0 else { return .unknown }
        let value = mgDL / 18.0
        let colors = resolvedColors
        for (index, boundary) in boundaries.enumerated() {
            if value < boundary { return colors[index] }
        }
        return colors[6]
    }

    /// Position within the current glucose threshold band, mapped linearly to 0.18...1.00
    /// so exact lower-boundary values (e.g. 5.0 mmol/L) stay clearly visible and distinct from 5.1.
    public func bandFraction(mgDL: Double?) -> Double? {
        guard let mgDL, mgDL.isFinite, mgDL > 0 else { return nil }
        let value = mgDL / 18.0
        let lo: Double
        let hi: Double
        if value < boundaries[0] {
            lo = boundaries[0] - 1.0
            hi = boundaries[0]
        } else if value >= boundaries[boundaries.count - 1] {
            lo = boundaries[boundaries.count - 1]
            hi = lo + 4.0
        } else {
            var lower = boundaries[0]
            var upper = boundaries[1]
            for index in 0 ..< (boundaries.count - 1) {
                if value < boundaries[index + 1] {
                    lower = boundaries[index]
                    upper = boundaries[index + 1]
                    break
                }
            }
            lo = lower
            hi = upper
        }
        let span = max(0.1, hi - lo)
        let pct = min(1.0, max(0.0, (value - lo) / span))
        return 0.18 + 0.82 * pct
    }
}

public struct PrivacyReading: Sendable {
    public let mgDL: Double
    public let date: Date

    public init(mgDL: Double, date: Date) {
        self.mgDL = mgDL
        self.date = date
    }
}

public struct PrivacyActivityState: Codable, Hashable, Sendable {
    public static let compactSlotCount = 6
    public static let wideSlotCount = 14
    public static let heightFloorMmolL = 2.5
    public static let heightCeilingMmolL = 11.5
    public static let progressFloorMmolL = 3.0
    public static let progressCeilingMmolL = 10.0

    public static func normalizedHeight(mgDL: Double) -> Double {
        let mmol = mgDL / 18.0
        return min(1, max(0.12, (mmol - heightFloorMmolL) / (heightCeilingMmolL - heightFloorMmolL)))
    }

    public static func normalizedProgress(mgDL: Double) -> Double {
        let mmol = mgDL / 18.0
        return min(0.96, max(0.04, (mmol - progressFloorMmolL) / (progressCeilingMmolL - progressFloorMmolL)))
    }

    public static let referenceBaselineFraction: Double = normalizedHeight(mgDL: 5.0 * 18.0)

    public let heights: [Double?]
    public let color: PrivacyColor
    public let measuredAt: Date?
    public let recoveredAt: Date?
    public private(set) var cover: Data?
    // Optional strings/flags keep old snapshots decodable and unknown future values harmless.
    public private(set) var meterStyle: String?
    public let wideHeights: [Double?]?
    public let wideHexColors: [UInt32?]?
    public let progressFraction: Double?
    public private(set) var colorMode: String?
    public private(set) var showBaseline: Bool?
    public private(set) var coverPreset: String?
    public private(set) var palettePreset: String?
    public private(set) var tunedSaturationPct: Int?
    public private(set) var tunedBrightnessPct: Int?
    public private(set) var coverBrightnessPct: Int?

    public init(
        readings: [PrivacyReading],
        now: Date,
        palette: PrivacyPalette = .init(),
        cover: Data? = nil,
        recoveredAt: Date? = nil,
        meterStyle: PrivacyMeterStyle = .bars,
        colorMode: PrivacyColorMode = .perPoint,
        showBaseline: Bool = true,
        coverPreset: PrivacyCoverPreset? = nil,
        coverBrightness: Double = 1.0
    ) {
        self.meterStyle = meterStyle == .bars ? nil : meterStyle.rawValue
        self.colorMode = colorMode == .perPoint ? nil : colorMode.rawValue
        self.showBaseline = showBaseline ? nil : false
        self.coverPreset = coverPreset.flatMap { $0 == .vinylDark ? nil : $0.rawValue }
        self.palettePreset = palette.preset == .quiet ? nil : palette.preset.rawValue
        self.tunedSaturationPct = palette.saturation.map { Int(($0 * 100).rounded()) }
        self.tunedBrightnessPct = palette.brightness.map { Int(($0 * 100).rounded()) }
        let coverPct = Int((PrivacyPreference.clampedCoverBrightness(coverBrightness) * 100).rounded())
        self.coverBrightnessPct = coverPct >= 100 ? nil : coverPct
        // A future or invalid reading cannot become the color/freshness anchor.
        let valid = readings.filter { $0.mgDL.isFinite && $0.mgDL > 0 && $0.mgDL <= 1000 && $0.date <= now }
            .sorted { $0.date > $1.date }
        measuredAt = valid.first?.date
        // Only a validated current-grid receipt may extend presentation. Arbitrary old history is not freshened.
        if let recoveredAt, let measuredAt, recoveredAt >= measuredAt, recoveredAt <= now,
           recoveredAt.timeIntervalSince(measuredAt) <= 300 {
            self.recoveredAt = recoveredAt
        } else {
            self.recoveredAt = nil
        }
        let usesBandScale = meterStyle == .bandBars
        color = usesBandScale ? palette.bandColor(mgDL: valid.first?.mgDL) : palette.color(mgDL: valid.first?.mgDL)
        self.cover = cover.flatMap { $0.count <= 1200 ? $0 : nil }
        guard let latest = valid.first else {
            heights = Array(repeating: nil, count: Self.compactSlotCount)
            wideHeights = Array(repeating: nil, count: Self.wideSlotCount)
            wideHexColors = Array(repeating: nil, count: Self.wideSlotCount)
            progressFraction = nil
            return
        }
        progressFraction = Self.normalizedProgress(mgDL: latest.mgDL)
        // Keep five-minute gaps visible rather than packing old readings together.
        var computedHeights: [Double?] = []
        var computedColors: [UInt32?] = []
        computedHeights.reserveCapacity(Self.wideSlotCount)
        computedColors.reserveCapacity(Self.wideSlotCount)
        for slot in (0 ..< Self.wideSlotCount).reversed() {
            let target = latest.date.addingTimeInterval(-Double(slot) * 300)
            let sample = valid.min { abs($0.date.timeIntervalSince(target)) < abs($1.date.timeIntervalSince(target)) }
            if let sample, abs(sample.date.timeIntervalSince(target)) < 150 {
                if usesBandScale {
                    computedHeights.append(palette.bandFraction(mgDL: sample.mgDL))
                    computedColors.append(palette.bandColor(mgDL: sample.mgDL).hexValue)
                } else {
                    computedHeights.append(Self.normalizedHeight(mgDL: sample.mgDL))
                    computedColors.append(palette.color(mgDL: sample.mgDL).hexValue)
                }
            } else {
                computedHeights.append(nil)
                computedColors.append(nil)
            }
        }
        wideHeights = computedHeights
        wideHexColors = computedColors
        heights = Array(computedHeights.suffix(Self.compactSlotCount))
    }

    // Five-minute readings get one minute of presentation grace; this never refreshes measurement age.
    public var staleDate: Date { (recoveredAt ?? measuredAt)?.addingTimeInterval(360) ?? .distantPast }
    public func isStale(at now: Date) -> Bool { now >= staleDate }

    public var resolvedMeterStyle: PrivacyMeterStyle { PrivacyMeterStyle.resolved(rawValue: meterStyle) }
    public var resolvedColorMode: PrivacyColorMode { PrivacyColorMode.resolved(rawValue: colorMode) }
    public var resolvedShowBaseline: Bool { showBaseline ?? true }
    public var resolvedCoverPreset: PrivacyCoverPreset { PrivacyCoverPreset.resolved(rawValue: coverPreset) }
    public var resolvedPalettePreset: PrivacyPalettePreset { PrivacyPalettePreset.resolved(rawValue: palettePreset) }
    public var resolvedPaletteColors: [PrivacyColor] {
        let sat = tunedSaturationPct.map { Double($0) / 100.0 }
        let bri = tunedBrightnessPct.map { Double($0) / 100.0 }
        return PrivacyPalette(preset: resolvedPalettePreset, saturation: sat, brightness: bri).resolvedColors
    }
    public var resolvedCoverBrightness: Double {
        guard let coverBrightnessPct else { return 1.0 }
        return PrivacyPreference.clampedCoverBrightness(Double(coverBrightnessPct) / 100.0)
    }

    public var waveformHeights: [Double?] { heights }
    public var wideWaveformHeights: [Double?] {
        if let wideHeights, !wideHeights.isEmpty { return wideHeights }
        return heights
    }

    public func slotColor(at index: Int, wide: Bool) -> PrivacyColor {
        guard resolvedColorMode == .perPoint, let wideHexColors, !wideHexColors.isEmpty else {
            return color
        }
        let targetCount = wide ? wideWaveformHeights.count : heights.count
        let offset = max(0, wideHexColors.count - targetCount)
        let colorIndex = offset + index
        guard wideHexColors.indices.contains(colorIndex), let hex = wideHexColors[colorIndex] else {
            return color
        }
        return PrivacyColor(hex: hex)
    }

    public func replacingCover(_ cover: Data?) -> Self {
        var copy = self
        copy.cover = cover.flatMap { $0.count <= 1200 ? $0 : nil }
        return copy
    }

    public func replacingCoverPreset(_ preset: PrivacyCoverPreset?) -> Self {
        var copy = self
        copy.coverPreset = preset.flatMap { $0 == .vinylDark ? nil : $0.rawValue }
        return copy
    }

    public func replacingCoverBrightness(_ brightness: Double) -> Self {
        var copy = self
        let pct = Int((PrivacyPreference.clampedCoverBrightness(brightness) * 100).rounded())
        copy.coverBrightnessPct = pct >= 100 ? nil : pct
        return copy
    }

    public func replacingMeterStyle(_ style: PrivacyMeterStyle) -> Self {
        var copy = self
        copy.meterStyle = style == .bars ? nil : style.rawValue
        return copy
    }

    public func replacingAppearance(
        meterStyle: PrivacyMeterStyle,
        colorMode: PrivacyColorMode,
        showBaseline: Bool,
        palettePreset: PrivacyPalettePreset? = nil,
        tunedSaturation: Double? = nil,
        tunedBrightness: Double? = nil
    ) -> Self {
        var copy = self
        copy.meterStyle = meterStyle == .bars ? nil : meterStyle.rawValue
        copy.colorMode = colorMode == .perPoint ? nil : colorMode.rawValue
        copy.showBaseline = showBaseline ? nil : false
        if let palettePreset {
            copy.palettePreset = palettePreset == .quiet ? nil : palettePreset.rawValue
            copy.tunedSaturationPct = tunedSaturation.map { Int((PrivacyPreference.clampedSaturation($0) * 100).rounded()) }
            copy.tunedBrightnessPct = tunedBrightness.map { Int((PrivacyPreference.clampedBrightness($0) * 100).rounded()) }
        }
        return copy
    }
}

public enum PrivacyGlucoseAlarm: String, CaseIterable, Sendable {
    case urgentLow, low, forecastedLow, high, carbsRequired, rapidRise, rapidFall

    public init?(identifier: String) {
        let parts = identifier.split(separator: ".")
        guard parts.count >= 2, parts[0] == "glucose" else { return nil }
        switch parts[1] {
        case "risingFast": self = .rapidRise
        case "fallingFast": self = .rapidFall
        case "mealRise": self = .high // Keep archived Build 63 notifications redacted.
        default:
            guard let value = Self(rawValue: String(parts[1])) else { return nil }
            self = value
        }
    }

    public var color: PrivacyColor {
        switch self {
        case .urgentLow: return PrivacyColor.palette[0]
        case .low, .forecastedLow, .carbsRequired, .rapidFall: return PrivacyColor.palette[1]
        case .high, .rapidRise: return PrivacyColor.palette[6]
        }
    }
}

public enum PrivacyText {
    public static var attention: String { String(localized: "Attention", bundle: .module) }
}
