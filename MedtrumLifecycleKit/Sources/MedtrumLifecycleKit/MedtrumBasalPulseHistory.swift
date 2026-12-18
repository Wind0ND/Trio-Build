import Foundation
import HiroCore

/// Display provenance only; never changes a dose or pump command.
public final class MedtrumBasalPulseHistory: @unchecked Sendable {
    public static let shared = MedtrumBasalPulseHistory(
        storageURL: HiroPulseHistoryStore.defaultDatabaseURL(),
        legacyDefaults: .standard
    )
    public static let eventMarker = "hiro.basalPulse.v1"
    private let store: HiroPulseHistoryStore

    public init(storageURL: URL? = nil, capacity: Int = 4096, legacyDefaults: UserDefaults? = nil) {
        self.store = HiroPulseHistoryStore(
            databaseURL: storageURL,
            capacity: capacity,
            legacyDefaults: legacyDefaults
        )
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
        let pulseIDs = intents
            .filter { $0.isValid && $0.automaticPulse == true && $0.pulseBudget != nil }
            .map(\.commandID)
        store.record(pulseIDs)
    }

    public func contains(_ decisionID: UUID?) -> Bool {
        store.contains(decisionID)
    }

    public func flush() {
        store.flush()
    }
}
