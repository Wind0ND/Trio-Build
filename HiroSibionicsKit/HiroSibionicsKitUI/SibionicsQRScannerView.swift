import AVFoundation
import SwiftUI

/// Live camera view for the sensor's GS1 label.
///
/// The label is described as a GS1 data matrix and is scanned as one; a QR print
/// of the same payload is accepted as well (``isSensorLabelSymbol``), because the
/// kit must not depend on which symbology a package used.
///
/// `onScan` returns whether the payload was accepted. A rejected payload keeps
/// the session running so a stray code in frame cannot end onboarding; the same
/// value is not offered again for a few seconds (R62). Only AVFoundation is
/// used: there is no third-party scanner dependency.
struct SibionicsQRScannerView: UIViewControllerRepresentable {
    let onScan: (String) -> Bool
    var onFailure: ((String) -> Void)?

    func makeUIViewController(context _: Context) -> SibionicsQRScannerViewController {
        let controller = SibionicsQRScannerViewController()
        controller.onScan = onScan
        controller.onFailure = onFailure
        return controller
    }

    func updateUIViewController(_ controller: SibionicsQRScannerViewController, context _: Context) {
        controller.onScan = onScan
        controller.onFailure = onFailure
    }
}

final class SibionicsQRScannerViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    var onScan: ((String) -> Bool)?
    var onFailure: ((String) -> Void)?

    /// The two symbologies the same GS1 payload is printed as. The package copy
    /// calls the label a data matrix; a QR print of the same code must work too.
    static func isSensorLabelSymbol(_ type: AVMetadataObject.ObjectType) -> Bool {
        type == .qr || type == .dataMatrix
    }

    private let session = AVCaptureSession()
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var rejectedValue: String?
    private var rejectedAt: Date = .distantPast
    private let rejectedCooldown: TimeInterval = 4

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        configureSession()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Starting in `didAppear`, not `willAppear`: the view is only in a
        // window here, and starting earlier left the sheet black.
        startIfPossible()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        guard session.isRunning else { return }
        let session = self.session
        DispatchQueue.global(qos: .userInitiated).async { session.stopRunning() }
    }

    private func fail(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            self?.onFailure?(message)
        }
    }

    private func configureSession() {
        // A host without the key is killed by iOS the moment the camera is
        // requested; fail with a message instead of crashing.
        guard Bundle.main.object(forInfoDictionaryKey: "NSCameraUsageDescription") != nil else {
            fail(SibionicsUILocalized.string(
                "onboarding.camera.missingUsage",
                fallback: "This app is missing the camera permission description it needs to scan. Add NSCameraUsageDescription to the app's Info.plist."
            ))
            return
        }

        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setUpSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    guard granted else {
                        self?.fail(SibionicsUILocalized.string(
                            "onboarding.camera.declined",
                            fallback: "Camera access was declined. Grant it in Settings to scan the sensor label."
                        ))
                        return
                    }
                    self?.setUpSession()
                    self?.startIfPossible()
                }
            }
        case .denied:
            fail(SibionicsUILocalized.string(
                "onboarding.camera.denied",
                fallback: "Camera access is off for this app. Turn it on in Settings › Privacy › Camera to scan the sensor label."
            ))
        case .restricted:
            fail(SibionicsUILocalized.string(
                "onboarding.camera.restricted",
                fallback: "This device does not allow camera access."
            ))
        @unknown default:
            fail(SibionicsUILocalized.string(
                "onboarding.camera.unavailable",
                fallback: "The camera is unavailable."
            ))
        }
    }

    private func startIfPossible() {
        guard !session.isRunning, !session.inputs.isEmpty else { return }
        let session = self.session
        DispatchQueue.global(qos: .userInitiated).async { session.startRunning() }
    }

    private func setUpSession() {
        guard let device = AVCaptureDevice.default(for: .video) else {
            fail(SibionicsUILocalized.string(
                "onboarding.camera.missing",
                fallback: "No camera is available on this device."
            ))
            return
        }
        guard let input = try? AVCaptureDeviceInput(device: device), session.canAddInput(input) else {
            fail(SibionicsUILocalized.string(
                "onboarding.camera.failed",
                fallback: "The camera could not be started."
            ))
            return
        }
        session.addInput(input)

        let output = AVCaptureMetadataOutput()
        guard session.canAddOutput(output) else {
            fail(SibionicsUILocalized.string(
                "onboarding.camera.failed",
                fallback: "The camera could not be started."
            ))
            return
        }
        session.addOutput(output)
        output.setMetadataObjectsDelegate(self, queue: .main)
        // The label is described as a GS1 data matrix; some labels are printed as
        // a QR symbol, and the two share the payload. Accept both, and nothing
        // else: a code in frame that is neither is not offered to the caller.
        output.metadataObjectTypes = [.qr, .dataMatrix]

        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = view.bounds
        view.layer.addSublayer(layer)
        previewLayer = layer
    }

    func metadataOutput(
        _: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from _: AVCaptureConnection
    ) {
        guard let code = metadataObjects
            .compactMap({ $0 as? AVMetadataMachineReadableCodeObject })
            .first(where: { Self.isSensorLabelSymbol($0.type) })?.stringValue
        else { return }

        if code == rejectedValue, Date().timeIntervalSince(rejectedAt) < rejectedCooldown {
            return
        }

        if onScan?(code) == true {
            let session = self.session
            DispatchQueue.global(qos: .userInitiated).async { session.stopRunning() }
        } else {
            rejectedValue = code
            rejectedAt = Date()
        }
    }
}
