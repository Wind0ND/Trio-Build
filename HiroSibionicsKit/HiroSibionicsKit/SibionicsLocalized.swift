import Foundation

/// Copy owned by the kit itself.
///
/// The kit is a framework: `String(localized:)` resolves against the host
/// app's bundle, so a status highlight would look in the wrong table. This
/// helper resolves against `HiroSibionicsKit.framework` and falls back to the
/// English source when a translation is missing.
public enum SibionicsLocalized {
    public static let bundle = Bundle(for: BundleToken.self)

    public static func string(_ key: String, fallback: String) -> String {
        NSLocalizedString(key, tableName: nil, bundle: bundle, value: fallback, comment: "")
    }

    private final class BundleToken {}
}

public extension SibionicsFailure {
    /// The user-facing message for Home and the settings row.
    var localizedMessage: String {
        switch self {
        case .historyTimeout:
            return SibionicsLocalized.string(
                "status.failure.historyTimeout",
                fallback: "History restore timed out"
            )
        case .setupTimeout:
            return SibionicsLocalized.string(
                "status.failure.setupTimeout",
                fallback: "Connection setup timed out"
            )
        case .authenticationFailed:
            return SibionicsLocalized.string(
                "status.failure.authenticationFailed",
                fallback: "Authentication failed"
            )
        }
    }

    /// The English phrase for the log only. It is never shown as UI copy.
    var diagnosticDescription: String {
        switch self {
        case .historyTimeout: return "History restore timed out"
        case .setupTimeout: return "Connection setup timed out"
        case .authenticationFailed: return "Authentication failed"
        }
    }
}
