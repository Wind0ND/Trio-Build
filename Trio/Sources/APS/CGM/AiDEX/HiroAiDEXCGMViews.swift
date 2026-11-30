import AiDEXKit
import CGMSetupKit
import LoopKit
import LoopKitUI
import SwiftUI
import UIKit

extension HiroAiDEXCGMManager {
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
            controller.setViewControllers([UIHostingController(rootView: setup)], animated: false)
            return .userInteractionRequired(controller)
        }
    }

    func settingsViewController(bluetoothProvider: BluetoothProvider, displayGlucosePreference: DisplayGlucosePreference,
                                colorPalette: LoopUIColorPalette, allowDebugFeatures: Bool) -> CGMManagerViewController {
        MainActor.assumeIsolated {
            let controller = CGMManagerSettingsNavigationViewController()
            let settings = HiroAiDEXSettingsView(manager: self) { [weak controller] in controller?.notifyComplete() }
            controller.setViewControllers([UIHostingController(rootView: settings)], animated: false)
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
    @StateObject private var discovery = AiDEXNearbyDiscovery()

    var body: some View {
        Form {
            Section {
                Text("Connect your AiDEX X sensor")
                    .font(.headline)
                Text("Choose a nearby sensor or scan its package. Connect an existing session, or explicitly activate a new sensor here.")
                    .font(.footnote)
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
        .onAppear { if manager == nil { discovery.start() } }
        .onDisappear { discovery.stop(); manager?.stopSetup() }
    }
}

private struct HiroAiDEXPreview: View {
    @ObservedObject var manager: HiroAiDEXCGMManager
    let complete: () -> Void
    @State private var now = Date()
    private let ticker = Timer.publish(every: 15, on: .main, in: .common).autoconnect()
    var body: some View {
        Section {
            Text(manager.serial).font(.body.monospaced())
            Text(manager.localizedConnectionStatus)
            if let end = manager.sensorWarmupEndDate, now < end {
                LabeledContent("Warmup ends around") { Text(end, style: .time) }
            }
            if let glucose = manager.latestGlucose, let date = manager.latestSampleDate {
                Text(String(format: "%.1f mmol/L", glucose / 18.0182)).font(.title2)
                LabeledContent("Sensor reading time") { Text(date, style: .time) }
            }
            Button("Use as CGM source", action: complete)
                .disabled(!manager.canCompleteSetup)
            Text("You can add a verified sensor during warmup. Readings become available when the sensor is ready.")
                .font(.footnote).foregroundStyle(.secondary)
            Button("Retry connection") { manager.retryConnection() }
        }
        .onReceive(ticker) { now = $0 }
    }
}

private struct HiroAiDEXSettingsView: View {
    @ObservedObject var manager: HiroAiDEXCGMManager
    let done: () -> Void
    @State private var confirmRemoval = false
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
                if let value = manager.latestGlucose, let date = manager.latestSampleDate {
                    Text(String(format: "%.1f mmol/L", value / 18.0182)).font(.title2)
                    LabeledContent("Sensor reading time") { Text(date, format: .dateTime) }
                    if tick.timeIntervalSince(date) >= 360 { Text("No recent sensor reading").foregroundStyle(.orange) }
                }
                Button("Retry connection") { manager.retryConnection() }
            }
            Section {
                Button("Remove this sensor", role: .destructive) { confirmRemoval = true }
            } footer: {
                Text("To use a replacement, remove this CGM source and add the new sensor by its own serial. Removing it here does not reset the sensor.")
            }
            HiroAiDEXLifetimeExperimentView(manager: manager)
        }
        .navigationTitle("AiDEX X")
        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done", action: done) } }
        .onReceive(ticker) { tick = $0 }
        .confirmationDialog("Remove this sensor?", isPresented: $confirmRemoval, titleVisibility: .visible) {
            Button("Remove this sensor", role: .destructive) { Task { await manager.delete(); done() } }
        }
    }
}

@MainActor private struct HiroAiDEXLifetimeExperimentView: View {
    @ObservedObject var manager: HiroAiDEXCGMManager
    @State private var enabled = false
    @State private var targetDays = 16
    @State private var confirmWrite = false

    private var status: AiDEXLifetimeExperimentStatus { manager.lifetimeExperimentStatus }
    private var busy: Bool { [.reading, .writing, .verifying].contains(status.stage) }

    var body: some View {
        Section("Experiment: write lifetime") {
            Toggle("Enable lifetime experiment", isOn: $enabled).disabled(busy)
            if enabled {
                Text("Firmware acceptance and readings beyond the original lifetime are unverified. This experiment does not reset the sensor.")
                    .font(.footnote).foregroundStyle(.secondary)
                Button("Read original parameters") { manager.readLifetimeExperiment() }.disabled(busy)
                if let info = status.deviceInfo {
                    LabeledContent("Model", value: info.model)
                    LabeledContent("Reported firmware", value: info.firmware)
                }
                if let days = status.originalDays {
                    LabeledContent("Original lifetime (days)", value: String(days))
                    if status.stage == .ready, days < 30 {
                        Stepper(value: $targetDays, in: (days + 1)...30) {
                            LabeledContent("Target lifetime (days)", value: String(targetDays))
                        }
                        Text("30 days is a software experiment limit, not a supported hardware lifetime.")
                            .font(.footnote).foregroundStyle(.secondary)
                        Button("Confirm target and write") { confirmWrite = true }
                    }
                }
                if let days = status.reportedDays {
                    LabeledContent("Device reported lifetime (days)", value: String(days))
                }
                if let hash = status.originalHash {
                    LabeledContent("Original parameter fingerprint", value: String(hash.prefix(16)))
                        .font(.caption.monospaced())
                }
                if let hash = status.candidateHash {
                    LabeledContent("Target parameter fingerprint", value: String(hash.prefix(16)))
                        .font(.caption.monospaced())
                }
                Text(resultText).font(.footnote)
                if busy { ProgressView() }
            }
        }
        .onChange(of: status.stage) { _, stage in
            if stage == .ready, let days = status.originalDays { targetDays = min(days + 1, 30) }
        }
        .confirmationDialog("Write experimental lifetime?", isPresented: $confirmWrite, titleVisibility: .visible) {
            Button("Confirm write", role: .destructive) { manager.writeLifetimeExperiment(targetDays: targetDays) }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(String(format: String(localized: "Target: %d days. Firmware acceptance is unverified."), targetDays))
        }
    }

    private var resultText: String {
        switch status.stage {
        case .idle: return String(localized: "Read the complete original table before choosing a target.")
        case .reading: return String(localized: "Reading device identity, history range and original parameters…")
        case .ready: return String(localized: "Original parameters retained locally. Choose a longer target lifetime to test.")
        case .writing: return String(localized: "Writing experimental parameters. Do not disconnect the sensor.")
        case .verifying: return String(localized: "Reading back all parameters and checking the original session…")
        case .verified: return String(localized: "Full readback matches and the device reports the target lifetime. Continued readings beyond the original lifetime still need testing.")
        case .savedOnly: return String(localized: "Parameters match the target; the device has not confirmed adopting the target lifetime. Extension remains unverified.")
        case .failed: return String(localized: "Experiment failed or could not start. No verified extension. Read the original parameters again before another attempt.")
        case .interrupted: return String(localized: "Connection or acknowledgement was interrupted. Result is unconfirmed; no write will be retried automatically.")
        case .unsupported: return String(localized: "Device identity, parameter format or local original backup could not be verified. Writing is unavailable.")
        }
    }
}
