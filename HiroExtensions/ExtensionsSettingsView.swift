import BackgroundKeepAliveKit
import AiDEXKit
import OttaiKit
import HiroSibionicsKit
import PrivacyKit
import PrivacyAppKit
import SwiftUI
import Swinject

private struct HiroExtensionFormModifier: ViewModifier {
    let title: LocalizedStringKey
    @Environment(\.colorScheme) private var colorScheme
    @Environment(AppState.self) private var appState

    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background(appState.trioBackgroundColor(for: colorScheme))
            .navigationTitle(title)
    }
}

/// Custom settings stay together; device setup and the upstream settings retain their own routes.
struct HiroExtensionsSettingsView: BaseView {
    let resolver: Resolver
    @ObservedObject var state: Settings.StateModel
    @AppStorage(PrivacyPreference.displayKey) private var privateDisplay = false
    @AppStorage(BackgroundKeepAlive.SettingsKey.mode) private var keepAliveMode = KeepAliveMode.smart.rawValue
    @AppStorage(OttaiWearExtension.activationWriteEnabledKey) private var ottaiWriteEnabled = false
    @AppStorage(AiDEXActivationLifetimePreference.enabledKey) private var aidexWriteEnabled = false
    @AppStorage(SibionicsGS1WearExtension.enabledKey) private var gs1WearEnabled = false

    private var catalogItems: [SettingItem] { HiroExtensionCatalog.navigationItems }

    private func items(for routes: [Screen]) -> [SettingItem] {
        routes.compactMap { route in catalogItems.first { $0.view == route } }
    }

    private func symbol(for route: Screen) -> (String, Color) {
        switch route {
        case .privacySettings: return ("eye.slash.fill", .indigo)
        case .hiroLowGlucoseAlarms: return ("bell.badge.fill", .red)
        case .alertJournal: return ("clock.arrow.circlepath", .orange)
        case .cgm: return ("sensor.tag.radiowaves.forward.fill", .teal)
        case .hiroDosingExtensions: return ("syringe.fill", .blue)
        case .deviceLifetimeExtensions: return ("calendar.badge.plus", .purple)
        case .backgroundProtection: return ("shield.lefthalf.filled", .green)
        case .iconConfig: return ("app.badge.fill", .pink)
        default: return ("slider.horizontal.3", .secondary)
        }
    }

    private func subtitle(for route: Screen) -> String? {
        switch route {
        case .privacySettings:
            return privateDisplay ? String(localized: "Private activity on") : String(localized: "Standard display")
        case .hiroDosingExtensions:
            return state.dosingMode.displayName
        case .deviceLifetimeExtensions:
            let active = [ottaiWriteEnabled, aidexWriteEnabled, gs1WearEnabled].filter { $0 }.count
            return active == 0 ? String(localized: "Default lifetime") : String(format: String(localized: "%d enabled"), active)
        case .backgroundProtection:
            switch KeepAliveMode(rawValue: keepAliveMode) ?? .smart {
            case .off: return String(localized: "Off")
            case .smart: return String(localized: "Automatic protection")
            case .always: return String(localized: "Continuous audio fallback")
            case .periodic: return String(localized: "Periodic audio (experimental)")
            }
        default:
            return nil
        }
    }

    private func rowLabel(for item: SettingItem) -> some View {
        let meta = symbol(for: item.view)
        return HStack(spacing: 12) {
            Image(systemName: meta.0)
                .foregroundStyle(meta.1)
                .frame(width: 24)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(LocalizedStringKey(item.title))
                if let sub = subtitle(for: item.view) {
                    Text(sub).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }

    var body: some View {
        Form {
            Section("Daily monitoring") {
                ForEach(items(for: [.privacySettings, .hiroLowGlucoseAlarms, .alertJournal])) { item in
                    rowLabel(for: item).navigationLink(to: item.view, from: self)
                }
            }
            Section("Devices & dosing") {
                ForEach(items(for: [.cgm, .hiroDosingExtensions, .deviceLifetimeExtensions])) { item in
                    rowLabel(for: item).navigationLink(to: item.view, from: self)
                }
            }
            Section {
                ForEach(items(for: [.backgroundProtection, .iconConfig])) { item in
                    rowLabel(for: item).navigationLink(to: item.view, from: self)
                }
                NavigationLink {
                    HiroLogExportSettingsView(logExport: state.logExport)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "square.and.arrow.up.fill")
                            .foregroundStyle(.blue)
                            .frame(width: 24)
                            .accessibilityHidden(true)
                        Text("Export Diagnostics")
                    }
                    .padding(.vertical, 2)
                }
            } header: {
                Text("System & tools")
            } footer: {
                Text("Export diagnostics and selected logs together in one ZIP.")
            }
        }
        .modifier(HiroExtensionFormModifier(title: "Extensions"))
        .onAppear { configureView() }
    }
}

struct HiroDosingExtensionsView: BaseView {
    let resolver: Resolver
    @ObservedObject var state: Settings.StateModel
    @State private var modeEnabled = false
    @State private var showModeDetails = false

    private var pulseMissingAlarmPermission: Bool {
        state.dosingMode == .basalPulse && !CriticalAlertAlarmScheduler.shared.isAuthorizedAndAvailable
    }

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
                if !modeEnabled {
                    Text("Connect both a CGM and an insulin pump to change dosing mode.")
                        .font(.footnote).foregroundStyle(.orange)
                }
                if pulseMissingAlarmPermission {
                    Label("Basal Pulse requires iOS Alarm permission to protect short temporary basals.", systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote).foregroundStyle(.orange)
                }
                if state.effectiveDosingMode != state.dosingMode {
                    Text("Currently running \(state.effectiveDosingMode.displayName)")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            Section {
                DisclosureGroup("About dosing modes", isExpanded: $showModeDetails) {
                    Text(DosingMode.basalOnly.description).font(.footnote).foregroundStyle(.secondary)
                    Text(DosingMode.basalPulse.description).font(.footnote).foregroundStyle(.secondary)
                }
            }
            Section {
                Text("Insulin Pump").navigationLink(to: .pumpConfig, from: self)
            }
        }
        .modifier(HiroExtensionFormModifier(title: "Dosing extensions"))
        .onAppear {
            configureView()
            modeEnabled = state.hasCgmAndPump()
        }
    }
}

struct HiroBackgroundProtectionView: View {
    var body: some View {
        Form { KeepAliveSettingsSection() }
            .modifier(HiroExtensionFormModifier(title: "Background protection"))
    }
}

struct HiroPrivacySettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(AppState.self) private var appState

    var body: some View {
        PrivacySettingsView()
            .scrollContentBackground(.hidden)
            .background(appState.trioBackgroundColor(for: colorScheme))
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
    @State private var showOttaiDetails = false
    @State private var showAidexDetails = false
    @State private var showGS1Details = false

    var body: some View {
        Form {
            Section("Ottai") {
                Toggle("Write lifetime when activating a new sensor", isOn: $ottaiActivationWriteEnabled)
                    .onChange(of: ottaiActivationWriteEnabled) { _, enabled in
                        if enabled && ottaiExtraWearDays == 0 { ottaiExtraWearDays = 1 }
                    }
                if ottaiActivationWriteEnabled {
                    Stepper(
                        ottaiExtraWearDays == 0 ? "Ottai wear extension: off" : "Ottai wear extension: +\(ottaiExtraWearDays) days",
                        value: $ottaiExtraWearDays, in: 0 ... 28, step: 1
                    )
                }
                DisclosureGroup("How lifetime extension works", isExpanded: $showOttaiDetails) {
                    Text("Extra days retain the local wear display. When writing is enabled, a new activation also writes the rated lifetime plus extra days, capped at 30 days, and checks the device readback. It does nothing to a running sensor or on reconnect. The official app keeps its own expiry rules.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            Section("AiDEX X") {
                Toggle("Write lifetime when activating a new sensor", isOn: $aidexActivationWriteEnabled)
                if aidexActivationWriteEnabled {
                    Stepper(value: $aidexExtraDays, in: 1 ... 29) {
                        Text(String(format: String(localized: "Additional wear: +%d days"), aidexExtraDays))
                    }
                }
                DisclosureGroup("How lifetime extension works", isExpanded: $showAidexDetails) {
                    Text("The switch and extra days are saved. Writing happens only before a new sensor is activated, after verifying and backing up its original parameters. Rated lifetime plus extra days is capped at 30 days. Existing sensors and reconnects are unchanged.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            Section("Sibionics GS1") {
                Toggle("Enable GS1 software wear extension (experimental)", isOn: $gs1WearExtensionEnabled)
                DisclosureGroup("How lifetime extension works", isExpanded: $showGS1Details) {
                    Text("Off: 14 days. On: up to 23 days 19 hours 41 minutes.")
                        .font(.footnote).foregroundStyle(.secondary)
                    Text("This saved switch applies only to GS1 CN/EU and Hematonix. It changes the local wear window without writing, activating or restarting the sensor. Remaining time is calculated locally, not read back from device lifetime parameters. Fresh readings are still required; longer usable wear is unverified.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            Section {
                Text("Lifetime writing is experimental. Parameter readback does not prove longer usable wear. Glucose validation and loop timing remain unchanged.")
                    .font(.footnote).foregroundStyle(.secondary)
                Text("Insulin Pump").navigationLink(to: .pumpConfig, from: self)
                Text("Patch duration options remain in the connected pump's settings.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .modifier(HiroExtensionFormModifier(title: "Lifetime extensions"))
        .onAppear { configureView() }
    }
}
