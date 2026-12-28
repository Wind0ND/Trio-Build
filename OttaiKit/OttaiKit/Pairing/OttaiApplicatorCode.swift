//
//  OttaiApplicatorCode.swift
//  OttaiKit
//
//  Copyright (c) 2026 Nightscout Foundation.
//  Licensed under the MIT License. See LICENSE in the project root.
//

import Foundation

/// Decode the applicator QR or a known M8 package label, never a retail EAN.
public enum OttaiApplicatorCode {
    /// The MAC in the same form BLE discovery reports it (12 uppercase hex
    /// digits), or nil when the payload isn't a MAC, so a stray QR code is
    /// never mistaken for a sensor.
    public static func mac(fromPayload payload: String) -> String? {
        let stripped = payload
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .filter { $0 != ":" && $0 != "-" }
        guard stripped.count == 12, stripped.allSatisfy({ $0.isASCII && $0.isHexDigit }) else { return nil }
        return stripped.uppercased()
    }

    /// The M8 package carries a GS1 element string. AI 01 is the product;
    /// only the delimited, final AI 21 is the individual sensor address.
    public static func mac(fromDataMatrix payload: String) -> String? {
        let raw = payload.trimmingCharacters(in: .whitespacesAndNewlines)
        let elements = raw.hasPrefix("]d2") ? raw.dropFirst(3) : raw[...]
        let fields = elements.split(separator: "\u{1D}", omittingEmptySubsequences: false)
        guard fields.count == 2, fields[0].hasPrefix("0106975130610259"),
              fields[1].hasPrefix("21"), fields[1].utf8.count == 14 else { return nil }
        let serial = fields[1].dropFirst(2)
        guard serial.allSatisfy({ $0.isASCII && $0.isHexDigit }) else { return nil }
        return serial.uppercased()
    }
}
