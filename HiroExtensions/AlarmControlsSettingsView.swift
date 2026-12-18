import BackgroundKeepAliveKit
import LoopKit
import SwiftUI
import Swinject

struct HiroAlarmControlsSettingsView: View {
    let resolver: Resolver
    @AppStorage(HiroAlarmControls.bannersKey) private var banners = false

    private var units: GlucoseUnits { resolver.resolve(SettingsManager.self)?.settings.units ?? .mmolL }

    var body: some View {
        Form {
            Section("Glucose alarms") {
                ForEach(HiroAlarmControls.originalGlucoseFamilies, id: \.self) { HiroAlarmTimingRow(family: $0, units: units) }
            }
            Section("Glucose trends") {
                ForEach(HiroAlarmControls.rapidGlucoseFamilies, id: \.self) { HiroAlarmTimingRow(family: $0, units: units) }
            }
            Section("Device Alarms") {
                ForEach(HiroAlarmControls.deviceFamilies, id: \.self) { HiroAlarmTimingRow(family: $0, units: units) }
            }
            Section("Loop and background") {
                ForEach(HiroAlarmControls.backgroundFamilies, id: \.self) { HiroAlarmTimingRow(family: $0, units: units) }
            }
            Section("Other reminders") {
                HiroAlarmTimingRow(family: .meal, units: units)
                HiroAlarmTimingRow(family: .other, units: units)
            }
            Section {
                Toggle("Foreground alert banners", isOn: $banners)
                NavigationLink("Add alarms and edit day or night periods") {
                    GlucoseAlerts.RootView(resolver: resolver)
                }
            } footer: {
                Text("Ringing duration applies to AlarmKit and in-app audio. iOS controls the sound length of ordinary notifications.")
            }
        }
        .navigationTitle("Alarm settings")
    }
}

private struct HiroAlarmTimingRow: View {
    let family: HiroAlarmControls.Family
    let units: GlucoseUnits
    @ObservedObject private var glucose = GlucoseAlertsStore.shared
    @ObservedObject private var loop = HiroLoopReminderPreferences.shared
    @State private var editing: GlucoseAlert?
    private var native: [GlucoseAlert] {
        glucose.alerts.filter { HiroAlarmControls.family(manager: "Trio", identifier: "glucose." + $0.type.rawValue) == family }
    }

    @AppStorage private var ringMode: Int
    @AppStorage private var seconds: Double
    @AppStorage private var rapidEnabled: Bool
    @AppStorage private var rapidRate: Double

    init(family: HiroAlarmControls.Family, units: GlucoseUnits) {
        self.family = family
        self.units = units
        let direction: HiroRapidGlucosePreferences.Direction = family == .rapidRise ? .rise : .fall
        _ringMode = AppStorage(wrappedValue: 0, HiroAlarmControls.key(family, "ringMode"))
        _seconds = AppStorage(wrappedValue: HiroAlarmControls.defaultRingDuration, HiroAlarmControls.key(family, "seconds"))
        _rapidEnabled = AppStorage(wrappedValue: true, HiroRapidGlucosePreferences.enabledKey(direction))
        _rapidRate = AppStorage(wrappedValue: 0.20, HiroRapidGlucosePreferences.thresholdKey(direction))
    }

    var body: some View {
        NavigationLink {
            Form {
                if family == .rapidRise || family == .rapidFall {
                    HiroGlucoseRateSettingsSection(rising: family == .rapidRise)
                }
                if family == .loop {
                    Section {
                        Toggle("Loop timeout reminders", isOn: $loop.enabled)
                    } footer: {
                        Text("Notify when automatic dosing has not completed for 20 minutes or longer. Turning this off also disables the two-hour escalation for this reminder. Other alerts remain enabled.")
                    }
                }
                if !native.isEmpty {
                    Section("Trio glucose alarms") {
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
                if family == .high { HiroHighRepeatSection() }
                if family == .low || family == .urgentLow {
                    Section {
                        Text("A tap on an alert banner only stops that alert. The separate Stop control keeps the shared pause for low and urgent-low alarms.")
                    }
                }
                HiroFocusSection(family: family)
                Section {
                    Picker("Ringing duration", selection: $ringMode) {
                        Text("Default (2 minutes)").tag(HiroAlarmControls.RingMode.inherit.rawValue)
                        Text("Timed").tag(HiroAlarmControls.RingMode.timed.rawValue)
                        Text("Until stopped").tag(HiroAlarmControls.RingMode.untilStopped.rawValue)
                        Text("Mute ringing only").tag(HiroAlarmControls.RingMode.off.rawValue)
                    }
                    .onChange(of: ringMode) { _, _ in
                        if family == .data { BackgroundKeepAlive.shared.settingsChanged() }
                    }
                    if ringMode == HiroAlarmControls.RingMode.timed.rawValue {
                        LabeledContent("Seconds (1–3600)") {
                            TextField("Seconds (1–3600)", value: $seconds, format: .number.precision(.fractionLength(0)))
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                } footer: {
                    Text("Off silences new alerts in this category, including critical alerts. Notifications and alert history stay on. Previously scheduled alarms may still ring.")
                        .foregroundStyle(ringMode == HiroAlarmControls.RingMode.off.rawValue ? Color.orange : Color.secondary)
                    if family == .pumpDelivery {
                        Text("Medtrum temporary basal cancellation protection will still ring until stopped when Off is selected.")
                    }
                }
                if HiroAlarmControls.isGlucose(family) {
                    Section {
                        Text("If the condition persists, glucose alarms can remind you again 15 minutes after ringing stops.")
                    }
                }
            }
            .sheet(item: $editing) { alarm in
                GlucoseAlertEditorView(store: glucose, initial: alarm, isNew: false, units: units,
                    onDone: { editing = nil }, onCancel: { editing = nil })
            }
            .navigationTitle(LocalizedStringKey(family.title))
        } label: {
            HStack(spacing: 12) {
                if let symbol = family.symbol {
                    Image(systemName: symbol).foregroundStyle(family.tint).frame(width: 24).accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(LocalizedStringKey(family.title))
                    Group {
                        if family == .rapidRise || family == .rapidFall {
                            Text(rapidText)
                        } else if !native.isEmpty {
                            Text(native.map(detail).joined(separator: " · "))
                        } else if family == .loop && !loop.enabled {
                            Text("Disabled")
                        }
                        durationLabel
                    }.font(.subheadline).foregroundStyle(.secondary)
                }
            }.padding(.vertical, 2)
        }
    }

    private var rapidText: String {
        let speed = rapidEnabled ? String(format: "%.2f mmol/L/min", rapidRate) : String(localized: "Off")
        let trio = native.contains(where: { $0.shouldEvaluate }) ? String(localized: "Enabled") : String(localized: "Disabled")
        return "hiro · " + speed + "   Trio · " + trio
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

    private var durationLabel: Text {
        let mode = HiroAlarmControls.RingMode(rawValue: ringMode) ?? .inherit
        if mode == .off { return Text("Mute ringing only") }
        guard let duration = HiroAlarmControls.duration(mode: mode, seconds: seconds) else { return Text("Until stopped") }
        if mode == .inherit { return Text("Default (2 minutes)") }
        let rounded = Int(duration.rounded())
        if rounded.isMultiple(of: 60) {
            return Text(String(format: String(localized: "%d minutes"), rounded / 60))
        }
        return Text(String(format: String(localized: "%d seconds"), rounded))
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
    @AppStorage private var directFocus: HiroFocusWindow

    init(family: HiroAlarmControls.Family) {
        self.family = family
        _directFocus = AppStorage(wrappedValue: HiroAlarmControls.defaultFocus(family), HiroAlarmControls.focusKey(family))
    }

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
            Section {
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
            } header: {
                VStack(alignment: .leading) {
                    Text("Trio glucose alarms")
                    Text("Override Silence & Focus Mode")
                }
            } footer: {
                Text("These settings sync with the corresponding Trio glucose alarms.")
            }
        }
        if [.meal, .data, .rapidRise, .rapidFall].contains(family) {
            Section {
                HiroFocusPicker(title: String(localized: "Override Silence & Focus Mode"), selection: $directFocus)
                    .onChange(of: directFocus) { _, _ in
                        if family == .data { BackgroundKeepAlive.shared.settingsChanged() }
                    }
            } header: {
                Text(LocalizedStringKey(family.title))
            } footer: {
                Text("Requires alarm permission and sound. Turning this off uses notifications that follow your Focus settings.")
            }
        } else if !HiroAlarmControls.isGlucose(family) {
            Section {
                ForEach(AlertCatalogRegistry.focusEntries.filter {
                    HiroAlarmControls.family(manager: $0.identifier.managerIdentifier,
                                             identifier: $0.identifier.alertIdentifier) == family
                }) { entry in
                    if let tier = DeviceAlertSeverity(level: entry.interruptionLevel) {
                        let now = Date()
                        let config = devices.config(for: tier, at: now, isNight: glucose.configuration.isNight(at: now))
                        HiroEventFocusPicker(event: AlertCatalogRegistry.focusID(for: entry),
                            title: title(entry), source: entry.identifier.managerIdentifier, muted: config?.playsSound != true)
                    }
                }
                if family != .loop {
                    HiroEventFocusPicker(event: "uncatalogued." + family.rawValue,
                        title: String(localized: "Unlisted events"), source: "", muted: false)
                }
            } header: {
                Text("Override Silence & Focus Mode")
            } footer: {
                Text("Events follow Device Alarms until changed. Enable Play Sound for the applicable period. Changes apply to new alerts.")
            }
        }
        Section {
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
                if muted { Text("Sound is off").font(.caption) }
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
        default: return nil
        }
    }
    var tint: Color {
        switch self {
        case .urgentLow: return .purple
        case .high, .rapidRise: return .red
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
    @AppStorage(HiroHighRepeatPolicy.enabledKey) private var enabled = true
    @AppStorage(HiroHighRepeatPolicy.matchKey) private var match = HiroHighRepeatPolicy.defaultMatch
    @AppStorage(HiroHighRepeatPolicy.observeKey) private var observe = HiroHighRepeatPolicy.defaultObservation

    var body: some View {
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
                Text("Only the first confirmed manual pump bolus or logged external injection in the selected window counts. The observation starts at the recorded injection time. Automatic SMBs do not extend it.")
                Text("After both the usual repeat interval and observation have ended, the next fresh reading at or above the high threshold can trigger a reminder. Other alarms are unchanged.")
            }
        }
    }
}
