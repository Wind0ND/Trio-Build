import BackgroundKeepAliveKit
import AiDEXKit
import OttaiKit
import HiroSibionicsKit
import PrivacyAppKit
import SwiftUI
import Swinject

/// Custom settings stay together; device setup and the upstream settings retain their own routes.
struct HiroExtensionsSettingsView: BaseView {
    let resolver: Resolver
    @ObservedObject var state: Settings.StateModel
    @StateObject private var alertStore = HiroLoopReminderPreferences.shared
    @Environment(\.colorScheme) var colorScheme
    @Environment(AppState.self) var appState

    var body: some View {
        Form {
            Section {
                ForEach(HiroExtensionCatalog.navigationItems) { item in
                    Text(LocalizedStringKey(item.title)).navigationLink(to: item.view, from: self)
                }
            }
            Section {
                Toggle("Loop timeout reminders", isOn: $alertStore.enabled)
            } footer: {
                Text("Notify when automatic dosing has not completed for 20 minutes or longer. Turning this off also disables the two-hour escalation for this reminder. Other alerts remain enabled.")
            }
            Section {
                NavigationLink {
                    HiroLogExportSettingsView(logExport: state.logExport)
                } label: {
                    Text("Export Diagnostics")
                }
            } footer: {
                Text("Export diagnostics and selected logs together in one ZIP.")
            }
        }
        .scrollContentBackground(.hidden)
        .background(appState.trioBackgroundColor(for: colorScheme))
        .navigationTitle("Extensions")
        .onAppear { configureView() }
    }
}

struct HiroLowGlucoseAlarmSettingsView: View {
    let resolver: Resolver

    var body: some View {
        Form {
            HiroGlucoseRateSettingsSection()
            Section("Low glucose alarms") {
                Text("With sound and silent-mode override enabled, low and urgent-low alarms keep sounding until you stop them or the reading recovers.")
                Text("Stopping either alarm pauses both for 15 minutes. A change in severity does not interrupt this pause. Fresh readings still low after the pause trigger another alarm.")
            }
            Section {
                NavigationLink {
                    GlucoseAlerts.RootView(resolver: resolver)
                } label: {
                    Text("Glucose Alerts")
                }
                Text("Other alarms retain their own settings.").font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Glucose alarms")
    }
}

struct HiroDosingExtensionsView: BaseView {
    let resolver: Resolver
    @ObservedObject var state: Settings.StateModel
    @State private var modeEnabled = false

    var body: some View {
        Form {
            Section {
                Picker("Dosing Mode", selection: $state.dosingMode) {
                    ForEach(DosingMode.userSelectable) { mode in
                        Text(mode.displayName).tag(mode)
                    }
                }
                .disabled(!modeEnabled)
                Text(state.dosingMode.miniHint).font(.footnote).foregroundStyle(.secondary)
                if state.effectiveDosingMode != state.dosingMode {
                    Text("Currently running \(state.effectiveDosingMode.displayName)")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            Section {
                Text(DosingMode.basalOnly.description)
                Text(DosingMode.basalPulse.description)
            }
            Section {
                Text("Insulin Pump").navigationLink(to: .pumpConfig, from: self)
            }
        }
        .navigationTitle("Dosing extensions")
        .onAppear {
            configureView()
            modeEnabled = state.hasCgmAndPump()
        }
    }
}

struct HiroBackgroundProtectionView: View {
    var body: some View {
        Form { KeepAliveSettingsSection() }
            .navigationTitle("Background protection")
    }
}

struct HiroDeviceLifetimeView: BaseView {
    let resolver: Resolver
    @ObservedObject var state: Settings.StateModel
    @AppStorage("ottaiExtraWearDays") private var ottaiExtraWearDays = 0
    @AppStorage(OttaiWearExtension.activationWriteEnabledKey) private var ottaiActivationWriteEnabled = false
    @AppStorage(AiDEXActivationLifetimePreference.enabledKey) private var aidexActivationWriteEnabled = false
    @AppStorage(AiDEXActivationLifetimePreference.daysKey) private var aidexExtraDays = 1
    @AppStorage(SibionicsGS1WearExtension.enabledKey) private var gs1WearExtensionEnabled = false

    var body: some View {
        Form {
            Section("Ottai") {
                Toggle("Write lifetime when activating a new sensor", isOn: $ottaiActivationWriteEnabled)
                Stepper(
                    ottaiExtraWearDays == 0 ? "Ottai wear extension: off" : "Ottai wear extension: +\(ottaiExtraWearDays) days",
                    value: $ottaiExtraWearDays, in: 0 ... 28, step: 1
                )
                Text("Extra days retain the local wear display. When writing is enabled, a new activation also writes the rated lifetime plus extra days, capped at 30 days, and checks the device readback. It does nothing to a running sensor or on reconnect. The official app keeps its own expiry rules.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Section("AiDEX X") {
                Toggle("Write lifetime when activating a new sensor", isOn: $aidexActivationWriteEnabled)
                Stepper(value: $aidexExtraDays, in: 1 ... 29) {
                    Text(String(format: String(localized: "Additional wear: +%d days"), aidexExtraDays))
                }
                Text("The switch and extra days are saved. Writing happens only before a new sensor is activated, after verifying and backing up its original parameters. Rated lifetime plus extra days is capped at 30 days. Existing sensors and reconnects are unchanged.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Section {
                Text("Lifetime writing is experimental. Parameter readback does not prove longer usable wear. Glucose validation and loop timing remain unchanged.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Section("Sibionics GS1") {
                Toggle("Enable GS1 software wear extension (experimental)", isOn: $gs1WearExtensionEnabled)
                Text("Off: 14 days. On: up to 23 days 19 hours 41 minutes.")
                    .font(.footnote).foregroundStyle(.secondary)
                Text("This saved switch applies only to GS1 CN/EU and Hematonix. It changes the local wear window without writing, activating or restarting the sensor. Remaining time is calculated locally, not read back from device lifetime parameters. Fresh readings are still required; longer usable wear is unverified.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Section {
                Text("Insulin Pump").navigationLink(to: .pumpConfig, from: self)
                Text("Patch duration options remain in the connected pump's settings.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Lifetime extensions")
        .onAppear { configureView() }
    }
}
