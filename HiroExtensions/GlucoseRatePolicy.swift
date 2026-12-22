import Foundation

/// Alarm-only stream. Never writes the selected glucose store or requests a loop.
struct HiroGlucoseRatePolicy {
    enum Direction: String, Codable, CaseIterable { case rise, fall }
    struct Sample: Equatable { let date: Date; let mgDL: Double }
    struct Signal: Equatable { let direction: Direction; let rateMgDLPerMinute: Double; let sample: Sample }
    struct Update: Equatable {
        let signal: Signal?
        let isCollecting: Bool
        let latestDeltaMgDL: Double?

        init(signal: Signal?, isCollecting: Bool = false, latestDeltaMgDL: Double? = nil) {
            self.signal = signal
            self.isCollecting = isCollecting
            self.latestDeltaMgDL = latestDeltaMgDL
        }
    }
    private var samples: [Sample] = []
    private var owner: String?
    private(set) var lastProcessedAt: Date?
    mutating func reset() { samples = []; owner = nil; lastProcessedAt = nil }

    mutating func ingest(_ sample: Sample, source: String, now: Date, expectedInterval: TimeInterval = 60,
                         riseThreshold: Double = 3.6, fallThreshold: Double = 3.6,
                         riseGlucoseMinimum: Double? = nil, fallGlucoseMaximum: Double? = nil) -> Update? {
        let declaredCadence = expectedInterval.isFinite && expectedInterval > 0 ? max(45, expectedInterval) : 60
        let intervals: [TimeInterval] = owner == source ? zip(samples, samples.dropFirst()).map {
            max(45, $1.date.timeIntervalSince($0.date))
        } : []
        // A driver's nominal five-minute cadence must never throttle real minute samples,
        // while a single jitter packet on a five-minute sensor must not collapse maxGap.
        let observedCadence = intervals.count >= 2 ? intervals.max() : nil
        let cadence = min(declaredCadence, observedCadence ?? declaredCadence)
        let maxGap = cadence * 2.5
        guard sample.mgDL.isFinite, sample.mgDL > 0,
              sample.date <= now.addingTimeInterval(30),
              now.timeIntervalSince(sample.date) <= maxGap else { return nil }
        if owner != source { reset(); owner = source }
        if let previous = samples.last {
            let interval = sample.date.timeIntervalSince(previous.date)
            guard interval > 0 else { return nil }
            if interval > maxGap { samples = [] }
            // Packet bursts and duplicate timestamps cannot create extra minute evidence.
            else if interval < 30 { return nil }
        }
        let deltaFromPrevious = samples.last.map { sample.mgDL - $0.mgDL }
        samples.append(sample); samples = Array(samples.suffix(4)); lastProcessedAt = sample.date
        guard samples.count == 4 else {
            return Update(signal: nil, isCollecting: true, latestDeltaMgDL: deltaFromPrevious)
        }
        let rates = zip(samples, samples.dropFirst()).map {
            ($1.mgDL - $0.mgDL) / ($1.date.timeIntervalSince($0.date) / 60)
        }
        let mean = (sample.mgDL - samples[0].mgDL) / (sample.date.timeIntervalSince(samples[0].date) / 60)
        // Tolerance only absorbs floating point representation at an exact threshold.
        let epsilon = 1e-9
        let rise = (riseGlucoseMinimum.map { sample.mgDL > $0 } ?? true) && riseThreshold > 0 && mean + epsilon >= riseThreshold && rates.last! > 0
            && rates.filter { $0 + epsilon >= riseThreshold }.count >= 2
        let fall = (fallGlucoseMaximum.map { sample.mgDL < $0 } ?? true) && fallThreshold > 0 && -mean + epsilon >= fallThreshold && rates.last! < 0
            && rates.filter { -$0 + epsilon >= fallThreshold }.count >= 2
        let direction: Direction? = rise ? .rise : (fall ? .fall : nil)
        return Update(
            signal: direction.map { Signal(direction: $0, rateMgDLPerMinute: mean, sample: sample) },
            isCollecting: false,
            latestDeltaMgDL: deltaFromPrevious
        )
    }
}
