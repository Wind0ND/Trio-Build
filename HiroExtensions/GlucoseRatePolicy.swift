import Foundation

struct HiroGlucoseRatePolicy {
    enum Direction: String, Codable, CaseIterable { case rise, fall }
    struct Sample: Equatable { let date: Date; let mgDL: Double }
    struct Signal: Equatable { let direction: Direction; let rateMgDLPerMinute: Double; let sample: Sample }
    struct Update { let signal: Signal? }
    private(set) var lastProcessedAt: Date?
    mutating func reset() { lastProcessedAt = nil }
    mutating func ingest(_ sample: Sample, source: String, now: Date, expectedInterval: TimeInterval = 60,
                         riseThreshold: Double = 3.6, fallThreshold: Double = 3.6) -> Update? { nil }
}
