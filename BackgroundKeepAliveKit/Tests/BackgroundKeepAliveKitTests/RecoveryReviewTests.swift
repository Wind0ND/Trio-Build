import XCTest
@testable import BackgroundKeepAliveKit

final class RecoveryReviewTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    func testNativeSelectionMigratesInPlaceWithoutSharingAnotherSource() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let original = KeepAliveSourceIdentity(defaults: defaults)
        original.select("xdrip/xdrip", replacing: false)
        let firstID = original.id
        let relaunched = KeepAliveSourceIdentity(defaults: defaults)
        relaunched.select("xdrip/", replacing: false, legacySelection: "xdrip/xdrip")
        XCTAssertEqual(relaunched.id, firstID)
        let migrated = KeepAliveSourceIdentity(defaults: defaults)
        migrated.select("xdrip/", replacing: false)
        XCTAssertEqual(migrated.id, firstID)
        migrated.select("nightscout/", replacing: false, legacySelection: "nightscout/nightscout")
        XCTAssertNotEqual(migrated.id, firstID)
        let secondID = migrated.id
        migrated.select("nightscout/", replacing: true, legacySelection: "nightscout/nightscout")
        XCTAssertNotEqual(migrated.id, secondID)
    }

    func testSourceSwitchAndOldCallbacksCannotAdvanceFreshness() {
        var state = SourceFreshness()
        state.select("simulator")
        XCTAssertTrue(state.accept(now, sourceID: "simulator", now: now))
        state.select("real")
        XCTAssertNil(state.latest(now: now))
        XCTAssertFalse(state.accept(now, sourceID: "simulator", now: now))
        XCTAssertNil(state.latest(now: now))
        XCTAssertTrue(state.accept(now, sourceID: "real", now: now))
    }
    func testFutureAndClockRollbackCannotHideEarlierValidSample() throws {
        var state = SourceFreshness()
        state.select("real")
        XCTAssertFalse(state.accept(now + 100, sourceID: "real", now: now))
        XCTAssertTrue(state.accept(now - 60, sourceID: "real", now: now))
        XCTAssertEqual(state.latest(now: now), now - 60)
        let restored = try JSONDecoder().decode(SourceFreshness.self, from: JSONEncoder().encode(state))
        XCTAssertNil(restored.latest(now: now - 120))
    }
    func testMissedPeriodicWindowsAreCountedWithoutCatchupAudio() {
        var state = PeriodicAudioWindows()
        XCTAssertEqual(state.observe(elapsed: 0, cycle: 1800, on: 300, started: true), 0)
        XCTAssertEqual(state.observe(elapsed: 3601, cycle: 1800, on: 300, started: true), 1)
        XCTAssertEqual(state.observe(elapsed: 5700, cycle: 1800, on: 300, started: false), 1)
        XCTAssertEqual(state.observe(elapsed: 9300, cycle: 1800, on: 300, started: false), 2)
        XCTAssertEqual(state.observe(elapsed: 9300, cycle: 1800, on: 300, started: false), 0)
    }
    func testAcknowledgedOutageSurvivesAdvancingStaleBackfillAndRestart() {
        XCTAssertFalse(KeepAliveReminderPolicy.shouldNotify(deadline: now - 60, now: now,
            acknowledged: now - 120))
        XCTAssertTrue(KeepAliveReminderPolicy.shouldNotify(deadline: now + 300, now: now,
            acknowledged: now - 120))
    }
    func testDuePlanStillWritesAfterNewerStaleBackfillButNotAfterActualRecovery() {
        XCTAssertTrue(KeepAliveReminderPolicy.canApply(planned: now - 120, current: now - 60, now: now))
        XCTAssertFalse(KeepAliveReminderPolicy.canApply(planned: now - 120, current: now + 300, now: now))
    }
    func testOrdinaryManagerStateUpdatesRetainTheSourceEpoch() {
        let name = "source-identity-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defer { defaults.removePersistentDomain(forName: name) }
        let identity = KeepAliveSourceIdentity(defaults: defaults)
        let manager = NSObject()
        identity.select("plugin/current", replacing: false)
        let initial = identity.id
        identity.select("plugin/current", replacing: KeepAliveSourceIdentity.isReplacement(current: manager, proposed: manager))
        XCTAssertEqual(identity.id, initial)
        XCTAssertFalse(KeepAliveSourceIdentity.isReplacement(current: manager, proposed: nil))
        identity.select("plugin/current", replacing: KeepAliveSourceIdentity.isReplacement(current: manager, proposed: NSObject()))
        XCTAssertNotEqual(identity.id, initial)
    }
    func testActualRecoveryResetsOldEpisodeEvenIfNewSchedulingFails() {
        let old = now - 600
        let recovered = KeepAliveReminderPolicy.acknowledgementAfterSample(old, sample: now, now: now)
        XCTAssertNil(recovered)
        XCTAssertTrue(KeepAliveReminderPolicy.shouldNotify(deadline: now + 360, now: now + 361,
            acknowledged: recovered))
        XCTAssertEqual(KeepAliveReminderPolicy.acknowledgementAfterSample(old, sample: now - 700, now: now), old)
    }

    func testContinuousClockIsMonotonicAndPositive() {
        let first = KeepAliveClock.continuousSeconds()
        let second = KeepAliveClock.continuousSeconds()
        XCTAssertGreaterThan(first, 0)
        XCTAssertGreaterThanOrEqual(second, first)
    }

    func testUnifiedLockCoordinatesIdentityAndAcceptedSnapshotStore() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let identity = KeepAliveSourceIdentity(defaults: defaults)
        identity.select("dexcom/g7", replacing: true)
        let activeID = identity.id
        let sampleDate = Date().addingTimeInterval(-60)
        AcceptedCGMSnapshotStore.record(sampleDate, sourceID: activeID, defaults: defaults)
        AcceptedCGMSnapshotStore.record(sampleDate.addingTimeInterval(30), sourceID: "wrong-source", defaults: defaults)
        var loaded = AcceptedCGMSnapshotStore.load(defaults: defaults)
        loaded.select(activeID)
        XCTAssertEqual(loaded.latest(now: Date()), sampleDate)
    }
}
