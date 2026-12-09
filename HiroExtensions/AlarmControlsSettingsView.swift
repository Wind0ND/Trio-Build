import SwiftUI
import Swinject

/// Timing overrides belong to the extension; upstream threshold/sound editors remain intact.
struct HiroAlarmControlsSettingsView: View {
    let resolver: Resolver
    @AppStorage(HiroAlarmControls.bannersKey) private var banners = false
    var body: some View {
        Form {
            Section {
                Toggle("Foreground alert banners", isOn: $banners)
            } footer: {
                Text("Show an extra banner at the top while Trio is open. Sound, background reminders and Alert History remain active when this is off.")
            }
            Section {
                NavigationLink("Glucose alarms") { HiroLowGlucoseAlarmSettingsView(resolver: resolver) }
            }
            Section {
                ForEach(HiroAlarmControls.Family.allCases, id: \.self) { family in
                    NavigationLink { HiroAlarmTimingEditor(family: family) } label: { Text(LocalizedStringKey(family.title)) }
                }
            } header: { Text("Alarm timing") } footer: {
                Text("Use original timing preserves existing behavior. Duration controls AlarmKit and in-app audio alarms; ordinary notification sound length is controlled by iOS. Reminders require a fresh reading or status that still meets the condition.")
            }
        }.navigationTitle("Alarm settings")
    }
}

private struct HiroAlarmTimingEditor: View {
    let family: HiroAlarmControls.Family
    @AppStorage private var ringMode: Int
    @AppStorage private var seconds: Double
    @AppStorage private var repeatMinutes: Double
    init(family: HiroAlarmControls.Family) {
        self.family = family
        _ringMode = AppStorage(wrappedValue: 0, HiroAlarmControls.key(family, "ringMode"))
        _seconds = AppStorage(wrappedValue: 6, HiroAlarmControls.key(family, "seconds"))
        _repeatMinutes = AppStorage(wrappedValue: 0, HiroAlarmControls.key(family, "repeatMinutes"))
    }
    var body: some View {
        Form {
            Section {
                Picker("Ringing duration", selection: $ringMode) {
                    Text("Use original timing").tag(0)
                    Text("Timed").tag(1)
                    Text("Until stopped").tag(2)
                }
                if ringMode == 1 {
                    Stepper(value: $seconds, in: 1 ... 3600, step: 1) {
                        Text(String(format: String(localized: "%d seconds"), Int(seconds)))
                    }
                }
            } header: { Text("Ringing duration") } footer: {
                Text("Ending a timed ring does not acknowledge an alert or confirm that a device problem has recovered.")
            }
            Section {
                Toggle("Use original timing", isOn: Binding(get: { repeatMinutes == 0 }, set: { repeatMinutes = $0 ? 0 : 15 }))
                if repeatMinutes > 0 {
                    Stepper(value: $repeatMinutes, in: 1 ... 360, step: 1) {
                        Text(String(format: String(localized: "%d minutes"), Int(repeatMinutes)))
                    }
                }
            } header: { Text("Remind again after stopping") } footer: {
                Text("Low and urgent-low alarms share the pause started by Stop. A severity change does not bypass it. Device protection and initial warning deadlines remain unchanged. Meal reminders repeat only when a custom interval is selected, until you cancel the reminder.")
            }
        }.navigationTitle(LocalizedStringKey(family.title))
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
