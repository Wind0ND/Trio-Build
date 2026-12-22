import SwiftUI

struct HiroGlucoseRateSettingsSection: View {
    let rising: Bool
    let units: GlucoseUnits
    @AppStorage private var enabled: Bool
    @AppStorage private var threshold: Double
    @AppStorage private var glucoseLimit: Double

    init(rising: Bool, units: GlucoseUnits = .mmolL) {
        self.rising = rising
        self.units = units
        let direction: HiroRapidGlucosePreferences.Direction = rising ? .rise : .fall
        _enabled = AppStorage(wrappedValue: true, HiroRapidGlucosePreferences.enabledKey(direction))
        _threshold = AppStorage(wrappedValue: 0.20, HiroRapidGlucosePreferences.thresholdKey(direction))
        _glucoseLimit = AppStorage(wrappedValue: 0.0, HiroRapidGlucosePreferences.glucoseLimitKey(direction))
    }

    private var isMmolL: Bool { units == .mmolL }

    private var displayThresholdBinding: Binding<Double> {
        Binding(
            get: { isMmolL ? threshold : (threshold * 18.0) },
            set: { newValue in
                let mmolValue = isMmolL ? newValue : (newValue / 18.0)
                threshold = min(0.50, max(0.05, (mmolValue * 20).rounded() / 20))
            }
        )
    }

    private var rateUnitText: String {
        isMmolL ? String(localized: "mmol/L/min") : String(localized: "mg/dL/min")
    }

    var body: some View {
        Section(rising ? LocalizedStringKey("Glucose Rising Fast") : LocalizedStringKey("Glucose Falling Fast")) {
            Toggle(rising ? LocalizedStringKey("Glucose Rising Fast") : LocalizedStringKey("Glucose Falling Fast"), isOn: $enabled)
            Stepper(
                value: displayThresholdBinding,
                in: isMmolL ? (0.05 ... 0.50) : (0.9 ... 9.0),
                step: isMmolL ? 0.05 : 0.9
            ) {
                HStack {
                    Text(rising ? LocalizedStringKey("Rise threshold") : LocalizedStringKey("Fall threshold"))
                    Spacer()
                    Text("\(displayThresholdBinding.wrappedValue, format: .number.precision(.fractionLength(isMmolL ? 2 : 1))) \(rateUnitText)")
                }
            }.disabled(!enabled)
            VStack(alignment: .leading) {
                if isMmolL {
                    Text(rising ? LocalizedStringKey("Current glucose above (mmol/L)") : LocalizedStringKey("Current glucose below (mmol/L)"))
                } else {
                    Text(rising ? LocalizedStringKey("Current glucose above (mg/dL)") : LocalizedStringKey("Current glucose below (mg/dL)"))
                }
                glucoseLimitField($glucoseLimit)
            }.disabled(!enabled)
            DisclosureGroup("How rapid-change detection works") {
                Text("Trio also offers separate rate alarms. Enabling both for the same direction can produce two alerts.")
                Text("Leave the glucose limit blank to use the rate alone.")
                Text("Minute sensors use four original readings over three minutes, with two qualifying intervals and a qualifying overall rate. Slower sensors use their actual sampling intervals. Single spikes, old data and missing readings do not create a trend.")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .onChange(of: enabled) { _, _ in changed() }
        .onChange(of: threshold) { _, _ in changed() }
        .onChange(of: glucoseLimit) { _, _ in changed() }
    }

    private func glucoseLimitField(_ stored: Binding<Double>) -> some View {
        let range = HiroRapidGlucosePreferences.glucoseLimitRangeMmolL
        return TextField("Off", value: Binding<Double?>(
            get: {
                guard range.contains(stored.wrappedValue) else { return nil }
                return isMmolL ? stored.wrappedValue : (stored.wrappedValue * 18.0).rounded()
            },
            set: { value in
                guard let value, value.isFinite, value > 0 else {
                    stored.wrappedValue = 0
                    return
                }
                let mmolL = isMmolL ? value : (value / 18.0)
                stored.wrappedValue = min(range.upperBound, max(range.lowerBound, mmolL))
            }
        ), format: .number)
        .keyboardType(.decimalPad)
    }

    private func changed() { Foundation.NotificationCenter.default.post(name: HiroRapidGlucosePreferences.changed, object: nil) }
}
