import SwiftUI

struct HiroGlucoseRateSettingsSection: View {
    let rising: Bool
    @AppStorage private var enabled: Bool
    @AppStorage private var threshold: Double
    @AppStorage private var glucoseLimit: Double

    init(rising: Bool) {
        self.rising = rising
        let direction: HiroRapidGlucosePreferences.Direction = rising ? .rise : .fall
        _enabled = AppStorage(wrappedValue: true, HiroRapidGlucosePreferences.enabledKey(direction))
        _threshold = AppStorage(wrappedValue: 0.20, HiroRapidGlucosePreferences.thresholdKey(direction))
        _glucoseLimit = AppStorage(wrappedValue: 0.0, HiroRapidGlucosePreferences.glucoseLimitKey(direction))
    }

    var body: some View {
        Section(rising ? LocalizedStringKey("Glucose Rising Fast") : LocalizedStringKey("Glucose Falling Fast")) {
            Toggle(rising ? LocalizedStringKey("Glucose Rising Fast") : LocalizedStringKey("Glucose Falling Fast"), isOn: $enabled)
            Stepper(value: $threshold, in: 0.05 ... 0.50, step: 0.05) {
                HStack {
                    Text(rising ? LocalizedStringKey("Rise threshold") : LocalizedStringKey("Fall threshold"))
                    Spacer()
                    Text(threshold, format: .number.precision(.fractionLength(2)))
                }
            }.disabled(!enabled)
            VStack(alignment: .leading) {
                Text(rising ? LocalizedStringKey("Current glucose above (mmol/L)") : LocalizedStringKey("Current glucose below (mmol/L)"))
                glucoseLimitField($glucoseLimit)
            }.disabled(!enabled)
            DisclosureGroup("How rapid-change detection works") {
                Text("Trio also offers separate rate alarms. Enabling both for the same direction can produce two alerts.")
                Text("Leave the glucose limit blank to use the rate alone.")
                Text("Thresholds are in mmol/L per minute. Minute sensors use four original readings over three minutes, with two qualifying intervals and a qualifying overall rate. Slower sensors use their actual sampling intervals. Single spikes, old data and missing readings do not create a trend.")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .onChange(of: enabled) { _, _ in changed() }
        .onChange(of: threshold) { _, _ in changed() }
        .onChange(of: glucoseLimit) { _, _ in changed() }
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
