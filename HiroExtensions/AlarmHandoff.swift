import Foundation

/// One asynchronous scheduling attempt, resolved at most once and invoked outside any lock.
enum HiroAlarmHandoff {
    private final class Attempt {
        private let lock = NSLock()
        private var finished = false

        func finish(isCurrent: () -> Bool, action: () -> Void) {
            let shouldExecute: Bool = lock.withLock { () -> Bool in
                guard !finished else { return false }
                finished = true
                return true
            }
            guard shouldExecute, isCurrent() else { return }
            action()
        }
    }

    static func start(
        schedule: (@escaping () -> Void, @escaping () -> Void) -> Bool,
        isCurrent: @escaping () -> Bool,
        confirmed: @escaping () -> Void,
        fallback: @escaping () -> Void
    ) {
        let attempt = Attempt()
        let fail = { attempt.finish(isCurrent: isCurrent, action: fallback) }
        if !schedule({ attempt.finish(isCurrent: isCurrent, action: confirmed) }, fail) { fail() }
    }
}
