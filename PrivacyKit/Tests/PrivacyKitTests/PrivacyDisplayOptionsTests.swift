import Foundation
import XCTest
@testable import PrivacyKit

final class PrivacyDisplayOptionsTests: XCTestCase {
    func testFourSevenBandPalettesAreDistinctAndContinuous() {
        XCTAssertEqual(PrivacyPalettePreset.allCases.count, 4)
        let unique = Set(PrivacyPalettePreset.allCases.map { preset in
            preset.colors.map { "\($0.hexValue)" }.joined(separator: ";")
        })
        XCTAssertEqual(unique.count, 4)
        for preset in PrivacyPalettePreset.allCases {
            let palette = PrivacyPalette(preset: preset)
            XCTAssertEqual(preset.colors.count, 7)
            for (index, value) in [2.0, 3.5, 4.5, 5.5, 6.5, 7.5, 8.8].enumerated() {
                XCTAssertEqual(palette.color(mgDL: value * 18), preset.colors[index])
            }
            for boundary in PrivacyPalette.defaultBoundaries {
                let left = palette.color(mgDL: (boundary - 0.0001) * 18)
                let right = palette.color(mgDL: (boundary + 0.0001) * 18)
                XCTAssertLessThan(abs(left.red - right.red) + abs(left.green - right.green) + abs(left.blue - right.blue), 0.003)
            }
        }
        // Legacy preset names resolve cleanly to default quiet palette.
        XCTAssertEqual(PrivacyPalettePreset.resolved(rawValue: "balanced"), .quiet)
        XCTAssertEqual(PrivacyPalettePreset.resolved(rawValue: nil), .quiet)
    }

    func testCustomSaturationAndBrightnessTuningClampsAndKeepsSevenDistinctColors() {
        let lowClamp = PrivacyPalette(preset: .quiet, saturation: 0.0, brightness: 0.0)
        XCTAssertEqual(lowClamp.saturation, PrivacyPreference.saturationRange.lowerBound)
        XCTAssertEqual(lowClamp.brightness, PrivacyPreference.brightnessRange.lowerBound)
        XCTAssertEqual(Set(lowClamp.resolvedColors.map(\.hexValue)).count, 7)

        let vivid = PrivacyPalette(preset: .quiet, saturation: 1.5, brightness: 1.5)
        XCTAssertEqual(vivid.saturation, 1.0)
        XCTAssertEqual(vivid.brightness, 1.0)
        XCTAssertEqual(Set(vivid.resolvedColors.map(\.hexValue)).count, 7)
        XCTAssertNotEqual(lowClamp.bandColor(mgDL: 5.5 * 18), vivid.bandColor(mgDL: 5.5 * 18))

        let defaultState = PrivacyActivityState(readings: [], now: Date())
        XCTAssertNil(defaultState.tunedSaturationPct)
        XCTAssertNil(defaultState.tunedBrightnessPct)
        XCTAssertNil(defaultState.coverBrightnessPct)
        XCTAssertEqual(defaultState.resolvedCoverBrightness, 1.0)
        XCTAssertEqual(defaultState.resolvedPaletteColors, PrivacyPalettePreset.quiet.colors)

        let tunedState = PrivacyActivityState(
            readings: [],
            now: Date(),
            palette: lowClamp,
            coverBrightness: 0.20
        )
        XCTAssertEqual(tunedState.tunedSaturationPct, 30)
        XCTAssertEqual(tunedState.tunedBrightnessPct, 45)
        XCTAssertEqual(tunedState.coverBrightnessPct, 35)
        XCTAssertEqual(tunedState.resolvedCoverBrightness, 0.35, accuracy: 0.001)
        XCTAssertEqual(tunedState.resolvedPaletteColors, lowClamp.resolvedColors)

        let restored = tunedState.replacingCoverBrightness(1.0)
        XCTAssertNil(restored.coverBrightnessPct)
        XCTAssertEqual(restored.resolvedCoverBrightness, 1.0)
    }

    func testThreeStylesAndPerPointVsMonochromeColoring() throws {
        let now = Date()
        let readings = [2.8, 3.5, 4.5, 5.5, 6.5, 8.6].enumerated().map { idx, mmol in
            PrivacyReading(mgDL: mmol * 18, date: now.addingTimeInterval(-Double((5 - idx) * 300)))
        }
        let state = PrivacyActivityState(
            readings: readings,
            now: now,
            meterStyle: .wave,
            colorMode: .perPoint,
            showBaseline: false,
            coverPreset: .auroraVivid
        )
        XCTAssertEqual(state.resolvedMeterStyle, .wave)
        XCTAssertEqual(state.resolvedColorMode, .perPoint)
        XCTAssertFalse(state.resolvedShowBaseline)
        XCTAssertEqual(state.resolvedCoverPreset, .auroraVivid)
        XCTAssertNotEqual(state.slotColor(at: 0, wide: false), state.slotColor(at: 5, wide: false))

        let mono = state.replacingAppearance(meterStyle: .dots, colorMode: .monochrome, showBaseline: true)
        XCTAssertEqual(mono.resolvedMeterStyle, .dots)
        XCTAssertEqual(mono.resolvedColorMode, .monochrome)
        XCTAssertTrue(mono.resolvedShowBaseline)
        XCTAssertEqual(mono.slotColor(at: 0, wide: false), mono.color)
        XCTAssertEqual(mono.slotColor(at: 5, wide: false), mono.color)

        let decoded = try JSONDecoder().decode(PrivacyActivityState.self, from: JSONEncoder().encode(mono))
        XCTAssertEqual(decoded, mono)
    }

    func testSixteenBuiltInCoversAndDeterministicRandomResolution() {
        XCTAssertEqual(PrivacyCoverPreset.darkCases.count, 8)
        XCTAssertEqual(PrivacyCoverPreset.vividCases.count, 8)
        XCTAssertEqual(PrivacyCoverPreset.allCases.count, 16)
        XCTAssertTrue(PrivacyCoverPreset.darkCases.allSatisfy(\.isDark))
        XCTAssertTrue(PrivacyCoverPreset.vividCases.allSatisfy { !$0.isDark })

        XCTAssertEqual(PrivacyCoverMode.resolvedPreset(mode: .preset, selected: .moonDark, seed: 99), .moonDark)
        XCTAssertNil(PrivacyCoverMode.resolvedPreset(mode: .photo, selected: .moonDark, seed: 99))

        let darkPick = PrivacyCoverMode.resolvedPreset(mode: .randomDark, selected: .vinylVivid, seed: 11)
        XCTAssertNotNil(darkPick)
        XCTAssertTrue(darkPick!.isDark)
        XCTAssertEqual(darkPick, PrivacyCoverMode.resolvedPreset(mode: .randomDark, selected: .vinylVivid, seed: 11))

        let allPick = PrivacyCoverMode.resolvedPreset(mode: .randomAll, selected: .vinylDark, seed: 13)
        XCTAssertEqual(allPick, PrivacyCoverPreset.allCases[13])
    }

    func testLegacyOrUnknownStyleRawValuesFallBackToBars() throws {
        let state = PrivacyActivityState(readings: [], now: Date(), meterStyle: .bars)
        XCTAssertEqual(state.resolvedMeterStyle, .bars)
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as? [String: Any])
        for style: String? in [nil, "history", "referenceFive", "unknown-future-style"] {
            json["meterStyle"] = style
            let decoded = try JSONDecoder().decode(PrivacyActivityState.self, from: JSONSerialization.data(withJSONObject: json))
            XCTAssertEqual(decoded.resolvedMeterStyle, .bars)
        }
    }
}
