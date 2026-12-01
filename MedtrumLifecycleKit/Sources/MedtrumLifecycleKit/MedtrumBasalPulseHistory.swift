import Foundation

/// Display provenance only; never changes a dose or pump command.
public final class MedtrumBasalPulseHistory: @unchecked Sendable {
    public static let shared = MedtrumBasalPulseHistory()
    public static let eventMarker = "hiro.basalPulse.v1"
    private static let storeKey = "hiro.medtrum.basalPulseHistory.commands.v1"
    private static let capacity = 4096
    private let defaults: UserDefaults
    private let lock = NSLock()
    private var ordered: [UUID]
    private var identifiers: Set<UUID>

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let saved = (defaults.stringArray(forKey: Self.storeKey) ?? []).compactMap(UUID.init(uuidString:))
        let retained = Array(saved.suffix(Self.capacity))
        ordered = retained
        identifiers = Set(retained)
    }

    /// Receives the driver's locked raw-state snapshot, not live mutable state.
    /// A remembered command only colors a matching real temp-basal event; a
    /// failed/pending command without a pump record creates no treatment.
    public func observe(rawState: [String: Any]) {
        let decoder = JSONDecoder()
        var intents: [MedtrumShortTempBasal] = []
        for key in ["shortTempBasal", "basalPulseContinuation"] {
            if let data = rawState[key] as? Data,
               let intent = try? decoder.decode(MedtrumShortTempBasal.self, from: data) {
                intents.append(intent)
            }
        }
        if let data = rawState["unresolvedShortTempBasals"] as? Data,
           let unresolved = try? decoder.decode([MedtrumShortTempBasal].self, from: data) {
            intents.append(contentsOf: unresolved)
        }
        let pulses = intents.filter { $0.isValid && $0.automaticPulse == true && $0.pulseBudget != nil }
        guard !pulses.isEmpty else { return }
        lock.lock()
        defer { lock.unlock() }
        var changed = false
        for pulse in pulses where identifiers.insert(pulse.commandID).inserted {
            ordered.append(pulse.commandID)
            changed = true
        }
        guard changed else { return }
        if ordered.count > Self.capacity {
            ordered.removeFirst(ordered.count - Self.capacity)
            identifiers = Set(ordered)
        }
        defaults.set(ordered.map(\.uuidString), forKey: Self.storeKey)
    }

    public func contains(_ decisionID: UUID?) -> Bool {
        guard let decisionID else { return false }
        lock.lock()
        defer { lock.unlock() }
        return identifiers.contains(decisionID)
    }
}
