#if canImport(UIKit)
import PhotosUI
import PrivacyKit
import SwiftUI
import UIKit

public struct PrivacySettingsView: View {
    @ObservedObject private var lock = PrivacyLockController.shared
    @AppStorage(PrivacyPreference.displayKey) private var privateDisplay = false
    @AppStorage(PrivacyPreference.alertsKey) private var privateAlerts = false
    @AppStorage(PrivacyPreference.biometricsKey) private var biometrics = false
    @AppStorage(PrivacyPreference.patternTraceKey) private var patternTrace = false
    @AppStorage(PrivacyPreference.paletteKey) private var palette = PrivacyPalettePreset.quiet.rawValue
    @AppStorage(PrivacyPreference.meterStyleKey) private var meterStyle = PrivacyMeterStyle.bars.rawValue
    @AppStorage(PrivacyPreference.colorModeKey) private var colorMode = PrivacyColorMode.perPoint.rawValue
    @AppStorage(PrivacyPreference.showBaselineKey) private var showBaseline = true
    @AppStorage(PrivacyPreference.coverModeKey) private var coverMode = PrivacyCoverMode.preset.rawValue
    @AppStorage(PrivacyPreference.coverPresetKey) private var coverPreset = PrivacyCoverPreset.vinylDark.rawValue
    @AppStorage(PrivacyPreference.coverSeedKey) private var coverSeed = 1
    @State private var showSetup = false
    @State private var method = PrivacyVault.method
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var coverSelectionGeneration = UUID()
    @State private var loadingCover = false
    @State private var cover = UserDefaults.standard.data(forKey: PrivacyPreference.coverKey)
    @State private var boundaryText = PrivacyPalette.stored().boundaries.map { formatBoundary($0) }
    @State private var saturationDraft: Double = PrivacyPreference.storedSaturation()
        ?? PrivacyPalettePreset.stored().recommendedTuning.saturation
    @State private var brightnessDraft: Double = PrivacyPreference.storedBrightness()
        ?? PrivacyPalettePreset.stored().recommendedTuning.brightness
    @State private var coverBrightnessDraft: Double = PrivacyPreference.storedCoverBrightness()
    @State private var isCustomTuning: Bool = PrivacyPreference.storedSaturation() != nil || PrivacyPreference.storedBrightness() != nil
    @State private var message: String?

    private static let bandLabels = ["<3", "3–4", "4–5", "5–6", "6–7", "7–8", "≥8"]

    public init() {}

    public var body: some View {
        Form {
            Section {
                Toggle(privacyText("Private Live Activity"), isOn: protected($privateDisplay))
                Toggle(privacyText("Private alert wording"), isOn: protected($privateAlerts))
                Text(privacyText("Private activities show a cover and disguised waveform. Public alerts say Attention. Existing alert sounds and schedules still apply."))
                    .font(.footnote).foregroundStyle(.secondary)
                Text(privacyText("System alarms already ringing keep their original title until stopped. Enable alert privacy before an alarm starts."))
                    .font(.footnote).foregroundStyle(.secondary)
            }

            Section(privacyText("Display appearance")) {
                VStack(spacing: 10) {
                    // Compact Dynamic Island live preview
                    HStack {
                        PrivacyCoverView(data: previewCoverData, preset: previewCoverPreset, size: 20, brightness: coverBrightnessDraft)
                        Spacer()
                        PrivacyWaveformView(state: previewState, stale: false, height: 18, presentation: .compact)
                    }
                    .padding(.horizontal, 12)
                    .frame(width: 132, height: 34)
                    .background(Color.black, in: Capsule())
                    .overlay(Capsule().strokeBorder(.white.opacity(0.12), lineWidth: 0.7))

                    // Lock Screen compact card live preview
                    HStack {
                        PrivacyCoverView(data: previewCoverData, preset: previewCoverPreset, size: 22, brightness: coverBrightnessDraft)
                        Spacer(minLength: 12)
                        PrivacyWaveformView(state: previewState, stale: false, height: 22, presentation: .compact)
                            .frame(width: 24, height: 22)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color(red: 0.08, green: 0.08, blue: 0.10), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(.white.opacity(0.10), lineWidth: 0.7))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)

                Picker(privacyText("Waveform style"), selection: protected($meterStyle)) {
                    Text(privacyText("Audio bars")).tag(PrivacyMeterStyle.bars.rawValue)
                    Text(privacyText("Band percentage bars")).tag(PrivacyMeterStyle.bandBars.rawValue)
                    Text(privacyText("Fluid wave")).tag(PrivacyMeterStyle.wave.rawValue)
                    Text(privacyText("Pulse dots")).tag(PrivacyMeterStyle.dots.rawValue)
                }

                Picker(privacyText("Coloring mode"), selection: protected($colorMode)) {
                    Text(privacyText("7-color per reading")).tag(PrivacyColorMode.perPoint.rawValue)
                    Text(privacyText("Monochrome fade")).tag(PrivacyColorMode.monochrome.rawValue)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(privacyText("Recommended palettes"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        ForEach(PrivacyPalettePreset.allCases) { item in
                            let isSelected = !isCustomTuning && palette == item.rawValue
                            Button {
                                applyRecommendedPalette(item)
                            } label: {
                                Text(privacyText(shortPaletteName(item)))
                                    .font(.footnote.weight(isSelected ? .semibold : .regular))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(isSelected ? Color.accentColor.opacity(0.18) : Color(.tertiarySystemFill))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.vertical, 2)

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(privacyText("Saturation"))
                        Spacer()
                        Text("\(Int((saturationDraft * 100).rounded()))%")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    Slider(
                        value: $saturationDraft,
                        in: PrivacyPreference.saturationRange,
                        step: 0.01
                    ) { editing in
                        if editing {
                            isCustomTuning = true
                        } else {
                            commitCustomTuning()
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(privacyText("Brightness"))
                        Spacer()
                        Text("\(Int((brightnessDraft * 100).rounded()))%")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    Slider(
                        value: $brightnessDraft,
                        in: PrivacyPreference.brightnessRange,
                        step: 0.01
                    ) { editing in
                        if editing {
                            isCustomTuning = true
                        } else {
                            commitCustomTuning()
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(privacyText("Cover brightness"))
                        Spacer()
                        Text("\(Int((coverBrightnessDraft * 100).rounded()))%")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    Slider(
                        value: $coverBrightnessDraft,
                        in: PrivacyPreference.coverBrightnessRange,
                        step: 0.01
                    ) { editing in
                        if !editing {
                            commitCoverBrightness()
                        }
                    }
                }

                HStack(spacing: 4) {
                    ForEach(0 ..< 7, id: \.self) { index in
                        VStack(spacing: 3) {
                            Capsule()
                                .fill(selectedColors[index].swiftUIColor)
                                .frame(height: 8)
                            Text(verbatim: Self.bandLabels[index])
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 2)
                .accessibilityHidden(true)

                Toggle(privacyText("Show 5.0 reference line"), isOn: protected($showBaseline))

                NavigationLink {
                    PrivacyColorRangesView(
                        lock: lock,
                        selectedColors: selectedColors,
                        boundaryText: $boundaryText,
                        message: $message,
                        onSave: saveBoundaries,
                        onReset: resetBoundaries
                    )
                } label: {
                    HStack {
                        Text(privacyText("Color ranges"))
                        Spacer()
                        Text(boundaryText.joined(separator: " / "))
                            .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                }

                Text(privacyText("Default seven-band scale maps cooler hues to lower values and warmer hues to higher values. Heights focus on 2.5–11.5 mmol/L so subtle changes stay readable."))
                    .font(.footnote).foregroundStyle(.secondary)
            }

            Section(privacyText("Cover")) {
                Picker(privacyText("Cover mode"), selection: protected($coverMode)) {
                    Text(privacyText("Built-in cover")).tag(PrivacyCoverMode.preset.rawValue)
                    Text(privacyText("Random (dark matte)")).tag(PrivacyCoverMode.randomDark.rawValue)
                    Text(privacyText("Random (all 16)")).tag(PrivacyCoverMode.randomAll.rawValue)
                    Text(privacyText("Custom photo")).tag(PrivacyCoverMode.photo.rawValue)
                }

                switch resolvedCoverMode {
                case .preset:
                    VStack(alignment: .leading, spacing: 8) {
                        Text(privacyText("Dark matte")).font(.caption).foregroundStyle(.secondary)
                        coverGrid(PrivacyCoverPreset.darkCases)
                        Text(privacyText("Classic vivid")).font(.caption).foregroundStyle(.secondary).padding(.top, 4)
                        coverGrid(PrivacyCoverPreset.vividCases)
                    }
                    .padding(.vertical, 4)

                case .randomDark, .randomAll:
                    HStack(spacing: 12) {
                        PrivacyCoverView(data: nil, preset: previewCoverPreset, size: 36, brightness: coverBrightnessDraft)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(privacyText(coverName(previewCoverPreset ?? .vinylDark))).font(.subheadline)
                            Text(privacyText("Rotates automatically when the Live Activity is recreated."))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(privacyText("Shuffle")) {
                            lock.requireAuthentication {
                                coverSeed = coverSeed &+ 1
                                PrivacyPreference.record(stage: "cover", outcome: "changed")
                                PrivacyPreference.notifyChanged()
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(.vertical, 2)

                case .photo:
                    HStack {
                        PrivacyCoverView(data: cover, preset: .vinylDark, size: 36, brightness: coverBrightnessDraft)
                        PhotosPicker(selection: $selectedPhoto, matching: .images, preferredItemEncoding: .compatible) {
                            Text(privacyText("Choose from Photos"))
                        }
                    }
                    if loadingCover { ProgressView(privacyText("Loading cover…")) }
                    if cover != nil {
                        Button(privacyText("Use built-in cover")) {
                            lock.requireAuthentication {
                                coverSelectionGeneration = UUID()
                                selectedPhoto = nil
                                loadingCover = false
                                UserDefaults.standard.removeObject(forKey: PrivacyPreference.coverKey)
                                cover = nil
                                coverMode = PrivacyCoverMode.preset.rawValue
                                PrivacyPreference.record(stage: "cover", outcome: "reset")
                                PrivacyPreference.notifyChanged()
                            }
                        }
                    }
                }
            }

            Section(privacyText("Viewing lock")) {
                Picker(privacyText("Unlock method"), selection: unlockMethodBinding) {
                    Text(privacyText("4-digit PIN")).tag(PrivacyLockMethod.pin)
                    Text(privacyText("Pattern")).tag(PrivacyLockMethod.pattern)
                }
                if method == .pattern {
                    Toggle(privacyText("Show pattern trace"), isOn: protected($patternTrace))
                    Text(privacyText("When off, pattern input shows neither the path nor selected dots."))
                        .font(.footnote).foregroundStyle(.secondary)
                }
                if lock.configured {
                    Button(privacyText("Change PIN or pattern")) { lock.requireAuthentication { showSetup = true } }
                    Toggle(privacyText("Allow Face ID or Touch ID"), isOn: protected($biometrics))
                    Button(privacyText("Lock now")) { lock.lockNow() }
                    Button(privacyText("Turn off viewing lock"), role: .destructive) {
                        lock.requireAuthentication { lock.disable() }
                    }
                } else {
                    Button(privacyText("Set up viewing lock")) { showSetup = true }
                }
                Text(privacyText("The viewing lock covers the app when you leave it. Data collection, automation and alarms run independently. A forgotten code can be reset after iPhone device-owner authentication."))
                    .font(.footnote).foregroundStyle(.secondary)
            }
            if let message { Text(message).font(.footnote).foregroundStyle(.secondary) }
        }
        .navigationTitle(privacyText("Privacy Protection"))
        .onAppear {
            method = lock.method
            if PrivacyMeterStyle(rawValue: meterStyle) == nil { meterStyle = PrivacyMeterStyle.bars.rawValue }
            if PrivacyPalettePreset(rawValue: palette) == nil { palette = PrivacyPalettePreset.quiet.rawValue }
            if PrivacyColorMode(rawValue: colorMode) == nil { colorMode = PrivacyColorMode.perPoint.rawValue }
            if PrivacyCoverMode(rawValue: coverMode) == nil { coverMode = PrivacyCoverMode.stored().rawValue }
            if PrivacyCoverPreset(rawValue: coverPreset) == nil { coverPreset = PrivacyCoverPreset.vinylDark.rawValue }
            boundaryText = PrivacyPalette.stored().boundaries.map { Self.formatBoundary($0) }
            syncTuningDraftFromStorage()
        }
        .sheet(isPresented: $showSetup, onDismiss: { method = lock.method }) {
            PrivacyLockSetup(method: method, controller: lock)
        }
        .task(id: selectedPhoto) { await loadCover() }
    }

    private func coverGrid(_ items: [PrivacyCoverPreset]) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(items) { item in
                let selected = item.rawValue == coverPreset
                Button {
                    lock.requireAuthentication {
                        coverPreset = item.rawValue
                        PrivacyPreference.record(stage: "cover", outcome: "changed")
                        PrivacyPreference.notifyChanged()
                    }
                } label: {
                    VStack(spacing: 4) {
                        PrivacyCoverView(data: nil, preset: item, size: 42)
                            .overlay(
                                RoundedRectangle(cornerRadius: 42 * 0.22, style: .continuous)
                                    .strokeBorder(selected ? Color.accentColor : Color.clear, lineWidth: 2)
                            )
                        Text(privacyText(coverName(item)))
                            .font(.caption2)
                            .foregroundStyle(selected ? .primary : .secondary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 2)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func coverName(_ preset: PrivacyCoverPreset) -> String {
        switch preset {
        case .vinylDark: return "Matte vinyl"
        case .duskDark: return "Dusk mist"
        case .mistDark: return "Dark aurora"
        case .oceanDark: return "Deep tide"
        case .monolithDark: return "Dark geo"
        case .cassetteDark: return "Matte tape"
        case .moonDark: return "Silver moon"
        case .frostDark: return "Cold frost"
        case .vinylVivid: return "Classic vinyl"
        case .sunsetVivid: return "Sunset glow"
        case .auroraVivid: return "Nordic aurora"
        case .oceanVivid: return "Moon ocean"
        case .bauhausVivid: return "Bauhaus"
        case .cassetteVivid: return "Lo-Fi tape"
        case .moonVivid: return "Night moon"
        case .frostVivid: return "Frost sheen"
        }
    }

    private var resolvedCoverMode: PrivacyCoverMode { PrivacyCoverMode.resolved(rawValue: coverMode) }
    private var selectedCoverPreset: PrivacyCoverPreset { PrivacyCoverPreset.resolved(rawValue: coverPreset) }
    private var previewCoverPreset: PrivacyCoverPreset? {
        PrivacyCoverMode.resolvedPreset(mode: resolvedCoverMode, selected: selectedCoverPreset, seed: coverSeed)
    }
    private var previewCoverData: Data? { resolvedCoverMode == .photo ? cover : nil }

    private var unlockMethodBinding: Binding<PrivacyLockMethod> {
        Binding(
            get: { method },
            set: { newMethod in
                guard newMethod != method else { return }
                if lock.configured {
                    lock.requireAuthentication {
                        method = newMethod
                        showSetup = true
                    }
                } else {
                    method = newMethod
                }
            }
        )
    }

    private func protected<Value>(_ binding: Binding<Value>) -> Binding<Value> {
        Binding(get: { binding.wrappedValue }, set: { value in
            lock.requireAuthentication {
                binding.wrappedValue = value
                PrivacyPreference.record(stage: "settings", outcome: "changed")
                PrivacyPreference.notifyChanged()
            }
        })
    }

    private var activePalette: PrivacyPalette {
        let preset = PrivacyPalettePreset.resolved(rawValue: palette)
        return PrivacyPalette(
            boundaries: PrivacyPalette.stored().boundaries,
            preset: preset,
            saturation: isCustomTuning ? saturationDraft : nil,
            brightness: isCustomTuning ? brightnessDraft : nil
        )
    }

    private var selectedColors: [PrivacyColor] {
        activePalette.resolvedColors
    }

    private func shortPaletteName(_ preset: PrivacyPalettePreset) -> String {
        switch preset {
        case .quiet: return "Quiet"
        case .clarity: return "Clear"
        case .pastel: return "Pastel"
        case .cinema: return "Film"
        }
    }

    private func syncTuningDraftFromStorage() {
        let preset = PrivacyPalettePreset.resolved(rawValue: palette)
        let savedS = PrivacyPreference.storedSaturation()
        let savedB = PrivacyPreference.storedBrightness()
        isCustomTuning = savedS != nil || savedB != nil
        saturationDraft = savedS ?? preset.recommendedTuning.saturation
        brightnessDraft = savedB ?? preset.recommendedTuning.brightness
        coverBrightnessDraft = PrivacyPreference.storedCoverBrightness()
    }

    private func applyRecommendedPalette(_ preset: PrivacyPalettePreset) {
        lock.requireAuthentication {
            palette = preset.rawValue
            UserDefaults.standard.removeObject(forKey: PrivacyPreference.saturationKey)
            UserDefaults.standard.removeObject(forKey: PrivacyPreference.brightnessKey)
            isCustomTuning = false
            saturationDraft = preset.recommendedTuning.saturation
            brightnessDraft = preset.recommendedTuning.brightness
            PrivacyPreference.record(stage: "settings", outcome: "changed")
            PrivacyPreference.notifyChanged()
        }
    }

    private func commitCustomTuning() {
        let targetS = PrivacyPreference.clampedSaturation(saturationDraft)
        let targetB = PrivacyPreference.clampedBrightness(brightnessDraft)
        lock.requireAuthentication({
            UserDefaults.standard.set(targetS, forKey: PrivacyPreference.saturationKey)
            UserDefaults.standard.set(targetB, forKey: PrivacyPreference.brightnessKey)
            isCustomTuning = true
            saturationDraft = targetS
            brightnessDraft = targetB
            PrivacyPreference.record(stage: "settings", outcome: "changed")
            PrivacyPreference.notifyChanged()
        }, onCancel: {
            syncTuningDraftFromStorage()
        })
    }

    private func commitCoverBrightness() {
        let target = PrivacyPreference.clampedCoverBrightness(coverBrightnessDraft)
        lock.requireAuthentication({
            if Int((target * 100).rounded()) >= 100 {
                UserDefaults.standard.removeObject(forKey: PrivacyPreference.coverBrightnessKey)
                coverBrightnessDraft = 1.0
            } else {
                UserDefaults.standard.set(target, forKey: PrivacyPreference.coverBrightnessKey)
                coverBrightnessDraft = target
            }
            PrivacyPreference.record(stage: "cover", outcome: "changed")
            PrivacyPreference.notifyChanged()
        }, onCancel: {
            syncTuningDraftFromStorage()
        })
    }

    private var previewState: PrivacyActivityState {
        let now = Date()
        let style = PrivacyMeterStyle.resolved(rawValue: meterStyle)
        let cMode = PrivacyColorMode.resolved(rawValue: colorMode)
        let sampleValuesMmolL: [Double] = [2.8, 3.3, 3.8, 4.3, 4.7, 5.1, 5.4, 5.8, 6.2, 6.7, 7.2, 7.6, 8.2, 8.6]
        let readings = sampleValuesMmolL.enumerated().map { idx, mmol in
            PrivacyReading(mgDL: mmol * 18.0, date: now.addingTimeInterval(-Double((sampleValuesMmolL.count - 1 - idx) * 300)))
        }
        return PrivacyActivityState(
            readings: readings,
            now: now,
            palette: activePalette,
            cover: previewCoverData,
            meterStyle: style,
            colorMode: cMode,
            showBaseline: showBaseline,
            coverPreset: previewCoverPreset,
            coverBrightness: coverBrightnessDraft
        )
    }

    private static func formatBoundary(_ value: Double) -> String {
        value.rounded() == value ? String(Int(value)) : String(format: "%.1f", value)
    }

    private func saveBoundaries() {
        let values = boundaryText.compactMap { Double($0.replacingOccurrences(of: ",", with: ".")) }
        guard PrivacyPalette.isValid(values) else {
            message = privacyText("Enter six increasing boundaries between 1 and 30, separated by at least 0.5 mmol/L.")
            return
        }
        lock.requireAuthentication {
            UserDefaults.standard.set(values, forKey: PrivacyPreference.boundariesKey)
            message = privacyText("Color ranges saved.")
            PrivacyPreference.record(stage: "settings", outcome: "changed")
            PrivacyPreference.notifyChanged()
        }
    }

    private func resetBoundaries() {
        lock.requireAuthentication {
            let defaults = PrivacyPalette.defaultBoundaries
            UserDefaults.standard.set(defaults, forKey: PrivacyPreference.boundariesKey)
            boundaryText = defaults.map { Self.formatBoundary($0) }
            message = privacyText("Color ranges reset to 3 / 4 / 5 / 6 / 7 / 8.")
            PrivacyPreference.record(stage: "settings", outcome: "changed")
            PrivacyPreference.notifyChanged()
        }
    }

    @MainActor private func loadCover() async {
        guard let photo = selectedPhoto else { return }
        let generation = UUID()
        coverSelectionGeneration = generation
        loadingCover = true
        message = nil
        defer {
            if generation == coverSelectionGeneration {
                loadingCover = false
                // Do not clear a newer selection whose task has not started yet.
                if selectedPhoto == photo { selectedPhoto = nil }
            }
        }
        do {
            guard let data = try await photo.loadTransferable(type: Data.self) else { throw PrivacyVaultError.storage }
            try Task.checkCancellation()
            guard generation == coverSelectionGeneration, selectedPhoto == photo else { return }
            guard let thumbnail = await PrivacyCoverImage.makeThumbnail(data) else {
                message = privacyText("This image could not be processed into a cover. Try another image.")
                PrivacyPreference.record(stage: "cover", outcome: "failed")
                return
            }
            lock.requireAuthentication {
                guard generation == coverSelectionGeneration, selectedPhoto == nil || selectedPhoto == photo else { return }
                UserDefaults.standard.set(thumbnail, forKey: PrivacyPreference.coverKey)
                cover = thumbnail
                coverMode = PrivacyCoverMode.photo.rawValue
                message = nil
                PrivacyPreference.record(stage: "cover", outcome: "succeeded")
                PrivacyPreference.notifyChanged()
            }
        } catch {
            guard !Task.isCancelled, generation == coverSelectionGeneration, selectedPhoto == photo else { return }
            message = privacyText("The photo could not be read or downloaded. Check your connection and try again.")
            PrivacyPreference.record(stage: "cover", outcome: "failed")
        }
    }
}

private struct PrivacyColorRangesView: View {
    @ObservedObject var lock: PrivacyLockController
    let selectedColors: [PrivacyColor]
    @Binding var boundaryText: [String]
    @Binding var message: String?
    let onSave: () -> Void
    let onReset: () -> Void

    private let bandLabels = [
        "Band 1 upper limit",
        "Band 2 upper limit",
        "Band 3 upper limit",
        "Band 4 upper limit",
        "Band 5 upper limit",
        "Band 6 upper limit"
    ]

    var body: some View {
        Form {
            Section {
                ForEach(0 ..< 6, id: \.self) { index in
                    HStack {
                        Circle().fill(selectedColors[index].swiftUIColor).frame(width: 12, height: 12)
                        Text(privacyText(bandLabels[index]))
                        TextField("mmol/L", text: $boundaryText[index]).keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text(verbatim: "mmol/L").foregroundStyle(.secondary)
                    }
                }
                HStack {
                    Circle().fill(selectedColors[6].swiftUIColor).frame(width: 12, height: 12)
                    Text(privacyText("Values above the final limit use this color."))
                }
            } footer: {
                Text(privacyText("Display ranges are independent of alarm thresholds. Heights focus on 2.5–11.5 mmol/L. Missing readings leave a dim slot. After six minutes without a new reading, a muted paused state keeps the layout discreet."))
            }
            Section {
                Button(privacyText("Save color ranges"), action: onSave)
                Button(privacyText("Reset to 3 / 4 / 5 / 6 / 7 / 8"), action: onReset)
                if let message {
                    Text(message).font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(privacyText("Color ranges"))
    }
}

private struct PrivacyLockSetup: View {
    let method: PrivacyLockMethod
    @ObservedObject var controller: PrivacyLockController
    @Environment(\.dismiss) private var dismiss
    @State private var first: String?
    @State private var value = ""
    @State private var busy = false
    @State private var message: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text(privacyText(first == nil ? "Enter a new code." : "Repeat the code to confirm."))
                if method == .pattern {
                    Text(privacyText("Use at least four dots. Trace visibility follows Privacy settings."))
                        .font(.footnote).foregroundStyle(.secondary)
                }
                PrivacySecretInput(method: method, value: $value, onComplete: accept).disabled(busy)
                if let message { Text(message).font(.footnote) }
            }
            .padding()
            .navigationTitle(privacyText("Set up viewing lock"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(privacyText("Cancel")) { dismiss() }.disabled(busy)
                }
            }
        }
        .interactiveDismissDisabled(busy)
    }

    private func accept(_ code: String) {
        guard !busy else { return }
        value = ""
        guard let first else { self.first = code; message = nil; return }
        guard first == code else {
            self.first = nil
            message = privacyText("The codes did not match. Start again.")
            return
        }
        busy = true
        Task {
            do {
                try await controller.configure(method: method, secret: code)
                dismiss()
            } catch { message = privacyText("The viewing lock could not be saved.") }
            busy = false
        }
    }
}

public struct PrivacyQuickButton: View {
    @AppStorage(PrivacyPreference.displayKey) private var enabled = false
    public init() {}
    public var body: some View {
        Button {
            // Enabling privacy is safe in public. Revealing numbers requires the viewing lock.
            if enabled {
                PrivacyLockController.shared.requireAuthentication { setEnabled(false) }
            } else { setEnabled(true) }
        } label: {
            Image(systemName: enabled ? "eye.slash" : "eye")
                .font(.system(size: 14)).frame(width: 36, height: 36)
        }
        .accessibilityLabel(Text(privacyText(enabled ? "Show full activity" : "Enable private activity")))
    }
    private func setEnabled(_ value: Bool) {
        enabled = value
        PrivacyPreference.record(stage: "settings", outcome: "changed")
        PrivacyPreference.notifyChanged()
    }
}
#endif
