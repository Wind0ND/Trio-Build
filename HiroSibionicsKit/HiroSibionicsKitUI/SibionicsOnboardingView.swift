import LoopKit
import PhotosUI
import Vision
import LoopKitUI
import HiroSibionicsKit
import SwiftUI

/// The pairing wizard and the post-pair status screen.
///
/// Order is fixed (R62): model, QR, identity, pairing, then warm-up or a
/// restoring-history progress. Every transition is a published fact on
/// ``SibionicsSettingsViewModel``; the only local state is the manual-entry text,
/// which never leaves the scanner screen.
struct SibionicsOnboardingView: View {
    @ObservedObject var viewModel: SibionicsSettingsViewModel
    let didFinish: () -> Void
    let didCancel: () -> Void

    /// The typed serial or pasted GS1 code, for a camera that cannot be used.
    @State private var manualEntry = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showingPlacementGuide = false
    /// True once the discovery screen has waited long enough to say it found
    /// nothing. The message still hides if a sensor arrives late.
    @State private var searchTimedOut = false

    var body: some View {
        content
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if viewModel.step != .progress {
                        Button(SibionicsUILocalized.string(
                            "onboarding.cancel",
                            fallback: "Cancel"
                        ), action: didCancel)
                    }
                }
                if viewModel.step == .progress {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(SibionicsUILocalized.string(
                            "onboarding.done",
                            fallback: "Done"
                        ), action: didFinish)
                    }
                }
            }
            .alert(
                SibionicsUILocalized.string(
                    "onboarding.upgrade.title",
                    fallback: "Restore sensor history"
                ),
                isPresented: upgradeNoticeBinding
            ) {
                Button(SibionicsUILocalized.string(
                    "onboarding.upgrade.button",
                    fallback: "Restore history"
                )) {
                    viewModel.acknowledgeUpgradeNotice()
                }
            } message: {
                Text(SibionicsUILocalized.string(
                    "onboarding.upgrade.message",
                    fallback: "This sensor was paired with the previous SiBionics driver. Its old calibration entries are not kept: they were taken against another pipeline, so readings resume from the sensor's factory pipeline until you add a reference reading. The sensor's stored history is downloaded so readings can continue without a gap; that can take a few minutes."
                ))
            }
            .confirmationDialog(
                SibionicsUILocalized.string(
                    "onboarding.experimental.title",
                    fallback: "Experimental sensor model"
                ),
                isPresented: $viewModel.showsExperimentalConfirmation,
                titleVisibility: .visible
            ) {
                Button(SibionicsUILocalized.string(
                    "onboarding.experimental.pairAnyway",
                    fallback: "Pair anyway"
                ), role: .destructive) {
                    viewModel.confirmExperimentalVariant()
                    viewModel.pair()
                }
                Button(SibionicsUILocalized.string(
                    "onboarding.cancel",
                    fallback: "Cancel"
                ), role: .cancel) {}
            } message: {
                Text(SibionicsUILocalized.string(
                    "onboarding.experimental.message",
                    fallback: "This model has not been tested on real hardware. It may not produce readings. Only pair it if you have a working alternative."
                ))
            }
            .onAppear { viewModel.refresh() }
            .sheet(isPresented: $showingPlacementGuide) {
                SibionicsPlacementGuideView()
            }
            .task(id: selectedPhoto) {
                guard let photo = selectedPhoto else { return }
                await readSensorPhoto(photo)
            }
            .onDisappear { viewModel.stopSearch() }
            .task(id: viewModel.step) {
                // Replay progress is not a status change, so the screen polls
                // while the post-pair progress is visible.
                while !Task.isCancelled, viewModel.step == .progress {
                    viewModel.refresh()
                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                }
            }
            .task(id: viewModel.step) {
                // A discovery screen that has been empty for a few seconds says
                // so instead of spinning forever.
                guard viewModel.step == .findDevice else { return }
                searchTimedOut = false
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                guard !Task.isCancelled else { return }
                searchTimedOut = true
            }
    }

    private var navigationTitle: String {
        switch viewModel.step {
        case .chooseVariant:
            return SibionicsUILocalized.string(
                "onboarding.title.add",
                fallback: "Add Sensor"
            )
        case .scanQR:
            return SibionicsUILocalized.string(
                "onboarding.title.scan",
                fallback: "Scan Sensor"
            )
        case .findDevice:
            return SibionicsUILocalized.string(
                "onboarding.title.findDevice",
                fallback: "Nearby Sensors"
            )
        case .review:
            return SibionicsUILocalized.string(
                "onboarding.title.review",
                fallback: "Confirm Sensor"
            )
        case .progress:
            return SibionicsUILocalized.string(
                "onboarding.title.progress",
                fallback: "Sensor"
            )
        }
    }

    private var upgradeNoticeBinding: Binding<Bool> {
        // Only the explicit "Restore history" button acknowledges. A system
        // dismissal must not mark the notice shown or start a replay.
        Binding(get: { viewModel.needsUpgradeNotice }, set: { _ in })
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.step {
        case .chooseVariant:
            variantSection
        case .scanQR:
            scannerSection
        case .findDevice:
            findDeviceSection
        case let .review(identity):
            reviewSection(identity)
        case .progress:
            progressSection
        }
    }

    // MARK: - Model

    private var variantSection: some View {
        List {
            Section {
                Text(SibionicsUILocalized.string(
                    "onboarding.variant.explainer",
                    fallback: "Supports legacy GS1 CN (AA55), GS1 EU/Hematonix and SiBionics 2 (V120). These models remain experimental. GS3 V2/V3 are not supported. Choose the exact model printed on the package."
                ))
                .font(.footnote)
                .foregroundStyle(.secondary)
            }

            Section(SibionicsUILocalized.string(
                "onboarding.variant.section",
                fallback: "Sensor model"
            )) {
                ForEach(SibionicsVariant.supportedVariants, id: \.rawValue) { variant in
                    Button {
                        viewModel.selectVariant(variant)
                    } label: {
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(variant.displayName)
                                    .foregroundStyle(.primary)
                                if !variant.isHardwareVerified {
                                    Text(SibionicsUILocalized.string(
                                        "onboarding.variant.experimental",
                                        fallback: "Experimental — not tested on real hardware"
                                    ))
                                    .font(.caption)
                                    .foregroundStyle(.orange)
                                }
                            }
                            Spacer()
                            if viewModel.selectedVariant == variant {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.tint)
                            }
                        }
                    }
                    .accessibilityAddTraits(
                        viewModel.selectedVariant == variant ? .isSelected : []
                    )
                }
            }

            Section {
                Button {
                    showingPlacementGuide = true
                } label: {
                    Label(
                        SibionicsUILocalized.string(
                            "onboarding.variant.placementGuide",
                            fallback: "Placement Guide"
                        ),
                        systemImage: "book.pages"
                    )
                }

                Button {
                    viewModel.beginScanning()
                } label: {
                    Label(
                        SibionicsUILocalized.string(
                            "onboarding.variant.scan",
                            fallback: "Scan sensor label"
                        ),
                        systemImage: "qrcode.viewfinder"
                    )
                }
            }

            Section {
                unofficialFooter
            }
        }
    }

    // MARK: - QR scanner

    private var scannerSection: some View {
        ZStack(alignment: .bottom) {
            SibionicsQRScannerView(
                onScan: { viewModel.submitQR($0) },
                onFailure: { message in
                    // The message is set through the same field the rejected
                    // codes use, so the screen explains a camera problem
                    // exactly like it explains a bad code.
                    viewModel.reportScannerFailure(message)
                }
            )
            .ignoresSafeArea()

            VStack(spacing: 12) {
                Text(SibionicsUILocalized.string(
                    "onboarding.scanner.instruction",
                    fallback: "Scan the GS1 data-matrix on the sensor package."
                ))
                .font(.headline)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial, in: Capsule())

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(10)
                        .background(Color.red.opacity(0.85), in: RoundedRectangle(cornerRadius: 10))
                        .padding(.horizontal)
                }

                manualEntryBox

                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    Label("Read label from photo", systemImage: "photo")
                }
                .buttonStyle(.borderedProminent)

                Button {
                    viewModel.startSearch()
                } label: {
                    Label(
                        SibionicsUILocalized.string(
                            "onboarding.scanner.findNearby",
                            fallback: "Find nearby"
                        ),
                        systemImage: "antenna.radiowaves.left.and.right"
                    )
                }
                .buttonStyle(.borderedProminent)

                Button {
                    viewModel.returnToVariantSelection()
                } label: {
                    Text(SibionicsUILocalized.string(
                        "onboarding.scanner.chooseAnother",
                        fallback: "Choose another model"
                    ))
                }
                .buttonStyle(.bordered)
                .tint(.white)
            }
            .padding(.bottom, 28)
        }
    }

    /// The typed fallback: the same intake path as a scanned code, so pairing
    /// never depends on the camera.
    private var manualEntryBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(SibionicsUILocalized.string(
                "onboarding.scanner.manualHint",
                fallback: "Camera not working? Paste the full code from the label, or type the SiBionics 2 serial."
            ))
            .font(.footnote)
            .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                TextField(
                    SibionicsUILocalized.string(
                        "onboarding.scanner.manualPlaceholder",
                        fallback: "Full code or SiBionics 2 serial"
                    ),
                    text: $manualEntry
                )
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)
                .onSubmit(submitManualEntry)

                Button {
                    submitManualEntry()
                } label: {
                    Text(SibionicsUILocalized.string(
                        "onboarding.scanner.manualButton",
                        fallback: "Use code"
                    ))
                }
                .buttonStyle(.borderedProminent)
                .disabled(manualEntry.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }

    /// Decode locally; selected photos and raw codes are never logged or uploaded.
    @MainActor
    private func readSensorPhoto(_ item: PhotosPickerItem) async {
        defer { selectedPhoto = nil }
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                viewModel.reportScannerFailure("The photo could not be opened. Choose another photo.")
                return
            }
            let payloads = try await Task.detached(priority: .userInitiated) {
                let request = VNDetectBarcodesRequest()
                request.symbologies = [.qr, .dataMatrix]
                try VNImageRequestHandler(data: data, options: [:]).perform([request])
                return request.results?.compactMap(\.payloadStringValue) ?? []
            }.value
            for payload in payloads where viewModel.submitQR(payload) { return }
            viewModel.reportScannerFailure("No complete SiBionics label was found. Choose a clearer photo or enter the full label code.")
        } catch {
            viewModel.reportScannerFailure("The label could not be read from this photo. Try another photo or enter the code.")
        }
    }

    private func submitManualEntry() {
        if viewModel.submitManualEntry(manualEntry) {
            manualEntry = ""
        }
    }

    // MARK: - Nearby sensors

    /// The label-free path. Only a name and a signal strength are available, so
    /// the model was chosen before this screen and the review will say what the
    /// label would have supplied.
    private var findDeviceSection: some View {
        List {
            Section {
                Text(SibionicsUILocalized.string(
                    "onboarding.findDevice.instruction",
                    fallback: "Sensors that are running nearby appear here, strongest first. Tap the one to pair."
                ))
                .font(.footnote)
                .foregroundStyle(.secondary)
            }

            if let error = viewModel.errorMessage {
                Section {
                    Label {
                        Text(error)
                    } icon: {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                    }
                }
            }

            Section(SibionicsUILocalized.string(
                "onboarding.findDevice.section",
                fallback: "Nearby sensors"
            )) {
                if viewModel.discoveredSensors.isEmpty {
                    VStack(spacing: 10) {
                        ProgressView()
                        Text(searchTimedOut
                            ? SibionicsUILocalized.string(
                                "onboarding.findDevice.empty",
                                fallback: "No sensor found yet. Keep the sensor nearby, or scan the label instead."
                            )
                            : SibionicsUILocalized.string(
                                "onboarding.findDevice.searching",
                                fallback: "Looking for nearby sensors…"
                            ))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                } else {
                    ForEach(viewModel.discoveredSensors) { sensor in
                        Button {
                            viewModel.select(discovered: sensor)
                        } label: {
                            HStack(alignment: .firstTextBaseline) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(sensor.name ?? SibionicsUILocalized.string(
                                        "onboarding.findDevice.unnamed",
                                        fallback: "Unnamed device"
                                    ))
                                    .foregroundStyle(.primary)
                                    Text(String(
                                        format: SibionicsUILocalized.string(
                                            "onboarding.findDevice.rssi",
                                            fallback: "%ld dBm"
                                        ),
                                        sensor.rssi
                                    ))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                }
            }

            Section {
                Button {
                    viewModel.returnToScanner()
                } label: {
                    Label(
                        SibionicsUILocalized.string(
                            "onboarding.findDevice.scanInstead",
                            fallback: "Scan the label instead"
                        ),
                        systemImage: "qrcode.viewfinder"
                    )
                }
            } footer: {
                Text(SibionicsUILocalized.string(
                    "onboarding.findDevice.footer",
                    fallback: "A nearby sensor does not reveal its model or the code printed on its label. Scanning the label reads both and can give a more precise sensitivity."
                ))
            }

            Section {
                unofficialFooter
            }
        }
        .onDisappear { viewModel.stopSearch() }
    }

    // MARK: - Identity review

    private func reviewSection(_ identity: SibionicsIdentity) -> some View {
        List {
            Section(SibionicsUILocalized.string(
                "onboarding.review.section",
                fallback: "Sensor"
            )) {
                identityRow(
                    SibionicsUILocalized.string(
                        "onboarding.review.model",
                        fallback: "Model"
                    ),
                    value: identity.variant.displayName
                )
                identityRow(
                    SibionicsUILocalized.string(
                        "onboarding.review.serial",
                        fallback: "Sensor serial"
                    ),
                    value: identity.serial
                )
                if !identity.batch.isEmpty {
                    identityRow(
                        SibionicsUILocalized.string(
                            "onboarding.review.batch",
                            fallback: "Batch"
                        ),
                        value: identity.batch
                    )
                }
                identityRow(
                    SibionicsUILocalized.string(
                        "onboarding.review.shortCode",
                        fallback: "Short code"
                    ),
                    value: identity.shortCode
                )
            }

            Section {
                if identity.variant == .sibionics2, viewModel.selectedPeripheralIdentifier == nil {
                    Text("Select the matching nearby transmitter before connecting. The label's calibration code does not identify an arbitrary P-series Bluetooth device.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                if identity.variant != .chinese {
                    Toggle("Activate a new sensor", isOn: $viewModel.activateNewSensor)
                    Text(viewModel.activateNewSensor
                        ? "Sends the legacy activation command once. Use only for a new, unused sensor. This protocol cannot confirm that a sensor is inactive before sending it. Activation is not repeated after reconnect or App restart."
                        : "Attach to an already activated sensor without sending activation. Its start time is read from sensor records.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    Text("GS1 CN uses the legacy AA55 read/request flow. This source has no separate confirmed activation command; activate with the official app if needed, then attach here.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            if !viewModel.pairingWarnings.isEmpty {
                Section {
                    ForEach(viewModel.pairingWarnings, id: \.self) { warning in
                        Label {
                            Text(warning)
                        } icon: {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                        }
                    }
                } header: {
                    Text(SibionicsUILocalized.string(
                        "onboarding.review.warnings",
                        fallback: "Before you pair"
                    ))
                }
            }

            if !identity.variant.isHardwareVerified, !viewModel.isExperimentalConfirmed {
                Section {
                    Label {
                        Text(SibionicsUILocalized.string(
                            "onboarding.review.experimentalWarning",
                            fallback: "This model is experimental and has not been tested on real hardware. Confirm before pairing."
                        ))
                    } icon: {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                    }
                }
            }

            Section {
                Button {
                    viewModel.pair()
                } label: {
                    Label(
                        SibionicsUILocalized.string(
                            "onboarding.review.pair",
                            fallback: "Pair sensor"
                        ),
                        systemImage: "link"
                    )
                }
            } footer: {
                Text(String(
                    format: SibionicsUILocalized.string(
                        "onboarding.review.warmup",
                        fallback: "Warm-up takes about %ld hours. Readings are not available until it ends."
                    ),
                    warmupHours
                ))
            }

            Section {
                unofficialFooter
            }
        }
    }

    private func identityRow(_ title: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
                .textSelection(.enabled)
        }
    }

    // MARK: - Progress

    private var progressSection: some View {
        List {
            Section {
                switch viewModel.activity {
                case .connecting, .none:
                    progressRow(
                        title: SibionicsUILocalized.string(
                            "onboarding.status.connecting",
                            fallback: "Connecting to the sensor…"
                        ),
                        detail: SibionicsUILocalized.string(
                            "onboarding.status.keepNearby",
                            fallback: "Keep the app open and the sensor nearby."
                        ),
                        value: nil
                    )
                case let .warmUp(endsAt):
                    TimelineView(.periodic(from: .now, by: 30)) { context in
                        progressRow(
                            title: SibionicsUILocalized.string(
                                "onboarding.status.warmUp",
                                fallback: "Sensor warm-up"
                            ),
                            detail: warmupDetail(endsAt: endsAt, now: context.date),
                            value: endsAt.map { warmupFraction(endsAt: $0, now: context.date) }
                        )
                    }
                case let .restoringHistory(progress):
                    progressRow(
                        title: SibionicsUILocalized.string(
                            "onboarding.status.restoring",
                            fallback: "Restoring history"
                        ),
                        detail: SibionicsUILocalized.string(
                            "onboarding.status.restoringDetail",
                            fallback: "The sensor's stored history is downloading. No readings are shown until this finishes. You can close this screen; the restore continues."
                        ),
                        value: progress
                    )
                case .ready:
                    Label {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(SibionicsUILocalized.string(
                                "onboarding.status.ready",
                                fallback: "Sensor connected"
                            ))
                            .font(.headline)
                            Text(SibionicsUILocalized.string(
                                "onboarding.status.readyDetail",
                                fallback: "Readings will appear as they arrive."
                            ))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }
                case let .failed(failure):
                    Label {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(SibionicsUILocalized.string(
                                "onboarding.status.failed",
                                fallback: "The sensor could not start"
                            ))
                            .font(.headline)
                            Text(failure.message)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                    }
                }
            }

            if viewModel.manager?.needsUpgradeReplay == true, !viewModel.needsUpgradeNotice {
                Section {
                    Button {
                        viewModel.acknowledgeUpgradeNotice()
                    } label: {
                        Label(
                            SibionicsUILocalized.string(
                                "onboarding.status.restoreHistory",
                                fallback: "Restore sensor history"
                            ),
                            systemImage: "arrow.clockwise"
                        )
                    }
                }
            }

            Section {
                unofficialFooter
            }
        }
    }

    private func progressRow(title: String, detail: String, value: Double?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            if let value {
                ProgressView(value: value)
                Text(value, format: .percent.precision(.fractionLength(0)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ProgressView()
            }
            Text(detail)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    private func warmupFraction(endsAt: Date, now: Date) -> Double {
        let duration = SibionicsCGMManager.warmupDuration
        let remaining = endsAt.timeIntervalSince(now)
        guard duration > 0 else { return 0 }
        return min(max(1 - remaining / duration, 0), 1)
    }

    /// The single source for the warm-up length in copy: the manager constant
    /// the countdown already uses.
    private var warmupHours: Int {
        max(Int((SibionicsCGMManager.warmupDuration / 3600).rounded()), 1)
    }

    private func warmupDetail(endsAt: Date?, now: Date) -> String {
        guard let endsAt else {
            return String(
                format: SibionicsUILocalized.string(
                    "onboarding.status.warmupNoEnd",
                    fallback: "Readings start after the warm-up (about %ld hours)."
                ),
                warmupHours
            )
        }
        let remaining = max(endsAt.timeIntervalSince(now), 0)
        let minutes = Int((remaining / 60).rounded(.up))
        if minutes <= 0 {
            return SibionicsUILocalized.string(
                "onboarding.status.warmupFinishing",
                fallback: "Warm-up is finishing. Readings will appear shortly."
            )
        }
        return String(
            format: SibionicsUILocalized.string(
                "onboarding.status.warmupMinutes",
                fallback: "About %ld minutes of warm-up remain. Readings start after that."
            ),
            minutes
        )
    }

    private var unofficialFooter: some View {
        Text(SibionicsUILocalized.string(
            "onboarding.disclaimer",
            fallback: "HiroSibionicsKit is unofficial and is not affiliated with SiBionics. It makes no accuracy claim. Readings feed an automated insulin delivery system, so keep a working alternative available."
        ))
        .font(.caption)
        .foregroundStyle(.secondary)
    }
}

struct SibionicsPlacementStep: Identifiable {
    let id: Int
    let imageName: String
    let title: String
    let body: String
    let tip: String
}

struct SibionicsPlacementGuideView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0

    private var steps: [SibionicsPlacementStep] {
        [
            SibionicsPlacementStep(
                id: 0,
                imageName: "sibionics_step1",
                title: SibionicsUILocalized.string("placement.step1.title", fallback: "Step 1: Choose and Clean Site"),
                body: SibionicsUILocalized.string(
                    "placement.step1.body",
                    fallback: "Choose a flat area on the outer back of your upper arm. Wipe thoroughly with an alcohol pad and let the skin air-dry completely."
                ),
                tip: SibionicsUILocalized.string(
                    "placement.step1.tip",
                    fallback: "Avoid scars, moles, bony areas, or sites within 2.5 cm of an insulin injection."
                )
            ),
            SibionicsPlacementStep(
                id: 1,
                imageName: "sibionics_step2",
                title: SibionicsUILocalized.string("placement.step2.title", fallback: "Step 2: Assemble Applicator"),
                body: SibionicsUILocalized.string(
                    "placement.step2.body",
                    fallback: "Peel open the sterile sensor pack, align the applicator directly over the sensor tray, and press straight down firmly until it clicks."
                ),
                tip: SibionicsUILocalized.string(
                    "placement.step2.tip",
                    fallback: "If using an all-in-one applicator that arrives pre-assembled, simply twist off the protective cap and continue to the next step."
                )
            ),
            SibionicsPlacementStep(
                id: 2,
                imageName: "sibionics_step3",
                title: SibionicsUILocalized.string("placement.step3.title", fallback: "Step 3: Remove Safety Lock"),
                body: SibionicsUILocalized.string(
                    "placement.step3.body",
                    fallback: "Remove the safety clip or protective ring from the applicator and peel off any adhesive liner without touching the adhesive or needle."
                ),
                tip: SibionicsUILocalized.string(
                    "placement.step3.tip",
                    fallback: "Do not press the launch button before the applicator is resting flat against your skin."
                )
            ),
            SibionicsPlacementStep(
                id: 3,
                imageName: "sibionics_step4",
                title: SibionicsUILocalized.string("placement.step4.title", fallback: "Step 4: Press Button to Apply"),
                body: SibionicsUILocalized.string(
                    "placement.step4.body",
                    fallback: "Place the applicator squarely against the prepared arm skin, press the top launch button firmly, then lift the applicator straight away."
                ),
                tip: SibionicsUILocalized.string(
                    "placement.step4.tip",
                    fallback: "Keep the applicator steady for a few seconds before lifting so the adhesive bonds evenly."
                )
            ),
            SibionicsPlacementStep(
                id: 4,
                imageName: "sibionics_step5",
                title: SibionicsUILocalized.string("placement.step5.title", fallback: "Step 5: Smooth Adhesive and Scan"),
                body: SibionicsUILocalized.string(
                    "placement.step5.body",
                    fallback: "Run your finger around the edge of the medical tape to secure it, then scan the GS1 QR code on the package to pair and start warm-up."
                ),
                tip: SibionicsUILocalized.string(
                    "placement.step5.tip",
                    fallback: "Warm-up takes about 1 to 2 hours before readings appear. Rated wear is 14 days for GS1."
                )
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
                                placementIllustration(named: item.imageName)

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
                            Button(SibionicsUILocalized.string("placement.back", fallback: "Back")) {
                                withAnimation { step -= 1 }
                            }
                            .buttonStyle(.bordered)
                            .frame(maxWidth: .infinity)
                        }
                        if step < steps.count - 1 {
                            Button(SibionicsUILocalized.string("placement.next", fallback: "Next")) {
                                withAnimation { step += 1 }
                            }
                            .buttonStyle(.borderedProminent)
                            .frame(maxWidth: .infinity)
                        } else {
                            Button(SibionicsUILocalized.string("onboarding.done", fallback: "Done")) {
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
            .navigationTitle(SibionicsUILocalized.string("placement.title", fallback: "SiBionics Placement Guide"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(SibionicsUILocalized.string("onboarding.done", fallback: "Done")) {
                        dismiss()
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func placementIllustration(named name: String) -> some View {
        if let image = UIImage(named: name, in: .main, compatibleWith: nil) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .frame(maxHeight: 230)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(6)
                .background(Color(UIColor.tertiarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}
