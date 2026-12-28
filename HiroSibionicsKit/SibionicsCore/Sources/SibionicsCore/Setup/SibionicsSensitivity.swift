import Foundation

/// Where a sensor's sensitivity came from. The settings screen shows it next to
/// the value so a user can tell a decoded label from a model default and from a
/// value they entered themselves.
///
/// The spelling is persisted with ``SibionicsState``; it is part of the state
/// encoding and must not be renamed without a migration.
public enum SibionicsSensitivitySource: String, Codable, Equatable, Sendable {
    /// The four-digit token in the QR label's short code.
    case shortCode
    /// The separate probe code a SiBionics 2 label carries.
    case probeCode
    /// Neither code was available, so the value is the model's own fallback.
    case variantDefault
    /// The user overrode the value on the settings screen.
    case manual
}

/// Short-code and sensitivity rules, ported from `SibionicsSensitivity` in
/// `SibionicsProtocol.kt`.
public enum SibionicsSensitivity {
    public static let minSensitivity: Float = 0.8
    public static let maxSensitivity: Float = 2.5

    private static let defaultSensitivity: Float = 1.27

    public static func isSupported(_ value: Float) -> Bool {
        value.isFinite && (minSensitivity...maxSensitivity).contains(value)
    }

    public static func deriveShortCode(source: String?, fallback: String) -> String {
        let normalized = normalizeBleName(source)
        if normalized.count >= 8 {
            let prefix = String(normalized.prefix(8))
            if tryDecode(prefix) != nil { return prefix }
        }

        let shortName: String
        if normalized.count <= 11, normalized.hasPrefix("LT"), normalized.count >= 8 {
            shortName = String((normalized.suffix(4) + normalized).prefix(11))
        } else if (1...10).contains(normalized.count) {
            shortName = String(repeating: "0", count: 11 - normalized.count) + normalized
        } else if normalized.count >= 11 {
            shortName = String(normalized.prefix(11))
        } else {
            shortName = fallback
        }
        let candidate = String(shortName.prefix(8))
        return candidate.count == 8 ? candidate : fallback
    }

    public static func sensitivityFor(
        shortCode: String?,
        variant: SibionicsVariant,
        probeCode: String? = nil
    ) -> Float {
        if variant == .sibionics2, let probe = SibionicsProbeSensitivity.decode(probeCode) {
            return probe
        }
        if let decoded = tryDecode(shortCode) { return decoded }
        // The legacy library retries this variant token when QR initialization
        // rejects an otherwise valid sensor identity (notably V120 XPT codes).
        if let decoded = tryDecode(variant.fallbackShortCode) { return decoded }
        return defaultSensitivity
    }

    /// Whether a short code carries a decodable sensitivity token.
    ///
    /// A pairing path that never had a label, such as the BLE-name discovery,
    /// uses this to tell the user that `sensitivityFor` will fall back instead of
    /// pretending a reading from an arbitrary name was decoded.
    public static func decodes(_ shortCode: String?) -> Bool {
        tryDecode(shortCode) != nil
    }

    /// The provenance ``sensitivityFor`` would report for the same inputs.
    ///
    /// The probe code wins for SiBionics 2, then the short code, and anything
    /// else is the model default - including a variant fallback token, because
    /// that is not this sensor's own label.
    public static func source(
        shortCode: String?,
        variant: SibionicsVariant,
        probeCode: String? = nil
    ) -> SibionicsSensitivitySource {
        if variant == .sibionics2, SibionicsProbeSensitivity.decode(probeCode) != nil {
            return .probeCode
        }
        if tryDecode(shortCode) != nil { return .shortCode }
        return .variantDefault
    }

    /// The provenance of an already resolved value: the derived source when the
    /// value is the one the identity produces, ``SibionicsSensitivitySource/manual``
    /// otherwise (a value the user set, or a persisted one that disagrees with
    /// its label).
    public static func source(
        for value: Float,
        shortCode: String?,
        variant: SibionicsVariant,
        probeCode: String? = nil
    ) -> SibionicsSensitivitySource {
        let derived = sensitivityFor(
            shortCode: shortCode,
            variant: variant,
            probeCode: probeCode
        )
        guard value == derived else { return .manual }
        return source(shortCode: shortCode, variant: variant, probeCode: probeCode)
    }

    static func tryDecode(_ shortCode: String?) -> Float? {
        let token = String(normalizeBleName(shortCode).suffix(4))
        guard token.count == 4 else { return nil }
        if token.allSatisfy(isDecimalDigit) {
            guard let value = Float(token) else { return nil }
            let sensitivity = value / 1000
            return isSupported(sensitivity) ? sensitivity : nil
        }
        for base: Character in ["A", "P"] {
            if let digits = decodedDigits(token, base: base) {
                let value = Float(digits) / 100
                if isSupported(value) { return value }
            }
        }
        return nil
    }

    private static func decodedDigits(_ token: String, base: Character) -> Int? {
        let mapped = token.uppercased().map { character -> Character in
            switch character {
            case "K": return "I"
            case "I": return "!"
            default: return character
            }
        }
        guard mapped.count == 4 else { return nil }

        let codes = mapped.map { Int($0.unicodeScalars.first?.value ?? 0) }
        let baseValue = Int(base.unicodeScalars.first?.value ?? 65)
        let t0 = codes[0]
        let t1 = codes[1]
        let t2 = codes[2]
        let t3 = codes[3]

        let out3 = (baseValue - t3) + 57
        var w9 = (t3 - baseValue) + 48

        var w10: Int
        let out2: Int
        if t2 >= baseValue {
            let delta = t2 - baseValue
            w10 = delta + 48
            w9 = (9 - delta) + w9
            out2 = w9
        } else {
            let limit = t2 <= (w9 & 0xFF) ? 48 : 57
            w9 = (limit - t2) + w9
            w10 = t2
            out2 = w9
        }

        let out1: Int
        let w11: Int
        if t1 >= baseValue {
            let delta = t1 - baseValue
            w11 = delta + 48
            w10 = (9 - delta) + w10
            out1 = w10
        } else {
            w11 = t1
            w10 = ((t1 <= (w10 & 0xFF) ? 48 : 57) - t1) + w10
            out1 = w10
        }

        let out0: Int
        if t0 >= baseValue {
            out0 = (baseValue - t0) + 9 + w11
        } else {
            out0 = ((t0 <= (w11 & 0xFF) ? 48 : 57) - t0) + w11
        }

        let checksum = floorMod(out0 + out1 + out2 - 0x90, 10)
        guard out3 - 48 == checksum else { return nil }
        // Kotlin builds a String from the three characters and calls
        // `toIntOrNull`, which accepts a leading `+` (and `-`).
        let units = [out0, out1, out2].map { UInt16(truncatingIfNeeded: $0) }
        return decimalInt(units)
    }

    /// Kotlin `String.toIntOrNull()` on three UTF-16 units: optional leading
    /// sign, then ASCII digits.
    private static func decimalInt(_ units: [UInt16]) -> Int? {
        var index = 0
        var sign = 1
        if let first = units.first {
            if first == 0x2B {
                index = 1
            } else if first == 0x2D {
                sign = -1
                index = 1
            }
        }
        guard index < units.count else { return nil }

        var value = 0
        while index < units.count {
            let unit = units[index]
            guard (0x30...0x39).contains(unit) else { return nil }
            value = value * 10 + Int(unit - 0x30)
            index += 1
        }
        return sign * value
    }

    private static func floorMod(_ value: Int, _ other: Int) -> Int {
        let remainder = value % other
        return remainder < 0 ? remainder + other : remainder
    }

    // MARK: - Kotlin parity helpers

    private static func normalizeBleName(_ raw: String?) -> String {
        // The filter drops every non-letter/digit scalar, so the exact Kotlin
        // whitespace set cannot change the result.
        let separators = CharacterSet(charactersIn: "\u{1C}\u{1D}\u{1E}\u{1F}")
        let trimmed = (raw ?? "").trimmingCharacters(in: .whitespacesAndNewlines.union(separators))
        var output = String.UnicodeScalarView()
        for scalar in trimmed.uppercased().unicodeScalars
        where isLetter(scalar) || isDecimalDigit(scalar) {
            output.append(scalar)
        }
        return String(output)
    }

    private static func isLetter(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.properties.generalCategory {
        case .uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .modifierLetter, .otherLetter:
            return true
        default:
            return false
        }
    }

    /// Kotlin `Char::isDigit` (Unicode General Category Nd).
    private static func isDecimalDigit(_ scalar: Unicode.Scalar) -> Bool {
        scalar.properties.numericType == .decimal
    }

    private static func isDecimalDigit(_ character: Character) -> Bool {
        character.unicodeScalars.count == 1
            && character.unicodeScalars.first.map(isDecimalDigit) == true
    }
}
