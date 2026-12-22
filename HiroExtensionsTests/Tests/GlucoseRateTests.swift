import Foundation
import Testing
@testable import HiroExtensionPolicy

@Suite("minute rate policy") struct GlucoseRateTests {
    let now = Date(timeIntervalSince1970: 100_000)
    func replay(_ values: [Double], interval: Double = 60, minimum: Double? = nil, maximum: Double? = nil) -> HiroGlucoseRatePolicy.Signal? {
        var policy = HiroGlucoseRatePolicy()
        var signal: HiroGlucoseRatePolicy.Signal?
        for (i, value) in values.enumerated() {
            let at = now.addingTimeInterval(Double(i) * interval)
            signal = policy.ingest(.init(date: at, mgDL: value * 18), source: "sensor-a", now: at,
                                   expectedInterval: interval, riseGlucoseMinimum: minimum, fallGlucoseMaximum: maximum)?.signal
        }
        return signal
    }
    @Test("four original minute readings trigger before five minute selection") func rise() throws {
        let signal = try #require(replay([6.8, 6.9, 7.2, 7.4]))
        #expect(signal.direction == .rise)
        #expect(abs(signal.rateMgDLPerMinute - 3.6) < 0.000_001)
    }
    @Test("minute samples are never throttled by a nominal five-minute driver cadence") func nominalCadence() throws {
        var policy = HiroGlucoseRatePolicy()
        var signal: HiroGlucoseRatePolicy.Signal?
        for (i,value) in [6.8,6.9,7.2,7.4].enumerated() {
            let at = now.addingTimeInterval(Double(i)*60)
            signal = policy.ingest(.init(date: at,mgDL: value*18),source: "a",now: at,expectedInterval: 300)?.signal
        }
        #expect(try #require(signal).direction == .rise)
    }
    @Test("rapid fall uses the same actual time window") func fall() throws {
        #expect(try #require(replay([7.4, 7.3, 7.0, 6.8])).direction == .fall)
    }
    @Test("isolated spikes and slow changes never become rapid alarms", arguments: [
        [7.0, 7.0, 8.0, 7.0], [7.0, 7.0, 7.0, 8.0], [7.0, 8.0, 7.0, 7.0],
        [7.0, 7.0, 6.0, 7.0], [7.0, 7.1, 7.2, 7.3], [7.0, 7.5, 8.0, 7.9]
    ]) func noise(_ values: [Double]) { #expect(replay(values) == nil) }
    @Test("source switch stale duplicate and gaps cannot complete a minute window") func ownership() {
        var policy = HiroGlucoseRatePolicy()
        for i in 0..<3 {
            let at = now.addingTimeInterval(Double(i)*60)
            _ = policy.ingest(.init(date: at, mgDL: 126 + Double(i)*5.4), source: "a", now: at)
        }
        #expect(policy.ingest(.init(date: now, mgDL: 160), source: "a", now: now.addingTimeInterval(120)) == nil)
        let next = now.addingTimeInterval(180)
        #expect(policy.ingest(.init(date: next, mgDL: 150), source: "b", now: next)?.signal == nil)
        #expect(policy.ingest(.init(date: next.addingTimeInterval(240), mgDL: 180), source: "b", now: next.addingTimeInterval(240))?.signal == nil)
    }
    @Test("the latest glucose must cross each direction's absolute limit")
    func absoluteLimits() {
        let rise = [6.0, 6.4, 6.8, 7.0]
        let fall = [7.0, 6.6, 6.2, 6.0]
        #expect(replay(rise, minimum: 126) == nil)
        #expect(replay(rise, minimum: 125)?.direction == .rise)
        #expect(replay(fall, maximum: 108) == nil)
        #expect(replay(fall, maximum: 109)?.direction == .fall)
        #expect(replay(rise)?.direction == .rise)
    }

    @Test("native slower samples use real elapsed minutes rather than invented minute points") func slowSensor() throws {
        #expect(try #require(replay([6.0, 7.0, 8.0, 9.0], interval: 300)).direction == .rise)
        #expect(replay([6.0, 6.3, 6.6, 6.9], interval: 300) == nil)

        // A single jitter interval on a 5-minute sensor does not collapse maxGap and drop the next 5-minute reading.
        var policy = HiroGlucoseRatePolicy()
        _ = policy.ingest(.init(date: now, mgDL: 6.0 * 18), source: "s5", now: now, expectedInterval: 300)
        let u2 = policy.ingest(.init(date: now.addingTimeInterval(40), mgDL: 7.0 * 18), source: "s5", now: now.addingTimeInterval(40), expectedInterval: 300)
        #expect(u2?.isCollecting == true)
        let u3 = policy.ingest(.init(date: now.addingTimeInterval(340), mgDL: 8.0 * 18), source: "s5", now: now.addingTimeInterval(340), expectedInterval: 300)
        #expect(u3?.isCollecting == true)
        let u4 = policy.ingest(.init(date: now.addingTimeInterval(640), mgDL: 10.5 * 18), source: "s5", now: now.addingTimeInterval(640), expectedInterval: 300)
        #expect(u4?.signal?.direction == .rise && u4?.isCollecting == false)
    }
}

@Suite("single alarm presentation handoff") struct AlarmHandoffTests {
    @Test("only confirmed system scheduling removes duplicate presentation") func success() {
        var success: (() -> Void)?; var failure: (() -> Void)?
        var confirmed = 0, fallback = 0
        HiroAlarmHandoff.start(schedule: { success = $0; failure = $1; return true }, isCurrent: { true },
            confirmed: { confirmed += 1 }, fallback: { fallback += 1 })
        #expect(confirmed == 0 && fallback == 0)
        success?(); failure?(); success?()
        #expect(confirmed == 1 && fallback == 0)
    }
    @Test("unavailable and asynchronous rejection retain exactly one fallback") func rejection() {
        var fallback = 0
        HiroAlarmHandoff.start(schedule: { _, failure in failure(); return false }, isCurrent: { true },
            confirmed: { Issue.record("No confirmed alarm") }, fallback: { fallback += 1 })
        #expect(fallback == 1)
    }
    @Test("late callbacks cannot resurrect a cancelled occurrence") func cancelled() {
        var success: (() -> Void)?; var failure: (() -> Void)?; var current = true
        HiroAlarmHandoff.start(schedule: { success = $0; failure = $1; return true }, isCurrent: { current },
            confirmed: { Issue.record("Obsolete success") }, fallback: { Issue.record("Obsolete fallback") })
        current = false; success?(); failure?()
    }
}

@Suite("compact dashboard chart policy") struct CompactChartTests {
    @Test("ordinary range reclaims upper whitespace without clipping higher readings") func bounds() {
        #expect(HiroCompactChartPolicy.upperBound(maximumMgDL: 13.6*18) == 270)
        #expect(HiroCompactChartPolicy.upperBound(maximumMgDL: 15.4*18) >= 15.4*18 + 18)
        #expect(HiroCompactChartPolicy.upperBound(maximumMgDL: 28*18) > 28*18)
    }
    @Test("recent alert row fits the small screen chart budget") func rowBudget() {
        #expect(HiroCompactChartPolicy.recentRowHeight(availableChart: 400, minimumChart: 130) == 44)
        #expect(HiroCompactChartPolicy.recentRowHeight(availableChart: 140, minimumChart: 130) == 32)
        #expect(HiroCompactChartPolicy.recentRowHeight(availableChart: 100, minimumChart: 130) == 32)
    }
}
