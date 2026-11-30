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
                guard let controller, manager.cgmManagerStatus.hasValidSensorSession else { return }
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

private struct HiroAiDEXSetupView: View {
    let complete: (HiroAiDEXCGMManager) -> Void
    @State private var serial = ""
    @State private var manager: HiroAiDEXCGMManager?
    @State private var invalidSerial = false

    var body: some View {
        Form {
            Section {
                Text("Connect an activated AiDEX X sensor")
                    .font(.headline)
                Text("Activate and warm up the sensor in the official app first. This connection keeps the current session and does not reset or activate it.")
                    .font(.footnote)
            }
            if let manager {
                HiroAiDEXPreview(manager: manager) { complete(manager) }
                Button("Choose another sensor") {
                    manager.stopSetup()
                    self.manager = nil
                    serial = ""
                }
            } else {
                Section("Sensor serial") {
                    CGMCodeInput(normalize: CGMPackageCode.aiDEXSerial) { serial = $0 }
                    TextField("Sensor serial", text: $serial)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .keyboardType(.asciiCapable)
                    Text("Scan or enter this sensor's serial. Each replacement sensor is configured separately.")
                        .font(.footnote)
                    if invalidSerial { Text("Enter a valid ten-character AiDEX X serial.").foregroundStyle(.red) }
                    Button("Connect sensor") {
                        guard let next = HiroAiDEXCGMManager(serial: serial) else { invalidSerial = true; return }
                        invalidSerial = false
                        manager = next
                        next.startConnection()
                    }
                    .disabled(serial.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .navigationTitle("AiDEX X")
        .onDisappear { manager?.stopSetup() }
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
            if let glucose = manager.latestGlucose, let date = manager.latestSampleDate {
                Text(String(format: "%.1f mmol/L", glucose / 18.0182)).font(.title2)
                LabeledContent("Sensor reading time") { Text(date, style: .time) }
            }
            Button("Use as CGM source", action: complete)
                .disabled(!manager.cgmManagerStatus.hasValidSensorSession ||
                    manager.latestSampleDate.map { now.timeIntervalSince($0) >= 360 } ?? true)
            Text("Only validated, current readings are sent to Trio. Existing closed-loop freshness checks and alerts remain active.")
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
        }
        .navigationTitle("AiDEX X")
        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done", action: done) } }
        .onReceive(ticker) { tick = $0 }
        .confirmationDialog("Remove this sensor?", isPresented: $confirmRemoval, titleVisibility: .visible) {
            Button("Remove this sensor", role: .destructive) { Task { await manager.delete(); done() } }
        }
    }
}
