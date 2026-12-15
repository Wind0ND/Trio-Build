import Foundation

/// Read-only glucose observations. No loop, dosing or treatment dependencies.
struct HiroMealRiseSettings: Codable, Equatable {
    enum Mode: String, Codable, CaseIterable { case off, silent, normal }
    struct Window: Codable, Equatable {
        var minutes: Int
        var rise: Int // tenths of mmol/L
        var enabled = true
    }
    var mode = Mode.normal
    var floor = 65
    var windows = [Window(minutes: 15, rise: 12), Window(minutes: 30, rise: 15),
                   Window(minutes: 60, rise: 18), Window(minutes: 120, rise: 25)]
    var minimumGrams = 10
    var mealMinutes = 120
    var afterMeal = true
    var delay = 0
    var repeatMinutes = 20
    static let key = "hiro.mealRise.settings.v1"

    static func read(_ defaults: UserDefaults = .standard) -> Self {
        guard let data = defaults.data(forKey: key),
              let value = try? JSONDecoder().decode(Self.self, from: data),
              value.windows.count == 4, (40 ... 150).contains(value.floor),
              (1 ... 100).contains(value.minimumGrams), (30 ... 360).contains(value.mealMinutes),
              (0 ... (value.mealMinutes - 5)).contains(value.delay), (5 ... 120).contains(value.repeatMinutes),
              value.windows.allSatisfy({ (10 ... 180).contains($0.minutes) && (5 ... 80).contains($0.rise) })
        else { return Self() }
        return value
    }
}

struct HiroMealRisePolicy {
    enum Kind: String, Codable { case missed, postMeal }
    struct Point {
        let time: Date
        let mg: Double
    }
    struct Signal: Equatable {
        let kind: Kind
        let minutes: Int
        let increase: Double
    }
    struct Meal {
        let time: Date
        let grams: Double
        let isEquivalent: Bool
    }

    static func latestMeal(_ meals: [Meal], at now: Date, settings: HiroMealRiseSettings) -> Date? {
        meals.lazy.filter {
            !$0.isEquivalent && $0.time <= now && $0.grams >= Double(settings.minimumGrams) &&
                now.timeIntervalSince($0.time) < Double(settings.mealMinutes) * 60
        }.map(\.time).max()
    }

    private(set) var points: [Point] = []
    private var owner = ""
    private var lastLow: Date?
    private var lastRapid: Date?
    private var mutedUntil: Date?
    private var flatSince: Date?
    mutating func dismissEpisode() { mutedUntil = points.last?.time.addingTimeInterval(120 * 60) }
    mutating func rapidAlarm(at time: Date) { lastRapid = time }

    enum Decision: Equatable { case ignore, clear, match(Signal) }
    mutating func ingest(_ point: Point, source: String, now: Date, interval: TimeInterval,
                         meals: [Meal], settings: HiroMealRiseSettings) -> Decision {
        guard settings.mode != .off else { self = Self(); return .clear }
        let cadence = max(45, min(300, interval))
        guard point.mg.isFinite, point.mg > 0, point.time <= now,
              now.timeIntervalSince(point.time) <= cadence * 1.5 else { return .ignore }
        if owner != source {
            self = Self()
            owner = source
        }
        if let previous = points.last {
            let gap = point.time.timeIntervalSince(previous.time)
            guard gap >= 30 else { return .ignore }
            if gap > cadence * 1.6 {
                points.removeAll()
                mutedUntil = nil
                flatSince = nil
            }
        }
        if point.mg < 70 {
            lastLow = point.time
            points.removeAll()
            mutedUntil = nil
            flatSince = nil
            return .clear
        }
        points.append(point)
        points.removeAll { point.time.timeIntervalSince($0.time) > 180 * 60 + 300 }
        guard points.count >= 3 else { return .clear }
        // Do not treat a lone jump, a plateau or a turn down as continuing rise.
        let trending = point.mg > points[points.count - 3].mg && point.mg >= points[points.count - 2].mg
        if !trending {
            if flatSince == nil { flatSince = point.time }
            if let flatSince, point.time.timeIntervalSince(flatSince) >= 15 * 60 { mutedUntil = nil }
            return .clear
        }
        flatSince = nil
        guard mutedUntil.map({ $0 <= point.time }) ?? true, point.mg >= Double(settings.floor) * 1.8,
              lastLow.map({ point.time.timeIntervalSince($0) >= 30 * 60 }) ?? true,
              lastRapid.map({ point.time.timeIntervalSince($0) >= 15 * 60 }) ?? true else { return .clear }

        let meal = Self.latestMeal(meals, at: point.time, settings: settings)
        if let meal {
            // No waiting by default. A meal distinguishes the wording, not the glucose evidence.
            guard settings.afterMeal, settings.delay == 0 || point.time.timeIntervalSince(meal) >= Double(settings.delay) * 60 else { return .clear }
        }
        for rule in settings.windows.filter(\.enabled).sorted(by: { $0.minutes < $1.minutes }) {
            let start = point.time.addingTimeInterval(-Double(rule.minutes) * 60)
            guard let i = points.lastIndex(where: { $0.time <= start.addingTimeInterval(min(30, cadence * 0.2)) }),
                  start.timeIntervalSince(points[i].time) < cadence * 1.5 else { continue }
            let delta = point.mg - points[i].mg
            guard delta + 1e-8 >= Double(rule.rise) * 1.8 else { continue }
            let segment = points[i...]
            let changes = zip(segment, segment.dropFirst()).map { $1.mg - $0.mg }
            let gains = changes.filter { $0 > 0 }.count
            guard gains >= 2, gains > changes.filter({ $0 < 0 }).count,
                  (changes.max() ?? 0) <= 0.85 * delta else { continue }
            return .match(Signal(kind: meal == nil ? .missed : .postMeal, minutes: rule.minutes, increase: delta))
        }
        return .clear
    }
}
