import Combine
import Foundation
import LoopKit
import Swinject

/// Shares the existing CGM callback. No polling, background task or independent dosing request.
@MainActor final class HiroMealRiseMonitor: ObservableObject {
    static let shared = HiroMealRiseMonitor()
    nonisolated static let slug = "glucose.mealRise.primary"
    nonisolated static let source = "hiro.mealRise"
    private let id = Alert.Identifier(managerIdentifier: source, alertIdentifier: slug)
    @Published var settings = HiroMealRiseSettings.read() {
        didSet {
            guard oldValue != settings, let data = try? JSONEncoder().encode(settings) else { return }
            UserDefaults.standard.set(data, forKey: HiroMealRiseSettings.key)
            if oldValue.mode != settings.mode {
                reset()
            } else {
                // Tuning an observation window must not throw away the glucose history.
                generation = UUID()
                retract()
            }
        }
    }
    struct Event: Codable, Identifiable {
        let date: Date
        let kind: HiroMealRisePolicy.Kind
        let minutes: Int
        var id: Date { date }
    }
    private static let logKey = "hiro.mealRise.silentLog.v1"
    @Published private(set) var log: [Event] = {
        guard let data = UserDefaults.standard.data(forKey: HiroMealRiseMonitor.logKey) else { return [] }
        return (try? JSONDecoder().decode([Event].self, from: data)) ?? []
    }()
    private var policy = HiroMealRisePolicy()
    private var subscription: AnyCancellable?
    private var generation = UUID()
    private var meals: [HiroMealRisePolicy.Meal]?
    private var lastSilent: Date?
    private var active = false
    private var lastKind: HiroMealRisePolicy.Kind?
    private var lastSource: String?
    private static let cooldown = "hiro.mealRise.accepted"
    private static let rapidKey = "hiro.mealRise.rapid"

    func clearLog() {
        log = []
        UserDefaults.standard.removeObject(forKey: Self.logKey)
    }

    func reset() {
        generation = UUID()
        policy = HiroMealRisePolicy()
        lastSource = nil
        lastSilent = nil
        meals = nil
        subscription = nil
        retract()
    }

    func dismissEpisode() {
        policy.dismissEpisode()
        retract()
    }

    private func retract() {
        if active {
            TrioApp.resolver.resolve(TrioAlertManager.self)?.retractAlert(identifier: id)
            active = false
        }
        lastKind = nil
    }

    // Called only once the manager has accepted an occurrence, never on a suppressed attempt.
    nonisolated static func accepted(_ identifier: Alert.Identifier, at date: Date) {
        let family = HiroAlarmControls.family(manager: identifier.managerIdentifier, identifier: identifier.alertIdentifier)
        if family == .rapidRise || family == .high {
            UserDefaults.standard.set(date, forKey: rapidKey)
            Task { @MainActor in shared.retract() }
        } else if family == .uam {
            UserDefaults.standard.set(date, forKey: cooldown)
        }
    }

    private func readMeals() async -> [HiroMealRisePolicy.Meal]? {
        if let meals { return meals }
        guard let store = TrioApp.resolver.resolve(CarbsStorage.self) else { return nil }
        if subscription == nil {
            subscription = store.updatePublisher.receive(on: DispatchQueue.main).sink { [weak self] _ in
                guard let self else { return }
                self.generation = UUID()
                self.meals = nil
                guard self.active else { return }
                let token = self.generation
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    guard let entries = await self.readMeals(), self.generation == token else { return }
                    if HiroMealRisePolicy.latestMeal(entries, at: Date(), settings: self.settings) != nil {
                        self.retract()
                    }
                }
            }
        }
        let token = generation
        guard let entries = try? await store.getCarbsForAlgorithm(additionalCarbs: nil, carbsDate: nil),
              token == generation else { return nil }
        let result = entries.map {
            HiroMealRisePolicy.Meal(time: $0.actualDate ?? $0.createdAt,
                grams: NSDecimalNumber(decimal: $0.carbs).doubleValue, isEquivalent: $0.isFPU == true)
        }
        meals = result
        return result
    }

    func consume(_ readings: [BloodGlucose], source: String, units: GlucoseUnits,
                 interval: TimeInterval?, authorized: @escaping @Sendable () -> Bool) async {
        guard settings.mode != .off, authorized(),
              let latest = readings.max(by: { $0.dateString < $1.dateString }),
              !latest.isSimulated, latest.mbg == nil, (latest.noise ?? 0) < 3,
              let mg = latest.glucose ?? latest.sgv, mg > 0 else { return }
        let start = latest.sessionStartDate ?? latest.activationDate
        let owner = source + "|" + (latest.transmitterID ?? "") + "|" + (start.map { String($0.timeIntervalSince1970) } ?? "")
        if lastSource != owner {
            reset()
            lastSource = owner
        }
        let token = generation
        guard let entries = await readMeals(), token == generation, authorized() else { return }
        let now = Date()
        if let rapid = UserDefaults.standard.object(forKey: Self.rapidKey) as? Date, rapid <= now {
            policy.rapidAlarm(at: rapid)
        }
        let cadence = interval ?? policy.points.last.map { latest.dateString.timeIntervalSince($0.time) } ?? 60
        let result = policy.ingest(.init(time: latest.dateString, mg: Double(mg)), source: owner,
            now: now, interval: cadence, meals: entries, settings: settings)
        switch result {
        case .ignore: return
        case .clear: retract()
        case let .match(signal):
            let repeatTime = Double(settings.repeatMinutes) * 60
            if settings.mode == .silent {
                guard lastSilent.map({ now.timeIntervalSince($0) >= repeatTime }) ?? true else { return }
                lastSilent = now
                log = Array(([Event(date: now, kind: signal.kind, minutes: signal.minutes)] + log).prefix(50))
                if let data = try? JSONEncoder().encode(log) { UserDefaults.standard.set(data, forKey: Self.logKey) }
                return
            }
            if lastKind != signal.kind { retract() }
            if let last = UserDefaults.standard.object(forKey: Self.cooldown) as? Date,
               last <= now, now.timeIntervalSince(last) < repeatTime { return }
            guard HiroAlarmControls.shared.pauseUntil(manager: Self.source, identifier: Self.slug, now: now) == nil else { return }
            // AlarmKit shows only the title. Keep the meal distinction there, too.
            let title = signal.kind == .missed ? String(localized: "Glucose is rising. Did you forget to log a meal?") :
                String(localized: "Glucose is still rising after a meal. Check the meal record.")
            let details = String(format: String(localized: "Up %@ in %d minutes."), Decimal(signal.increase).formatted(withUnits: units), signal.minutes)
            let content = Alert.Content(title: title, body: details,
                acknowledgeActionButtonLabel: String(localized: "Stop"))
            let focus = HiroAlarmControls.shared.overridesFocus(.uam, isNight: GlucoseAlertsStore.shared.configuration.isNight(at: now))
            active = true
            lastKind = signal.kind
            TrioApp.resolver.resolve(TrioAlertManager.self)?.issueAlert(Alert(identifier: id,
                foregroundContent: content, backgroundContent: content, trigger: .immediate,
                interruptionLevel: focus ? .critical : .timeSensitive,
                sound: .sound(name: GlucoseAlertType.high.defaultSoundFilename)))
        }
    }
}
