import SwiftUI
import UIKit

enum Icon_: String, CaseIterable, Identifiable {
    case primary
    case trioBlack
    case liqglass
    case trioWhiteShadow
    case trioColorBG
    case trioWhite
    case trioCircledNoBackground
    case trio3D
    case wilford = "diabeetus"
    case catWithPod
    case catWithPodWhite = "catWithPodWhiteBG"
    case hiroSleepCat, hiroRoundCat, hiroShiba, hiroSpaniel, hiroCorgi
    var id: String { rawValue }

    // The upstream preview namespace is separate from the registered .icon names.
    var previewAssetName: String { assetName.hasPrefix("hiro") ? assetName : "app_icon_images/\(assetName)" }
    var image: Image { Image(previewAssetName) }
}

@MainActor final class Icons: ObservableObject {
    @Published private(set) var appIcon: Icon_

    init() {
        appIcon = Icon_.resolvedIcon(named: UIApplication.shared.alternateIconName)
    }

    func setAlternateAppIcon(icon: Icon_) {
        guard icon != appIcon else { return }
        Task {
            do {
                try await UIApplication.shared.setAlternateIconName(icon == .primary ? nil : icon.rawValue)
                appIcon = icon
            } catch {
                warning(.ui, "Changing the app icon failed", error: error)
            }
        }
    }
}
