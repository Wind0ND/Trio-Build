import XCTest
import LoopKit
import LoopKitUI
import HiroSibionicsKit
import HiroSibionicsKitUI

/// The plugin is a separate product, not a linked test dependency: the host
/// discovers it as a bundle. This test does what the host does — read the built
/// `.loopplugin`, check the keys `LoopPluginBundleKey` declares, load the
/// principal class and ask it for the manager type.
final class SibionicsPluginTests: XCTestCase {
    private static let bundleName = "HiroSibionicsKitPlugin.loopplugin"

    private func pluginBundleURL() throws -> URL {
        let productsDirectory = Bundle(for: SibionicsPluginTests.self)
            .bundleURL
            .deletingLastPathComponent()
        let url = productsDirectory.appendingPathComponent(Self.bundleName)
        return try XCTUnwrap(
            FileManager.default.fileExists(atPath: url.path) ? url : nil,
            "expected \(Self.bundleName) next to the test bundle at \(url.path)"
        )
    }

    func testPluginAdvertisesSibionicsManager() throws {
        let bundle = try XCTUnwrap(Bundle(url: try pluginBundleURL()))
        let info = try XCTUnwrap(bundle.infoDictionary)

        XCTAssertEqual(
            info[LoopPluginBundleKey.cgmManagerIdentifier.rawValue] as? String,
            SibionicsCGMManager.pluginIdentifier,
            "the host matches the stored manager identifier from this key"
        )
        XCTAssertEqual(
            info[LoopPluginBundleKey.cgmManagerDisplayName.rawValue] as? String,
            SibionicsCGMManager.localizedTitle,
            "the host shows this name next to the manager's own title"
        )
        XCTAssertFalse(
            (info["NSPrincipalClass"] as? String ?? "").isEmpty,
            "the host resolves the plugin class from NSPrincipalClass"
        )

        XCTAssertTrue(bundle.load(), "the plugin executable should load")
        let uiFramework = bundle.bundleURL
            .appendingPathComponent("Frameworks/HiroSibionicsKitUI.framework")
        XCTAssertTrue(
            FileManager.default.fileExists(atPath: uiFramework.path),
            "the UI framework travels inside the plugin, so its strings table resolves in a host that does not link it"
        )
        let principalClass = try XCTUnwrap(
            bundle.principalClass as? NSObject.Type,
            "NSPrincipalClass must name a class in the plugin"
        )
        let plugin = try XCTUnwrap(principalClass.init() as? CGMManagerUIPlugin)

        let managerType = try XCTUnwrap(plugin.cgmManagerType)
        XCTAssertTrue(
            ObjectIdentifier(managerType) == ObjectIdentifier(SibionicsCGMManager.self),
            "expected \(SibionicsCGMManager.self), got \(managerType)"
        )
    }
}
