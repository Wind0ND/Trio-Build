import Foundation

/// GS1 QR parsing and identity derivation, ported from `SibionicsRegistry.kt`
/// (`supportedQrMatch`, `buildIdentity`, `deriveNativeQrName`,
/// `deriveGs1V120CalibrationSerial`) and `SibionicsConstants.kt`
/// (`SENSOR_QR_PATTERN`, `SIBIONICS_GTIN_PREFIX`). The short-code fallback is
/// `SibionicsSensitivity.deriveShortCode`.
public enum SibionicsQR {
    private static let gtinPrefix = "0697283164"
    private static let sensorQRPattern = try? NSRegularExpression(
        pattern: "^\u{1D}?01([0-9]{14})11[0-9]{6}17[0-9]{6}10([A-Z0-9]{8,20})\u{1D}?21([A-Z0-9]{10,20})\u{1D}?$"
    )

    private enum StrictResult {
        case parsed(gtin: String, batch: String, serial: String, probeCode: String?)
        case notGS1
        case rejected
    }

    public static func parse(_ raw: String) -> (gtin: String, batch: String, serial: String, probeCode: String?)? {
        switch parseStrict(raw) {
        case let .parsed(gtin, batch, serial, probeCode):
            return (gtin: gtin, batch: batch, serial: serial, probeCode: probeCode)
        case .notGS1:
            return parseLegacy(raw)
        case .rejected:
            return nil
        }
    }

    public static func identity(raw: String, variant: SibionicsVariant, bleName: String) -> SibionicsIdentity? {
        let normalizedBle = normalizeBleName(bleName)
        let normalizedRaw = normalizeBleName(raw)
        let source = firstNonEmpty(normalizedRaw, normalizedBle)
        let structuredV120 = variant == .sibionics2

        let strict = parseStrict(raw)
        if case .rejected = strict {
            return nil
        }
        let parsed: (gtin: String, batch: String, serial: String, probeCode: String?)?
        switch strict {
        case let .parsed(gtin, batch, serial, probeCode):
            parsed = (gtin: gtin, batch: batch, serial: serial, probeCode: probeCode)
        case .notGS1:
            parsed = parseLegacy(raw)
        case .rejected:
            parsed = nil
        }

        if let parsed {
            let qrName = nativeQrName(from: raw, useStructuredV120Serial: structuredV120)
                ?? nativeQrName(from: source, useStructuredV120Serial: structuredV120)
            let display = qrName.map { String($0.suffix(11)) } ?? displayName(from: source, variant: variant)
            let shortSource = firstNonEmpty(
                bleAlias(from: firstNonEmpty(normalizedBle, source)) ?? "",
                source,
                raw
            )
            let shortCode = qrName.map { String($0.suffix(11).prefix(8)) }
                ?? SibionicsSensitivity.deriveShortCode(source: shortSource, fallback: variant.fallbackShortCode)
            let probeCode = variant == .sibionics2 && !parsed.gtin.isEmpty && parsed.serial.count == 14
                ? parsed.serial
                : nil
            return SibionicsIdentity(
                serial: display,
                batch: parsed.batch,
                shortCode: shortCode,
                probeCode: probeCode,
                variant: variant
            )
        }

        guard !source.isEmpty else { return nil }
        let shortSource = firstNonEmpty(bleAlias(from: firstNonEmpty(normalizedBle, source)) ?? "", source)
        return SibionicsIdentity(
            serial: displayName(from: source, variant: variant),
            batch: "",
            shortCode: SibionicsSensitivity.deriveShortCode(source: shortSource, fallback: variant.fallbackShortCode),
            probeCode: nil,
            variant: variant
        )
    }

    /// The identity a scan can also derive from a bare serial typed off the label.
    ///
    /// The scanner's identity is not the serial: it is the eleven-character window
    /// the label's native name ends with, and the eight-character short code that
    /// leads it is where the sensitivity token lives. That name is assembled from
    /// the *whole* GS1 element string, and for a GS1 label its window depends on
    /// the length of the batch (AI 10), of every separator and of the serial, so a
    /// bare serial cannot reproduce it: measured across serials of 10-17 and 19
    /// characters and batches of 8-16 characters, every length changes the window
    /// for at least one label layout. Accepting one anyway would pair the sensor
    /// at a different short code, and therefore a different sensitivity, without
    /// telling the user.
    ///
    /// The one shape that is derived from the serial alone is the SIBIONICS2
    /// structured V120 calibration serial: Kotlin builds the native name as `"1"`
    /// followed by the first sixteen characters of the P-form serial without its
    /// check character, whatever the rest of the label says. Only that shape is
    /// accepted here; everything else returns nil and the caller must ask the user
    /// to scan the label or paste the full code.
    ///
    /// - Returns: the identity a scan of the same label produces, or nil when the
    ///   value is not a serial this kit can derive without the label.
    public static func identity(fromSerial serial: String, variant: SibionicsVariant) -> SibionicsIdentity? {
        let normalized = normalizeBleName(serial)
        guard variant == .sibionics2,
              normalized.count >= 16,
              normalized.hasPrefix("P")
        else { return nil }

        let calibrationSerial = String(normalized.prefix(16))
        let window = String(("1" + calibrationSerial.dropLast()).suffix(11))
        guard window.count == 11 else { return nil }

        return SibionicsIdentity(
            serial: window,
            batch: "",
            shortCode: String(window.prefix(8)),
            probeCode: nil,
            variant: .sibionics2
        )
    }

    // MARK: - Strict GS1

    private static func parseStrict(_ raw: String) -> StrictResult {
        let cleaned = cleanQrPayload(raw)
        guard let regex = sensorQRPattern else { return .notGS1 }
        let range = NSRange(cleaned.startIndex..<cleaned.endIndex, in: cleaned)
        guard let match = regex.firstMatch(in: cleaned, options: [], range: range),
              match.range == range
        else {
            // A GS1 element string that starts with AI (01) is someone's label, not a
            // hand-typed serial: if it is not a complete SiBionics sensor code it is
            // rejected here instead of being mined for an AI (21) value.
            return hasGS1Header(cleaned) ? .rejected : .notGS1
        }

        func group(_ index: Int) -> String? {
            guard match.range(at: index).location != NSNotFound,
                  let groupRange = Range(match.range(at: index), in: cleaned)
            else { return nil }
            return String(cleaned[groupRange])
        }

        guard let gtin = group(1), let batch = group(2), let serial = group(3) else { return .rejected }
        guard gtin.hasPrefix(gtinPrefix), isValidGTIN(gtin) else { return .rejected }
        guard nativeQrName(from: raw) != nil else { return .rejected }
        return .parsed(
            gtin: gtin,
            batch: batch,
            serial: serial,
            probeCode: serial.count == 14 ? serial : nil
        )
    }

    private static func hasGS1Header(_ cleaned: String) -> Bool {
        var characters = Array(cleaned)
        if characters.first == "\u{1D}" {
            characters.removeFirst()
        }
        guard characters.count >= 16, characters[0] == "0", characters[1] == "1" else { return false }
        return characters[2..<16].allSatisfy { ("0"..."9").contains($0) }
    }

    private static func isValidGTIN(_ gtin: String) -> Bool {
        let digits = Array(gtin)
        guard digits.count == 14 else { return false }
        let body = digits.dropLast()
        var sum = 0
        for (index, character) in body.enumerated() {
            guard let digit = character.wholeNumberValue else { return false }
            sum += (body.count - index) % 2 == 1 ? digit * 3 : digit
        }
        guard let check = digits.last?.wholeNumberValue else { return false }
        return (10 - sum % 10) % 10 == check
    }

    private static func cleanQrPayload(_ raw: String) -> String {
        var value = javaTrim(raw).uppercased()
        if value.hasPrefix("]D2") {
            value.removeFirst(3)
        }
        value = value.replacingOccurrences(of: "^]", with: "\u{1D}")
        return String(value.filter { $0.isLetter || $0.isNumber || $0 == "\u{1D}" })
    }

    // MARK: - Legacy plain serial

    private static func parseLegacy(_ raw: String) -> (gtin: String, batch: String, serial: String, probeCode: String?)? {
        let cleaned = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\u{1D}", with: "|")
            .replacingOccurrences(of: "(01)", with: "")
            .replacingOccurrences(of: "(10)", with: "|10")
            .replacingOccurrences(of: "(21)", with: "|21")
            .replacingOccurrences(of: "(", with: "|")
            .replacingOccurrences(of: ")", with: "")

        var batch: String?
        var serial: String?
        let segments = cleaned.split(separator: "|").map { $0.trimmingCharacters(in: .whitespaces) }

        for segment in segments {
            if let value = field(segment, applicationIdentifier: "10"), isValidBatch(value) {
                batch = value
            } else if let value = field(segment, applicationIdentifier: "21"), isValidSerial(value) {
                serial = value
            } else if isPlainSerial(segment) {
                serial = segment
            }
        }

        if serial == nil {
            // A lone segment is only a serial when it is not a field-prefixed batch or a GS1
            // header, otherwise `10LT4TEST0001` would be paired as if it were the serial.
            serial = segments.last.flatMap { isPlainSerial($0) ? $0 : nil }
        }

        guard let resolved = serial, isValidSerial(resolved) else { return nil }
        return (gtin: "", batch: batch ?? "", serial: resolved, probeCode: nil)
    }

    private static func field(_ segment: String, applicationIdentifier: String) -> String? {
        guard segment.hasPrefix(applicationIdentifier) else { return nil }
        let value = String(segment.dropFirst(applicationIdentifier.count))
        return value.isEmpty ? nil : value
    }

    private static func isValidBatch(_ batch: String) -> Bool {
        let cleaned = batch.filter { $0.isLetter || $0.isNumber }
        return (8...16).contains(cleaned.count)
    }

    private static func isValidSerial(_ serial: String) -> Bool {
        let cleaned = serial.filter { $0.isLetter || $0.isNumber }
        return (10...20).contains(cleaned.count)
    }

    private static func isPlainSerial(_ segment: String) -> Bool {
        isValidSerial(segment)
            && !segment.hasPrefix("10")
            && !segment.hasPrefix("01")
            && !segment.hasPrefix("21")
    }

    // MARK: - Native QR name

    private static func nativeQrName(
        from source: String?,
        useStructuredV120Serial: Bool = false
    ) -> String? {
        let cleaned = cleanQrPayload(source ?? "")
        guard cleaned.contains(gtinPrefix), cleaned.count >= 50 else { return nil }

        if useStructuredV120Serial, let serial = v120CalibrationSerial(in: cleaned) {
            // The native visible identity excludes the serial check character: its 16-byte
            // end window is the final AI digit followed by the first 15 serial characters.
            return "1" + String(serial.dropLast())
        }

        let characters = Array(cleaned)
        let name: String
        if characters.count < 65 {
            let endLength = characters.count - 49
            let startLength = 16 - endLength
            guard endLength > 0,
                  startLength >= 0,
                  characters.count >= 49 + endLength,
                  characters.count >= 22 + startLength
            else { return nil }
            name = String(characters[22..<(22 + startLength)]) + String(characters[49..<(49 + endLength)])
        } else {
            let start = characters.count - 17
            name = String(characters[start..<(start + 16)])
        }
        guard name.count == 16 else { return nil }
        return normalizeBleName(name)
    }

    private static func v120CalibrationSerial(in payload: String) -> String? {
        let characters = Array(payload)
        guard let magicPosition = index(of: Array(gtinPrefix), in: characters, from: 0) else { return nil }

        let valueStart: Int
        if let explicitAI21 = index(of: Array("\u{1D}21"), in: characters, from: magicPosition + 10) {
            valueStart = explicitAI21 + 3
        } else {
            // Some scanners omit FNC1/group separators. In that representation, locate AI (21)
            // only after the validated variable-length AI (10) batch field.
            guard let ai10 = batchAI10Index(in: characters) else { return nil }
            let batchStart = ai10 + 2
            guard let ai21 = index(of: Array("21"), in: characters, from: batchStart + 8),
                  (8...16).contains(ai21 - batchStart)
            else { return nil }
            valueStart = ai21 + 2
        }

        // Only the established P-format V120 serial has a validated sensitivity token.
        guard characters.count - valueStart >= 16 else { return nil }
        let serial = String(characters[valueStart..<(valueStart + 16)])
        guard serial.first == "P", serial.allSatisfy({ $0.isLetter || $0.isNumber }) else { return nil }
        return serial
    }

    private static func batchAI10Index(in characters: [Character]) -> Int? {
        let magic = Array(gtinPrefix)
        let searchStart = index(of: magic, in: characters, from: 0).map { $0 + magic.count } ?? 0
        var position = index(of: Array("10"), in: characters, from: searchStart)

        while let current = position {
            let valueStart = current + 2
            if let nextAI21 = index(of: Array("21"), in: characters, from: valueStart + 8),
               nextAI21 > valueStart,
               (8...16).contains(nextAI21 - valueStart)
            {
                return current
            }
            let tailLength = characters.count - valueStart
            if (8...16).contains(tailLength) {
                return current
            }
            position = index(of: Array("10"), in: characters, from: current + 1)
        }
        return nil
    }

    // MARK: - Display, BLE name and short code

    private static func displayName(from source: String, variant: SibionicsVariant) -> String {
        let normalized = normalizeBleName(source)
        if normalized.isEmpty { return variant.displayName }
        if normalized.count <= 18 { return normalized }
        if normalized.contains(gtinPrefix), normalized.count >= 17 {
            let window = String(normalized.suffix(17).dropLast().suffix(11))
            return window.isEmpty ? String(normalized.suffix(11)) : window
        }
        return String(normalized.suffix(16))
    }

    private static func bleAlias(from source: String?) -> String? {
        let compact = normalizeBleName(source ?? "")
        if (8...16).contains(compact.count) { return compact }

        let characters = Array(compact)
        guard let ai10 = batchAI10Index(in: characters) else { return nil }
        let start = ai10 + 2
        let end: Int
        if let nextAI21 = index(of: Array("21"), in: characters, from: start + 8), nextAI21 > start {
            end = nextAI21
        } else if (8...16).contains(characters.count - start) {
            end = characters.count
        } else {
            return nil
        }
        guard end > start else { return nil }
        let candidate = String(characters[start..<end])
        return (8...16).contains(candidate.count) ? candidate : nil
    }

    // MARK: - Small helpers

    private static func normalizeBleName(_ raw: String) -> String {
        javaTrim(raw)
            .uppercased()
            .filter { $0.isLetter || $0.isNumber }
    }

    /// Java's `String.trim()` (used by the Kotlin source) also strips U+001C–U+001F,
    /// which includes the FNC1 separator at the edges of a framed QR payload.
    private static func javaTrim(_ raw: String) -> String {
        let separators = CharacterSet(charactersIn: "\u{1C}\u{1D}\u{1E}\u{1F}")
        return raw.trimmingCharacters(in: .whitespacesAndNewlines.union(separators))
    }

    private static func firstNonEmpty(_ values: String...) -> String {
        values.first { !$0.isEmpty } ?? ""
    }

    private static func index(of needle: [Character], in characters: [Character], from start: Int) -> Int? {
        guard !needle.isEmpty else { return nil }
        let first = Swift.max(0, start)
        guard first <= characters.count - needle.count else { return nil }
        var position = first
        while position <= characters.count - needle.count {
            if Array(characters[position..<(position + needle.count)]) == needle {
                return position
            }
            position += 1
        }
        return nil
    }
}
