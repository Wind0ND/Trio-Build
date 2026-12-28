import Foundation
import XCTest
@testable import BackgroundKeepAliveKit

final class KeepAlivePolicyTests: XCTestCase {
    func testRelaunchAfterWarmupPreservesOriginalInterruptionDeadline() throws {
        var first = KeepAlivePolicy()
        first.beginMonitoring(at: now)
        let warmup = DateInterval(start: now, duration: 420)
        first.observeWarmup(warmup, now: now)
        let encoded = try JSONEncoder().encode(XCTUnwrap(first.monitoringClock(sourceID: "aidex")))
        let clock = try JSONDecoder().decode(KeepAlivePolicy.MonitoringClock.self, from: encoded)
        for age: TimeInterval in [420, 720, 781] {
            var restarted = KeepAlivePolicy()
            restarted.restoreMonitoring(clock, sourceID: "aidex", now: now + age)
            restarted.beginMonitoring(at: now + age)
            restarted.observeWarmup(nil, now: now + age)
            XCTAssertNil(restarted.latestSample)
            XCTAssertEqual(restarted.interruptionDeadline, now + 780)
            XCTAssertEqual(restarted.interruptionDue(at: now + age), age >= 780)
            restarted.accept(now + 790, now: now + 790)
            restarted.observeWarmup(nil, now: now + 790)
            XCTAssertNil(restarted.monitoringClock(sourceID: "aidex"))
            XCTAssertEqual(restarted.interruptionDeadline, now + 1150)
        }
    }

    func testMonitoringClockDoesNotAssumeWarmupOnFaultReplacementOrClockRollback() {
        var first = KeepAlivePolicy()
        first.beginMonitoring(at: now)
        let initialClock = first.monitoringClock(sourceID: "a")
        var waiting = KeepAlivePolicy()
        waiting.restoreMonitoring(initialClock, sourceID: "a", now: now + 300)
        waiting.beginMonitoring(at: now + 300)
        XCTAssertEqual(waiting.interruptionDeadline, now + 360)

        first.observeWarmup(DateInterval(start: now, duration: 420), now: now)
        let warmupClock = first.monitoringClock(sourceID: "a")
        var fault = KeepAlivePolicy()
        fault.restoreMonitoring(warmupClock, sourceID: "a", now: now + 400)
        fault.observeWarmup(nil, now: now + 400)
        XCTAssertTrue(fault.interruptionDue(at: now + 400))

        var changed = KeepAlivePolicy()
        changed.restoreMonitoring(warmupClock, sourceID: "b", now: now + 720)
        XCTAssertNil(changed.interruptionDeadline)
        changed.restoreMonitoring(warmupClock, sourceID: "a", now: now - 10)
        XCTAssertNil(changed.interruptionDeadline)
    }

    func testExpectedWarmupDoesNotManufactureGlucoseOrDelayRecovery() {
        for duration: TimeInterval in [7 * 60, 60 * 60, 120 * 60] {
            var policy = KeepAlivePolicy()
            let warmup = DateInterval(start: now, duration: duration)
            policy.beginMonitoring(at: now)
            policy.observeWarmup(warmup, now: now)
            XCTAssertTrue(policy.isStale(now: now + 360, interval: 360))
            XCTAssertNil(policy.latestSample)
            XCTAssertFalse(policy.interruptionDue(at: now + 360))
            XCTAssertEqual(policy.interruptionDeadline, warmup.end + 360)
            XCTAssertFalse(KeepAliveReminderPolicy.canApply(planned: now + 360, current: policy.interruptionDeadline!, now: now + 360))
            policy.observeWarmup(nil, now: warmup.end)
            XCTAssertFalse(policy.interruptionDue(at: warmup.end + 359))
            XCTAssertTrue(policy.interruptionDue(at: warmup.end + 360))
            XCTAssertTrue(policy.accept(warmup.end + 370, now: warmup.end + 370))
            policy.observeWarmup(nil, now: warmup.end + 370)
            XCTAssertEqual(policy.interruptionDeadline, warmup.end + 730)
        }
    }

    func testAcceptedEarlyReadingEndsWarmupButPreviousSessionBackfillDoesNot() {
        var policy = KeepAlivePolicy()
        let warmup = DateInterval(start: now, duration: 7200)
        policy.beginMonitoring(at: now)
        policy.accept(now - 30, now: now)
        policy.observeWarmup(warmup, now: now)
        XCTAssertFalse(policy.interruptionDue(at: now + 400))
        policy.accept(now + 60, now: now + 62)
        policy.observeWarmup(warmup, now: now + 62)
        XCTAssertEqual(policy.interruptionDeadline, now + 420)
        XCTAssertTrue(policy.interruptionDue(at: now + 420))
    }

    func testFaultOrSourceReplacementDropsWarmupAndBadClocksCannotSilenceAlerts() {
        var policy = KeepAlivePolicy()
        let warmup = DateInterval(start: now, duration: 3600)
        policy.beginMonitoring(at: now)
        policy.observeWarmup(warmup, now: now)
        policy.observeWarmup(nil, now: now + 400)
        XCTAssertTrue(policy.interruptionDue(at: now + 400))
        policy.observeWarmup(warmup, now: now + 400)
        policy.endMonitoring()
        policy.beginMonitoring(at: now + 500)
        XCTAssertEqual(policy.interruptionDeadline, now + 860)
        for invalid in [DateInterval(start: now + 800, duration: 300), DateInterval(start: now, duration: 86400)] {
            policy.observeWarmup(invalid, now: now + 500)
            XCTAssertEqual(policy.interruptionDeadline, now + 860)
        }
    }

    func testNextGridStoredTwoSecondsAfterStaleBoundaryCanCancelNotificationBeforeDelivery() {
        let sample = Date(timeIntervalSince1970: 1_800_000_000)
        let deadline = sample.addingTimeInterval(360)
        let nextStored = deadline.addingTimeInterval(2)
        var policy = KeepAlivePolicy()
        XCTAssertTrue(policy.accept(sample, now: sample.addingTimeInterval(60)))
        XCTAssertTrue(policy.isStale(now: deadline, interval: 360), "Six-minute freshness cutoff stays unchanged")
        let fireDate = KeepAliveReminderPolicy.fireDate(deadline: deadline, snoozeUntil: nil)
        XCTAssertGreaterThan(fireDate, nextStored, "Allow the normal grid write to replace the pending notification")
        XCTAssertLessThanOrEqual(fireDate.timeIntervalSince(deadline), 5, "A real outage must still notify promptly")
        XCTAssertTrue(policy.accept(sample.addingTimeInterval(300), now: nextStored))
        XCTAssertFalse(policy.isStale(now: nextStored, interval: 360))
    }

    func testDeliveryToleranceDoesNotMoveARealOutageOrExtendGlobalSnooze() {
        let deadline = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(KeepAliveReminderPolicy.fireDate(deadline: deadline, snoozeUntil: nil), deadline.addingTimeInterval(5))
        XCTAssertEqual(KeepAliveReminderPolicy.fireDate(deadline: deadline, snoozeUntil: deadline.addingTimeInterval(600)), deadline.addingTimeInterval(600))
    }
    private let now = Date(timeIntervalSince1970: 10_000)

    func testForegroundRecoversMissingInterruptionEndAndRespectsOtherAudio() {
        var interruption = KeepAliveInterruptionState()
        interruption.began()
        interruption.foreground(otherAudio: true)
        XCTAssertTrue(interruption.blocked)
        interruption.wake(otherAudio: false)
        XCTAssertFalse(interruption.blocked)
        interruption.began()
        interruption.foreground(otherAudio: false)
        XCTAssertFalse(interruption.blocked)
    }

    func testOutageDueDuringSnoozeKeepsItsDeadlineAndIsDeliveredAtSnoozeEnd() {
        let deadline = now.addingTimeInterval(360)
        let snoozeEnd = now.addingTimeInterval(900)
        XCTAssertEqual(KeepAliveReminderPolicy.fireDate(deadline: deadline, snoozeUntil: snoozeEnd), snoozeEnd)
        XCTAssertEqual(KeepAliveReminderPolicy.fireDate(deadline: deadline, snoozeUntil: now), deadline.addingTimeInterval(5))
        XCTAssertEqual(KeepAliveReminderPolicy.fireDate(deadline: deadline, snoozeUntil: nil), deadline.addingTimeInterval(5))
    }

    func testAnActiveInterruptionCannotBeClearedByADataWake() {
        var interruption = KeepAliveInterruptionState()
        interruption.began()
        interruption.wake(otherAudio: false)
        XCTAssertTrue(interruption.blocked)
        interruption.ended(shouldResume: false, otherAudio: true)
        XCTAssertTrue(interruption.blocked)
        interruption.wake(otherAudio: false)
        XCTAssertFalse(interruption.blocked)
    }

    func testPrivacyChangeCannotRepeatAnAcknowledgedOutageSound() {
        XCTAssertFalse(KeepAliveReminderPolicy.shouldNotify(deadline: now - 1, now: now, acknowledged: now - 1))
        XCTAssertTrue(KeepAliveReminderPolicy.shouldNotify(deadline: now + 60, now: now, acknowledged: now - 1))
        XCTAssertTrue(KeepAliveReminderPolicy.shouldNotify(deadline: now - 1, now: now, acknowledged: nil))
    }

    func testAutomaticAudioOnlyRunsAfterSixMinutesAndStopsAsSoonAsDataRecovers() {
        var policy = KeepAlivePolicy()
        policy.beginMonitoring(at: now)
        policy.accept(now, now: now)
        let config = KeepAlivePolicy.Configuration(mode: "smart")
        XCTAssertFalse(policy.wantsAudio(configuration: config, now: now + 1, background: true, blocked: false))
        XCTAssertFalse(policy.wantsAudio(configuration: config, now: now + 359, background: true, blocked: false))
        XCTAssertTrue(policy.wantsAudio(configuration: config, now: now + 360, background: true, blocked: false))
        XCTAssertTrue(policy.wantsAudio(configuration: config, now: now + 7200, background: true, blocked: false))
        policy.accept(now + 7200, now: now + 7200)
        XCTAssertFalse(policy.wantsAudio(configuration: config, now: now + 7201, background: true, blocked: false))
        XCTAssertFalse(policy.wantsAudio(configuration: config, now: now + 1, background: false, blocked: false))
        XCTAssertFalse(policy.wantsAudio(configuration: config, now: now + 301, background: true, blocked: true))
        XCTAssertFalse(policy.wantsAudio(configuration: config, now: now + 301, background: true, blocked: false))
    }

    func testNewerBackfillDoesNotCountAsRecovery() {
        var policy = KeepAlivePolicy()
        XCTAssertTrue(policy.accept(now - 900, now: now))
        XCTAssertTrue(policy.isStale(now: now, interval: 600))
        XCTAssertTrue(policy.accept(now - 700, now: now))
        XCTAssertTrue(policy.isStale(now: now, interval: 600))
        XCTAssertTrue(policy.accept(now - 120, now: now))
        XCTAssertFalse(policy.isStale(now: now, interval: 600))
    }

    func testFutureAndRegressingTimestampsDoNotMoveDeadline() {
        var policy = KeepAlivePolicy()
        XCTAssertTrue(policy.accept(now - 120, now: now))
        XCTAssertFalse(policy.accept(now + 30, now: now))
        XCTAssertFalse(policy.accept(now - 120, now: now))
        XCTAssertFalse(policy.accept(now - 900, now: now))
        XCTAssertEqual(policy.deadline(interval: 600), now + 480)
    }

    func testThresholdAndAbsentSample() {
        var policy = KeepAlivePolicy()
        XCTAssertNil(policy.deadline(interval: 600))
        XCTAssertFalse(policy.isStale(now: now, interval: 600))
        XCTAssertTrue(policy.accept(now - 600, now: now))
        XCTAssertTrue(policy.isStale(now: now, interval: 600))
    }

    func testMonitoringWithoutFirstSampleHasStableDeadline() {
        var policy = KeepAlivePolicy()
        policy.beginMonitoring(at: now)
        policy.beginMonitoring(at: now + 120)
        XCTAssertEqual(policy.deadline(interval: 600), now + 600)
        XCTAssertTrue(policy.isStale(now: now + 600, interval: 600))
        XCTAssertTrue(policy.accept(now + 630, now: now + 630))
        XCTAssertEqual(policy.deadline(interval: 600), now + 1230)
    }

    func testConfigurationUsesFixedStallIntervalAndClampsPeriodicTiming() {
        let defaults = KeepAlivePolicy.Configuration(mode: nil)
        XCTAssertEqual(defaults.mode, .smart)
        XCTAssertEqual(KeepAlivePolicy.stallInterval, 360)
        let limits = KeepAlivePolicy.Configuration(mode: "always", cycleMinutes: Int.max, audioMinutes: Int.max)
        XCTAssertEqual(limits.mode, .always)
        XCTAssertEqual(limits.cycleInterval, 240 * 60)
        XCTAssertEqual(limits.audioInterval, 239 * 60)
    }

    func testPeriodicDefaultWindowHasFiveMinutesOnAndTwentyFiveOff() {
        var policy = KeepAlivePolicy()
        policy.beginMonitoring(at: now)
        let config = KeepAlivePolicy.Configuration(mode: "periodic")
        XCTAssertEqual(config.mode.rawValue, "periodic")
        XCTAssertTrue(policy.wantsAudio(configuration: config, now: now, background: true, blocked: false))
        XCTAssertTrue(policy.wantsAudio(configuration: config, now: now + 299, background: true, blocked: false))
        XCTAssertFalse(policy.wantsAudio(configuration: config, now: now + 300, background: true, blocked: false))
        XCTAssertFalse(policy.wantsAudio(configuration: config, now: now + 1799, background: true, blocked: false))
        XCTAssertTrue(policy.wantsAudio(configuration: config, now: now + 1800, background: true, blocked: false))
    }

    func testHealthyFiveMinuteSamplesNeverReachTheNotificationDeadline() {
        var policy = KeepAlivePolicy()
        for cycle in 0 ..< 12 {
            let sample = now + Double(cycle) * 300
            policy.accept(sample, now: sample)
            XCTAssertFalse(policy.isStale(now: sample + 315, interval: KeepAlivePolicy.stallInterval))
        }
    }

    func testPeriodicUsesMonotonicUptimeAndDoesNotExtendAWindowOnEverySample() {
        var policy = KeepAlivePolicy()
        policy.beginMonitoring(at: now)
        policy.backgroundChanged(true, uptime: 100)
        let config = KeepAlivePolicy.Configuration(mode: "periodic", cycleMinutes: 30, audioMinutes: 5)
        XCTAssertTrue(policy.wantsAudio(configuration: config, now: now + 99999, background: true, blocked: false, uptime: 399))
        policy.accept(now + 1, now: now + 1)
        XCTAssertFalse(policy.wantsAudio(configuration: config, now: now - 99999, background: true, blocked: false, uptime: 400))
        XCTAssertTrue(policy.wantsAudio(configuration: config, now: now, background: true, blocked: false, uptime: 1900))
        let bounded = KeepAlivePolicy.Configuration(mode: "periodic", cycleMinutes: 5, audioMinutes: Int.max)
        XCTAssertEqual(bounded.audioInterval, 240)
        XCTAssertLessThan(bounded.audioInterval, bounded.cycleInterval)
    }

    func testRefreshIsBoundedToOneRequestPerMinute() {
        var policy = KeepAlivePolicy()
        XCTAssertTrue(policy.reserveRefresh(now: now))
        XCTAssertFalse(policy.reserveRefresh(now: now + 1))
        XCTAssertFalse(policy.reserveRefresh(now: now + 59))
        XCTAssertTrue(policy.reserveRefresh(now: now + 60))
        XCTAssertTrue(policy.reserveRefresh(now: now - 30))
    }

    func testDisabledBlockedAndContinuousModesHaveExplicitSemantics() {
        let policy = KeepAlivePolicy()
        let off = KeepAlivePolicy.Configuration(mode: "off")
        let always = KeepAlivePolicy.Configuration(mode: "always")
        XCTAssertFalse(policy.wantsAudio(configuration: off, now: now, background: true, blocked: false))
        XCTAssertTrue(policy.wantsAudio(configuration: always, now: now, background: true, blocked: false))
        XCTAssertFalse(policy.wantsAudio(configuration: always, now: now, background: true, blocked: true))
    }
}
