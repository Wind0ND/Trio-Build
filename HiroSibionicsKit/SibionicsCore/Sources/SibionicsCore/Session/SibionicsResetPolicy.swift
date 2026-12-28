import Foundation

/// When a SIBIONICS2 sensor gets its 22-day maintenance reset, and whether a
/// reset is comfortable enough to go out right now.
///
/// Ported from `SibionicsResetPolicy.kt`. The policy is a pure function of the
/// clock, the session start and the latest glucose: it never reads the current
/// date, schedules anything or talks to a sensor. Every time rule is in whole
/// seconds, and the only outputs are "show a reminder", "reset now" and whether
/// the reset was forced by the end of the expected lifetime.
///
/// Only SIBIONICS2 has a reset path. Every other variant normalizes to
/// `disabledDays`, so no caller can enable one by persisting a setting. A
/// SIBIONICS2 state without a persisted choice is disabled too: the reset writes
/// to the sensor and is never switched on by a default.
public enum SibionicsResetPolicy {
    /// `ENABLED_DAYS`
    public static let enabledDays = 22

    /// `DISABLED_DAYS`. `300` is Kotlin's disabled sentinel and is compared for
    /// equality in `normalizedDays`, so a persisted `300` must stay disabled
    /// instead of falling through to the 22-day default.
    public static let disabledDays = 300

    /// The day count a SIBIONICS2 state starts with.
    ///
    /// The reset restarts the sensor's wear cycle, which is irreversible and has
    /// never been exercised on hardware by this build, so a sensor this build has
    /// never driven stays disabled until the user turns the reset on. Only an
    /// explicit, persisted choice enables it.
    public static let defaultDays = disabledDays

    /// `REMINDER_LEAD_MS`: the reminder, and the reset window, open this early.
    public static let reminderLead: TimeInterval = 4 * 60 * 60

    /// `POSTPONE_MS`: minimum gap between two reminders.
    public static let postpone: TimeInterval = 2 * 60 * 60

    /// `EXPECTED_END_GUARD_MS`: the forced reset fires this before the expected
    /// end of the sensor, so it is not attempted against an expired sensor.
    public static let expectedEndGuard: TimeInterval = 4 * 60 * 60

    /// `COMFORTABLE_GLUCOSE_MIN_MGDL`
    private static let comfortableGlucoseMinMgdl: Float = 80

    /// `COMFORTABLE_GLUCOSE_MAX_MGDL`
    private static let comfortableGlucoseMaxMgdl: Float = 180

    /// `COMFORTABLE_RATE_MAX_MGDL_PER_MIN`
    private static let comfortableRateMaxMgdlPerMin: Float = 2

    /// `DAY_MS`
    private static let day: TimeInterval = 24 * 60 * 60

    public struct Decision: Equatable, Sendable {
        public let showReminder: Bool
        public let resetNow: Bool
        public let forced: Bool

        public init(showReminder: Bool = false, resetNow: Bool = false, forced: Bool = false) {
            self.showReminder = showReminder
            self.resetNow = resetNow
            self.forced = forced
        }
    }

    /// The persisted setting a variant is allowed to have.
    ///
    /// A non-SIBIONICS2 variant is always disabled. Without a persisted setting
    /// the reset is off (``defaultDays``), so an upgrade or a fresh pairing never
    /// acquires an automatic reset the user did not ask for. A persisted value
    /// inside `1...22` is kept, and anything else - including the disabled
    /// sentinel - stays disabled rather than falling back to an enabled default.
    public static func normalizedDays(
        variant: SibionicsVariant,
        persistedDays: Int,
        hasPersistedSetting: Bool
    ) -> Int {
        guard variant == .sibionics2 else { return disabledDays }
        guard hasPersistedSetting else { return defaultDays }
        guard (1...enabledDays).contains(persistedDays) else { return disabledDays }
        return persistedDays
    }

    /// Whether a day count turns the automatic reset on.
    public static func isEnabled(_ days: Int) -> Bool {
        (1...enabledDays).contains(days)
    }

    /// When the reset is due: the session start plus the effective day count.
    /// A disabled or out-of-range count is evaluated at the full 22 days, so a
    /// disabled setting never moves the due date closer.
    public static func dueAt(start: Date, autoResetDays: Int) -> Date {
        let effectiveDays = isEnabled(autoResetDays) ? autoResetDays : enabledDays
        return start.addingTimeInterval(Double(effectiveDays) * day)
    }

    /// The last moment a reset is attempted: the expected lifetime of a
    /// SIBIONICS2 sensor minus `expectedEndGuard`.
    public static func hardDeadline(start: Date) -> Date {
        start.addingTimeInterval(SibionicsVariant.sibionics2.expectedLifetime - expectedEndGuard)
    }

    /// Whether the reminder window is open at `now`, ignoring the `postpone`
    /// throttle ``Decision/showReminder`` applies between two events.
    ///
    /// The window opens `reminderLead` before the due date and stays open until a
    /// reset moves the session start or the caller postpones it. A UI uses this to
    /// keep the notice visible for the whole window while the event itself is
    /// emitted at most once per `postpone`, and the manager uses it to let the
    /// user postpone at any point in the window.
    public static func isReminderWindowOpen(
        now: Date,
        start: Date,
        autoResetDays: Int,
        postponedUntil: Date?
    ) -> Bool {
        guard start.timeIntervalSince1970 > 0, now >= start else { return false }
        guard !(postponedUntil.map { $0 > now } ?? false) else { return false }
        return now >= dueAt(start: start, autoResetDays: autoResetDays)
            .addingTimeInterval(-reminderLead)
    }

    /// The reminder and reset decision for one moment.
    ///
    /// - A start at or before the epoch, or a clock before the start, decides
    ///   nothing.
    /// - At or past the hard deadline the decision is forced: `resetNow` and
    ///   `forced` are both true, regardless of the setting, a postponement or the
    ///   glucose. Callers must not act on it: the manager shows it as a warning,
    ///   never writes it automatically, and refuses even a manual write while the
    ///   setting is off.
    /// - The reminder first appears when the window opens (`dueAt -
    ///   reminderLead`), is suppressed while postponed, and repeats no more
    ///   often than `postpone`.
    /// - Inside the window a reset is allowed only when glucose is between
    ///   80 and 180 mg/dL inclusive and the rate is at most 2 mg/dL/min in
    ///   either direction; both values must be finite.
    ///
    /// A disabled setting suppresses `resetNow` everywhere except the forced
    /// branch above. It does not suppress `showReminder`: Kotlin computes the
    /// reminder from the fallback due date before checking `isEnabled`, and this
    /// port keeps that for parity. The manager filters it, so a disabled policy
    /// shows neither a reminder nor a warning.
    ///
    /// `nil` for `postponedUntil` or `lastReminderAt` replaces Kotlin's `0`
    /// sentinel for "not postponed" and "never reminded".
    public static func evaluate(
        now: Date,
        start: Date,
        autoResetDays: Int,
        postponedUntil: Date?,
        lastReminderAt: Date?,
        glucoseMgdl: Float,
        rateMgdlPerMin: Float
    ) -> Decision {
        if start.timeIntervalSince1970 <= 0 || now < start {
            return Decision()
        }

        let due = dueAt(start: start, autoResetDays: autoResetDays)
        let resetWindow = due.addingTimeInterval(-reminderLead)
        let deadline = hardDeadline(start: start)
        if now >= deadline {
            return Decision(resetNow: true, forced: true)
        }

        let postponeActive = postponedUntil.map { $0 > now } ?? false
        let reminderDue = now >= resetWindow
            && !postponeActive
            && (lastReminderAt.map { now.timeIntervalSince($0) >= postpone } ?? true)

        if !isEnabled(autoResetDays) || now < resetWindow || postponeActive {
            return Decision(showReminder: reminderDue)
        }

        let comfortable = glucoseMgdl.isFinite
            && glucoseMgdl >= comfortableGlucoseMinMgdl
            && glucoseMgdl <= comfortableGlucoseMaxMgdl
            && rateMgdlPerMin.isFinite
            && abs(rateMgdlPerMin) <= comfortableRateMaxMgdlPerMin
        return Decision(showReminder: reminderDue, resetNow: comfortable)
    }
}
