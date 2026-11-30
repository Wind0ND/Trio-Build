import LoopKit
import LoopKitUI
import HiroSibionicsKit
import SwiftUI
import UIKit

// The manager is final and lives in HiroSibionicsKit, which has no UI dependency.
// The UI conformance is therefore added here, in the module that owns SwiftUI
// and AVFoundation, exactly as Trio's other CGM kits do (R61).
extension SibionicsCGMManager: @retroactive CGMManagerUI {
    public static var onboardingImage: UIImage? { nil }
    public var smallImage: UIImage? { nil }
    public var cgmStatusBadge: DeviceStatusBadge? { nil }

    public static func setupViewController(
        bluetoothProvider _: BluetoothProvider,
        displayGlucosePreference _: DisplayGlucosePreference,
        colorPalette: LoopUIColorPalette,
        allowDebugFeatures _: Bool,
        prefersToSkipUserInteraction _: Bool
    ) -> SetupUIResult<CGMManagerViewController, CGMManagerUI> {
        // Pairing needs the user: the model, the QR and the experimental
        // confirmation cannot be skipped (R62/R63).
        .userInteractionRequired(
            SibionicsUICoordinator(colorPalette: colorPalette)
        )
    }

    public func settingsViewController(
        bluetoothProvider _: BluetoothProvider,
        displayGlucosePreference _: DisplayGlucosePreference,
        colorPalette: LoopUIColorPalette,
        allowDebugFeatures _: Bool
    ) -> CGMManagerViewController {
        SibionicsUICoordinator(cgmManager: self, colorPalette: colorPalette)
    }
}

/// Hosts the pairing wizard and the paired sensor's settings screen.
///
/// LoopKit asks for a `CGMManagerViewController` in both cases and distinguishes
/// them by whether a manager already exists, so one coordinator covers both.
final class SibionicsUICoordinator: UINavigationController,
    CGMManagerOnboarding,
    CompletionNotifying
{
    weak var cgmManagerOnboardingDelegate: CGMManagerOnboardingDelegate?
    weak var completionDelegate: CompletionDelegate?

    private let colorPalette: LoopUIColorPalette
    private let isOnboarding: Bool
    private let viewModel: SibionicsSettingsViewModel

    init(cgmManager: SibionicsCGMManager? = nil, colorPalette: LoopUIColorPalette) {
        self.colorPalette = colorPalette
        isOnboarding = cgmManager == nil
        viewModel = SibionicsSettingsViewModel(manager: cgmManager)
        super.init(navigationBarClass: UINavigationBar.self, toolbarClass: UIToolbar.self)
    }

    @available(*, unavailable) required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationBar.prefersLargeTitles = true
        setViewControllers([rootViewController()], animated: false)
    }

    private func rootViewController() -> UIViewController {
        if isOnboarding {
            let view = SibionicsOnboardingView(
                viewModel: viewModel,
                didFinish: { [weak self] in self?.finish() },
                didCancel: { [weak self] in self?.finish() }
            )
            return DismissibleHostingController(content: view, colorPalette: colorPalette)
        }

        let view = SibionicsSettingsView(
            viewModel: viewModel,
            didFinish: { [weak self] in self?.finish() }
        )
        return DismissibleHostingController(content: view, colorPalette: colorPalette)
    }

    private func finish() {
        if isOnboarding, let manager = viewModel.manager {
            cgmManagerOnboardingDelegate?.cgmManagerOnboarding(didCreateCGMManager: manager)
            cgmManagerOnboardingDelegate?.cgmManagerOnboarding(didOnboardCGMManager: manager)
        }
        completionDelegate?.completionNotifyingDidComplete(self)
    }
}
