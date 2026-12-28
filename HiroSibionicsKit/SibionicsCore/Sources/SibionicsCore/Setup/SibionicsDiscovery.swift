import Foundation

/// Advertised-name and address matching for the scan, ported from
/// `SibionicsBleManager.kt` (`matchDeviceName`, `matchesBleNameAlias`,
/// `matchesQrShortName`), `SibionicsConstants.kt` (`normalizeBleName`,
/// `normalizeBleAddress`, `matchesId`, `stripManagedPrefix`,
/// `canonicalSensorId`, `isSibionics2TransmitterName`) and
/// `SibionicsRegistry.kt` (`deriveBleName`).
///
/// A sensor is the only device a scan may connect to, so discovery is stricter
/// than the FF30 service filter: when two sensors are nearby, the advertised
/// name has to agree with the persisted identity.
public enum SibionicsDiscovery {
    /// A user-selected CoreBluetooth handle is stronger than any name alias.
    /// Never connect to a different nearby sensor just because its name matches.
    public static func matchesSelectedPeripheral(_ candidate: UUID, selected: UUID?) -> Bool {
        selected == nil || candidate == selected
    }

    /// Runtime connection gate shared by scan and OS restoration. A selected
    /// local peripheral handle overrides a missing name, never another UUID.
    public static func acceptsPeripheral(_ candidate: UUID, selected: UUID?, identityMatches: Bool) -> Bool {
        if let selected { return candidate == selected }
        return identityMatches
    }

    private static let managedPrefix = "SIBI:"
    private static let gtinMagic = "0697283164"

    /// `normalizeBleName`: uppercase alphanumerics only.
    public static func normalizeName(_ raw: String?) -> String {
        raw?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
            .filter { $0.isLetter || $0.isNumber }
            ?? ""
    }

    /// `normalizeToken`: uppercase, keeping the separators identities use.
    static func normalizeToken(_ raw: String?) -> String {
        raw?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
            .filter { $0.isLetter || $0.isNumber || $0 == ":" || $0 == "-" || $0 == "_" }
            ?? ""
    }

    /// `normalizeBleAddress`: `AA:BB:CC:DD:EE:FF`, or nil when the text is not
    /// a six-byte MAC.
    public static func normalizeAddress(_ raw: String?) -> String? {
        let text = raw?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
            ?? ""
        guard !text.isEmpty else { return nil }

        let parts = text.split(separator: ":", omittingEmptySubsequences: false)
        if parts.count == 6, parts.allSatisfy({ $0.count == 2 && $0.allSatisfy(isHexDigit) }) {
            return parts.joined(separator: ":")
        }

        let compact = text.filter(isHexDigit)
        guard compact.count == 12 else { return nil }
        let bytes = Array(compact)
        return stride(from: 0, to: 12, by: 2)
            .map { String(bytes[$0..<($0 + 2)]) }
            .joined(separator: ":")
    }

    /// `isSibionics2TransmitterName`: a `P` followed by three digits, total
    /// length 8...16.
    public static func isSibionics2TransmitterName(_ raw: String?) -> Bool {
        let name = normalizeName(raw)
        guard (8...16).contains(name.count), name.first == "P" else { return false }
        let digits = name.dropFirst().prefix(3)
        return digits.count == 3 && digits.allSatisfy(\.isNumber)
    }

    /// `deriveBleName`: the name is already an 8-to-16 character token, or it is
    /// the AI-10 batch value following the SiBionics GTIN magic.
    public static func deriveBleName(_ source: String?) -> String? {
        let compact = normalizeName(source)
        if (8...16).contains(compact.count) { return compact }

        let characters = Array(compact)
        guard let ai10 = findBatchAI10(characters) else { return nil }

        let start = ai10 + 2
        let nextAI21 = index(of: "21", in: characters, from: start + 8)
        let end: Int
        if let nextAI21, nextAI21 > start {
            end = nextAI21
        } else if (8...16).contains(characters.count - start) {
            end = characters.count
        } else {
            end = -1
        }

        guard end > start, end <= characters.count else { return nil }
        let candidate = String(characters[start..<end])
        return (8...16).contains(candidate.count) ? candidate : nil
    }

    /// `matchesId`: canonical `SIBI:` token first, then the stripped token, with
    /// equality or a six-character tail agreeing in either direction.
    public static func matchesID(_ left: String?, _ right: String?) -> Bool {
        guard let a = canonicalSensorID(left), !a.isEmpty,
              let b = canonicalSensorID(right), !b.isEmpty
        else { return false }
        if a == b { return true }

        let shortA = stripManagedPrefix(a)
        let shortB = stripManagedPrefix(b)
        guard !shortA.isEmpty, !shortB.isEmpty else { return false }
        return shortA == shortB
            || (shortA.count >= 6 && shortB.hasSuffix(String(shortA.suffix(6))))
            || (shortB.count >= 6 && shortA.hasSuffix(String(shortB.suffix(6))))
    }

    static func canonicalSensorID(_ raw: String?) -> String? {
        let normalized = normalizeToken(raw)
        guard !normalized.isEmpty else { return nil }
        if normalized.hasPrefix(managedPrefix) {
            let rest = normalized.dropFirst(managedPrefix.count)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return managedPrefix + rest
        }
        return managedPrefix + normalized
    }

    /// `stripManagedPrefix`: the raw token without the managed `SIBI:` prefix,
    /// falling back to the normalized BLE name for a token that is only a prefix.
    public static func stripManagedPrefix(_ raw: String?) -> String {
        var token = normalizeToken(raw)
        if token.hasPrefix(managedPrefix) {
            token = String(token.dropFirst(managedPrefix.count))
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if token.isEmpty { return normalizeName(raw) }
        return token
    }

    /// `matchDeviceName`: whether an advertiser is the persisted sensor.
    ///
    /// - Parameters:
    ///   - advertisedName: the scan's local name, if any.
    ///   - address: the advertised address, if the platform exposes one.
    ///     CoreBluetooth does not, so the transport passes nil.
    ///   - identity: the persisted sensor identity.
    ///   - knownAddress: the persisted MAC as `AA:BB:CC:DD:EE:FF`.
    ///   - otherBoundNames: names already claimed by other persisted sensors.
    public static func matches(
        advertisedName: String?,
        address: String?,
        identity: SibionicsIdentity,
        knownAddress: String?,
        otherBoundNames: [String] = []
    ) -> Bool {
        let scanned = normalizeAddress(address)
        let known = normalizeAddress(knownAddress)
        // 1. The persisted address is the strongest identity.
        if let known, let scanned, known == scanned { return true }

        let name = normalizeName(advertisedName)
        guard !name.isEmpty else { return false }

        let display = normalizeName(identity.serial)
        let stripped = normalizeName(stripManagedPrefix(identity.serial))

        // A label calibration window is not a transmitter binding. There is no
        // source-backed mapping from an arbitrary QR window to any P### name.
        // Only an actual exact transmitter name (or the MAC comparison above)
        // may match without the explicit peripheral selection gate.
        if identity.variant == .sibionics2 {
            return isSibionics2TransmitterName(identity.serial)
                && name == normalizeName(identity.serial)
        }

        // 3. A persisted BLE-name alias. `SibionicsIdentity` does not carry the
        //    Kotlin record's `bleName` override, so there is no alias to compare.

        // 4. The name derived from the identity's own label.
        if matchesAlias(name, deriveBleName(identity.serial)) { return true }
        if matchesAlias(name, deriveBleName(stripped)) { return true }

        // 5. A QR identity name that is embedded as the advertiser's suffix.
        if matchesQRShortName(name, display) || matchesQRShortName(name, stripped) {
            return true
        }

        // 6. The old fallback: equal, contained, or a shared six-character tail.
        if matchesFallbackName(name, display) || matchesFallbackName(name, stripped) {
            return true
        }
        return false
    }

    private static func matchesAlias(_ advertisedName: String, _ alias: String?) -> Bool {
        let normalizedAlias = normalizeName(alias)
        guard advertisedName.count >= 6, normalizedAlias.count >= 6 else { return false }
        return advertisedName == normalizedAlias
            || advertisedName.hasSuffix(String(normalizedAlias.suffix(6)))
            || normalizedAlias.hasSuffix(String(advertisedName.suffix(6)))
    }

    private static func matchesQRShortName(_ advertisedName: String, _ qrShortName: String?) -> Bool {
        let normalizedQR = normalizeName(qrShortName)
        guard advertisedName.count >= 8, normalizedQR.count >= 8 else { return false }
        return advertisedName.hasSuffix(String(normalizedQR.prefix(4)))
    }

    private static func matchesFallbackName(_ advertisedName: String, _ candidate: String) -> Bool {
        guard !candidate.isEmpty else { return false }
        return advertisedName == candidate
            || candidate.contains(advertisedName)
            || advertisedName.hasSuffix(String(candidate.suffix(6)))
            || candidate.hasSuffix(String(advertisedName.suffix(6)))
    }

    private static func findBatchAI10(_ compact: [Character]) -> Int? {
        var searchStart = 0
        if let magicIndex = index(of: gtinMagic, in: compact, from: 0) {
            searchStart = magicIndex + gtinMagic.count
        }

        var position = index(of: "10", in: compact, from: searchStart)
        while let pos = position {
            let valueStart = pos + 2
            if let nextAI21 = index(of: "21", in: compact, from: valueStart + 8),
               nextAI21 > valueStart,
               (8...16).contains(nextAI21 - valueStart) {
                return pos
            }
            if (8...16).contains(compact.count - valueStart) { return pos }
            position = index(of: "10", in: compact, from: pos + 1)
        }
        return nil
    }

    /// The first occurrence of `needle` at or after `from`, as a character index.
    private static func index(
        of needle: String,
        in characters: [Character],
        from start: Int
    ) -> Int? {
        let needle = Array(needle)
        guard !needle.isEmpty, start >= 0, start <= characters.count - needle.count else {
            return nil
        }
        var index = start
        while index <= characters.count - needle.count {
            if Array(characters[index..<(index + needle.count)]) == needle { return index }
            index += 1
        }
        return nil
    }

    private static func isHexDigit(_ character: Character) -> Bool {
        ("0"..."9").contains(character) || ("A"..."F").contains(character)
    }
}
