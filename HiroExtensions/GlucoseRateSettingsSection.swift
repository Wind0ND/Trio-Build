import SwiftUI

struct HiroGlucoseRateSettingsSection: View {
    @AppStorage("hiro.rapidGlucose.rise.enabled") private var riseEnabled = true
    @AppStorage("hiro.rapidGlucose.fall.enabled") private var fallEnabled = true
    @AppStorage("hiro.rapidGlucose.rise.threshold") private var riseThreshold = 0.20
    @AppStorage("hiro.rapidGlucose.fall.threshold") private var fallThreshold = 0.20

    var body: some View {
        Section("Rapid glucose changes") {
            Toggle("Glucose Rising Fast", isOn: $riseEnabled)
            Stepper(value: $riseThreshold, in: 0.05 ... 0.50, step: 0.05) {
                HStack { Text("Rise threshold"); Spacer(); Text(riseThreshold, format: .number.precision(.fractionLength(2))) }
            }.disabled(!riseEnabled)
            Toggle("Glucose Falling Fast", isOn: $fallEnabled)
            Stepper(value: $fallThreshold, in: 0.05 ... 0.50, step: 0.05) {
                HStack { Text("Fall threshold"); Spacer(); Text(fallThreshold, format: .number.precision(.fractionLength(2))) }
            }.disabled(!fallEnabled)
            Text("Thresholds are in mmol/L per minute. Minute sensors use four original readings over three minutes, with two qualifying intervals and a qualifying overall rate. Slower sensors use their actual sampling intervals. Single spikes, old data and missing readings do not create a trend.")
                .font(.footnote).foregroundStyle(.secondary)
            Text("Rapid-change alarms use the system alarm when authorized. Stop pauses the same direction for 15 minutes by default. Duration and reminder intervals can be changed in Alarm settings.")
                .font(.footnote).foregroundStyle(.secondary)
        }
        .onChange(of: riseEnabled) { _, _ in changed() }
        .onChange(of: fallEnabled) { _, _ in changed() }
        .onChange(of: riseThreshold) { _, _ in changed() }
        .onChange(of: fallThreshold) { _, _ in changed() }
    }
    private func changed() { Foundation.NotificationCenter.default.post(name: HiroRapidGlucosePreferences.changed, object: nil) }
}
