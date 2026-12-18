import XCTest
@testable import MedtrumLifecycleKit

final class MedtrumBasalPulseHistoryTests: XCTestCase {
    func testOnlyExplicitCorrectionPulseCommandsAreRememberedAcrossReload() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("pulse-history-test-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let dbURL = dir.appendingPathComponent("pulse-history.sqlite")
        let history = MedtrumBasalPulseHistory(storageURL: dbURL)
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        func intent(automatic: Bool, budget: Double?) throws -> MedtrumShortTempBasal {
            var value = try XCTUnwrap(MedtrumShortTempBasal(sessionID: Data([1]),
                sessionStartedAt: now.addingTimeInterval(-3600), commandID: UUID(),
                rate: 4, minutes: 4, requestedAt: now, automatic: automatic))
            value.pulseBudget = budget
            return value
        }
        let pulse = try intent(automatic: true, budget: 0.2)
        let manual = try intent(automatic: false, budget: nil)
        let companion = try intent(automatic: true, budget: nil)
        let encoder = JSONEncoder()
        XCTAssertFalse(history.contains(pulse.commandID))
        history.observe(rawState: ["shortTempBasal": try encoder.encode(pulse),
            "unresolvedShortTempBasals": try encoder.encode([manual, companion])])
        XCTAssertTrue(history.contains(pulse.commandID))
        XCTAssertFalse(history.contains(manual.commandID))
        XCTAssertFalse(history.contains(companion.commandID))
        XCTAssertFalse(history.contains(nil))
        XCTAssertFalse(history.contains(UUID()))
        history.flush()

        let restored = MedtrumBasalPulseHistory(storageURL: dbURL)
        XCTAssertTrue(restored.contains(pulse.commandID))
        XCTAssertFalse(restored.contains(manual.commandID))
    }

    func testRecoveryAndContinuationSourcesRetainParentWithoutGuessingFromRate() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("pulse-recovery-test-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let dbURL = dir.appendingPathComponent("pulse-history.sqlite")
        let history = MedtrumBasalPulseHistory(storageURL: dbURL)
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        var pulse = try XCTUnwrap(MedtrumShortTempBasal(sessionID: Data([1]), sessionStartedAt: now,
            commandID: UUID(), rate: 4, minutes: 4, requestedAt: now, automatic: true))
        pulse.pulseBudget = 0.2
        history.observe(rawState: ["basalPulseContinuation": try JSONEncoder().encode(pulse)])
        XCTAssertTrue(history.contains(pulse.commandID))
        history.flush()

        let second = MedtrumBasalPulseHistory(storageURL: dbURL)
        second.observe(rawState: ["unresolvedShortTempBasals": try JSONEncoder().encode([pulse])])
        XCTAssertTrue(second.contains(pulse.commandID))
        history.observe(rawState: ["shortTempBasal": Data([0, 1, 2])])
        XCTAssertTrue(history.contains(pulse.commandID))
    }

    func testLegacyUserDefaultsMigratesAndClearsOldKey() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("pulse-migrate-test-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let dbURL = dir.appendingPathComponent("pulse-history.sqlite")
        let suite = "pulse-legacy-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let legacyID = UUID()
        defaults.set([legacyID.uuidString], forKey: "hiro.medtrum.basalPulseHistory.commands.v1")
        let history = MedtrumBasalPulseHistory(storageURL: dbURL, legacyDefaults: defaults)
        XCTAssertTrue(history.contains(legacyID))
        XCTAssertNil(defaults.object(forKey: "hiro.medtrum.basalPulseHistory.commands.v1"))
        history.flush()

        let reopened = MedtrumBasalPulseHistory(storageURL: dbURL)
        XCTAssertTrue(reopened.contains(legacyID))
    }
}
