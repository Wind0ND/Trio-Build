import Foundation
import LoopKit
import XCTest
@testable import HiroSibionicsKit
@testable import HiroSibionicsKitUI

/// The settings half of the shared view model: sensor facts, status facts,
/// diagnostics and the SIBIONICS2 maintenance reset.
///
/// Every test drives a real `SibionicsCGMManager` over a fake transport and the
/// injected clock, so availability questions ("is there a reading?", "is the
/// start verified?") are answered by the kit's own state rather than a mock.
/// Every serial and address below is synthetic.
@MainActor
final class SibionicsSettingsViewModelTests: XCTestCase {
    private static let day: TimeInterval = 24 * 60 * 60
    private let serial = "SN000000000021"
    private let address: [UInt8] = [0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0xFF]

    private final class Clock {
        var date = Date(timeIntervalSince1970: 1_700_000_000)
    }

    private let clock = Clock()

    private final class FakeTransport: SibionicsTransporting {
        var onEvent: (SibionicsTransportEvent) -> Void = { _ in }
        var stopCount = 0
        func send(_: SibionicsSessionAction) {}
        func connect(after _: TimeInterval) {}
        func stop() { stopCount += 1 }
    }

    private var journalDirectories: [URL] = []

    override func tearDown() {
        for directory in journalDirectories {
            try? FileManager.default.removeItem(at: directory)
        }
        journalDirectories.removeAll()
        SibionicsLogger.clear()
        super.tearDown()
    }

    // MARK: - Fixtures

    private func identity(variant: SibionicsVariant) -> SibionicsIdentity {
        SibionicsIdentity(
            serial: serial,
            batch: "B021",
            shortCode: "ABCD9021",
            probeCode: nil,
            variant: variant
        )
    }

    private func makeManager(
        variant: SibionicsVariant = .eu,
        protocolMode: SibionicsProtocolMode = .v120,
        sensitivity: Float = 1.27,
        autoResetDays: Int? = nil,
        sessionStart: Date? = nil,
        sessionStartVerified: Bool = false,
        lastResetAt: Date? = nil,
        lastResetResult: String? = nil,
        lastReading: (mgdl: Float, at: Date)? = nil,
        transport: FakeTransport? = nil
    ) -> SibionicsCGMManager {
        var state = SibionicsState(
            identity: identity(variant: variant),
            protocolMode: protocolMode,
            sensitivity: sensitivity,
            address: address,
            sessionStart: sessionStart,
            sessionStartVerified: sessionStartVerified,
            lastGlucoseMgdl: lastReading?.mgdl,
            lastReadingAt: lastReading?.at,
            autoResetDays: autoResetDays,
            lastResetAt: lastResetAt,
            lastResetResult: lastResetResult
        )
        state.protocolMode = protocolMode

        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("sibionics-settings-\(UUID().uuidString)", isDirectory: true)
        journalDirectories.append(directory)
        return SibionicsCGMManager(
            state: state,
            transport: transport ?? FakeTransport(),
            journalDirectory: directory,
            now: { [clock] in clock.date }
        )
    }

    private func makeViewModel(_ manager: SibionicsCGMManager?) -> SibionicsSettingsViewModel {
        SibionicsSettingsViewModel(
            manager: manager,
            store: MemoryStore(),
            now: { [clock] in clock.date }
        )
    }

    private final class MemoryStore: SibionicsOnboardingStore {
        var selectedVariant: SibionicsVariant?
    }

    private func row(
        _ id: String,
        in rows: [SibionicsSettingsViewModel.SettingsRow]
    ) -> SibionicsSettingsViewModel.SettingsRow? {
        rows.first { $0.id == id }
    }

    private func allText(in viewModel: SibionicsSettingsViewModel) -> String {
        var lines = (viewModel.sensorRows + viewModel.statusRows)
            .map { "\($0.title) \($0.value.displayText)" }
        if let lastReset = viewModel.resetAction?.lastResetText {
            lines.append(lastReset)
        }
        return lines.joined(separator: "\n")
    }

    // MARK: - Age and lifetime

    func testAgeAndLifetimeComeFromVariant() throws {
        let verifiedStart = clock.date.addingTimeInterval(-2 * Self.day)
        let verified = makeManager(
            variant: .sibionics2,
            sessionStart: verifiedStart,
            sessionStartVerified: true
        )
        let viewModel = makeViewModel(verified)

        // 22 days is the official SIBIONICS2 lifetime. The 23-day expected
        // lifetime is not a fact this screen may show (R67).
        XCTAssertEqual(viewModel.sensorLifetime, SibionicsVariant.sibionics2.officialLifetime)
        XCTAssertEqual(viewModel.sensorLifetime, 22 * Self.day)
        XCTAssertEqual(try XCTUnwrap(viewModel.sensorAge), 2 * Self.day, accuracy: 1)
        XCTAssertEqual(
            row("settings.status.lifetime", in: viewModel.statusRows)?.value,
            .text("22 days")
        )
        XCTAssertEqual(
            row("settings.status.age", in: viewModel.statusRows)?.value,
            .text("2 days")
        )
        let sessionStartValue = row("settings.status.sessionStart", in: viewModel.statusRows)?.value
        XCTAssertNotEqual(sessionStartValue, .unknown)

        // The same lifetime is chosen per variant rather than hard-coded.
        let eu = makeViewModel(makeManager(variant: .eu))
        XCTAssertEqual(eu.sensorLifetime, SibionicsVariant.eu.officialLifetime)
        XCTAssertEqual(eu.sensorLifetime, 14 * Self.day)
        XCTAssertEqual(
            row("settings.status.lifetime", in: eu.statusRows)?.value,
            .text("14 days")
        )

        // An unverified start is a pairing-time guess: no age, no date, but the
        // lifetime is still the variant's official value (R67).
        let unverified = makeViewModel(makeManager(
            variant: .sibionics2,
            sessionStart: verifiedStart,
            sessionStartVerified: false
        ))
        XCTAssertNil(unverified.sensorAge)
        XCTAssertEqual(
            row("settings.status.age", in: unverified.statusRows)?.value,
            .unknown
        )
        XCTAssertEqual(
            row("settings.status.sessionStart", in: unverified.statusRows)?.value,
            .unknown
        )
        XCTAssertEqual(
            unverified.statusRows.first { $0.id == "settings.status.age" }?.value.displayText,
            "Unknown"
        )
        XCTAssertEqual(
            row("settings.status.lifetime", in: unverified.statusRows)?.value,
            .text("22 days")
        )
    }

    // MARK: - Battery

    func testBatteryIsUnavailableBeforeFirstReading() throws {
        // v1 never reads the standard Battery Level service. A stored reading
        // must not be turned into a plausible-looking percentage (R66).
        let at = clock.date.addingTimeInterval(-60)
        let manager = makeManager(lastReading: (120, at))
        let viewModel = makeViewModel(manager)
        viewModel.refresh()

        XCTAssertEqual(viewModel.batteryValue, .unavailable)

        let battery = try XCTUnwrap(
            row("settings.status.battery", in: viewModel.statusRows)
        )
        XCTAssertEqual(battery.value, .unavailable)
        XCTAssertEqual(battery.value.displayText, "Not available")
        XCTAssertFalse(battery.value.displayText.contains("%"))
        XCTAssertFalse(battery.title.contains("%"))
    }

    // MARK: - Diagnostics

    func testDiagnosticsRingBufferKeepsLastTwoHundredLines() {
        let manager = makeManager()
        SibionicsLogger.clear()
        for index in 1 ... 249 {
            SibionicsLogger.info("diagnostic line \(index)")
        }
        SibionicsLogger.info(
            "serial-check \(serial) address-check AA:BB:CC:DD:EE:FF"
        )

        let viewModel = makeViewModel(manager)
        viewModel.refresh()

        XCTAssertEqual(viewModel.diagnosticsLines.count, 200)
        XCTAssertEqual(SibionicsSettingsViewModel.diagnosticsLineLimit, 200)
        XCTAssertTrue(viewModel.diagnosticsLines.first?.contains("diagnostic line 51") == true)
        XCTAssertFalse(viewModel.diagnosticsLines.contains { $0.contains("diagnostic line 50") })
        XCTAssertTrue(viewModel.diagnosticsLines.last?.contains("serial-check") == true)

        let shared = viewModel.diagnosticsText
        XCTAssertEqual(shared, viewModel.diagnosticsLines.joined(separator: "\n"))
        XCTAssertFalse(shared.contains(serial))
        XCTAssertFalse(shared.contains("AA:BB:CC:DD:EE:FF"))
        XCTAssertTrue(shared.contains(SibionicsLogger.identifier(serial)))
        XCTAssertTrue(shared.contains(SibionicsLogger.identifier("AA:BB:CC:DD:EE:FF")))
    }

    // MARK: - Reset

    func testResetActionHiddenUnlessEnabled() throws {
        let start = clock.date.addingTimeInterval(-20 * Self.day)
        let lastReset = clock.date.addingTimeInterval(-60 * 60)
        let enabled = makeViewModel(makeManager(
            variant: .sibionics2,
            autoResetDays: SibionicsResetPolicy.enabledDays,
            sessionStart: start,
            sessionStartVerified: true,
            lastResetAt: lastReset,
            lastResetResult: SibionicsCGMManager.resetResultSent
        ))

        let action = try XCTUnwrap(enabled.resetAction)
        let explanation = action.explanation.lowercased()
        XCTAssertTrue(explanation.contains("vendor app"))
        XCTAssertTrue(explanation.contains("unofficial"))
        XCTAssertEqual(action.confirmationTitle, "Reset the sensor?")
        XCTAssertTrue(action.lastResetText?.contains("Sent") == true)

        // Only SIBIONICS2 has a reset path, even if a forged persisted setting
        // says 22 days.
        XCTAssertNil(makeViewModel(makeManager(
            variant: .eu,
            autoResetDays: SibionicsResetPolicy.enabledDays,
            sessionStart: start,
            sessionStartVerified: true
        )).resetAction)

        // SIBIONICS2 with the policy disabled has no reset action.
        XCTAssertNil(makeViewModel(makeManager(
            variant: .sibionics2,
            autoResetDays: SibionicsResetPolicy.disabledDays,
            sessionStart: start,
            sessionStartVerified: true
        )).resetAction)

        // No sensor, no settings.
        XCTAssertNil(makeViewModel(nil).resetAction)
    }

    /// The automatic reset is off for a fresh SIBIONICS2 sensor and is only
    /// enabled by an explicit, persisted choice from this screen.
    func testAutomaticResetDefaultsOffAndNeedsAToggle() throws {
        let start = clock.date.addingTimeInterval(-Self.day)
        let stress = makeViewModel(makeManager(
            variant: .sibionics2,
            sessionStart: start,
            sessionStartVerified: true
        ))

        XCTAssertTrue(stress.isResetSettingsVisible)
        XCTAssertFalse(stress.isAutomaticResetEnabled)
        XCTAssertNil(stress.resetAction, "no manual reset while the policy is off")
        XCTAssertEqual(
            stress.manager?.currentState.autoResetDays,
            SibionicsResetPolicy.disabledDays
        )

        stress.setAutomaticResetEnabled(true)
        XCTAssertTrue(stress.isAutomaticResetEnabled)
        XCTAssertEqual(
            stress.manager?.currentState.autoResetDays,
            SibionicsResetPolicy.enabledDays
        )
        XCTAssertNotNil(stress.resetAction)

        let relaunched = makeViewModel(stress.manager)
        XCTAssertTrue(relaunched.isAutomaticResetEnabled, "the choice is persisted in the state")

        stress.setAutomaticResetEnabled(false)
        XCTAssertFalse(stress.isAutomaticResetEnabled)
        XCTAssertEqual(
            stress.manager?.currentState.autoResetDays,
            SibionicsResetPolicy.disabledDays
        )
        XCTAssertNil(stress.resetAction)

        // Only SIBIONICS2 has the controls; a forged enable cannot appear on
        // another variant.
        let eu = makeViewModel(makeManager(variant: .eu))
        XCTAssertFalse(eu.isResetSettingsVisible)
        eu.setAutomaticResetEnabled(true)
        XCTAssertFalse(eu.isAutomaticResetEnabled)
        XCTAssertEqual(eu.manager?.currentState.autoResetDays, SibionicsResetPolicy.disabledDays)
    }

    // MARK: - Delete CGM

    /// The host app has no delete button for a plugin CGM, so the settings
    /// screen always offers one for a paired manager. The copy must say what
    /// actually happens: the app drops the sensor and stops Bluetooth, and the
    /// sensor itself is not reset.
    func testDeleteActionExistsForPairedManagerAndNeedsConfirmation() throws {
        let viewModel = makeViewModel(makeManager())

        let action = try XCTUnwrap(viewModel.deleteAction)
        XCTAssertEqual(action.buttonTitle, "Delete CGM")
        XCTAssertEqual(action.confirmationTitle, "Delete this sensor?")
        let explanation = action.explanation.lowercased()
        XCTAssertTrue(explanation.contains("bluetooth"))
        XCTAssertTrue(explanation.contains("not reset"))
        XCTAssertTrue(viewModel.canDelete)
        XCTAssertFalse(viewModel.isDeleting)
        XCTAssertFalse(viewModel.didDelete)

        // No sensor, no removal row.
        XCTAssertNil(makeViewModel(nil).deleteAction)
        XCTAssertFalse(makeViewModel(nil).canDelete)
    }

    /// Deleting goes through the manager's own path exactly once: the fake
    /// transport records the stop, and no real BLE is involved. A second call
    /// after the first completed is ignored.
    func testDeleteCallsManagerDeleteExactlyOnce() async throws {
        let transport = FakeTransport()
        let viewModel = makeViewModel(makeManager(transport: transport))

        XCTAssertEqual(transport.stopCount, 0)

        await viewModel.performDelete()

        XCTAssertEqual(transport.stopCount, 1)
        XCTAssertFalse(viewModel.isDeleting)
        XCTAssertTrue(viewModel.didDelete)
        XCTAssertNil(viewModel.deleteAction, "the row disappears once the sensor is deleted")
        XCTAssertFalse(viewModel.isSearching)
        XCTAssertTrue(viewModel.discoveredSensors.isEmpty)

        await viewModel.performDelete()
        XCTAssertEqual(transport.stopCount, 1, "delete is not repeated")
    }

    // MARK: - Sensitivity

    func testSensitivityEditorBoundsAndSource() throws {
        let derived = SibionicsSensitivity.sensitivityFor(
            shortCode: "ABCD9021",
            variant: .eu
        )
        let manager = makeManager(variant: .eu, sensitivity: derived)
        let viewModel = makeViewModel(manager)

        let editor = try XCTUnwrap(viewModel.sensitivityEditor)
        XCTAssertEqual(editor.currentValue, derived)
        XCTAssertEqual(editor.minimum, 0.80)
        XCTAssertEqual(editor.maximum, 2.50)
        XCTAssertEqual(editor.step, 0.01)
        XCTAssertEqual(editor.source, .variantDefault)
        XCTAssertEqual(editor.sourceText, "Model default — no sensor code was read")
        XCTAssertEqual(
            row("settings.sensitivity.value", in: viewModel.sensitivityRows)?.value,
            .text("1.580")
        )

        // The editor cannot hold a value the manager would reject.
        viewModel.setSensitivityDraft(0.10)
        XCTAssertEqual(viewModel.sensitivityDraft, 0.80)
        viewModel.setSensitivityDraft(9.00)
        XCTAssertEqual(viewModel.sensitivityDraft, 2.50)
        viewModel.setSensitivityDraft(1.50)
        XCTAssertEqual(viewModel.sensitivityDraft, 1.50, accuracy: 1e-4)

        viewModel.applySensitivityDraft()
        XCTAssertEqual(manager.currentState.sensitivity, 1.50, accuracy: 1e-4)
        XCTAssertEqual(manager.currentState.sensitivitySource, .manual)

        let updated = try XCTUnwrap(viewModel.sensitivityEditor)
        XCTAssertEqual(updated.currentValue, 1.50, accuracy: 1e-4)
        XCTAssertEqual(updated.source, .manual)
        XCTAssertEqual(updated.sourceText, "Set manually")
        XCTAssertEqual(
            row("settings.sensitivity.value", in: viewModel.sensitivityRows)?.value,
            .text("1.500")
        )
    }

    // MARK: - Identity hygiene and the UI bundle

    func testSettingsShowsSerialButDiagnosticsHashIt() throws {
        let viewModel = makeViewModel(makeManager(
            variant: .sibionics2,
            autoResetDays: SibionicsResetPolicy.enabledDays,
            sessionStart: clock.date.addingTimeInterval(-Self.day),
            sessionStartVerified: true
        ))

        let serialRow = try XCTUnwrap(row("settings.sensor.serial", in: viewModel.sensorRows))
        XCTAssertEqual(serialRow.value, .text(serial))
        XCTAssertEqual(serialRow.title, "Sensor serial")

        // The BLE address is never shown, not even to the owner.
        XCTAssertFalse(allText(in: viewModel).contains("AA:BB:CC:DD:EE:FF"))

        // Diagnostics and the share text keep the hashed identifier only.
        SibionicsLogger.clear()
        SibionicsLogger.info("reading for \(serial) at AA:BB:CC:DD:EE:FF")
        let diagnostics = viewModel.diagnosticsText
        XCTAssertFalse(diagnostics.contains(serial))
        XCTAssertFalse(diagnostics.contains("AA:BB:CC:DD:EE:FF"))
        XCTAssertTrue(diagnostics.contains(SibionicsLogger.identifier(serial)))
    }

    func testUIStringsResolveFromTheUIFrameworkBundle() {
        XCTAssertNotEqual(SibionicsUILocalized.bundle, Bundle.main)
        XCTAssertEqual(
            SibionicsUILocalized.string("settings.sensor.model", fallback: "missing resource"),
            "Model"
        )
        XCTAssertNotEqual(
            SibionicsUILocalized.string("settings.unavailable", fallback: "missing resource"),
            "missing resource"
        )
    }
}
