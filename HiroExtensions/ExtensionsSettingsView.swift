import BackgroundKeepAliveKit
import AiDEXKit
import LocalAuthentication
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
    @State private var quietUntil: Date? = HiroQuietMode.shared.untilDate()

    private var catalogItems: [SettingItem] { HiroExtensionCatalog.navigationItems }

    private func items(for routes: [Screen]) -> [SettingItem] {
        routes.compactMap { route in catalogItems.first { $0.view == route } }
    }

    private func symbol(for route: Screen) -> (String, Color) {
        switch route {
        case .privacySettings: return ("eye.slash.fill", .indigo)
        case .hiroLowGlucoseAlarms: return ("bell.badge.fill", .red)
        case .hiroQuietMode: return ("moon.circle.fill", .indigo)
        case .alertJournal: return ("clock.arrow.circlepath", .orange)
        case .cgm: return ("sensor.tag.radiowaves.forward.fill", .teal)
        case .hiroDosingExtensions: return ("syringe.fill", .blue)
        case .deviceLifetimeExtensions: return ("calendar.badge.plus", .purple)
        case .emergencyRecovery: return ("bolt.shield.fill", .red)
        case .backgroundProtection: return ("shield.lefthalf.filled", .green)
        case .iconConfig: return ("app.badge.fill", .pink)
        default: return ("slider.horizontal.3", .secondary)
        }
    }

    private func subtitle(for route: Screen) -> String? {
        switch route {
        case .privacySettings:
            return privateDisplay ? String(localized: "Private activity on") : String(localized: "Standard display")
        case .hiroQuietMode:
            if let until = quietUntil, until > Date() {
                return String(format: String(localized: "Active until %@"), until.formatted(.timeOfDay))
            }
            return String(localized: "Off · Exams & meetings")
        case .hiroDosingExtensions:
            return state.dosingMode.displayName
        case .deviceLifetimeExtensions:
            let active = [ottaiWriteEnabled, aidexWriteEnabled, gs1WearEnabled].filter { $0 }.count
            return active == 0 ? String(localized: "Default lifetime") : String(format: String(localized: "%d enabled"), active)
        case .emergencyRecovery:
            let issues = (resolver.resolve(DeviceDataManager.self)?.pumpManager as? HiroPumpCapabilities)?.hiroAbnormalPumpStateSummary ?? []
            return issues.isEmpty ? String(localized: "待命（未检测到异常锁定）") : String(format: String(localized: "检测到 %d 项异常锁定"), issues.count)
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
                ForEach(items(for: [.privacySettings, .hiroLowGlucoseAlarms, .hiroQuietMode, .alertJournal])) { item in
                    rowLabel(for: item).navigationLink(to: item.view, from: self)
                }
            }
            Section("Devices & dosing") {
                ForEach(items(for: [.cgm, .hiroDosingExtensions, .deviceLifetimeExtensions])) { item in
                    rowLabel(for: item).navigationLink(to: item.view, from: self)
                }
            }
            Section {
                ForEach(items(for: [.emergencyRecovery, .backgroundProtection, .iconConfig])) { item in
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
        .onAppear {
            configureView()
            quietUntil = HiroQuietMode.shared.untilDate()
        }
        .onReceive(Foundation.NotificationCenter.default.publisher(for: HiroQuietMode.changedNotification)) { _ in
            quietUntil = HiroQuietMode.shared.untilDate()
        }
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

struct HiroEmergencyRecoveryView: View {
    let resolver: Resolver
    @Environment(\.colorScheme) private var colorScheme
    @Environment(AppState.self) private var appState

    private enum PendingAction: String, Identifiable {
        case clearAll
        case clearPumpOnly
        case clearAlertsOnly
        var id: String { rawValue }
    }

    @State private var pumpIssues: [String] = []
    @State private var pendingAction: PendingAction?
    @State private var isWorking = false
    @State private var statusMessage: String?

    var body: some View {
        Form {
            Section("当前状态") {
                if pumpIssues.isEmpty {
                    Label("未检测到卡死的泵锁定状态", systemImage: "checkmark.shield.fill")
                        .foregroundStyle(.green)
                } else {
                    ForEach(pumpIssues, id: \.self) { issue in
                        Label(issue, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                    }
                }
            }

            Section {
                Button(role: .destructive) {
                    pendingAction = .clearAll
                } label: {
                    HStack {
                        Label("一键清除全部异常状态", systemImage: "bolt.shield.fill")
                            .fontWeight(.semibold)
                        Spacer()
                        if isWorking { ProgressView() }
                    }
                }
                .disabled(isWorking)
            } header: {
                Text("紧急最高命令")
            } footer: {
                Text("仅清除 hiro 软件侧异常锁死状态与滞留告警，并重建灵动岛；不会向泵发送给药或停泵指令。操作前需要身份验证，操作后请自行核对泵实际状态。")
            }

            Section("分项操作") {
                Button(role: .destructive) {
                    pendingAction = .clearPumpOnly
                } label: {
                    Label("仅清除泵异常锁定（大剂量/基础率/同步基线）", systemImage: "arrow.triangle.2.circlepath.circle")
                }
                .disabled(isWorking)

                Button {
                    pendingAction = .clearAlertsOnly
                } label: {
                    Label("仅清理滞留异常告警", systemImage: "bell.slash.circle")
                }
                .disabled(isWorking)

                Button {
                    rebuildLiveActivity()
                } label: {
                    Label("立即强制重建灵动岛", systemImage: "arrow.clockwise.circle")
                }
                .disabled(isWorking)
            }

            if let statusMessage {
                Section("执行结果") {
                    Text(statusMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .modifier(HiroExtensionFormModifier(title: "紧急状态恢复"))
        .onAppear { refreshIssues() }
        .alert(item: $pendingAction) { action in
            Alert(
                title: Text(alertTitle(for: action)),
                message: Text("仅清除 hiro 软件侧异常锁死状态与滞留告警，不会向泵发送给药或停泵指令；操作后请自行核对泵实际状态。"),
                primaryButton: .destructive(Text("验证并执行")) {
                    authenticateAndRun(action)
                },
                secondaryButton: .cancel(Text("取消"))
            )
        }
    }

    private func alertTitle(for action: PendingAction) -> String {
        switch action {
        case .clearAll: return "确认一键清除全部异常状态？"
        case .clearPumpOnly: return "确认清除泵异常锁定？"
        case .clearAlertsOnly: return "确认清理滞留异常告警？"
        }
    }

    private func refreshIssues() {
        pumpIssues = (resolver.resolve(DeviceDataManager.self)?.pumpManager as? HiroPumpCapabilities)?.hiroAbnormalPumpStateSummary ?? []
    }

    private func authenticateAndRun(_ action: PendingAction) {
        if PrivacyLockController.shared.configured {
            PrivacyLockController.shared.requireAuthentication {
                Task { @MainActor in await self.perform(action) }
            }
            return
        }
        let context = LAContext()
        var authError: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError) {
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "验证身份以执行紧急状态恢复") { success, error in
                Task { @MainActor in
                    if success {
                        await self.perform(action)
                    } else {
                        self.statusMessage = error?.localizedDescription ?? "身份验证未通过，未执行任何操作。"
                    }
                }
            }
        } else {
            statusMessage = "当前设备无法执行系统身份验证，请先在系统设置中开启锁屏密码或在隐私保护中设置查看锁。"
        }
    }

    @MainActor private func perform(_ action: PendingAction) async {
        guard !isWorking else { return }
        isWorking = true
        defer {
            isWorking = false
            refreshIssues()
        }

        var notes: [String] = []
        if action == .clearAll || action == .clearPumpOnly {
            if let capabilities = resolver.resolve(DeviceDataManager.self)?.pumpManager as? HiroPumpCapabilities {
                do {
                    let result = try await capabilities.hiroEmergencyClearAbnormalStates()
                    notes.append("泵状态：\(result)")
                } catch {
                    notes.append("泵状态清除失败：\(error.localizedDescription)")
                }
            } else {
                notes.append("泵状态：当前泵无需软件解锁")
            }
        }

        if action == .clearAll || action == .clearAlertsOnly {
            if let alertManager = resolver.resolve(TrioAlertManager.self) {
                alertManager.retractAlert(identifier: HiroPumpDeliveryConfirmation.identifier)
                alertManager.acknowledgeAllOutstanding()
                notes.append("告警：已清理滞留异常告警")
            }
        }

        if action == .clearAll {
            if #available(iOS 16.2, *), let liveActivity = resolver.resolve(LiveActivityManager.self) {
                do {
                    try await liveActivity.rebuildActivityNow()
                    notes.append("灵动岛：已强制重建")
                } catch {
                    notes.append("灵动岛重建跳过：\(error.localizedDescription)")
                }
            }
        }

        let summary = notes.joined(separator: "；")
        statusMessage = summary
        info(.pump, "User executed emergency state recovery (\(action.rawValue)): \(summary)")
        DiagnosticEventStore.shared.record(feature: "recovery", stage: "emergency_reset", outcome: "executed")
    }

    private func rebuildLiveActivity() {
        guard !isWorking else { return }
        isWorking = true
        statusMessage = nil
        Task { @MainActor in
            defer { isWorking = false }
            if #available(iOS 16.2, *), let liveActivity = resolver.resolve(LiveActivityManager.self) {
                do {
                    try await liveActivity.rebuildActivityNow()
                    statusMessage = "灵动岛已强制重建"
                } catch {
                    statusMessage = error.localizedDescription
                }
            } else {
                statusMessage = "当前环境不支持灵动岛"
            }
        }
    }
}

struct HiroQuietModeView: View {
    let resolver: Resolver
    @State private var activeUntil: Date? = HiroQuietMode.shared.untilDate()
    @State private var customMinutes: Int = 90
    @State private var isWorking = false

    private func durationLabel(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds / 60)
        if minutes < 60 {
            return String(format: String(localized: "%d minutes"), minutes)
        }
        let hours = minutes / 60
        let rem = minutes % 60
        if rem == 0 {
            return hours == 1
                ? String(localized: "1 hour")
                : String(format: String(localized: "%d hours"), hours)
        }
        return String(format: String(localized: "%1$dh %2$dm"), hours, rem)
    }

    var body: some View {
        Form {
            Section("Current status") {
                if let until = activeUntil, until > Date() {
                    HStack(spacing: 12) {
                        Image(systemName: "moon.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.indigo)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(String(format: String(localized: "Silencing all alerts until %@"), until.formatted(.timeOfDay)))
                                .font(.headline)
                            TimelineView(.periodic(from: Date(), by: 15)) { context in
                                let mins = max(1, Int(ceil(until.timeIntervalSince(context.date) / 60)))
                                Text(String(format: String(localized: "%d minutes remaining · auto-restores at expiry"), mins))
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(.vertical, 4)

                    Button(role: .destructive) {
                        apply(duration: 0)
                    } label: {
                        HStack {
                            Label("End Emergency Quiet Mode", systemImage: "bell.badge.fill")
                                .fontWeight(.semibold)
                            Spacer()
                            if isWorking { ProgressView() }
                        }
                    }
                    .disabled(isWorking)
                } else {
                    Label("Inactive · All alerts are operating normally", systemImage: "bell.fill")
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                ForEach(HiroQuietMode.presetDurations, id: \.self) { duration in
                    Button {
                        apply(duration: duration)
                    } label: {
                        HStack {
                            Text(durationLabel(duration))
                                .foregroundStyle(.primary)
                            Spacer()
                            Text(Date().addingTimeInterval(duration).formatted(.timeOfDay))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .disabled(isWorking)
                }
            } header: {
                Text("Quick silence (exams & meetings)")
            } footer: {
                Text("Silences all routine and critical alerts (including Urgent Low, Low, High, Rapid changes, Loop timeout, Device faults, Data interruption and Meal reminders) with zero sound, vibration or pop-ups until expiry.")
            }

            Section("Custom duration") {
                Stepper(value: $customMinutes, in: 15 ... 360, step: 15) {
                    LabeledContent("Duration", value: durationLabel(TimeInterval(customMinutes * 60)))
                }
                Button {
                    apply(duration: TimeInterval(customMinutes * 60))
                } label: {
                    HStack {
                        Label("Start custom quiet mode", systemImage: "moon.fill")
                            .fontWeight(.semibold)
                        Spacer()
                        Text(Date().addingTimeInterval(TimeInterval(customMinutes * 60)).formatted(.timeOfDay))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .disabled(isWorking)
            }

            Section {
                Text("Closed-loop dosing, Live Activity and Alert History remain active while quiet mode is on. Normal alerts resume automatically at the end time (max 6 hours; never permanent). Medtrum short-temp cancellation protection remains exempt.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } header: {
                Text("Safety notes")
            }
        }
        .modifier(HiroExtensionFormModifier(title: "Emergency Quiet Mode"))
        .onAppear {
            activeUntil = HiroQuietMode.shared.untilDate()
        }
        .onReceive(Foundation.NotificationCenter.default.publisher(for: HiroQuietMode.changedNotification)) { _ in
            activeUntil = HiroQuietMode.shared.untilDate()
        }
    }

    private func apply(duration: TimeInterval) {
        guard !isWorking else { return }
        isWorking = true
        let manager = resolver.resolve(TrioAlertManager.self)
        Task { @MainActor in
            defer {
                isWorking = false
                activeUntil = HiroQuietMode.shared.untilDate()
            }
            await manager?.applyQuietMode(for: duration)
        }
    }
}
