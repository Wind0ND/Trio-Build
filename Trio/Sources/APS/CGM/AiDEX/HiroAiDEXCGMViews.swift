import AiDEXKit
import CGMSetupKit
import LoopKit
import LoopKitUI
import SwiftUI
import UIKit

extension HiroAiDEXCGMManager {
    func formattedLatestGlucose(using preference: DisplayGlucosePreference) -> String? {
        latestGlucose.map { preference.format(LoopQuantity(unit: .milligramsPerDeciliter, doubleValue: $0)) }
    }

    static func setupViewController(bluetoothProvider: BluetoothProvider, displayGlucosePreference: DisplayGlucosePreference,
                                    colorPalette: LoopUIColorPalette, allowDebugFeatures: Bool,
                                    prefersToSkipUserInteraction: Bool) -> SetupUIResult<CGMManagerViewController, CGMManagerUI> {
        MainActor.assumeIsolated {
            let controller = CGMManagerSettingsNavigationViewController()
            let setup = HiroAiDEXSetupView { [weak controller] manager in
                guard let controller, manager.canCompleteSetup else { return }
                controller.cgmManagerOnboardingDelegate?.cgmManagerOnboarding(didCreateCGMManager: manager)
                controller.cgmManagerOnboardingDelegate?.cgmManagerOnboarding(didOnboardCGMManager: manager)
                controller.notifyComplete()
            }
            controller.setViewControllers([UIHostingController(rootView: setup.environmentObject(displayGlucosePreference))], animated: false)
            return .userInteractionRequired(controller)
        }
    }

    func settingsViewController(bluetoothProvider: BluetoothProvider, displayGlucosePreference: DisplayGlucosePreference,
                                colorPalette: LoopUIColorPalette, allowDebugFeatures: Bool) -> CGMManagerViewController {
        MainActor.assumeIsolated {
            let controller = CGMManagerSettingsNavigationViewController()
            let settings = HiroAiDEXSettingsView(manager: self) { [weak controller] in controller?.notifyComplete() }
            controller.setViewControllers([UIHostingController(rootView: settings.environmentObject(displayGlucosePreference))], animated: false)
            return controller
        }
    }
}

@MainActor private struct HiroAiDEXSetupView: View {
    let complete: (HiroAiDEXCGMManager) -> Void
    @State private var serial = ""
    @State private var manager: HiroAiDEXCGMManager?
    @State private var invalidSerial = false
    @State private var activateNewSensor = false
    @State private var selectedSensor: AiDEXDiscoveredSensor?
    @State private var showingPlacementGuide = false
    @StateObject private var discovery = AiDEXNearbyDiscovery()

    var body: some View {
        Form {
            Section {
                Text("Connect your AiDEX X sensor")
                    .font(.headline)
                Text("Choose a nearby sensor or scan its package. Connect an existing session, or explicitly activate a new sensor here.")
                    .font(.footnote)
                Button {
                    showingPlacementGuide = true
                } label: {
                    Label(String(localized: "Placement Guide"), systemImage: "book.pages")
                }
            }
            if let manager {
                HiroAiDEXPreview(manager: manager) { complete(manager) }
                Button("Choose another sensor") {
                    manager.stopSetup()
                    self.manager = nil
                    serial = ""
                    selectedSensor = nil
                    discovery.start()
                }
            } else {
                Section("Nearby sensors") {
                    if discovery.state == .unavailable {
                        Text("Bluetooth is unavailable. Check permission and Bluetooth settings.")
                    } else if discovery.sensors.isEmpty {
                        HStack { ProgressView(); Text("Searching for nearby AiDEX X sensors") }
                    }
                    ForEach(discovery.sensors) { sensor in
                        Button {
                            serial = sensor.serial
                            selectedSensor = sensor
                        } label: {
                            HStack {
                                Text(sensor.serial).font(.body.monospaced())
                                Spacer()
                                if let rssi = sensor.rssi { Text("\(rssi) dBm").foregroundStyle(.secondary) }
                                if selectedSensor?.id == sensor.id { Image(systemName: "checkmark") }
                            }
                        }
                    }
                    if !discovery.unmatchedCGMDevices.isEmpty {
                        DisclosureGroup("Other nearby CGM devices (\(discovery.unmatchedCGMDevices.count))") {
                            ForEach(discovery.unmatchedCGMDevices) { device in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(device.name).font(.subheadline.monospaced())
                                        if !device.serviceUUIDs.isEmpty {
                                            Text(device.serviceUUIDs.joined(separator: ", "))
                                                .font(.caption2).foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                    if let rssi = device.rssi {
                                        Text("\(rssi) dBm").font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                    Button("Scan again") { discovery.stop(); discovery.start() }
                }
                Section("Sensor serial") {
                    CGMCodeInput(normalize: CGMPackageCode.aiDEXSerial) { serial = $0 }
                    TextField("Sensor serial", text: $serial)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .keyboardType(.asciiCapable)
                    Text("Scan or enter this sensor's serial. Each replacement sensor is configured separately.")
                        .font(.footnote)
                    if invalidSerial { Text("Enter a valid ten-character AiDEX X serial.").foregroundStyle(.red) }
                    Toggle("Activate a new sensor", isOn: $activateNewSensor)
                    if activateNewSensor {
                        Text("Start a new, unused sensor. An already active sensor keeps its existing start time. A new sensor needs a warmup period before readings are available.")
                            .font(.footnote)
                        Text("Lifetime writing follows the saved switch and extra days in Device Lifetime Extensions. It only runs for an unused sensor during activation.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Button(activateNewSensor ? String(localized: "Activate or connect sensor") : String(localized: "Connect existing sensor")) {
                        let selectedID = selectedSensor.flatMap {
                            AiDEXSerialMatcher.normalizedSerial(serial) == $0.serial ? $0.id : nil
                        }
                        guard let next = HiroAiDEXCGMManager(serial: serial, peripheralID: selectedID,
                                                            activateNewSensor: activateNewSensor) else { invalidSerial = true; return }
                        invalidSerial = false
                        discovery.stop()
                        manager = next
                        next.startConnection()
                    }
                    .disabled(serial.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .navigationTitle("AiDEX X")
        .sheet(isPresented: $showingPlacementGuide) {
            HiroAiDEXPlacementGuideView()
        }
        .onAppear { if manager == nil { discovery.start() } }
        .onDisappear { discovery.stop(); manager?.stopSetup() }
    }
}

private struct HiroAiDEXPreview: View {
    @EnvironmentObject private var preference: DisplayGlucosePreference
    @ObservedObject var manager: HiroAiDEXCGMManager
    let complete: () -> Void
    @State private var now = Date()
    private let ticker = Timer.publish(every: 15, on: .main, in: .common).autoconnect()
    var body: some View {
        Section {
            Text(manager.serial).font(.body.monospaced())
            Text(manager.localizedConnectionStatus)
            if manager.lifetimeExperimentStatus.stage != .idle {
                Text(manager.localizedLifetimeStatus).font(.footnote).foregroundStyle(.secondary)
            }
            if let end = manager.sensorWarmupEndDate, now < end {
                LabeledContent("Warmup ends around") { Text(end, style: .time) }
            }
            if let glucose = manager.formattedLatestGlucose(using: preference), let date = manager.latestSampleDate {
                Text(glucose).font(.title2)
                LabeledContent("Sensor reading time") { Text(date, style: .time) }
            }
            Button("Use as CGM source", action: complete)
                .disabled(!manager.canCompleteSetup)
            Text("You can add a verified sensor during warmup. Readings become available when the sensor is ready.")
                .font(.footnote).foregroundStyle(.secondary)
            Button("Retry connection") { manager.retryConnection() }
            if manager.canActivateWithStandardLifetime {
                Text("The lifetime extension could not be prepared. You can activate this new sensor with its standard lifetime.")
                    .font(.footnote).foregroundStyle(.secondary)
                Button("Activate using standard lifetime") { manager.activateWithStandardLifetime() }
            }
        }
        .onReceive(ticker) { now = $0 }
    }
}

private struct HiroAiDEXSettingsView: View {
    @EnvironmentObject private var preference: DisplayGlucosePreference
    @ObservedObject var manager: HiroAiDEXCGMManager
    let done: () -> Void
    @State private var confirmRemoval = false
    @State private var showAllReadings = false
    @State private var showingPlacementGuide = false
    private let ticker = Timer.publish(every: 15, on: .main, in: .common).autoconnect()
    @State private var tick = Date()

    var body: some View {
        Form {
            Section("Sensor") {
                LabeledContent("Sensor serial", value: manager.serial)
                Text(manager.localizedConnectionStatus)
                if let start = manager.sensorStartedAt {
                    LabeledContent("Started at") { Text(start, format: .dateTime) }
                }
                if let end = manager.sensorWarmupEndDate, tick < end {
                    LabeledContent("Warmup ends around") { Text(end, style: .time) }
                }
                if let glucose = manager.formattedLatestGlucose(using: preference), let date = manager.latestSampleDate {
                    Text(glucose).font(.title2)
                    LabeledContent("Sensor reading time") { Text(date, format: .dateTime) }
                    if tick.timeIntervalSince(date) >= 360 { Text("No recent sensor reading").foregroundStyle(.orange) }
                }
                Button("Retry connection") { manager.retryConnection() }
                Button {
                    showingPlacementGuide = true
                } label: {
                    Label(String(localized: "Placement Guide"), systemImage: "book.pages")
                }
            }
            if !manager.recentReadings.isEmpty {
                Section("Recent Readings") {
                    HiroAiDEXReadingHeader()
                    ForEach(Array(manager.recentReadings.prefix(5))) { HiroAiDEXReadingRow(sample: $0) }
                    if manager.recentReadings.count > 5 {
                        Button { showAllReadings = true } label: {
                            HStack {
                                Text(String(format: String(localized: "Show all %d"), manager.recentReadings.count))
                                Spacer()
                                Image(systemName: "chevron.forward").font(.footnote)
                            }
                        }
                    }
                }
            }
            if manager.lifetimeExperimentStatus.stage != .idle {
                Section("Activation lifetime result") {
                    Text(manager.localizedLifetimeStatus).font(.footnote)
                    if let days = manager.lifetimeExperimentStatus.targetDays {
                        LabeledContent("Target lifetime (days)", value: String(days))
                    }
                }
            }
            Section {
                Button("Remove this sensor", role: .destructive) { confirmRemoval = true }
            } footer: {
                Text("To use a replacement, remove this CGM source and add the new sensor by its own serial. Removing it here does not reset the sensor.")
            }
        }
        .navigationTitle("AiDEX X")
        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done", action: done) } }
        .onReceive(ticker) { tick = $0 }
        .sheet(isPresented: $showAllReadings) {
            NavigationStack {
                Form {
                    Section {
                        HiroAiDEXReadingHeader()
                        ForEach(manager.recentReadings) { HiroAiDEXReadingRow(sample: $0) }
                    } footer: {
                        Text("Actual sensor readings before the main chart filter. Missing minutes are not filled in. Rate and trend are calculated from adjacent readings up to two minutes apart; they do not change loop timing.")
                        Text("Bold readings were accepted by Trio after filtering.")
                    }
                }
                .navigationTitle("Recent Readings")
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showAllReadings = false } } }
            }
        }
        .sheet(isPresented: $showingPlacementGuide) {
            HiroAiDEXPlacementGuideView()
        }
        .confirmationDialog("Remove this sensor?", isPresented: $confirmRemoval, titleVisibility: .visible) {
            Button("Remove this sensor", role: .destructive) { Task { await manager.delete(); done() } }
        }
    }
}

private struct HiroAiDEXReadingHeader: View {
    @EnvironmentObject private var preference: DisplayGlucosePreference
    var body: some View {
        HStack {
            Text("Time").frame(width: 64, alignment: .leading)
            Text(preference.unit.shortLocalizedUnitString()).frame(width: 54, alignment: .trailing)
            Text(String(format: String(localized: "%@/min"), preference.unit.shortLocalizedUnitString()))
                .frame(width: 62, alignment: .trailing)
            Spacer()
            Text("Trend")
        }
        .font(.caption).foregroundStyle(.secondary)
    }
}

private struct HiroAiDEXReadingRow: View {
    @EnvironmentObject private var preference: DisplayGlucosePreference
    let sample: AiDEXRecentReadings.Sample
    var body: some View {
        HStack {
            Text(sample.date, style: .time).frame(width: 64, alignment: .leading)
            Text(preference.format(LoopQuantity(unit: .milligramsPerDeciliter, doubleValue: sample.glucoseMgdL), includeUnit: false))
                .fontWeight(sample.wasAccepted == true ? .bold : .regular).frame(width: 54, alignment: .trailing)
            Group {
                if let rate = sample.rateMgdLPerMinute {
                    Text(preference.formatMinuteRate(LoopQuantity(unit: .milligramsPerDeciliterPerMinute, doubleValue: rate), includeUnit: false))
                } else { Text("—") }
            }
            .foregroundStyle(.secondary).frame(width: 62, alignment: .trailing)
            Spacer()
            Image(systemName: trendSymbol).foregroundStyle(.secondary)
        }
        .font(.subheadline).monospacedDigit()
        .fontWeight(sample.wasAccepted == true ? .bold : .regular)
        .foregroundStyle(sample.wasAccepted == true ? .primary : .secondary)
        .opacity(sample.wasAccepted == true ? 1 : 0.7)
    }
    private var trendSymbol: String {
        guard let rate = sample.rateMgdLPerMinute else { return "minus" }
        if rate >= 2 { return "arrow.up" }
        if rate >= 1 { return "arrow.up.right" }
        if rate <= -2 { return "arrow.down" }
        if rate <= -1 { return "arrow.down.right" }
        return "arrow.right"
    }
}

private struct HiroAiDEXPlacementStep: Identifiable {
    let id: Int
    let imageName: String
    let title: String
    let body: String
    let tip: String
}

private struct HiroAiDEXPlacementGuideView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0

    private var steps: [HiroAiDEXPlacementStep] {
        [
            HiroAiDEXPlacementStep(
                id: 0,
                imageName: "aidex_step1",
                title: String(localized: "Step 1: Choose Site"),
                body: String(localized: "Choose a flat area on your abdomen (at least 5 cm away from the navel) or the outer upper arm."),
                tip: String(localized: "Avoid scars, moles, stretch marks, irritated skin, or sites within 2.5 cm of an insulin injection.")
            ),
            HiroAiDEXPlacementStep(
                id: 1,
                imageName: "aidex_step2",
                title: String(localized: "Step 2: Clean and Air-Dry"),
                body: String(localized: "Clean the chosen skin area thoroughly with an alcohol wipe and wait 1 to 2 minutes until completely dry."),
                tip: String(localized: "Moisture or skin oil weakens adhesion and can cause the sensor to loosen early.")
            ),
            HiroAiDEXPlacementStep(
                id: 2,
                imageName: "aidex_step3",
                title: String(localized: "Step 3: Open One-Piece Applicator"),
                body: String(localized: "Twist off the protective bottom cover of the one-piece AiDEX X applicator and peel off the adhesive liner."),
                tip: String(localized: "Do not touch the adhesive surface or the sterile needle inside the applicator.")
            ),
            HiroAiDEXPlacementStep(
                id: 3,
                imageName: "aidex_step4",
                title: String(localized: "Step 4: Press Firmly to Apply"),
                body: String(localized: "Hold the applicator flat against your skin and press firmly downward until the sensor deploys, then lift the shell away."),
                tip: String(localized: "Keep the applicator steady and perpendicular to the skin during insertion.")
            ),
            HiroAiDEXPlacementStep(
                id: 4,
                imageName: "aidex_step5",
                title: String(localized: "Step 5: Smooth Edge and Pair"),
                body: String(localized: "Run your finger around the adhesive edge to secure it, then scan the package code or select the nearby sensor to activate."),
                tip: String(localized: "Allow about 60 minutes for sensor warmup before readings appear. Standard wear is 15 days.")
            )
        ]
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TabView(selection: $step) {
                    ForEach(steps) { item in
                        ScrollView {
                            VStack(alignment: .leading, spacing: 14) {
                                HStack(spacing: 12) {
                                    Text("\(item.id + 1)")
                                        .font(.headline)
                                        .foregroundStyle(.white)
                                        .frame(width: 30, height: 30)
                                        .background(Circle().fill(Color.accentColor))
                                    Text(item.title)
                                        .font(.headline)
                                }
                                Image(item.imageName)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxWidth: .infinity)
                                    .frame(maxHeight: 230)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .padding(6)
                                    .background(Color(UIColor.tertiarySystemGroupedBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                                Text(item.body)
                                    .font(.body)
                                    .fixedSize(horizontal: false, vertical: true)

                                HStack(alignment: .firstTextBaseline, spacing: 8) {
                                    Image(systemName: "info.circle.fill")
                                        .foregroundStyle(Color.accentColor)
                                    Text(item.tip)
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.accentColor.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .padding(16)
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .padding()
                        }
                        .tag(item.id)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        ForEach(steps) { item in
                            Circle()
                                .fill(item.id == step ? Color.accentColor : Color.secondary.opacity(0.3))
                                .frame(width: 7, height: 7)
                        }
                    }
                    HStack(spacing: 12) {
                        if step > 0 {
                            Button(String(localized: "Back")) {
                                withAnimation { step -= 1 }
                            }
                            .buttonStyle(.bordered)
                            .frame(maxWidth: .infinity)
                        }
                        if step < steps.count - 1 {
                            Button(String(localized: "Next")) {
                                withAnimation { step += 1 }
                            }
                            .buttonStyle(.borderedProminent)
                            .frame(maxWidth: .infinity)
                        } else {
                            Button(String(localized: "Done")) {
                                dismiss()
                            }
                            .buttonStyle(.borderedProminent)
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                .padding()
            }
            .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle(String(localized: "AiDEX X Placement Guide"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Done")) { dismiss() }
                }
            }
        }
    }
}
