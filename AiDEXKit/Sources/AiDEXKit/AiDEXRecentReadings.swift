import Foundation

/// Display history of validated actual measurements, independent of host filtering.
public struct AiDEXRecentReadings: Sendable {
    public struct Sample: Identifiable, Codable, Equatable, Sendable {
        public let date: Date
        public let glucoseMgdL: Double
        public let rateMgdLPerMinute: Double?
        public var wasAccepted: Bool? = nil
        public var id: Date { date }
    }
    public private(set) var samples: [Sample] = []
    public init() {}

    public mutating func markAccepted(dates: Set<Date>) -> Bool {
        var changed = false
        for index in samples.indices where dates.contains(samples[index].date) && samples[index].wasAccepted != true {
            samples[index].wasAccepted = true
            changed = true
        }
        return changed
    }

    public mutating func append(date: Date, glucoseMgdL: Double) {
        guard glucoseMgdL.isFinite, (20...500).contains(glucoseMgdL),
              samples.first.map({ date.timeIntervalSince($0.date) >= 60 }) ?? true else { return }
        var rate: Double?
        if let previous = samples.first {
            let minutes = date.timeIntervalSince(previous.date) / 60
            if minutes <= 2 { rate = (glucoseMgdL - previous.glucoseMgdL) / minutes }
        }
        samples.insert(Sample(date: date, glucoseMgdL: glucoseMgdL, rateMgdLPerMinute: rate), at: 0)
        if samples.count > 60 { samples.removeLast(samples.count - 60) }
    }
}
