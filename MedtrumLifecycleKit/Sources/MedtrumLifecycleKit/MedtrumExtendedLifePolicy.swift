import Foundation

/// Session-scoped capability policy. It never calculates insulin doses.
public struct MedtrumExtendedLifePolicy: Codable, Equatable {
    public static let maximumBaseAge: TimeInterval = 120 * 60 * 60
    public static let maximumExtendedAge: TimeInterval = 128 * 60 * 60
    public enum Restriction: String {
        case none = "available"
        case extendedAgeLimit = "basal_only"
        case ageUnknown = "age_unknown"
        case noActiveSession = "no_active_session"
    }

    private var observedSessionID: Data?
    private var observedAge: TimeInterval?
    private var observedAt: Date?
    private var extendedSessionID: Data?
    private var restrictedSessionID: Data?
    private var pulseWindowClosedSessionID: Data?

    // Transient in-memory monotonic anchor (excluded from Codable) prevents transient forward wall-clock jumps
    // from permanently latching 120h/128h closures when hardware patchAge is known to be young in this process.
    private var transientObservedBootTime: TimeInterval?
    private var transientObservedSessionID: Data?

    private enum CodingKeys: String, CodingKey {
        case observedSessionID
        case observedAge
        case observedAt
        case extendedSessionID
        case restrictedSessionID
        case pulseWindowClosedSessionID
    }

    public init() {}

    /// Age eligibility only. The driver validates model/session state and calls evaluate before this query.
    public func isWithinPulseWindow(
        sessionID: Data,
        activatedAt: Date?,
        now: Date,
        monotonicNow: TimeInterval? = nil
    ) -> Bool {
        guard !sessionID.isEmpty, pulseWindowClosedSessionID != sessionID,
              let age = effectiveAge(sessionID: sessionID, activatedAt: activatedAt, now: now, monotonicNow: monotonicNow)
        else { return false }
        return age.isFinite && age >= Self.maximumBaseAge && age < Self.maximumExtendedAge
    }

    public mutating func observe(
        age: TimeInterval,
        sessionID: Data,
        at: Date,
        monotonicAt: TimeInterval? = nil
    ) {
        guard age.isFinite, age >= 0, !sessionID.isEmpty else { return }
        if observedSessionID == sessionID, let observedAge, age <= observedAge { return }
        observedSessionID = sessionID
        observedAge = age
        observedAt = at
        if let monotonicAt, monotonicAt.isFinite, monotonicAt >= 0 {
            transientObservedBootTime = monotonicAt
            transientObservedSessionID = sessionID
        }
    }

    public mutating func evaluate(
        extended: Bool,
        activeSession: Bool,
        sessionID: Data,
        activatedAt: Date?,
        now: Date,
        monotonicNow: TimeInterval? = nil
    ) -> Restriction {
        if activeSession, !sessionID.isEmpty, extended { extendedSessionID = sessionID }
        let result = restriction(
            extended: extended,
            activeSession: activeSession,
            sessionID: sessionID,
            activatedAt: activatedAt,
            now: now,
            monotonicNow: monotonicNow
        )
        if result == .extendedAgeLimit {
            restrictedSessionID = sessionID
            if let age = effectiveAge(sessionID: sessionID, activatedAt: activatedAt, now: now, monotonicNow: monotonicNow),
               age >= Self.maximumExtendedAge
            {
                pulseWindowClosedSessionID = sessionID
            }
        }
        return result
    }

    public func restriction(
        extended: Bool,
        activeSession: Bool,
        sessionID: Data,
        activatedAt: Date?,
        now: Date,
        monotonicNow: TimeInterval? = nil
    ) -> Restriction {
        guard activeSession, !sessionID.isEmpty else { return .noActiveSession }
        if restrictedSessionID == sessionID { return .extendedAgeLimit }
        guard extended || extendedSessionID == sessionID else { return .none }
        guard let age = effectiveAge(sessionID: sessionID, activatedAt: activatedAt, now: now, monotonicNow: monotonicNow) else {
            return .ageUnknown
        }
        return age >= Self.maximumBaseAge ? .extendedAgeLimit : .none
    }

    private func effectiveAge(
        sessionID: Data,
        activatedAt: Date?,
        now: Date,
        monotonicNow: TimeInterval? = nil
    ) -> TimeInterval? {
        if observedSessionID == sessionID,
           transientObservedSessionID == sessionID,
           let observedAge, observedAge.isFinite, observedAge >= 0,
           let bootStart = transientObservedBootTime,
           let bootNow = monotonicNow,
           bootNow.isFinite, bootNow >= bootStart
        {
            let hardwareAnchoredAge = observedAge + (bootNow - bootStart)
            var wallCandidates: [TimeInterval] = [hardwareAnchoredAge]
            if let activatedAt {
                let elapsed = now.timeIntervalSince(activatedAt)
                // Only trust activation wall-clock when it is within 15 minutes of hardware-anchored monotonic age.
                if elapsed.isFinite, elapsed >= 0, elapsed <= hardwareAnchoredAge + 900 {
                    wallCandidates.append(elapsed)
                }
            }
            if let observedAt {
                let elapsed = now.timeIntervalSince(observedAt)
                if elapsed.isFinite, observedAge + max(0, elapsed) <= hardwareAnchoredAge + 900 {
                    wallCandidates.append(observedAge + max(0, elapsed))
                }
            }
            return wallCandidates.max()
        }

        var ages: [TimeInterval] = []
        if let activatedAt {
            let elapsed = now.timeIntervalSince(activatedAt)
            if elapsed.isFinite, elapsed >= 0 { ages.append(elapsed) }
        }
        if observedSessionID == sessionID, let observedAge, observedAge.isFinite, observedAge >= 0,
           let observedAt {
            let elapsed = now.timeIntervalSince(observedAt)
            if elapsed.isFinite { ages.append(observedAge + max(0, elapsed)) }
        }
        return ages.max()
    }
}
