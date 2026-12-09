import Foundation

/// One asynchronous scheduling attempt, resolved once and only for its current occurrence.
enum HiroAlarmHandoff {
    private final class Attempt {
        private let lock = NSRecursiveLock()
        private var finished = false
        func finish(isCurrent: () -> Bool, action: () -> Void) {
            lock.lock(); defer { lock.unlock() }
            guard !finished else { return }
            finished = true
            if isCurrent() { action() }
        }
    }
    static func start(schedule: (@escaping () -> Void, @escaping () -> Void) -> Bool,
                      isCurrent: @escaping () -> Bool, confirmed: @escaping () -> Void,
                      fallback: @escaping () -> Void) {
        let attempt = Attempt()
        let fail = { attempt.finish(isCurrent: isCurrent, action: fallback) }
        if !schedule({ attempt.finish(isCurrent: isCurrent, action: confirmed) }, fail) { fail() }
    }
}
