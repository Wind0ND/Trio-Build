import SwiftUI

struct HiroGlucoseRateSettingsSection: View {
    @AppStorage("hiro.rapidGlucose.rise.enabled") private var riseEnabled = true
    @AppStorage("hiro.rapidGlucose.fall.enabled") private var fallEnabled = true
    @AppStorage("hiro.rapidGlucose.rise.threshold") private var riseThreshold = 0.20
    @AppStorage("hiro.rapidGlucose.fall.threshold") private var fallThreshold = 0.20

    @AppStorage(HiroRapidGlucosePreferences.glucoseLimitKey(.rise)) private var riseGlucoseLimit = 0.0
    @AppStorage(HiroRapidGlucosePreferences.glucoseLimitKey(.fall)) private var fallGlucoseLimit = 0.0

    var body: some View {
        Section("Rapid glucose changes") {
            Toggle("Glucose Rising Fast", isOn: $riseEnabled)
            Stepper(value: $riseThreshold, in: 0.05 ... 0.50, step: 0.05) {
                HStack { Text("Rise threshold"); Spacer(); Text(riseThreshold, format: .number.precision(.fractionLength(2))) }
            }.disabled(!riseEnabled)
            VStack(alignment: .leading) {
                Text("Current glucose above (mmol/L)")
                glucoseLimitField($riseGlucoseLimit)
            }.disabled(!riseEnabled)
            Toggle("Glucose Falling Fast", isOn: $fallEnabled)
            Stepper(value: $fallThreshold, in: 0.05 ... 0.50, step: 0.05) {
                HStack { Text("Fall threshold"); Spacer(); Text(fallThreshold, format: .number.precision(.fractionLength(2))) }
            }.disabled(!fallEnabled)
            VStack(alignment: .leading) {
                Text("Current glucose below (mmol/L)")
                glucoseLimitField($fallGlucoseLimit)
            }.disabled(!fallEnabled)
            Text("Trio also offers separate rate alarms. Enabling both for the same direction can produce two alerts.")
                .font(.footnote).foregroundStyle(.secondary)
            Text("Leave the glucose limit blank to use the rate alone.")
            Text("Thresholds are in mmol/L per minute. Minute sensors use four original readings over three minutes, with two qualifying intervals and a qualifying overall rate. Slower sensors use their actual sampling intervals. Single spikes, old data and missing readings do not create a trend.")
                .font(.footnote).foregroundStyle(.secondary)
            Text("Rapid-change alarms use the system alarm when authorized. After ringing ends or you stop it, the same direction can alert again after 15 minutes. Set ringing duration in Alarm settings.")
                .font(.footnote).foregroundStyle(.secondary)
        }
        .onChange(of: riseEnabled) { _, _ in changed() }
        .onChange(of: fallEnabled) { _, _ in changed() }
        .onChange(of: riseThreshold) { _, _ in changed() }
        .onChange(of: fallThreshold) { _, _ in changed() }
        .onChange(of: riseGlucoseLimit) { _, _ in changed() }
        .onChange(of: fallGlucoseLimit) { _, _ in changed() }
    }
    private func glucoseLimitField(_ stored: Binding<Double>) -> some View {
        TextField("Off", value: Binding<Double?>(
            get: { stored.wrappedValue > 0 ? stored.wrappedValue : nil },
            set: { value in stored.wrappedValue = value.flatMap { $0.isFinite && $0 > 0 ? $0 : nil } ?? 0 }
        ), format: .number)
        .keyboardType(.decimalPad)
    }

    private func changed() { Foundation.NotificationCenter.default.post(name: HiroRapidGlucosePreferences.changed, object: nil) }
}
