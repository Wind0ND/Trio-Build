import BackgroundKeepAliveKit
import LoopKit
import SwiftUI
import Swinject

private struct HiroAlarmFormStyle: ViewModifier {
    let title: LocalizedStringKey
    @Environment(\.colorScheme) private var colorScheme
    @Environment(AppState.self) private var appState

    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background(appState.trioBackgroundColor(for: colorScheme))
            .navigationTitle(title)
    }
}

private enum HiroRingPreset: Hashable {
    case inherit
    case seconds30
    case minute1
    case minute2
    case minute5
    case untilStopped
    case off
    case custom

    static func resolve(mode: Int, seconds: Double) -> Self {
        switch HiroAlarmControls.RingMode(rawValue: mode) ?? .inherit {
        case .inherit: return .inherit
        case .untilStopped: return .untilStopped
        case .off: return .off
        case .timed:
            switch Int(seconds.rounded()) {
            case 30: return .seconds30
            case 60: return .minute1
            case 120: return .minute2
            case 300: return .minute5
            default: return .custom
            }
        }
    }

    var label: LocalizedStringKey {
        switch self {
        case .inherit: return "Default (2 minutes)"
        case .seconds30: return "30 seconds"
        case .minute1: return "1 minute"
        case .minute2: return "2 minutes"
        case .minute5: return "5 minutes"
        case .untilStopped: return "Until stopped"
        case .off: return "Mute ringing only"
        case .custom: return "Custom"
        }
    }
}

struct HiroAlarmControlsSettingsView: View {
    let resolver: Resolver
    @ObservedObject private var glucose = GlucoseAlertsStore.shared
    @ObservedObject private var loop = HiroLoopReminderPreferences.shared
    @AppStorage(HiroRapidGlucosePreferences.enabledKey(.rise)) private var riseEnabled = true
    @AppStorage(HiroRapidGlucosePreferences.enabledKey(.fall)) private var fallEnabled = true
    @AppStorage(HiroRapidGlucosePreferences.thresholdKey(.rise)) private var riseRate = 0.20
    @AppStorage(HiroRapidGlucosePreferences.thresholdKey(.fall)) private var fallRate = 0.20
    @State private var quietUntil: Date? = HiroQuietMode.shared.untilDate()

    private var units: GlucoseUnits { resolver.resolve(SettingsManager.self)?.settings.units ?? .mmolL }

    private var windowSummary: String {
        let cfg = glucose.configuration
        let day = String(format: "%02d:%02d", cfg.dayStart.hour, cfg.dayStart.minute)
        let night = String(format: "%02d:%02d", cfg.nightStart.hour, cfg.nightStart.minute)
        return String(format: String(localized: "Day %1$@ · Night %2$@"), day, night)
    }

    private var rapidSummary: String {
        var parts: [String] = []
        let isMmolL = units == .mmolL
        let unitLabel = isMmolL ? String(localized: "mmol/L/min") : String(localized: "mg/dL/min")
        if riseEnabled {
            let formatted = String(format: isMmolL ? "%.2f" : "%.1f", isMmolL ? riseRate : riseRate * 18.0)
            parts.append(String(format: String(localized: "Rise ≥ %@"), "\(formatted) \(unitLabel)"))
        }
        if fallEnabled {
            let formatted = String(format: isMmolL ? "%.2f" : "%.1f", isMmolL ? fallRate : fallRate * 18.0)
            parts.append(String(format: String(localized: "Fall ≥ %@"), "\(formatted) \(unitLabel)"))
        }
        return parts.isEmpty ? String(localized: "Off") : parts.joined(separator: " · ")
    }

    var body: some View {
        Form {
            Section("Schedule & defaults") {
                NavigationLink {
                    HiroQuietModeView(resolver: resolver)
                } label: {
                    HiroAlarmNavLabel(
                        title: "Emergency Quiet Mode",
                        subtitle: quietUntil.flatMap { $0 > Date() ? String(format: String(localized: "Active until %@"), $0.formatted(.timeOfDay)) : nil }
                            ?? String(localized: "Off · Exams & meetings"),
                        symbol: "moon.circle.fill",
                        tint: .indigo
                    )
                }
                NavigationLink {
                    AlarmWindows.RootView(resolver: resolver)
                } label: {
                    HiroAlarmNavLabel(
                        title: "Day & Night Windows",
                        subtitle: windowSummary,
                        symbol: "sun.max.fill",
                        tint: .orange
                    )
                }
                HiroGlobalDefaultRingControls()
            }

            Section("Glucose alarms") {
                ForEach([HiroAlarmControls.Family.urgentLow, .low, .forecastLow, .high], id: \.self) { family in
                    HiroAlarmFamilyLink(family: family, units: units)
                }
                NavigationLink {
                    HiroRapidGlucoseHubView(units: units)
                } label: {
                    HiroAlarmNavLabel(
                        title: "Rapid glucose changes",
                        subtitle: rapidSummary,
                        symbol: "waveform.path.ecg",
                        tint: .red
                    )
                }
            }

            Section("Safety & devices") {
                HiroAlarmFamilyLink(family: .data, units: units)
                NavigationLink {
                    HiroAlarmDetailView(family: .loop, units: units)
                } label: {
                    HiroAlarmNavLabel(
                        title: LocalizedStringKey(HiroAlarmControls.Family.loop.title),
                        subtitle: loop.enabled ? HiroAlarmSummary.ringAndFocus(family: .loop) : String(localized: "Disabled"),
                        symbol: "arrow.triangle.2.circlepath",
                        tint: .blue
                    )
                }
                NavigationLink {
                    HiroDeviceAlarmsHubView(resolver: resolver, units: units)
                } label: {
                    HiroAlarmNavLabel(
                        title: "Pump & CGM alarms",
                        subtitle: String(localized: "Delivery, pump status, CGM and algorithm"),
                        symbol: "sensor.tag.radiowaves.forward.fill",
                        tint: .teal
                    )
                }
            }

            Section("Reminders & advanced") {
                NavigationLink {
                    HiroMealAndCarbsHubView(units: units)
                } label: {
                    HiroAlarmNavLabel(
                        title: "Meal & carb reminders",
                        subtitle: String(localized: "Meal-time and carbs required alerts"),
                        symbol: "fork.knife",
                        tint: .green
                    )
                }
                NavigationLink {
                    HiroAdvancedAlarmsView(resolver: resolver, units: units)
                } label: {
                    HiroAlarmNavLabel(
                        title: "Advanced alarm options",
                        subtitle: String(localized: "Banners, unlisted events and full lists"),
                        symbol: "slider.horizontal.3",
                        tint: .secondary
                    )
                }
            }
        }
        .modifier(HiroAlarmFormStyle(title: "Alarm settings"))
        .onAppear { quietUntil = HiroQuietMode.shared.untilDate() }
        .onReceive(Foundation.NotificationCenter.default.publisher(for: HiroQuietMode.changedNotification)) { _ in
            quietUntil = HiroQuietMode.shared.untilDate()
        }
    }
}

private struct HiroAlarmNavLabel: View {
    let title: LocalizedStringKey
    let subtitle: String
    var symbol: String?
    var tint: Color = .blue

    var body: some View {
        HStack(spacing: 12) {
            if let symbol {
                Image(systemName: symbol)
                    .foregroundStyle(tint)
                    .frame(width: 24)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 2)
    }
}

private enum HiroAlarmSummary {
    static func formatDuration(_ duration: TimeInterval?) -> String {
        guard let duration else { return String(localized: "Until stopped") }
        let rounded = Int(duration.rounded())
        if rounded.isMultiple(of: 60) {
            return String(format: String(localized: "%d minutes"), rounded / 60)
        }
        return String(format: String(localized: "%d seconds"), rounded)
    }

    static func ringAndFocus(family: HiroAlarmControls.Family, defaults: UserDefaults = .standard) -> String {
        let mode = HiroAlarmControls.RingMode(rawValue: defaults.integer(forKey: HiroAlarmControls.key(family, "ringMode"))) ?? .inherit
        let seconds = defaults.object(forKey: HiroAlarmControls.key(family, "seconds")) as? Double ?? HiroAlarmControls.defaultRingDuration
        if mode == .off {
            return String(localized: "Mute ringing only")
        }
        let duration = HiroAlarmControls.duration(mode: mode, seconds: seconds, defaults: defaults)
        if mode == .inherit {
            return String(format: String(localized: "Default (%@)"), formatDuration(duration))
        }
        return formatDuration(duration)
    }
}

private struct HiroGlobalDefaultRingControls: View {
    @AppStorage(HiroAlarmControls.defaultRingModeKey) private var mode = HiroAlarmControls.RingMode.timed.rawValue
    @AppStorage(HiroAlarmControls.defaultRingSecondsKey) private var seconds = HiroAlarmControls.defaultRingDuration

    private var presetBinding: Binding<HiroRingPreset> {
        Binding(
            get: {
                let effectiveMode = mode == HiroAlarmControls.RingMode.untilStopped.rawValue
                    ? HiroAlarmControls.RingMode.untilStopped.rawValue
                    : HiroAlarmControls.RingMode.timed.rawValue
                return HiroRingPreset.resolve(mode: effectiveMode, seconds: seconds)
            },
            set: { preset in
                switch preset {
                case .seconds30:
                    mode = HiroAlarmControls.RingMode.timed.rawValue; seconds = 30
                case .minute1:
                    mode = HiroAlarmControls.RingMode.timed.rawValue; seconds = 60
                case .minute2, .inherit, .off:
                    mode = HiroAlarmControls.RingMode.timed.rawValue; seconds = 120
                case .minute5:
                    mode = HiroAlarmControls.RingMode.timed.rawValue; seconds = 300
                case .untilStopped:
                    mode = HiroAlarmControls.RingMode.untilStopped.rawValue
                case .custom:
                    mode = HiroAlarmControls.RingMode.timed.rawValue
                    if [30, 60, 120, 300].contains(Int(seconds.rounded())) || !(1 ... 3600).contains(seconds) {
                        seconds = 90
                    }
                }
            }
        )
    }

    var body: some View {
        Picker("Default ringing duration", selection: presetBinding) {
            ForEach([HiroRingPreset.seconds30, .minute1, .minute2, .minute5, .untilStopped, .custom], id: \.self) { preset in
                Text(preset.label).tag(preset)
            }
        }
        if presetBinding.wrappedValue == .custom {
            Stepper(value: $seconds, in: 10 ... 3600, step: 10) {
                LabeledContent("Custom seconds", value: String(format: String(localized: "%d seconds"), Int(seconds.rounded())))
            }
        }
    }
}

private struct HiroAlarmFamilyLink: View {
    let family: HiroAlarmControls.Family
    let units: GlucoseUnits
    @ObservedObject private var glucose = GlucoseAlertsStore.shared
    @AppStorage private var ringMode: Int
    @AppStorage private var seconds: Double
    @AppStorage(HiroAlarmControls.defaultRingModeKey) private var defaultRingMode = HiroAlarmControls.RingMode.timed.rawValue
    @AppStorage(HiroAlarmControls.defaultRingSecondsKey) private var defaultRingSeconds = HiroAlarmControls.defaultRingDuration

    init(family: HiroAlarmControls.Family, units: GlucoseUnits) {
        self.family = family
        self.units = units
        _ringMode = AppStorage(wrappedValue: 0, HiroAlarmControls.key(family, "ringMode"))
        _seconds = AppStorage(wrappedValue: HiroAlarmControls.defaultRingDuration, HiroAlarmControls.key(family, "seconds"))
    }

    private var native: [GlucoseAlert] {
        glucose.alerts.filter { HiroAlarmControls.family(manager: "Trio", identifier: "glucose." + $0.type.rawValue) == family }
    }

    private var subtitle: String {
        if !native.isEmpty {
            let enabled = native.filter(\.shouldEvaluate)
            guard !enabled.isEmpty else { return String(localized: "Disabled") }
            return enabled.map { alarm in
                let value: String
                if alarm.type.isRateDriven {
                    value = GlucoseAlertType.formattedRate(alarm.thresholdMgDL, units: units)
                } else if alarm.type == .carbsRequired {
                    value = "\(alarm.thresholdMgDL) g"
                } else {
                    value = "\(alarm.thresholdMgDL.formatted(for: units)) \(units.rawValue)"
                }
                let muted = alarm.playsSound ? "" : " · " + String(localized: "Sound is off")
                return value + " · " + alarm.activeOption.displayName + muted
            }.joined(separator: " / ")
        }
        _ = ringMode
        _ = seconds
        _ = defaultRingMode
        _ = defaultRingSeconds
        return HiroAlarmSummary.ringAndFocus(family: family)
    }

    var body: some View {
        NavigationLink {
            HiroAlarmDetailView(family: family, units: units)
        } label: {
            HiroAlarmNavLabel(
                title: LocalizedStringKey(family.title),
                subtitle: subtitle,
                symbol: family.symbol,
                tint: family.tint
            )
        }
    }
}

private struct HiroRapidGlucoseHubView: View {
    let units: GlucoseUnits
    @ObservedObject private var glucose = GlucoseAlertsStore.shared
    @State private var editing: GlucoseAlert?

    private var activeNativeRateAlarms: [GlucoseAlert] {
        glucose.alerts.filter { ($0.type == .risingFast || $0.type == .fallingFast) && $0.shouldEvaluate }
    }

    var body: some View {
        Form {
            if !activeNativeRateAlarms.isEmpty {
                Section {
                    Label("Trio built-in rate alarms are also enabled and may cause duplicate alerts.", systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                        .font(.subheadline)
                    ForEach(activeNativeRateAlarms) { alarm in
                        Button {
                            editing = alarm
                        } label: {
                            HStack {
                                Text(alarm.displayName).foregroundStyle(.primary)
                                Spacer()
                                Text(GlucoseAlertType.formattedRate(alarm.thresholdMgDL, units: units))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            HiroGlucoseRateSettingsSection(rising: true, units: units)
            Section {
                HiroRingPresetControls(family: .rapidRise)
                HiroDirectFocusPicker(family: .rapidRise)
            } header: {
                Text("Rising alert sound & Focus")
            }

            HiroGlucoseRateSettingsSection(rising: false, units: units)
            Section {
                HiroRingPresetControls(family: .rapidFall)
                HiroDirectFocusPicker(family: .rapidFall)
            } header: {
                Text("Falling alert sound & Focus")
            }
        }
        .sheet(item: $editing) { alarm in
            GlucoseAlertEditorView(
                store: glucose,
                initial: alarm,
                isNew: false,
                units: units,
                onDone: { editing = nil },
                onCancel: { editing = nil }
            )
        }
        .modifier(HiroAlarmFormStyle(title: "Rapid glucose changes"))
    }
}

private struct HiroDeviceAlarmsHubView: View {
    let resolver: Resolver
    let units: GlucoseUnits

    var body: some View {
        Form {
            Section("Categories") {
                ForEach([HiroAlarmControls.Family.pumpDelivery, .pumpState, .cgm, .algorithm], id: \.self) { family in
                    HiroAlarmFamilyLink(family: family, units: units)
                }
            }
            Section("Severity & sounds") {
                NavigationLink("Manage device alarm rules") {
                    DeviceAlarms.RootView(resolver: resolver)
                }
            }
        }
        .modifier(HiroAlarmFormStyle(title: "Pump & CGM alarms"))
    }
}

private struct HiroMealAndCarbsHubView: View {
    let units: GlucoseUnits

    var body: some View {
        Form {
            Section("Reminders") {
                HiroAlarmFamilyLink(family: .meal, units: units)
                HiroAlarmFamilyLink(family: .carbs, units: units)
            }
        }
        .modifier(HiroAlarmFormStyle(title: "Meal & carb reminders"))
    }
}

private struct HiroAdvancedAlarmsView: View {
    let resolver: Resolver
    let units: GlucoseUnits
    @AppStorage(HiroAlarmControls.bannersKey) private var banners = false
    @AppStorage(HiroAlarmControls.alarmKitEnabledKey) private var alarmKitEnabled = false

    var body: some View {
        Form {
            Section {
                Toggle("Use system AlarmKit for alerts", isOn: $alarmKitEnabled)
                    .onChange(of: alarmKitEnabled) { _, _ in
                        BackgroundKeepAlive.shared.settingsChanged()
                    }
            } footer: {
                Text("Off by default to protect Dynamic Island stability: glucose, device and data alerts pierce Silence & Focus via Critical Notifications and background audio instead. Medtrum short-temp protection and meal reminders still use system alarms.")
            }
            Section {
                Toggle("Foreground alert banners", isOn: $banners)
            } footer: {
                Text("Show an extra banner at the top while Trio is open. Sound, background reminders and Alert History remain active when this is off.")
            }
            Section("Other categories") {
                HiroAlarmFamilyLink(family: .other, units: units)
            }
            Section("Full upstream lists") {
                NavigationLink("Glucose Alarms") {
                    GlucoseAlerts.RootView(resolver: resolver)
                }
                NavigationLink("Device Alarms") {
                    DeviceAlarms.RootView(resolver: resolver)
                }
            }
        }
        .modifier(HiroAlarmFormStyle(title: "Advanced alarm options"))
    }
}

private struct HiroAlarmDetailView: View {
    let family: HiroAlarmControls.Family
    let units: GlucoseUnits
    @ObservedObject private var glucose = GlucoseAlertsStore.shared
    @ObservedObject private var loop = HiroLoopReminderPreferences.shared
    @State private var editing: GlucoseAlert?
    @State private var showAdvancedEvents = false
    @AppStorage private var ringMode: Int

    init(family: HiroAlarmControls.Family, units: GlucoseUnits) {
        self.family = family
        self.units = units
        _ringMode = AppStorage(wrappedValue: 0, HiroAlarmControls.key(family, "ringMode"))
    }

    private var native: [GlucoseAlert] {
        glucose.alerts.filter { HiroAlarmControls.family(manager: "Trio", identifier: "glucose." + $0.type.rawValue) == family }
    }

    private var hasMutedNativeSound: Bool {
        native.contains { $0.shouldEvaluate && !$0.playsSound }
    }

    private var hasCatalogEvents: Bool {
        !HiroAlarmControls.isGlucose(family) && ![.meal, .data, .rapidRise, .rapidFall].contains(family)
    }

    var body: some View {
        Form {
            if hasMutedNativeSound && ringMode != HiroAlarmControls.RingMode.off.rawValue {
                Section {
                    Label("Sound is off in the underlying alarm rule, so Focus override and ringing duration will not play audio.", systemImage: "speaker.slash.fill")
                        .foregroundStyle(.orange)
                        .font(.subheadline)
                }
            }

            // Part 1: When it alerts
            if !native.isEmpty {
                Section("When it alerts") {
                    ForEach(native) { alarm in
                        Button { editing = alarm } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(alarm.displayName).foregroundStyle(.primary)
                                    Text(detail(alarm)).font(.subheadline).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                            }
                        }.buttonStyle(.plain)
                    }
                }
            }
            if family == .high {
                HiroHighRepeatSection()
            }
            if family == .loop {
                Section {
                    Toggle("Loop timeout reminders", isOn: $loop.enabled)
                } header: {
                    Text("When it alerts")
                } footer: {
                    Text("Notify when automatic dosing has not completed for 20 minutes or longer. Turning this off also disables the two-hour escalation for this reminder.")
                }
            }

            // Part 2: How it rings
            Section {
                HiroRingPresetControls(family: family)
                if [.meal, .data, .rapidRise, .rapidFall].contains(family) {
                    HiroDirectFocusPicker(family: family)
                }
            } header: {
                Text("How it rings")
            } footer: {
                Text("Ringing duration applies to AlarmKit and in-app audio. iOS controls the sound length of ordinary notifications.")
                if ringMode == HiroAlarmControls.RingMode.off.rawValue {
                    Text("Off silences new alerts in this category, including critical alerts. Notifications and alert history stay on.")
                        .foregroundStyle(.orange)
                }
                if family == .pumpDelivery {
                    Text("Medtrum temporary basal cancellation protection will still ring until stopped when Off is selected.")
                }
                if family == .low || family == .urgentLow {
                    Text("A tap on an alert banner only stops that alert. The separate Stop control keeps the shared pause for low and urgent-low alarms.")
                }
                if HiroAlarmControls.isGlucose(family) {
                    Text("If the condition persists, glucose alarms can remind you again 15 minutes after ringing stops.")
                }
            }

            // Part 3: Advanced (collapsed by default)
            if hasCatalogEvents || !native.isEmpty {
                Section("Advanced") {
                    DisclosureGroup("Per-event Focus overrides", isExpanded: $showAdvancedEvents) {
                        HiroFocusSection(family: family)
                    }
                }
            }
        }
        .sheet(item: $editing) { alarm in
            GlucoseAlertEditorView(
                store: glucose,
                initial: alarm,
                isNew: false,
                units: units,
                onDone: { editing = nil },
                onCancel: { editing = nil }
            )
        }
        .modifier(HiroAlarmFormStyle(title: LocalizedStringKey(family.title)))
    }

    private func detail(_ alarm: GlucoseAlert) -> String {
        let value: String
        if alarm.type.isRateDriven {
            value = GlucoseAlertType.formattedRate(alarm.thresholdMgDL, units: units)
        } else if alarm.type == .carbsRequired {
            value = "\(alarm.thresholdMgDL) g"
        } else {
            value = "\(alarm.thresholdMgDL.formatted(for: units)) \(units.rawValue)"
        }
        let state = alarm.shouldEvaluate ? alarm.activeOption.displayName : String(localized: "Disabled")
        return value + " · " + state + (alarm.playsSound ? "" : " · " + String(localized: "Sound is off"))
    }
}

private struct HiroRingPresetControls: View {
    let family: HiroAlarmControls.Family
    @AppStorage private var ringMode: Int
    @AppStorage private var seconds: Double
    @AppStorage(HiroAlarmControls.defaultRingModeKey) private var defaultRingMode = HiroAlarmControls.RingMode.timed.rawValue
    @AppStorage(HiroAlarmControls.defaultRingSecondsKey) private var defaultRingSeconds = HiroAlarmControls.defaultRingDuration

    init(family: HiroAlarmControls.Family) {
        self.family = family
        _ringMode = AppStorage(wrappedValue: 0, HiroAlarmControls.key(family, "ringMode"))
        _seconds = AppStorage(wrappedValue: HiroAlarmControls.defaultRingDuration, HiroAlarmControls.key(family, "seconds"))
    }

    private var presetBinding: Binding<HiroRingPreset> {
        Binding(
            get: { HiroRingPreset.resolve(mode: ringMode, seconds: seconds) },
            set: { preset in
                switch preset {
                case .inherit:
                    ringMode = HiroAlarmControls.RingMode.inherit.rawValue
                case .seconds30:
                    ringMode = HiroAlarmControls.RingMode.timed.rawValue
                    seconds = 30
                case .minute1:
                    ringMode = HiroAlarmControls.RingMode.timed.rawValue
                    seconds = 60
                case .minute2:
                    ringMode = HiroAlarmControls.RingMode.timed.rawValue
                    seconds = 120
                case .minute5:
                    ringMode = HiroAlarmControls.RingMode.timed.rawValue
                    seconds = 300
                case .untilStopped:
                    ringMode = HiroAlarmControls.RingMode.untilStopped.rawValue
                case .off:
                    ringMode = HiroAlarmControls.RingMode.off.rawValue
                case .custom:
                    ringMode = HiroAlarmControls.RingMode.timed.rawValue
                    if ![30, 60, 120, 300].contains(Int(seconds.rounded())) && (1 ... 3600).contains(seconds) {
                        break
                    }
                    seconds = 90
                }
                if family == .data { BackgroundKeepAlive.shared.settingsChanged() }
            }
        )
    }

    private var inheritLabel: String {
        _ = defaultRingMode
        _ = defaultRingSeconds
        return String(format: String(localized: "Default (%@)"), HiroAlarmSummary.formatDuration(HiroAlarmControls.globalDefaultDuration()))
    }

    var body: some View {
        Picker("Ringing duration", selection: presetBinding) {
            ForEach([HiroRingPreset.inherit, .seconds30, .minute1, .minute2, .minute5, .untilStopped, .off, .custom], id: \.self) { preset in
                if preset == .inherit {
                    Text(inheritLabel).tag(preset)
                } else {
                    Text(preset.label).tag(preset)
                }
            }
        }
        if HiroRingPreset.resolve(mode: ringMode, seconds: seconds) == .custom {
            Stepper(value: $seconds, in: 10 ... 3600, step: 10) {
                LabeledContent("Custom seconds", value: String(format: String(localized: "%d seconds"), Int(seconds.rounded())))
            }
        }
    }
}

private struct HiroDirectFocusPicker: View {
    let family: HiroAlarmControls.Family
    @ObservedObject private var glucose = GlucoseAlertsStore.shared
    @AppStorage private var directFocus: HiroFocusWindow

    init(family: HiroAlarmControls.Family) {
        self.family = family
        _directFocus = AppStorage(wrappedValue: HiroAlarmControls.defaultFocus(family), HiroAlarmControls.focusKey(family))
    }

    var body: some View {
        HiroFocusPicker(title: String(localized: "Override Silence & Focus Mode"), selection: $directFocus)
            .onChange(of: directFocus) { _, _ in
                if family == .data { BackgroundKeepAlive.shared.settingsChanged() }
            }
        HiroFocusWindowHelp(configuration: glucose.configuration)
            .font(.footnote)
            .foregroundStyle(.secondary)
    }
}

extension HiroFocusWindow {
    var title: String {
        switch self {
        case .off: return String(localized: "Off")
        case .day: return ActiveOption.day.displayName
        case .night: return ActiveOption.night.displayName
        case .always: return ActiveOption.always.displayName
        }
    }
}

struct HiroFocusPicker: View {
    let title: String
    @Binding var selection: HiroFocusWindow

    var body: some View {
        Picker(title, selection: $selection) {
            ForEach(HiroFocusWindow.allCases, id: \.self) { window in
                Text(window.title).tag(window)
            }
        }
    }
}

struct HiroFocusWindowHelp: View {
    let configuration: GlucoseAlertConfiguration

    private func clock(_ time: TimeOfDay) -> String {
        String(format: "%02d:%02d", time.hour, time.minute)
    }

    var body: some View {
        Text(String(format: String(localized: "Day starts at %1$@ and night at %2$@. Outside the chosen period, notifications follow iOS settings. This does not change when the alarm is enabled."),
                    clock(configuration.dayStart), clock(configuration.nightStart)))
    }
}

private struct HiroFocusSection: View {
    let family: HiroAlarmControls.Family
    @ObservedObject private var glucose = GlucoseAlertsStore.shared
    @ObservedObject private var devices = DeviceAlertsStore.shared

    private var native: [GlucoseAlert] {
        glucose.alerts.filter { HiroAlarmControls.family(manager: "Trio", identifier: "glucose." + $0.type.rawValue) == family }
    }

    private func nativeSelection(_ alarm: GlucoseAlert) -> Binding<HiroFocusWindow> {
        Binding(get: {
            glucose.alerts.first { $0.id == alarm.id }?.focusWindow ?? alarm.focusWindow
        }, set: { window in
            guard var current = glucose.alerts.first(where: { $0.id == alarm.id }) else { return }
            current.focusWindow = window
            glucose.update(current)
        })
    }

    var body: some View {
        if !native.isEmpty {
            ForEach(native) { alarm in
                VStack(alignment: .leading, spacing: 4) {
                    HiroFocusPicker(title: alarm.displayName, selection: nativeSelection(alarm))
                    HStack {
                        Text("Enabled period")
                        Text(alarm.activeOption.displayName)
                        if !alarm.shouldEvaluate { Text("Disabled") }
                        else if !alarm.playsSound { Text("Sound is off") }
                    }.font(.caption).foregroundStyle(.secondary)
                }
            }
            HiroFocusWindowHelp(configuration: glucose.configuration)
                .font(.footnote).foregroundStyle(.secondary)
        } else if !HiroAlarmControls.isGlucose(family) {
            ForEach(AlertCatalogRegistry.focusEntries.filter {
                HiroAlarmControls.family(manager: $0.identifier.managerIdentifier,
                                         identifier: $0.identifier.alertIdentifier) == family
            }) { entry in
                if let tier = DeviceAlertSeverity(level: entry.interruptionLevel) {
                    let now = Date()
                    let config = devices.config(for: tier, at: now, isNight: glucose.configuration.isNight(at: now))
                    HiroEventFocusPicker(
                        event: AlertCatalogRegistry.focusID(for: entry),
                        title: title(entry),
                        source: entry.identifier.managerIdentifier,
                        muted: config?.playsSound != true
                    )
                }
            }
            if family != .loop {
                HiroEventFocusPicker(
                    event: "uncatalogued." + family.rawValue,
                    title: String(localized: "Unlisted events"),
                    source: "",
                    muted: false
                )
            }
            HiroFocusWindowHelp(configuration: glucose.configuration)
                .font(.footnote).foregroundStyle(.secondary)
        }
    }

    private func title(_ entry: LoopKit.Alert.CatalogEntry) -> String {
        if let step = NotLoopingMonitor.focusSteps.first(where: { $0.id == entry.identifier }) {
            return String(format: String(localized: "%d minutes"), step.minutes)
        }
        return NSLocalizedString(entry.title, comment: "Alarm catalog title")
    }
}

private struct HiroEventFocusPicker: View {
    let title: String
    let source: String
    let muted: Bool
    @AppStorage private var selection: String

    init(event: String, title: String, source: String, muted: Bool) {
        self.title = title
        self.source = source
        self.muted = muted
        _selection = AppStorage(wrappedValue: "", HiroAlarmControls.eventKey(event))
    }

    var body: some View {
        Picker(selection: $selection) {
            Text("Default").tag("")
            ForEach(HiroFocusWindow.allCases, id: \.self) { window in
                Text(window.title).tag(window.rawValue)
            }
        } label: {
            VStack(alignment: .leading) {
                Text(title)
                if !source.isEmpty { Text(source).font(.caption).foregroundStyle(.secondary) }
                if muted { Text("Sound is off").font(.caption).foregroundStyle(.orange) }
            }
        }
    }
}

extension HiroAlarmControls.Family {
    var symbol: String? {
        switch self {
        case .urgentLow: return "exclamationmark.triangle.fill"
        case .low: return "arrow.down.circle.fill"
        case .forecastLow: return "arrow.down.right.circle"
        case .high: return "arrow.up.circle.fill"
        case .carbs: return "fork.knife"
        case .rapidRise: return "arrow.up.forward"
        case .rapidFall: return "arrow.down.forward"
        case .pumpDelivery: return "syringe.fill"
        case .pumpState: return "battery.50"
        case .cgm: return "sensor.fill"
        case .loop: return "arrow.triangle.2.circlepath"
        case .algorithm: return "cpu"
        case .meal: return "fork.knife"
        case .data: return "wifi.exclamationmark"
        case .other: return "bell.badge"
        }
    }

    var tint: Color {
        switch self {
        case .urgentLow: return .purple
        case .high, .rapidRise: return .red
        case .pumpDelivery, .data: return .orange
        case .meal, .carbs: return .green
        default: return .blue
        }
    }

    var title: String {
        switch self {
        case .urgentLow: return "Urgent Low Glucose"
        case .low: return "Low Glucose"
        case .forecastLow: return "Low Glucose Soon"
        case .high: return "High Glucose"
        case .carbs: return "Carbs Required"
        case .rapidRise: return "Glucose Rising Fast"
        case .rapidFall: return "Glucose Falling Fast"
        case .pumpDelivery: return "Pump delivery alarms"
        case .pumpState: return "Pump status alarms"
        case .cgm: return "CGM alarms"
        case .loop: return "Loop timeout reminders"
        case .algorithm: return "Algorithm alarms"
        case .meal: return "Meal-Time Reminder"
        case .data: return "Data and background alarms"
        case .other: return "Other alarms"
        }
    }
}

private struct HiroHighRepeatSection: View {
    @AppStorage(HiroHighRepeatPolicy.suppressWhileFallingKey) private var suppressWhileFalling = true
    @AppStorage(HiroHighRepeatPolicy.enabledKey) private var enabled = true
    @AppStorage(HiroHighRepeatPolicy.matchKey) private var match = HiroHighRepeatPolicy.defaultMatch
    @AppStorage(HiroHighRepeatPolicy.observeKey) private var observe = HiroHighRepeatPolicy.defaultObservation

    var body: some View {
        Section {
            Toggle("Pause high repeats while glucose is falling", isOn: $suppressWhileFalling)
        } footer: {
            Text("After the first high glucose alert, repeats stay quiet while sensor readings are trending down. If glucose plateaus or rebounds upward while still high, alerts resume immediately.")
        }

        Section {
            Toggle("Delay high glucose repeats after a bolus", isOn: $enabled)
            if enabled {
                Stepper(value: $match, in: HiroHighRepeatPolicy.matchRange, step: 5) {
                    LabeledContent("Bolus after alert", value: String(format: String(localized: "%d minutes"), match))
                }
                Stepper(value: $observe, in: HiroHighRepeatPolicy.observationRange, step: 5) {
                    LabeledContent("Observe after bolus", value: String(format: String(localized: "%d minutes"), observe))
                }
            }
        } footer: {
            if enabled {
                Text("Only the first confirmed manual bolus or external injection in the window counts; automatic SMBs do not extend the pause.")
            }
        }
    }
}
