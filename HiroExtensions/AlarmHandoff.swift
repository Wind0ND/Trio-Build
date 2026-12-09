import Foundation

/// Owns one asynchronous attempt; success and fallback must be mutually exclusive.
enum HiroAlarmHandoff {
    static func start(schedule: (@escaping () -> Void, @escaping () -> Void) -> Bool,
                      isCurrent: @escaping () -> Bool, confirmed: @escaping () -> Void,
                      fallback: @escaping () -> Void) {
        fallback()
    }
}
