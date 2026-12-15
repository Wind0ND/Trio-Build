import PrivacyKit
import SwiftUI

struct HiroMealRiseSettingsSections: View {
    @ObservedObject private var monitor = HiroMealRiseMonitor.shared
    @AppStorage(PrivacyGlucoseAlarm.mealColorKey) private var tint = "amber"
    @State private var confirming = false

    var body: some View {
        Section {
            Picker("Detection mode", selection: $monitor.settings.mode) {
                Text("Off").tag(HiroMealRiseSettings.Mode.off)
                Text("Silent detection").tag(HiroMealRiseSettings.Mode.silent)
                Text("Notify me").tag(HiroMealRiseSettings.Mode.normal)
            }
            if monitor.settings.mode == .silent || !monitor.log.isEmpty {
                NavigationLink("Silent detection history") { HiroSilentRiseHistory() }
            }
        } footer: {
            Text("Silent detection keeps the latest 50 matches on this phone without notifications, sounds or vibration.")
        }
        if monitor.settings.mode != .off {
            Section {
                HiroRiseValue(label: "Minimum glucose", value: $monitor.settings.floor, range: 40 ... 150)
                ForEach(monitor.settings.windows.indices, id: \.self) { index in
                    HiroRiseWindowRow(number: index + 1, rule: $monitor.settings.windows[index])
                }
            } header: {
                Text("Sustained rise")
            } footer: {
                if monitor.settings.windows.contains(where: { $0.enabled }) {
                    Text("Glucose must reach the minimum and still be rising. Any enabled window can trigger a reminder. Values use mmol/L.")
                } else {
                    Label("All detection windows are off.", systemImage: "exclamationmark.triangle")
                }
            }
            Section {
                Stepper(value: $monitor.settings.minimumGrams, in: 1 ... 100) {
                    LabeledContent("Minimum meal carbs", value: "\(monitor.settings.minimumGrams) g")
                }
                HiroRiseMinutes(label: "Meal window", value: Binding(get: { monitor.settings.mealMinutes }, set: { newValue in
                    var updated = monitor.settings
                    updated.mealMinutes = newValue
                    updated.delay = min(updated.delay, newValue - 5)
                    monitor.settings = updated
                }), range: 30 ... 360, step: 5)
                Toggle("Continued rise after meals", isOn: $monitor.settings.afterMeal)
                if monitor.settings.afterMeal {
                    HiroRiseMinutes(label: "Start checking after", value: $monitor.settings.delay,
                        range: 0 ... (monitor.settings.mealMinutes - 5), step: 5)
                }
            } header: {
                Text("Meal records")
            } footer: {
                Text("By default a meal changes the message, not the rise threshold. An optional delay starts at the recorded meal time. With post-meal reminders off, only missed meals are checked outside the meal window.")
            }
            Section {
                HiroRiseMinutes(label: "Remind again after", value: $monitor.settings.repeatMinutes, range: 5 ... 120, step: 5)
                Picker("Privacy color", selection: $tint) {
                    Text("Amber").tag("amber")
                    Text("Teal").tag("teal")
                    Text("Rose").tag("pink")
                }
            } footer: {
                Text("Checked on new readings. A rise does not confirm a missed meal. This reminder never enters carbs or delivers insulin.")
            }
        }
        Section {
            Button("Restore detection defaults") { confirming = true }
                .confirmationDialog("Restore detection defaults?", isPresented: $confirming) {
                    Button("Restore detection defaults", role: .destructive) {
                        var defaults = HiroMealRiseSettings()
                        defaults.mode = monitor.settings.mode
                        monitor.settings = defaults
                        tint = "amber"
                    }
                }
        }
    }
}

private struct HiroRiseWindowRow: View {
    let number: Int
    @Binding var rule: HiroMealRiseSettings.Window
    var body: some View {
        NavigationLink {
            Form {
                Toggle("Enable this window", isOn: $rule.enabled)
                HiroRiseMinutes(label: "Look back", value: $rule.minutes, range: 10 ... 180, step: 5)
                HiroRiseValue(label: "Minimum rise", value: $rule.rise, range: 5 ... 80)
            }.navigationTitle(String(format: String(localized: "Window %d"), number))
        } label: {
            LabeledContent {
                if rule.enabled {
                    Text(String(format: String(localized: "%d min · +%.1f mmol/L"), rule.minutes, Double(rule.rise) / 10))
                        .monospacedDigit()
                } else { Text("Off") }
            } label: { Text(String(format: String(localized: "Window %d"), number)) }
        }
    }
}

private struct HiroRiseMinutes: View {
    let label: LocalizedStringKey
    @Binding var value: Int
    let range: ClosedRange<Int>
    let step: Int
    var body: some View {
        Stepper(value: $value, in: range, step: step) {
            LabeledContent(label, value: value == 0 ? String(localized: "No delay") : String(format: String(localized: "%d minutes"), value))
        }
    }
}

private struct HiroRiseValue: View {
    let label: LocalizedStringKey
    @Binding var value: Int
    let range: ClosedRange<Int>
    var body: some View {
        Stepper(value: $value, in: range) {
            LabeledContent(label, value: String(format: "%.1f mmol/L", Double(value) / 10))
        }
    }
}

private struct HiroSilentRiseHistory: View {
    @ObservedObject private var monitor = HiroMealRiseMonitor.shared
    var body: some View {
        List {
            if monitor.log.isEmpty {
                Text("No silent detections yet.").foregroundStyle(.secondary)
            }
            ForEach(monitor.log) { event in
                VStack(alignment: .leading, spacing: 4) {
                    Text(event.kind == .missed ? String(localized: "Possible missed meal") : String(localized: "Continued rise after meals"))
                    Text(event.date.formatted() + " · " + String(format: String(localized: "%d minutes"), event.minutes))
                        .font(.subheadline).foregroundStyle(.secondary)
                }
            }
            if !monitor.log.isEmpty {
                Button("Clear silent history", role: .destructive) { monitor.clearLog() }
            }
        }.navigationTitle("Silent detection history")
    }
}
