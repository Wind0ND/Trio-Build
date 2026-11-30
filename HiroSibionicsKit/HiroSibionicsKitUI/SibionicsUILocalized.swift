import Foundation

/// Copy owned by the UI framework.
///
/// Like the kit's `SibionicsLocalized`, but for `HiroSibionicsKitUI.framework`:
/// `String(localized:)` resolves against the host app's bundle, so a settings
/// row would look in the wrong table. This helper resolves against the UI
/// framework and falls back to the English source when a translation is
/// missing. The name differs from the kit's helper because this module imports
/// `HiroSibionicsKit`, and two same-named types would be ambiguous at every use.
public enum SibionicsUILocalized {
    public static let bundle = Bundle(for: BundleToken.self)

    public static func string(_ key: String, fallback: String) -> String {
        NSLocalizedString(key, tableName: nil, bundle: bundle, value: fallback, comment: "")
    }

    private final class BundleToken {}
}
