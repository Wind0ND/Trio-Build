import BackgroundKeepAliveKit
import LoopKit
import SwiftUI
import Swinject

struct HiroAlarmControlsSettingsView: View {
    let resolver: Resolver
    @AppStorage(HiroAlarmControls.bannersKey) private var banners = false

    var body: some View {
        Form {
            Section {
                Toggle("Foreground alert banners", isOn: $banners)
            }
            Section {
                NavigationLink("Glucose alarm conditions") { HiroLowGlucoseAlarmSettingsView(resolver: resolver) }
                Text("Trio glucose alarms").font(.footnote).foregroundStyle(.secondary)
                ForEach(HiroAlarmControls.originalGlucoseFamilies, id: \.self) { HiroAlarmTimingRow(family: $0) }
                Text("hiro rapid glucose alarms").font(.footnote).foregroundStyle(.secondary)
                ForEach(HiroAlarmControls.rapidGlucoseFamilies, id: \.self) { HiroAlarmTimingRow(family: $0) }
            } header: {
                Text("Glucose alarms")
            } footer: {
                Text("If the condition persists, glucose alarms can remind you again 15 minutes after ringing stops.")
            }
            Section("Device Alarms") {
                ForEach(HiroAlarmControls.deviceFamilies, id: \.self) { HiroAlarmTimingRow(family: $0) }
            }
            Section("Loop and background") {
                ForEach(HiroAlarmControls.backgroundFamilies, id: \.self) { HiroAlarmTimingRow(family: $0) }
            }
            Section("Meal-Time Reminder") {
                HiroAlarmTimingRow(family: .meal)
            }
            Section {
                DisclosureGroup("Other alarms") {
                    HiroAlarmTimingRow(family: .other)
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
    @AppStorage private var ringMode: Int
    @AppStorage private var seconds: Double

    init(family: HiroAlarmControls.Family) {
        self.family = family
        _ringMode = AppStorage(wrappedValue: 0, HiroAlarmControls.key(family, "ringMode"))
        _seconds = AppStorage(wrappedValue: HiroAlarmControls.defaultRingDuration, HiroAlarmControls.key(family, "seconds"))
    }

    var body: some View {
        NavigationLink {
            Form {
                HiroFocusSection(family: family)
                Section {
                    Picker("Ringing duration", selection: $ringMode) {
                        Text("Default (2 minutes)").tag(HiroAlarmControls.RingMode.inherit.rawValue)
                        Text("Timed").tag(HiroAlarmControls.RingMode.timed.rawValue)
                        Text("Until stopped").tag(HiroAlarmControls.RingMode.untilStopped.rawValue)
                        Text("Off").tag(HiroAlarmControls.RingMode.off.rawValue)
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
            .navigationTitle(LocalizedStringKey(family.title))
        } label: {
            LabeledContent {
                durationLabel
            } label: {
                Text(LocalizedStringKey(family.title))
            }
        }
    }

    private var durationLabel: Text {
        let mode = HiroAlarmControls.RingMode(rawValue: ringMode) ?? .inherit
        if mode == .off { return Text("Off") }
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
        if HiroAlarmControls.isGlucose(family) {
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
            guard let minutes = step.minutes else { return String(localized: "Repeated loop warning") }
            return String(format: String(localized: "%d minutes"), minutes)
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
