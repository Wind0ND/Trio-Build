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

private struct HiroFocusSection: View {
    let family: HiroAlarmControls.Family
    @ObservedObject private var glucose = GlucoseAlertsStore.shared
    @ObservedObject private var devices = DeviceAlertsStore.shared
    @AppStorage private var directFocus: Bool

    init(family: HiroAlarmControls.Family) {
        self.family = family
        _directFocus = AppStorage(wrappedValue: HiroAlarmControls.defaultFocus(family), HiroAlarmControls.focusKey(family))
    }

    private var native: [GlucoseAlert] {
        glucose.alerts.filter { HiroAlarmControls.family(manager: "Trio", identifier: "glucose." + $0.type.rawValue) == family }
    }

    var body: some View {
        if HiroAlarmControls.isGlucose(family) {
            Section {
                ForEach(native) { alarm in
                    Toggle(isOn: Binding(get: {
                        glucose.alerts.first { $0.id == alarm.id }?.overridesSilenceAndDND ?? alarm.overridesSilenceAndDND
                    }, set: { enabled in
                        guard var current = glucose.alerts.first(where: { $0.id == alarm.id }) else { return }
                        current.overridesSilenceAndDND = enabled
                        glucose.update(current)
                    })) {
                        VStack(alignment: .leading) {
                            Text(alarm.displayName)
                            Text(alarm.activeOption.displayName).font(.caption).foregroundStyle(.secondary)
                            if !alarm.shouldEvaluate { Text("Disabled").font(.caption) }
                            else if !alarm.playsSound { Text("Sound is off").font(.caption) }
                        }
                    }
                }
            } header: {
                Text("Override Silence & Focus Mode")
            } footer: {
                Text("These switches use your existing Trio glucose alarms, including separate day and night settings.")
            }
        }
        if [.meal, .data, .rapidRise, .rapidFall].contains(family) {
            Section {
                Toggle("Override Silence & Focus Mode", isOn: $directFocus)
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
                        HiroEventFocusToggle(event: AlertCatalogRegistry.focusID(for: entry),
                            title: title(entry), source: entry.identifier.managerIdentifier,
                            inherited: tier == .critical || config?.overridesSilenceAndDND == true,
                            muted: config?.playsSound != true)
                    }
                }
                if family != .loop {
                    HiroEventFocusToggle(event: "uncatalogued." + family.rawValue,
                        title: String(localized: "Unlisted events"), source: "", inherited: nil, muted: false)
                }
            } header: {
                Text("Override Silence & Focus Mode")
            } footer: {
                Text("Events follow Device Alarms until changed. Enable Play Sound for the applicable period. Changes apply to new alerts.")
            }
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

private struct HiroEventFocusToggle: View {
    let title: String
    let source: String
    let inherited: Bool?
    let muted: Bool
    @AppStorage private var overrideFocus: Bool?

    init(event: String, title: String, source: String, inherited: Bool?, muted: Bool) {
        self.title = title
        self.source = source
        self.inherited = inherited
        self.muted = muted
        _overrideFocus = AppStorage(HiroAlarmControls.eventKey(event))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let inherited {
                Toggle(isOn: Binding(get: { overrideFocus ?? inherited }, set: { overrideFocus = $0 })) {
                    VStack(alignment: .leading) {
                        Text(title)
                        Text(source).font(.caption).foregroundStyle(.secondary)
                        if muted { Text("Sound is off").font(.caption) }
                    }
                }
                if overrideFocus != nil {
                    Button("Use device settings") { overrideFocus = nil }
                        .font(.caption).buttonStyle(.borderless)
                }
            } else {
                Picker(title, selection: $overrideFocus) {
                    Text("Default").tag(nil as Bool?)
                    Text("On").tag(true as Bool?)
                    Text("Off").tag(false as Bool?)
                }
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
