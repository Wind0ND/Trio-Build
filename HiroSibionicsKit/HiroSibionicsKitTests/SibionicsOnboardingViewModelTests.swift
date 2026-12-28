import Foundation
import LoopKit
import XCTest
@testable import HiroSibionicsKit
@testable import HiroSibionicsKitUI

/// The onboarding half of the shared settings view model: variant choice, QR
/// intake, identity review, pairing, warm-up/restore activity and the one-time
/// upgrade notice.
///
/// The view model drives the real manager: every test builds a
/// `SibionicsCGMManager` over a fake transport, so no CoreBluetooth and no
/// wall-clock waits are involved. Every serial and code below is synthetic.
@MainActor
final class SibionicsOnboardingViewModelTests: XCTestCase {
    private let validQR = "\u{1D}0106972831641476112601011727010110LT4TEST0001\u{1D}21P1234567890ABCD1"
    private let foreignGS1QR = "\u{1D}0100012345600012\u{1D}10ABC1234\u{1D}21SERIAL123456"

    private final class MemoryStore: SibionicsOnboardingStore {
        var selectedVariant: SibionicsVariant?
    }

    private final class Clock {
        var date = Date(timeIntervalSince1970: 1_700_000_000)
    }

    private let clock = Clock()

    private final class FakeTransport: SibionicsTransporting {
        var onEvent: (SibionicsTransportEvent) -> Void = { _ in }
        private(set) var connectDelays: [TimeInterval] = []

        func send(_: SibionicsSessionAction) {}
        func connect(after delay: TimeInterval) { connectDelays.append(delay) }
        func stop() {}
    }

    /// Discovery is the one part of pairing that needs a radio, so the view
    /// model is always driven through this list here.
    private final class FakeScanner: SibionicsScanning {
        var onUpdate: (([SibionicsDiscoveredSensor]) -> Void)?
        private(set) var startCount = 0
        private(set) var stopCount = 0

        func start() { startCount += 1 }
        func stop() { stopCount += 1 }

        func push(_ sensors: [SibionicsDiscoveredSensor]) {
            onUpdate?(sensors)
        }
    }

    private var journalDirectories: [URL] = []

    override func tearDown() {
        for directory in journalDirectories {
            try? FileManager.default.removeItem(at: directory)
        }
        journalDirectories.removeAll()
        super.tearDown()
    }

    // MARK: - Fixtures

    private func identity(variant: SibionicsVariant = .eu) -> SibionicsIdentity {
        SibionicsIdentity(
            serial: "SN000000000020",
            batch: "B020",
            shortCode: "ABCD9020",
            probeCode: nil,
            variant: variant
        )
    }

    private func makeManager(
        lastIndex: Int? = nil,
        variant: SibionicsVariant = .eu,
        migratedFromLegacy: Bool = false,
        sessionStart: Date? = nil
    ) -> SibionicsCGMManager {
        let state = SibionicsState(
            identity: identity(variant: variant),
            protocolMode: .unknown,
            sensitivity: 1.27,
            sessionStart: sessionStart,
            sessionStartVerified: sessionStart != nil,
            lastIndex: lastIndex,
            migratedFromLegacy: migratedFromLegacy ? true : nil
        )
        return makeManager(state: state)
    }

    private func makeManager(state: SibionicsState) -> SibionicsCGMManager {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("sibionics-onboarding-\(UUID().uuidString)", isDirectory: true)
        journalDirectories.append(directory)
        return SibionicsCGMManager(
            state: state,
            transport: FakeTransport(),
            journalDirectory: directory,
            now: { [clock] in clock.date }
        )
    }

    private func makeViewModel(
        store: SibionicsOnboardingStore,
        scanner: SibionicsScanning? = nil
    ) -> SibionicsSettingsViewModel {
        SibionicsSettingsViewModel(
            store: store,
            now: { [clock] in clock.date },
            makeManager: { [self] identity, sensitivity in
                let directory = FileManager.default.temporaryDirectory
                    .appendingPathComponent("sibionics-onboarding-\(UUID().uuidString)", isDirectory: true)
                journalDirectories.append(directory)
                return SibionicsCGMManager(
                    identity: identity,
                    sensitivity: sensitivity,
                    transport: FakeTransport(),
                    journalDirectory: directory,
                    now: { [clock] in clock.date }
                )
            },
            scanner: scanner
        )
    }

    private func v120Handshake(_ opcode: UInt8) -> Data {
        var plaintext: [UInt8] = [0x04, opcode, 0x00, 0x00, 0x00]
        plaintext[4] = SibionicsKeys.checksum(Array(plaintext[0 ..< 4]))
        return Data(SibionicsKeys.encrypt(plaintext))
    }

    private func driveToStreaming(_ transport: FakeTransport) {
        transport.onEvent(.connected)
        transport.onEvent(.servicesResolved)
        transport.onEvent(.addressResolved([0x02, 0x11, 0x22, 0x33, 0x44, 0x55]))
        transport.onEvent(.notification(
            SibionicsTransportCharacteristic.notifyFF31,
            v120Handshake(0x01)
        ))
        transport.onEvent(.notification(
            SibionicsTransportCharacteristic.notifyFF31,
            v120Handshake(0x08)
        ))
    }

    func testActivationDefaultsToAttachAndUnsupportedModelCannotBeSelected() {
        let viewModel = makeViewModel(store: MemoryStore())
        XCTAssertFalse(viewModel.activateNewSensor)
        viewModel.selectVariant(.gs3)
        XCTAssertNotEqual(viewModel.selectedVariant, .gs3)
    }

    // MARK: - Variant choice

    func testVariantSelectionPersistsBeforePairing() {
        let store = MemoryStore()
        let viewModel = makeViewModel(store: store)

        viewModel.selectVariant(.chinese)

        // The choice is written before any sensor identity exists, so leaving
        // and re-entering setup does not forget it.
        XCTAssertEqual(store.selectedVariant, .chinese)
        XCTAssertEqual(viewModel.selectedVariant, .chinese)

        let reopened = makeViewModel(store: store)
        XCTAssertEqual(reopened.selectedVariant, .chinese)

        reopened.beginScanning()
        XCTAssertTrue(reopened.submitQR(validQR))
        guard case let .review(identity) = reopened.step else {
            return XCTFail("a valid QR must advance to identity review")
        }
        XCTAssertEqual(identity.variant, .chinese)

        reopened.confirmExperimentalVariant()
        XCTAssertTrue(reopened.pair())
        XCTAssertEqual(reopened.manager?.currentState.variant, .chinese)
        XCTAssertEqual(reopened.manager?.currentState.identity, identity)
    }

    // MARK: - QR intake

    func testInvalidQRShowsErrorAndStaysOnScanner() {
        let viewModel = makeViewModel(store: MemoryStore())
        viewModel.selectVariant(.eu)
        viewModel.beginScanning()
        XCTAssertEqual(viewModel.step, .scanQR)

        XCTAssertFalse(viewModel.submitQR("not a sensor code"))
        XCTAssertEqual(viewModel.step, .scanQR)
        XCTAssertNil(viewModel.identity)
        XCTAssertNil(viewModel.manager)
        XCTAssertEqual(
            viewModel.errorMessage,
            String(
                localized: "That code is not a SiBionics sensor code. Scan the data-matrix label on the sensor package.",
                comment: "Onboarding error: the scanned text is not a sensor code at all"
            )
        )

        // A well-formed GS1 label for a different product never advances with a
        // partial identity either, and says why.
        XCTAssertFalse(viewModel.submitQR(foreignGS1QR))
        XCTAssertEqual(viewModel.step, .scanQR)
        XCTAssertNil(viewModel.identity)
        XCTAssertEqual(
            viewModel.errorMessage,
            String(
                localized: "This is a GS1 label, but not a SiBionics sensor code. Check that you scanned the sensor's own label.",
                comment: "Onboarding error: a GS1 label from another product"
            )
        )

        // The scanner works on a fresh code after a rejected one.
        XCTAssertTrue(viewModel.submitQR(validQR))
        guard case .review = viewModel.step else {
            return XCTFail("a valid QR must advance to identity review")
        }
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertNotNil(viewModel.identity)
    }

    /// Pairing must not depend on the camera: the label's code or its serial can
    /// be typed, and it lands on the same review/pair path as a scan.
    func testTypedPayloadPairsWithoutCamera() {
        let viewModel = makeViewModel(store: MemoryStore())
        viewModel.selectVariant(.eu)
        viewModel.beginScanning()

        // The typed path still rejects a string that is not a code or a serial.
        XCTAssertFalse(viewModel.submitManualEntry("not a sensor code"))
        XCTAssertFalse(viewModel.submitManualEntry("NOTASENSORCODE"))
        XCTAssertEqual(viewModel.step, .scanQR)
        XCTAssertNil(viewModel.identity)

        // The full GS1 payload, pasted rather than scanned.
        XCTAssertTrue(viewModel.submitManualEntry(validQR))
        guard case let .review(identity) = viewModel.step else {
            return XCTFail("a typed GS1 code must advance to identity review")
        }
        XCTAssertEqual(identity.variant, .eu)
        XCTAssertNil(viewModel.errorMessage)

        // Pairing from the typed entry needs no scanner and no camera.
        viewModel.confirmExperimentalVariant()
        XCTAssertTrue(viewModel.pair())
        XCTAssertNotNil(viewModel.manager)

        let serialEntry = makeViewModel(store: MemoryStore())
        serialEntry.selectVariant(.eu)
        serialEntry.beginScanning()

        // A GS1 serial is refused with a scan prompt: its label window is
        // assembled from the whole element string, so the kit cannot derive it
        // from the serial without risking a different sensitivity.
        XCTAssertFalse(serialEntry.submitManualEntry("P1234567890ABCD1"))
        XCTAssertEqual(serialEntry.step, .scanQR)
        XCTAssertNil(serialEntry.identity)
        XCTAssertEqual(
            serialEntry.errorMessage,
            SibionicsUILocalized.string(
                "onboarding.error.scanLabelInstead",
                fallback: "A typed serial cannot reproduce the sensor code printed on the label, so it could pair the sensor with the wrong sensitivity. Scan the label, or paste the full code from it."
            )
        )

        // An all-digit value is a serial the scan accepts, so it gets the scan
        // prompt too, not "not a sensor code".
        XCTAssertFalse(serialEntry.submitManualEntry("1234567890123456"))
        XCTAssertEqual(
            serialEntry.errorMessage,
            SibionicsUILocalized.string(
                "onboarding.error.scanLabelInstead",
                fallback: "A typed serial cannot reproduce the sensor code printed on the label, so it could pair the sensor with the wrong sensitivity. Scan the label, or paste the full code from it."
            )
        )

        // The SIBIONICS2 calibration serial is the one shape a scan derives from
        // the serial alone, so it still pairs without a camera.
        let sibionics2Entry = makeViewModel(store: MemoryStore(), scanner: FakeScanner())
        sibionics2Entry.selectVariant(.sibionics2)
        sibionics2Entry.beginScanning()
        XCTAssertTrue(sibionics2Entry.submitManualEntry("P1234567890ABCD1"))
        guard case let .review(bare) = sibionics2Entry.step else {
            return XCTFail("a typed SIBIONICS2 serial must advance to identity review")
        }
        XCTAssertEqual(bare.serial, "4567890ABCD")
        XCTAssertEqual(bare.shortCode, "4567890A")
        XCTAssertEqual(bare.variant, .sibionics2)

        sibionics2Entry.confirmExperimentalVariant()
        XCTAssertFalse(sibionics2Entry.pair())
        XCTAssertNil(sibionics2Entry.manager)
        XCTAssertEqual(sibionics2Entry.step, .findDevice)
        XCTAssertTrue(sibionics2Entry.select(discovered: discovered(name: "P123TEST0001")))
        XCTAssertEqual(sibionics2Entry.identity, bare, "BLE selection must not replace label calibration")
        XCTAssertTrue(sibionics2Entry.pair())
        XCTAssertNotNil(sibionics2Entry.manager)
        XCTAssertEqual(sibionics2Entry.manager?.currentState.identity.serial, "4567890ABCD")
    }

    func testSibionics2LabelRequiresExplicitBLEChoiceWithoutReplacingCalibration() {
        let scanner = FakeScanner()
        let viewModel = makeViewModel(store: MemoryStore(), scanner: scanner)
        viewModel.selectVariant(.sibionics2)
        viewModel.beginScanning()
        XCTAssertTrue(viewModel.submitQR(validQR))
        let label = viewModel.identity
        viewModel.activateNewSensor = true
        viewModel.confirmExperimentalVariant()
        XCTAssertFalse(viewModel.pair())
        XCTAssertNil(viewModel.manager, "No manager/transport may be created for an unbound label")
        XCTAssertEqual(viewModel.step, .findDevice)
        XCTAssertEqual(scanner.startCount, 1)
        let chosen = discovered(name: "P123TEST0001")
        XCTAssertTrue(viewModel.select(discovered: chosen))
        XCTAssertEqual(viewModel.selectedPeripheralIdentifier, chosen.id)
        XCTAssertEqual(viewModel.identity, label)
        XCTAssertTrue(viewModel.pair())
        XCTAssertEqual(viewModel.manager?.currentState.identity, label)
    }

    // MARK: - BLE discovery

    /// A full GS1 label whose short code decodes: pairing it must not claim a
    /// sensitivity fallback.
    private let decodableQR =
        "\u{1D}0106972831641476112601011727010110LT4TEST0001\u{1D}21P123456781234AA1"

    private func discovered(name: String?, rssi: Int = -50) -> SibionicsDiscoveredSensor {
        SibionicsDiscoveredSensor(id: UUID(), name: name, rssi: rssi)
    }

    private func search(store: SibionicsOnboardingStore = MemoryStore(),
                        scanner: FakeScanner,
                        variant: SibionicsVariant = .eu) -> SibionicsSettingsViewModel {
        let viewModel = makeViewModel(store: store, scanner: scanner)
        viewModel.selectVariant(variant)
        viewModel.beginScanning()
        viewModel.startSearch()
        return viewModel
    }

    func testDiscoverySelectionReviewsTheDerivedIdentity() {
        let scanner = FakeScanner()
        let viewModel = search(scanner: scanner, variant: .eu)

        XCTAssertEqual(viewModel.step, .findDevice)
        XCTAssertTrue(viewModel.isSearching)
        XCTAssertEqual(scanner.startCount, 1)

        let sensor = discovered(name: "7010N9NY80Z", rssi: -42)
        scanner.push([sensor])
        XCTAssertEqual(viewModel.discoveredSensors, [sensor])

        XCTAssertTrue(viewModel.select(discovered: sensor))
        guard case let .review(identity) = viewModel.step else {
            return XCTFail("selecting a named advertiser must advance to identity review")
        }
        XCTAssertEqual(identity.serial, "7010N9NY80Z")
        XCTAssertEqual(identity.shortCode, "7010N9NY")
        XCTAssertEqual(identity.variant, .eu)
        XCTAssertNil(identity.probeCode)
        XCTAssertNil(viewModel.errorMessage)
        // Discovery stops as soon as a sensor is accepted.
        XCTAssertFalse(viewModel.isSearching)
        XCTAssertEqual(scanner.stopCount, 1)
    }

    func testNamelessSensorCannotBeSelected() {
        let scanner = FakeScanner()
        let viewModel = search(scanner: scanner, variant: .eu)

        let sensor = discovered(name: nil)
        scanner.push([sensor])
        XCTAssertEqual(viewModel.discoveredSensors, [sensor])

        XCTAssertFalse(viewModel.select(discovered: sensor))
        XCTAssertEqual(viewModel.step, .findDevice)
        XCTAssertNil(viewModel.identity)
        XCTAssertEqual(
            viewModel.errorMessage,
            SibionicsUILocalized.string(
                "onboarding.findDevice.error.noName",
                fallback: "This nearby device does not advertise a sensor name, so it cannot be identified. Scan the label instead."
            )
        )
        // The list and the radio stay usable after the refusal.
        XCTAssertTrue(viewModel.isSearching)
        XCTAssertEqual(scanner.stopCount, 0)
        XCTAssertEqual(viewModel.discoveredSensors, [sensor])
    }

    func testUndecodableShortCodeWarnsAboutTheSensitivityFallback() {
        let scanner = FakeScanner()
        let viewModel = search(scanner: scanner, variant: .eu)

        // "LT4TEST0001" is an advertisement-shaped name whose eight-character
        // short code ("0001LT4T") carries no sensitivity token, so pairing falls
        // back to the model default.
        let sensor = discovered(name: "LT4TEST0001")
        scanner.push([sensor])
        XCTAssertTrue(viewModel.select(discovered: sensor))

        XCTAssertEqual(
            viewModel.pairingWarnings,
            [SibionicsUILocalized.string(
                "onboarding.review.sensitivityFallback",
                fallback: "No short code for this sensor could be read, so its sensitivity is the model default and accuracy may be lower. Scanning the label fixes this."
            )]
        )
    }

    func testSibionics2WithoutAProbeCodeWarns() {
        let scanner = FakeScanner()
        let viewModel = search(scanner: scanner, variant: .sibionics2)

        // This name's short code decodes (ABCD1234), so the only missing fact is
        // the probe code, which a BLE name can never carry.
        let sensor = discovered(name: "ABCD1234567")
        scanner.push([sensor])
        XCTAssertTrue(viewModel.select(discovered: sensor))

        guard case let .review(identity) = viewModel.step else {
            return XCTFail("a named SIBIONICS2 advertiser must advance to review")
        }
        XCTAssertNil(identity.probeCode)
        XCTAssertTrue(SibionicsSensitivity.decodes(identity.shortCode))
        XCTAssertEqual(
            viewModel.pairingWarnings,
            [SibionicsUILocalized.string(
                "onboarding.review.probeCodeMissing",
                fallback: "This SiBionics 2 sensor was paired without its probe code, so its sensitivity is the model default and accuracy may be lower. Scanning the label fixes this."
            )]
        )
    }

    func testQRPairingWithADecodableShortCodeHasNoWarning() {
        let viewModel = makeViewModel(store: MemoryStore())
        viewModel.selectVariant(.eu)
        viewModel.beginScanning()

        XCTAssertTrue(viewModel.submitQR(decodableQR))
        guard case let .review(identity) = viewModel.step else {
            return XCTFail("the GS1 label must advance to identity review")
        }
        XCTAssertEqual(identity.shortCode, "56781234")
        XCTAssertTrue(SibionicsSensitivity.decodes(identity.shortCode))
        XCTAssertTrue(viewModel.pairingWarnings.isEmpty)
    }

    func testSearchStartAndStopAreIdempotentAndStopOnAccept() {
        let scanner = FakeScanner()
        let viewModel = makeViewModel(store: MemoryStore(), scanner: scanner)
        viewModel.selectVariant(.eu)
        viewModel.beginScanning()

        viewModel.startSearch()
        viewModel.startSearch()
        XCTAssertEqual(viewModel.step, .findDevice)
        XCTAssertEqual(scanner.startCount, 1)

        viewModel.stopSearch()
        viewModel.stopSearch()
        XCTAssertEqual(scanner.stopCount, 1)
        XCTAssertFalse(viewModel.isSearching)

        // Leaving and re-entering keeps the one scanner.
        viewModel.startSearch()
        XCTAssertEqual(scanner.startCount, 2)
        let sensor = discovered(name: "7010N9NY80Z")
        scanner.push([sensor])
        XCTAssertTrue(viewModel.select(discovered: sensor))
        XCTAssertEqual(scanner.stopCount, 2)

        // Back from the list to the label scanner also stops discovery.
        let back = FakeScanner()
        let second = search(scanner: back)
        second.returnToScanner()
        XCTAssertEqual(second.step, .scanQR)
        XCTAssertEqual(back.stopCount, 1)
        XCTAssertFalse(second.isSearching)
    }

    // MARK: - Post-pair activity

    func testRestoringStateShowsProgressNotReading() {
        let manager = makeManager(lastIndex: 120)
        manager.startUpgradeReplay()
        XCTAssertTrue(manager.isReplayingHistory)

        let viewModel = SibionicsSettingsViewModel(manager: manager, store: MemoryStore())

        XCTAssertEqual(viewModel.step, .progress)
        XCTAssertEqual(viewModel.activity, .restoringHistory(progress: 0))
        // The activity surface has no glucose value at all: while the replay
        // runs the screen shows transfer progress, not a reading.
        XCTAssertNotEqual(viewModel.activity, .ready)
        XCTAssertNil(viewModel.errorMessage)
    }

    // MARK: - Upgrade notice

    func testUpgradeNoticeIsShownOnce() {
        let store = MemoryStore()
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let manager = makeManager(
            lastIndex: 120,
            migratedFromLegacy: true,
            sessionStart: start
        )
        XCTAssertTrue(manager.needsUpgradeReplay)
        XCTAssertTrue(manager.needsUpgradeNotice)
        XCTAssertFalse(manager.isReplayingHistory)

        let viewModel = SibionicsSettingsViewModel(manager: manager, store: store)
        XCTAssertTrue(viewModel.needsUpgradeNotice)

        viewModel.acknowledgeUpgradeNotice()

        XCTAssertFalse(viewModel.needsUpgradeNotice)
        XCTAssertFalse(manager.needsUpgradeNotice)
        // A pending upgrade notice starts the replay only when one is still
        // needed.
        XCTAssertTrue(manager.isReplayingHistory)

        // The same sensor and session epoch does not repeat the notice.
        let reopenedManager = makeManager(state: manager.currentState)
        let reopened = SibionicsSettingsViewModel(manager: reopenedManager, store: store)
        XCTAssertFalse(reopened.needsUpgradeNotice)

        // A new session epoch is a new upgrade and is not suppressed by the
        // previous acknowledgement.
        var otherSessionState = manager.currentState
        otherSessionState.sessionStart = start.addingTimeInterval(10 * 60)
        otherSessionState.sessionStartVerified = true
        let otherSession = makeManager(state: otherSessionState)
        let otherViewModel = SibionicsSettingsViewModel(manager: otherSession, store: MemoryStore())
        XCTAssertTrue(otherViewModel.needsUpgradeNotice)

        // A migrated manager may have started rebuilding its journal before the
        // user opens the screen. The notice is independent of the replay.
        let replayed = makeManager(state: SibionicsState(
            identity: identity(),
            sensitivity: 1.27,
            sessionStart: start,
            sessionStartVerified: true,
            lastIndex: 120,
            migratedFromLegacy: true
        ))
        replayed.startUpgradeReplay()
        XCTAssertFalse(replayed.needsUpgradeReplay)
        XCTAssertTrue(replayed.needsUpgradeNotice)
        let afterReplay = SibionicsSettingsViewModel(manager: replayed, store: MemoryStore())
        XCTAssertTrue(afterReplay.needsUpgradeNotice)

        // A fresh pairing is not an upgrade and never shows it.
        let fresh = makeViewModel(store: MemoryStore())
        XCTAssertFalse(fresh.needsUpgradeNotice)
        fresh.selectVariant(.eu)
        fresh.beginScanning()
        XCTAssertTrue(fresh.submitQR(validQR))
        fresh.confirmExperimentalVariant()
        XCTAssertTrue(fresh.pair())
        XCTAssertFalse(fresh.needsUpgradeNotice)
    }

    // MARK: - Failure copy

    func testFailureCopyIsLocalised() {
        let start = clock.date.addingTimeInterval(-3 * 60 * 60)
        let transport = FakeTransport()
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("sibionics-onboarding-\(UUID().uuidString)", isDirectory: true)
        journalDirectories.append(directory)
        let state = SibionicsState(
            identity: identity(),
            sensitivity: 1.27,
            sessionStart: start,
            sessionStartVerified: true,
            lastIndex: 120
        )
        let manager = SibionicsCGMManager(
            state: state,
            transport: transport,
            journalDirectory: directory,
            now: { [clock] in clock.date }
        )
        driveToStreaming(transport)
        manager.startUpgradeReplay()
        XCTAssertTrue(manager.isReplayingHistory)

        // The replay's own window expires and the session publishes its raw
        // English diagnostic.
        clock.date = clock.date.addingTimeInterval(181)
        manager.tick()
        XCTAssertEqual(manager.connectionStatus, .failed(.historyTimeout))

        let viewModel = SibionicsSettingsViewModel(manager: manager, store: MemoryStore())

        guard case let .failed(failure) = viewModel.activity else {
            return XCTFail("a failed session must be a typed failure")
        }
        XCTAssertEqual(failure, .historyRestoreTimedOut)
        XCTAssertEqual(
            failure.message,
            String(
                localized: "History restore timed out. Readings resume when the sensor's stored data is available.",
                comment: "Post-pair failure: the history transfer exceeded its window"
            )
        )
        // The raw English diagnostic stays on the manager for diagnostics; the
        // view model's primary copy is its own localized string.
        XCTAssertEqual(manager.lastReplayError, SibionicsCGMManager.replayTimeoutMessage)
        XCTAssertNotEqual(failure.message, manager.lastReplayError)

        // Every manager kind maps by value, never by comparing message text.
        XCTAssertEqual(SibionicsSettingsViewModel.Failure(.historyTimeout), .historyRestoreTimedOut)
        XCTAssertEqual(SibionicsSettingsViewModel.Failure(.setupTimeout), .setupTimedOut)
        XCTAssertEqual(SibionicsSettingsViewModel.Failure(.authenticationFailed), .authenticationFailed)
    }

    // MARK: - Experimental variants

    func testExperimentalVariantRequiresExplicitConfirmation() throws {
        let variant = try XCTUnwrap(
            SibionicsVariant.allCases.first { !$0.isHardwareVerified },
            "no unverified variant left; the experimental-confirmation branch is unreachable"
        )

        let viewModel = makeViewModel(store: MemoryStore())
        viewModel.selectVariant(variant)
        XCTAssertTrue(viewModel.isExperimental)

        viewModel.beginScanning()
        XCTAssertTrue(viewModel.submitQR(validQR))

        XCTAssertFalse(viewModel.pair())
        XCTAssertNil(viewModel.manager)
        XCTAssertTrue(viewModel.showsExperimentalConfirmation)
        XCTAssertNotNil(viewModel.errorMessage)

        viewModel.confirmExperimentalVariant()
        XCTAssertTrue(viewModel.pair())
        XCTAssertNotNil(viewModel.manager)
        XCTAssertEqual(viewModel.manager?.currentState.variant, variant)
        XCTAssertFalse(viewModel.showsExperimentalConfirmation)
    }
}
