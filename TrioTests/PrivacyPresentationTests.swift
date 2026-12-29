import Foundation
import LoopKit
import PrivacyKit
import SwiftUI
import Testing
import UIKit

@testable import Trio

@Suite("Private Live Activity payload") struct PrivacyPresentationTests {
    @Test("A disabled cold start and a system revocation end all matching activities without CGM data")
    @MainActor func disabledActivityCleanup() async {
        let lifecycle = LiveActivityLifecycle()
        var ended = [String]()
        let coldStart = await lifecycle.prepare(userEnabled: { false }, systemEnabled: { true }) {
            ended += LiveActivityLifecycle.targets(current: nil, existing: ["old", "orphan"], id: { $0 })
        }
        #expect(coldStart == nil)
        #expect(ended == ["old", "orphan"])

        ended.removeAll()
        let revoked = await lifecycle.prepare(userEnabled: { true }, systemEnabled: { false }) {
            ended += LiveActivityLifecycle.targets(current: "current", existing: ["orphan", "current"], id: { $0 })
        }
        #expect(revoked == nil)
        #expect(ended == ["current", "orphan"])
        let trackedOnly = LiveActivityLifecycle.targets(current: "local", existing: [String](), id: { $0 })
        #expect(trackedOnly == ["local"])
    }

    @Test("A recovery snapshot cannot publish after revocation and re-enablement during its fetch")
    @MainActor func revokedSnapshot() async throws {
        let lifecycle = LiveActivityLifecycle()
        var enabled = true
        var published = false
        let initial = await lifecycle.prepare(userEnabled: { true }, systemEnabled: { enabled }, endAll: {})
        let authorized = try #require(initial)
        try await AuthorizedSnapshot.publish(fetch: {
            enabled = false
            #expect(!authorized())
            _ = await lifecycle.prepare(userEnabled: { true }, systemEnabled: { enabled }, endAll: {})
            enabled = true
            let current = await lifecycle.prepare(userEnabled: { true }, systemEnabled: { enabled }, endAll: {})
            #expect(current?() == true)
            return 1
        }, isAuthorized: authorized, commit: { _, _ in published = true })
        #expect(!published)
        #expect(!authorized())
    }

    @Test("A rapid re-enable waits until the old activity has finished ending")
    @MainActor func waitForActivityCleanup() async {
        let lifecycle = LiveActivityLifecycle()
        let (started, signal) = AsyncStream<Void>.makeStream()
        let (pending, release) = AsyncStream<Void>.makeStream()
        var finished = false
        let shutdown = Task { @MainActor in
            defer { signal.finish() }
            _ = await lifecycle.prepare(userEnabled: { false }, systemEnabled: { true }) {
                signal.finish()
                for await _ in pending {}
                finished = true
            }
        }
        for await _ in started {}
        let current = await lifecycle.prepare(userEnabled: {
            release.finish()
            return true
        }, systemEnabled: { true }, endAll: {})
        #expect(finished)
        #expect(current?() == true)
        release.finish()
        await shutdown.value
    }

    @Test("A manual entry cannot revive private CGM bars") func manualDoesNotRevive() {
        let now = Date()
        let sensor = GlucoseData(glucose: 100, date: now.addingTimeInterval(-600), direction: nil)
        let manual = GlucoseData(glucose: 120, date: now, direction: nil, isManual: true)
        let state = LiveActivityAttributes.ContentState(
            new: manual, prev: sensor, units: .mmolL, chart: [manual, sensor], settings: TrioSettings(),
            determination: nil, iob: nil, override: nil, tempTarget: nil, widgetItems: [], privateDisplay: true
        )
        #expect(state.privacy?.measuredAt == sensor.date)
        #expect(state.privacy?.isStale(at: now) == true)
        #expect(state.glucoseMeasuredAt == sensor.date)
    }
    @Test("All three waveform styles render non-empty pixels cleanly across narrow and wide widths") @MainActor
    func narrowWaveformRendering() throws {
        let now = Date()
        let values = [2.8, 3.4, 4.3, 5.4, 6.6, 8.4]
        let state = PrivacyActivityState(readings: values.enumerated().map { idx, mmol in
            PrivacyReading(mgDL: mmol * 18, date: now.addingTimeInterval(-Double((values.count - 1 - idx) * 300)))
        }, now: now)
        for style in [PrivacyMeterStyle.bars, .bandBars, .wave, .dots] {
            for presentation in [PrivacyMeterPresentation.standard, .compact, .minimal] {
                let width: Double = presentation == .minimal ? 16 : 24
                let lit = try renderedLitPixels(state: state.replacingMeterStyle(style), stale: false, width: width, height: 18, presentation: presentation)
                #expect(lit > 0, "Expected visible pixels for style \(style) in \(presentation)")
            }
            let wideLit = try renderedLitPixels(state: state.replacingMeterStyle(style), stale: false, width: 240, height: 36, presentation: .wide)
            #expect(wideLit > 0, "Expected visible pixels for wide style \(style)")
        }
    }

    @Test("Band percentage bars keep 5.0 clearly visible, grow monotonically within a band, and hard-cut colors across boundaries")
    func bandPercentageScaleAndHardCutColors() throws {
        let palette = PrivacyPalette(boundaries: [3, 4, 5, 6, 7, 8], preset: .clarity)
        let f49 = try #require(palette.bandFraction(mgDL: 4.9 * 18.0))
        let f50 = try #require(palette.bandFraction(mgDL: 5.0 * 18.0))
        let f51 = try #require(palette.bandFraction(mgDL: 5.1 * 18.0))
        let f59 = try #require(palette.bandFraction(mgDL: 5.9 * 18.0))
        let fLow = try #require(palette.bandFraction(mgDL: 2.0 * 18.0))
        let fHighMid = try #require(palette.bandFraction(mgDL: 10.0 * 18.0))
        let fHighCap = try #require(palette.bandFraction(mgDL: 13.0 * 18.0))

        #expect(abs(f50 - 0.18) < 0.001)
        #expect(f51 > f50 + 0.05)
        #expect(f59 > f51 && f59 < 1.0)
        #expect(f49 > 0.90)
        #expect(abs(fLow - 0.18) < 0.001)
        #expect(abs(fHighMid - 0.59) < 0.001)
        #expect(abs(fHighCap - 1.0) < 0.001)

        // Hard-cut band colors must not blend across 5.0 boundary.
        #expect(palette.bandColor(mgDL: 4.95 * 18.0) == PrivacyPalettePreset.clarity.colors[2])
        #expect(palette.bandColor(mgDL: 5.0 * 18.0) == PrivacyPalettePreset.clarity.colors[3])

        let now = Date()
        let readings = [4.9, 5.0, 5.5].enumerated().map { idx, mmol in
            PrivacyReading(mgDL: mmol * 18.0, date: now.addingTimeInterval(-Double((2 - idx) * 300)))
        }
        let state = PrivacyActivityState(readings: readings, now: now, palette: palette, meterStyle: .bandBars)
        #expect(state.resolvedMeterStyle == .bandBars)
        #expect(state.color == PrivacyPalettePreset.clarity.colors[3])
        #expect(abs((state.heights.last ?? nil ?? 0) - 0.59) < 0.001)
    }

    @Test("All 16 native vector cover presets render non-empty pixels without Canvas") @MainActor
    func coverPresetRendering() throws {
        for preset in PrivacyCoverPreset.allCases {
            let content = PrivacyCoverView(data: nil, preset: preset, size: 22)
                .background(Color.black)
                .environment(\.colorScheme, .dark)
            let renderer = ImageRenderer(content: content)
            renderer.scale = 3
            let cgImage = try #require(renderer.cgImage)
            let bytesPerRow = cgImage.width * 4
            var bytes = [UInt8](repeating: 0, count: bytesPerRow * cgImage.height)
            try bytes.withUnsafeMutableBytes { buffer in
                let context = try #require(CGContext(
                    data: buffer.baseAddress, width: cgImage.width, height: cgImage.height,
                    bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
                ))
                context.draw(cgImage, in: CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))
            }
            var lit = 0
            for idx in stride(from: 0, to: bytes.count, by: 4) {
                if Int(bytes[idx]) + Int(bytes[idx + 1]) + Int(bytes[idx + 2]) > 30 {
                    lit += 1
                }
            }
            #expect(lit > 0, "Expected visible pixels for cover preset \(preset)")
        }
        // Dimmed cover brightness must still render cleanly without Canvas and produce darker output than 100%.
        let bright = PrivacyCoverView(data: nil, preset: .sunsetVivid, size: 22, brightness: 1.0)
            .background(Color.black).environment(\.colorScheme, .dark)
        let dimmed = PrivacyCoverView(data: nil, preset: .sunsetVivid, size: 22, brightness: 0.45)
            .background(Color.black).environment(\.colorScheme, .dark)
        @MainActor func totalLuma<V: View>(_ view: V) throws -> Int {
            let renderer = ImageRenderer(content: view)
            renderer.scale = 3
            let cgImage = try #require(renderer.cgImage)
            let bytesPerRow = cgImage.width * 4
            var bytes = [UInt8](repeating: 0, count: bytesPerRow * cgImage.height)
            try bytes.withUnsafeMutableBytes { buffer in
                let context = try #require(CGContext(
                    data: buffer.baseAddress, width: cgImage.width, height: cgImage.height,
                    bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
                ))
                context.draw(cgImage, in: CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))
            }
            var sum = 0
            for idx in stride(from: 0, to: bytes.count, by: 4) {
                sum += Int(bytes[idx]) + Int(bytes[idx + 1]) + Int(bytes[idx + 2])
            }
            return sum
        }
        let brightLuma = try totalLuma(bright)
        let dimmedLuma = try totalLuma(dimmed)
        #expect(dimmedLuma > 0 && dimmedLuma < brightLuma)
    }

    @Test("Overdue paused state renders subtly for all styles without crashing") @MainActor
    func centeredOverdueRing() throws {
        let now = Date()
        let state = PrivacyActivityState(readings: (0 ..< 6).map {
            PrivacyReading(mgDL: 108, date: now.addingTimeInterval(-Double($0) * 300))
        }, now: now)
        for style in [PrivacyMeterStyle.bars, .bandBars, .wave, .dots] {
            let lit = try renderedLitPixels(state: state.replacingMeterStyle(style), stale: true, width: 20, height: 18, presentation: .compact)
            #expect(lit > 0, "Expected subtle paused pixels for style \(style)")
        }
    }

    @MainActor private func renderedLitPixels(state: PrivacyActivityState, stale: Bool, width: Double, height: Double, presentation: PrivacyMeterPresentation) throws -> Int {
        let content = PrivacyWaveformView(state: state, stale: stale, height: height, presentation: presentation)
            .frame(width: width, height: height).clipped().background(Color.black)
            .environment(\.colorScheme, .dark)
        let renderer = ImageRenderer(content: content)
        renderer.scale = 3
        let cgImage = try #require(renderer.cgImage)
        let bytesPerRow = cgImage.width * 4
        var bytes = [UInt8](repeating: 0, count: bytesPerRow * cgImage.height)
        try bytes.withUnsafeMutableBytes { buffer in
            let context = try #require(CGContext(
                data: buffer.baseAddress, width: cgImage.width, height: cgImage.height,
                bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
            ))
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))
        }
        var count = 0
        for idx in stride(from: 0, to: bytes.count, by: 4) {
            if Int(bytes[idx]) + Int(bytes[idx + 1]) + Int(bytes[idx + 2]) > 45 {
                count += 1
            }
        }
        return count
    }

    @Test("Icon picker follows the built primary and keeps all original alternatives")
    @MainActor func iconCatalog() throws {
        let icons = Icon_.availableIcons
        #expect(icons.contains(.primary))
        #expect(icons.filter { $0.assetName == Icon_.primaryAssetName }.count == 1)
        #expect(Icon_.resolvedIcon(named: nil) == .primary)
        #expect(Icon_.resolvedIcon(named: "removed-or-unknown-icon") == .primary)
        #expect(Icon_.resolvedIcon(named: Icon_.primaryAssetName) == .primary)
        let metadata = Bundle.main.object(forInfoDictionaryKey: "CFBundleIcons") as? [String: Any]
        let alternatives = metadata?["CFBundleAlternateIcons"] as? [String: Any] ?? [:]
        let expected = ["trioBlack", "liqglass", "trioWhiteShadow", "trioColorBG", "trioWhite", "trioCircledNoBackground", "trio3D", "diabeetus", "catWithPod", "catWithPodWhiteBG", "hiroSleepCat", "hiroRoundCat", "hiroShiba", "hiroSpaniel", "hiroCorgi"]
        for name in expected {
            let icon = try #require(icons.first { $0.assetName == name })
            #expect(UIImage(named: icon.previewAssetName) != nil, "Missing preview for \(name)")
            #expect(name == Icon_.primaryAssetName || alternatives[name] != nil, "Alternate icon must be registered, not only available as a preview")
        }
    }

    @Test("A current-grid recovery refreshes presentation but preserves the actual sample timestamp") func recoveredGridReceipt() {
        let receivedAt = Date()
        let measuredAt = receivedAt.addingTimeInterval(-240)
        let reading = GlucoseData(glucose: 108, date: measuredAt, direction: nil)
        let state = LiveActivityAttributes.ContentState(
            new: reading, prev: nil, units: .mmolL, chart: [reading],
            settings: TrioSettings(), determination: nil, iob: nil,
            override: nil, tempTarget: nil, widgetItems: [], privateDisplay: true,
            privateRecoveredAt: receivedAt
        )
        #expect(state.glucoseMeasuredAt == measuredAt)
        #expect(state.privacy?.measuredAt == measuredAt)
        #expect(state.privacy?.recoveredAt == receivedAt)
        #expect(state.privacy?.staleDate == receivedAt.addingTimeInterval(360))
        let fallback = LiveActivityAttributes.ContentState.privateFallback(previous: state, settings: TrioSettings())
        #expect(fallback.privacy?.staleDate == state.privacy?.staleDate)
    }

    @Test("Private alert content preserves the dependency's complete action list") func alertActions() {
        let content = LoopKit.Alert.Content(
            title: "Low Glucose", body: "Clinical details",
            actions: [.init(label: "OK", identifier: "acknowledge")]
        )
        let alert = LoopKit.Alert(
            identifier: .init(managerIdentifier: "Trio", alertIdentifier: "glucose.low.test"),
            foregroundContent: content, backgroundContent: content,
            trigger: .immediate, interruptionLevel: .critical, sound: .sound(name: "alarm.caf")
        )
        let presentation = TrioPrivacyAlert.content(content, for: alert, enabled: true)
        #expect(presentation?.title == PrivacyText.attention)
        #expect(presentation?.body == "")
        #expect(presentation?.actions == content.actions)
        #expect(TrioPrivacyAlert.content(content, for: alert, enabled: false) == content)
        #expect(alert.backgroundContent == content)
        #expect(TrioPrivacyAlert.inAppContent(content, for: alert, isActive: false, isLocked: false, enabled: true)?.body == "")
        #expect(TrioPrivacyAlert.inAppContent(content, for: alert, isActive: true, isLocked: false, enabled: true) == content)
    }

    @Test("Private snapshots fit ActivityKit and omit health text") func payloadBudget() throws {
        let now = Date()
        let readings = (0 ..< 14).map { idx in
            GlucoseData(glucose: 80 + idx * 8, date: now.addingTimeInterval(-Double(idx) * 300), direction: nil)
        }
        let state = LiveActivityAttributes.ContentState(
            new: readings[0], prev: readings[1], units: .mmolL, chart: readings,
            settings: TrioSettings(), determination: nil, iob: 3,
            override: nil, tempTarget: nil, widgetItems: [],
            privateDisplay: true, privateCover: Data(repeating: 0, count: 1200)
        )
        #expect(state.bg.isEmpty)
        #expect(state.glucose == nil)
        #expect(state.detailedViewState.chart.isEmpty)
        #expect(state.detailedViewState.iob == 0)
        #expect(state.privacy?.measuredAt == now)
        #expect(state.privacy?.staleDate == now.addingTimeInterval(360))
        #expect(state.privacy?.wideWaveformHeights.count == 14)
        #expect(try JSONEncoder().encode(state).count < 3400)
    }

    @Test("Fallback removes the cover while retaining stale geometry and measurement time") func fallbackCoverRemoval() {
        let now = Date().addingTimeInterval(-7 * 3600)
        let reading = GlucoseData(glucose: 142, date: now, direction: nil)
        let state = LiveActivityAttributes.ContentState(
            new: reading, prev: nil, units: .mmolL, chart: [reading],
            settings: TrioSettings(), determination: nil, iob: 3,
            override: nil, tempTarget: nil, widgetItems: [],
            privateDisplay: true, privateCover: Data([1, 2, 3])
        )
        let fallback = LiveActivityAttributes.ContentState.privateFallback(previous: state, settings: TrioSettings(), cover: nil)
        #expect(fallback.privacy?.cover == nil)
        #expect(fallback.privacy?.measuredAt == state.privacy?.measuredAt)
        #expect(fallback.privacy?.heights == state.privacy?.heights)
        #expect(fallback.privacy?.color == state.privacy?.color)
        #expect(fallback.privacy?.isStale(at: Date()) == true)
    }

    @Test("Non-private 1-minute readings stay within ActivityKit 4KB budget") func nonPrivatePayloadBudget() throws {
        let now = Date()
        let readings = (0 ..< 360).map {
            GlucoseData(glucose: 110 + ($0 % 40), date: now.addingTimeInterval(-Double($0) * 60), direction: .flat)
        }
        var simpleSettings = TrioSettings()
        simpleSettings.lockScreenView = .simple
        simpleSettings.smartStackView = .simple
        let simpleState = LiveActivityAttributes.ContentState(
            new: readings[0], prev: readings[1], units: .mmolL, chart: readings,
            settings: simpleSettings, determination: nil, iob: 1.5,
            override: nil, tempTarget: nil, widgetItems: LiveActivityAttributes.LiveActivityItem.defaultItems,
            privateDisplay: false
        )
        #expect(simpleState.detailedViewState.chart.isEmpty)
        #expect(simpleState.date == readings[0].date)
        #expect(try JSONEncoder().encode(simpleState).count < 4096)

        var detailedSettings = TrioSettings()
        detailedSettings.lockScreenView = .detailed
        detailedSettings.displayGlucoseForecasts = true
        detailedSettings.forecastDisplayType = .lines
        let forecast = (0 ..< 24).map { 110 + $0 }
        let det = DeterminationData(
            cob: 20, tdd: 40, target: 100, date: now,
            minForecast: forecast, maxForecast: forecast.map { $0 + 15 },
            forecastLines: [
                (type: "iob", values: forecast),
                (type: "cob", values: forecast),
                (type: "uam", values: forecast),
                (type: "zt", values: forecast)
            ]
        )
        let detailedState = LiveActivityAttributes.ContentState(
            new: readings[0], prev: readings[1], units: .mmolL, chart: readings,
            settings: detailedSettings, determination: det, iob: 2.0,
            override: nil, tempTarget: nil, widgetItems: LiveActivityAttributes.LiveActivityItem.defaultItems,
            privateDisplay: false
        )
        #expect(detailedState.detailedViewState.chart.count <= 54)
        let fitted = detailedState.fittedForActivityKit()
        #expect(try JSONEncoder().encode(fitted).count <= 3400)
        #expect(try JSONEncoder().encode(fitted).count < 4096)
    }

    @Test("Live Activity teardown cooldown enforces SpringBoard slot release window")
    @MainActor func teardownCooldown() {
        let now = Date()
        #expect(LiveActivityLifecycle.cooldownRemaining(since: nil, now: now, cooldown: 2.0) == 0)
        let after3ms = LiveActivityLifecycle.cooldownRemaining(since: now.addingTimeInterval(-0.003), now: now, cooldown: 2.0)
        #expect(after3ms > 1.99 && after3ms <= 2.0)
        #expect(LiveActivityLifecycle.cooldownRemaining(since: now.addingTimeInterval(-2.5), now: now, cooldown: 2.0) == 0)
    }

    @Test("Live Activity proactive recreation refreshes foreground activities after 7.0 hours")
    @MainActor func proactiveRecreationWindow() {
        let now = Date()
        #expect(LiveActivityLifecycle.proactiveRecreationAge == 7.0 * 3600)
        #expect(!LiveActivityLifecycle.needsProactiveRecreation(startedAt: now.addingTimeInterval(-6.0 * 3600), now: now))
        #expect(!LiveActivityLifecycle.needsProactiveRecreation(startedAt: now.addingTimeInterval(-7.0 * 3600), now: now))
        #expect(LiveActivityLifecycle.needsProactiveRecreation(startedAt: now.addingTimeInterval(-(7.0 * 3600 + 1)), now: now))
    }

    @Test("ContentState uses stable defaults so unchanged snapshots deduplicate")
    func stableDeduplicationDefaults() {
        let readingDate = Date().addingTimeInterval(-60)
        let reading = GlucoseData(glucose: 120, date: readingDate, direction: .flat)
        let det1 = DeterminationData(cob: 10, tdd: 30, target: 100, date: readingDate, minForecast: [], maxForecast: [], forecastLines: [])
        let det2 = DeterminationData(cob: 10, tdd: 30, target: 100, date: readingDate.addingTimeInterval(30), minForecast: [], maxForecast: [], forecastLines: [])

        let private1 = LiveActivityAttributes.ContentState(
            new: reading, prev: nil, units: .mmolL, chart: [reading],
            settings: TrioSettings(), determination: det1, iob: 1.0,
            override: nil, tempTarget: nil, widgetItems: [], privateDisplay: true
        )
        let private2 = LiveActivityAttributes.ContentState(
            new: reading, prev: nil, units: .mmolL, chart: [reading],
            settings: TrioSettings(), determination: det2, iob: 1.0,
            override: nil, tempTarget: nil, widgetItems: [], privateDisplay: true
        )
        #expect(private1 == private2)
        #expect(private1.date == nil)
        #expect(private1.detailedViewState.overrideDate == .distantPast)
        #expect(private1.detailedViewState.tempTargetDate == .distantPast)

        let public1 = LiveActivityAttributes.ContentState(
            new: reading, prev: nil, units: .mmolL, chart: [reading],
            settings: TrioSettings(), determination: det1, iob: 1.0,
            override: nil, tempTarget: nil, widgetItems: [], privateDisplay: false
        )
        let public2 = LiveActivityAttributes.ContentState(
            new: reading, prev: nil, units: .mmolL, chart: [reading],
            settings: TrioSettings(), determination: det1, iob: 1.0,
            override: nil, tempTarget: nil, widgetItems: [], privateDisplay: false
        )
        #expect(public1 == public2)
        #expect(public1.detailedViewState.overrideDate == .distantPast)
        #expect(public1.detailedViewState.tempTargetDate == .distantPast)
    }
}
