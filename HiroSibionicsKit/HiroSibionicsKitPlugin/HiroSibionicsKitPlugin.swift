import Foundation
import LoopKitUI
import HiroSibionicsKit
import HiroSibionicsKitUI

/// The Loop plugin entry point. It answers the host's one question — which CGM
/// manager type this bundle builds — and owns no manager logic.
public final class HiroSibionicsKitPlugin: NSObject, CGMManagerUIPlugin {
    public var cgmManagerType: CGMManagerUI.Type? {
        SibionicsCGMManager.self
    }

    public override init() {
        super.init()
    }
}
