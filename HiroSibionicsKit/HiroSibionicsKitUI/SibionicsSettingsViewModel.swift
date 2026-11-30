import Combine
import Foundation
import LoopKit
import HiroSibionicsKit

/// Persisted onboarding choices: the sensor model the user picked.
///
/// It deliberately stores no sensor identity: the serial hashed into the
/// journal file and the manager's `rawState` is the only place a sensor is
/// remembered. The upgrade notice acknowledgement lives in the manager state,
/// scoped to the sensor and its session epoch, so one install cannot suppress
/// another sensor's notice.
public protocol SibionicsOnboardingStore: AnyObject {
    var selectedVariant: SibionicsVariant? { get set }
}

/// The production store. A private suite is used instead of `UserDefaults.standard`
/// so the kit never shares a domain with the host app.
public final class SibionicsOnboardingDefaultsStore: SibionicsOnboardingStore {
    private enum Key {
        static let variant = "SibionicsOnboardingVariant"
    }

    private let defaults: UserDefaults?
    private var variantCache: SibionicsVariant?

    public init(suiteName: String = "org.loopkit.HiroSibionicsKitUI") {
        defaults = UserDefaults(suiteName: suiteName)
    }

    public var selectedVariant: SibionicsVariant? {
        get {
            defaults?.string(forKey: Key.variant)
                .flatMap(SibionicsVariant.init(rawValue:))
                ?? variantCache
        }
        set {
            variantCache = newValue
            defaults?.set(newValue?.rawValue, forKey: Key.variant)
        }
    }
}

/// Drives the pairing wizard and, after Task 21, the settings screen for one
/// sensor.
///
/// The wizard is a small explicit state machine (R62): choose a model, scan the
/// GS1 QR, review the identity, pair, then show warm-up or restore progress.
/// A rejected code never leaves ``step`` as ``Step/scanQR`` and never produces
/// an identity (R62). An unverified model needs an explicit confirmation before
/// ``pair()`` (R63). A migrated state with a cursor but no journal shows the
/// calibration-drop notice once and starts the history replay from there (R64).
@MainActor
public final class SibionicsSettingsViewModel: ObservableObject {
    public typealias ManagerFactory = (SibionicsIdentity, Float) -> SibionicsCGMManager

    /// Where the wizard is. ``Step/progress`` is also the screen settings uses:
    /// the sensor exists and only its activity is worth showing.
    public enum Step: Equatable {
        case chooseVariant
        case scanQR
        /// The BLE-only pairing path: no label, so no variant detection and no
        /// probe code. The user picks a model first and selects an advertiser.
        case findDevice
        case review(SibionicsIdentity)
        case progress
    }

    /// What the paired manager is doing. There is intentionally no glucose
    /// value here: during a restore the screen shows transfer progress, not a
    /// reading (R58).
    public enum Activity: Equatable {
        case connecting
        case warmUp(endsAt: Date?)
        case restoringHistory(progress: Double?)
        case ready
        case failed(Failure)
    }

    /// A typed failure with user-facing, localized copy. The manager reports a
    /// stable ``SibionicsFailure`` kind; its English diagnostic stays in the
    /// logger and is never primary UI text.
    public enum Failure: Equatable {
        case wrongVariant
        case addressUnavailable
        case historyRestoreTimedOut
        case setupTimedOut
        case authenticationFailed

        public var message: String {
            switch self {
            case .wrongVariant:
                return SibionicsUILocalized.string(
                    "onboarding.failure.wrongVariant",
                    fallback: "The sensor is not answering as the selected model. Re-run setup with the model printed on the package."
                )
            case .addressUnavailable:
                return SibionicsUILocalized.string(
                    "onboarding.failure.addressUnavailable",
                    fallback: "The sensor's Bluetooth address could not be read. Keep the sensor nearby and try again."
                )
            case .historyRestoreTimedOut:
                return SibionicsUILocalized.string(
                    "onboarding.failure.historyRestoreTimedOut",
                    fallback: "History restore timed out. Readings resume when the sensor's stored data is available."
                )
            case .setupTimedOut:
                return SibionicsUILocalized.string(
                    "onboarding.failure.setupTimedOut",
                    fallback: "Connection setup timed out. Move closer to the sensor and try again."
                )
            case .authenticationFailed:
                return SibionicsUILocalized.string(
                    "onboarding.failure.authenticationFailed",
                    fallback: "The sensor rejected the connection. Check the sensor model and try again."
                )
            }
        }

        /// Map the manager's stable kind. No message text is compared, so a
        /// wording change cannot reclassify a failure. The manager has no other
        /// kind, so every case is reachable.
        public init(_ failure: SibionicsFailure) {
            switch failure {
            case .historyTimeout: self = .historyRestoreTimedOut
            case .setupTimeout: self = .setupTimedOut
            case .authenticationFailed: self = .authenticationFailed
            }
        }
    }

    @Published public private(set) var step: Step
    @Published public private(set) var selectedVariant: SibionicsVariant
    @Published public private(set) var identity: SibionicsIdentity?
    @Published public private(set) var activity: Activity?
    @Published public private(set) var errorMessage: String?
    @Published public private(set) var isExperimentalConfirmed: Bool
    /// Set when pairing was blocked pending the experimental confirmation. The
    /// view presents a confirmation dialog from this flag.
    @Published public var showsExperimentalConfirmation = false
    /// Defaults to attach/read an existing wear. Activation is never inferred.
    @Published public var activateNewSensor = false
    @Published public private(set) var needsUpgradeNotice = false
    /// Why a manual reset did not go out. The manager's comfort gate has the
    /// last word, so a tapped reset can legitimately write nothing.
    @Published public private(set) var resetMessage: String?
    @Published public private(set) var manager: SibionicsCGMManager?
    /// The nearby FF30 advertisers, strongest first. Empty until the first
    /// report and after leaving the discovery screen.
    @Published public private(set) var discoveredSensors: [SibionicsDiscoveredSensor] = []
    /// Set while the discovery radio is on.
    @Published public private(set) var isSearching = false
    /// Set while the manager's delete is running. The row is disabled so a
    /// second tap cannot race the first.
    @Published public private(set) var isDeleting = false
    /// Set once the manager's delete returned. The host owns the removal; this
    /// only stops this screen from offering the action again.
    @Published public private(set) var didDelete = false
    /// What the BLE-only path could not learn from the label. Shown on review so
    /// a fallback sensitivity is never silent.
    @Published public private(set) var pairingWarnings: [String] = []
    /// The sensitivity editor's working value. Changing it recalculates nothing
    /// until the user confirms the change.
    @Published public private(set) var sensitivityDraft: Float
    /// Why a sensitivity change did not go through, or that it was already the
    /// current value. Nil after a successful change.
    @Published public private(set) var sensitivityMessage: String?
    /// Why the last reference change did not go through, or that it was already
    /// stored. Nil after a successful change.
    @Published public private(set) var referenceMessage: String?

    public let store: SibionicsOnboardingStore
    private let now: () -> Date
    private let makeManager: ManagerFactory
    private let usesInjectedManagerFactory: Bool
    public private(set) var selectedPeripheralIdentifier: UUID?
    private let injectedScanner: SibionicsScanning?
    private var scanner: SibionicsScanning?
    private var statusObserver: StatusObserver?

    /// - Parameters:
    ///   - manager: an existing manager for the settings screen or a migrated
    ///     setup. Nil starts a fresh pairing.
    ///   - store: persisted choices, injectable for tests.
    ///   - now: the clock the warm-up countdown uses.
    ///   - makeManager: builds the manager at pairing. Tests inject a fake
    ///     transport; production uses the CoreBluetooth transport.
    ///   - scanner: BLE discovery, injectable for tests. Nil builds the real
    ///     scanner lazily, on the first search, so constructing the view model
    ///     never starts CoreBluetooth.
    public init(
        manager: SibionicsCGMManager? = nil,
        store: SibionicsOnboardingStore = SibionicsOnboardingDefaultsStore(),
        now: @escaping () -> Date = Date.init,
        makeManager: ManagerFactory? = nil,
        scanner: SibionicsScanning? = nil
    ) {
        self.store = store
        self.now = now
        self.injectedScanner = scanner
        self.usesInjectedManagerFactory = makeManager != nil
        self.makeManager = makeManager ?? { identity, sensitivity in
            SibionicsCGMManager(identity: identity, sensitivity: sensitivity)
        }

        let variant = manager?.currentState.variant ?? store.selectedVariant ?? .eu
        self.selectedVariant = variant.isSupportedByHiro ? variant : .eu
        self.isExperimentalConfirmed = variant.isHardwareVerified
        self.step = manager == nil ? .chooseVariant : .progress
        self.manager = manager
        self.sensitivityDraft = manager?.currentState.sensitivity ?? Self.defaultSensitivity

        if manager != nil {
            observeManager()
            refresh()
        }
    }

    // MARK: - Variant choice

    /// Whether the chosen model still lacks hardware validation (R63).
    public var isExperimental: Bool {
        !selectedVariant.isHardwareVerified
    }

    /// Persist the choice immediately, before an identity exists, so leaving and
    /// re-entering setup keeps it. A changed model revokes an earlier
    /// confirmation: the confirmation is about one model, not about pairing.
    public func selectVariant(_ variant: SibionicsVariant) {
        guard variant.isSupportedByHiro else { return }
        selectedPeripheralIdentifier = nil
        activateNewSensor = false
        selectedVariant = variant
        isExperimentalConfirmed = variant.isHardwareVerified
        showsExperimentalConfirmation = false
        errorMessage = nil
        pairingWarnings = []
        store.selectedVariant = variant
    }

    public func beginScanning() {
        errorMessage = nil
        pairingWarnings = []
        step = .scanQR
    }

    public func returnToVariantSelection() {
        stopSearch()
        errorMessage = nil
        identity = nil
        discoveredSensors = []
        pairingWarnings = []
        step = .chooseVariant
    }

    // MARK: - BLE discovery

    /// Open the nearby-sensor screen and start the scan.
    ///
    /// Discovery can only offer what an FF30 advertisement carries: a name and
    /// an RSSI. The model was chosen before this screen, and the label's short
    /// code and probe code are unavailable here, so ``pairingWarnings`` explains
    /// the sensitivity fallback on review.
    public func startSearch() {
        switch step {
        case .scanQR, .findDevice: break
        case .review where selectedVariant == .sibionics2: break
        default: return
        }
        step = .findDevice
        guard !isSearching else { return }

        errorMessage = nil
        discoveredSensors = []
        isSearching = true

        let scanner = activeScanner()
        scanner.onUpdate = { [weak self] sensors in
            self?.applyDiscovered(sensors)
        }
        scanner.start()
    }

    /// Stop the radio. Idempotent, and safe to call from any screen.
    public func stopSearch() {
        guard isSearching else { return }
        isSearching = false
        scanner?.stop()
    }

    /// Back to the label scanner from the nearby-sensor screen.
    public func returnToScanner() {
        stopSearch()
        discoveredSensors = []
        pairingWarnings = []
        errorMessage = nil
        identity = nil
        step = .scanQR
    }

    /// Accept one advertiser as the sensor to review.
    ///
    /// A nameless advertiser cannot be identified: the derivation needs a name.
    /// That is not the sensor's fault, so the list stays and the error says to
    /// scan the label. An accepted sensor stops discovery before review.
    @discardableResult
    public func select(discovered sensor: SibionicsDiscoveredSensor) -> Bool {
        guard step == .findDevice else { return false }

        // Keep label-derived serial/shortCode/probeCode intact. Nearby BLE
        // selection binds only the local peripheral, not replacement calibration.
        let labelIdentity = selectedVariant == .sibionics2 ? identity : nil
        guard let identity = labelIdentity ?? SibionicsQR.identity(
            raw: "",
            variant: selectedVariant,
            bleName: sensor.name ?? ""
        ) else {
            errorMessage = SibionicsUILocalized.string(
                "onboarding.findDevice.error.noName",
                fallback: "This nearby device does not advertise a sensor name, so it cannot be identified. Scan the label instead."
            )
            return false
        }

        stopSearch()
        selectedPeripheralIdentifier = sensor.id
        accept(identity)
        return true
    }

    private func activeScanner() -> SibionicsScanning {
        if let scanner { return scanner }
        let created = injectedScanner ?? SibionicsSensorScanner()
        scanner = created
        return created
    }

    private func applyDiscovered(_ sensors: [SibionicsDiscoveredSensor]) {
        guard step == .findDevice else { return }
        discoveredSensors = sensors
    }

    /// Report a camera problem on the scanner screen. It uses the same field as
    /// a rejected code so the user sees one explanation at a time.
    public func reportScannerFailure(_ message: String) {
        guard step == .scanQR else { return }
        errorMessage = message
    }

    // MARK: - QR intake

    /// Accept a scanned or pasted GS1 payload.
    ///
    /// Only a complete SiBionics GS1 code advances the wizard: the strict parse
    /// must yield a GTIN and the identity derivation must succeed. A rejected
    /// code leaves the user on the scanner with a reason and no partial
    /// identity (R62).
    @discardableResult
    public func submitQR(_ raw: String) -> Bool {
        intake(raw, allowPlainSerial: false)
    }

    /// Accept a typed or pasted code when the camera cannot be used.
    ///
    /// The full GS1 string is handled exactly like a scanned one, and so is the
    /// one serial shape whose identity a scan derives from the serial alone (a
    /// 16-character P-form SIBIONICS2 calibration serial). Any other bare serial
    /// is refused with a scan prompt: a GS1 label's window is assembled from the
    /// whole element string, so guessing it from the serial would pair the sensor
    /// with a different short code and sensitivity. Pasting the full code still
    /// works, so pairing never depends on the camera.
    @discardableResult
    public func submitManualEntry(_ raw: String) -> Bool {
        intake(raw, allowPlainSerial: true)
    }

    private func intake(_ raw: String, allowPlainSerial: Bool) -> Bool {
        guard step == .scanQR else { return false }
        selectedPeripheralIdentifier = nil

        if let parsed = SibionicsQR.parse(raw),
           !parsed.gtin.isEmpty,
           let identity = SibionicsQR.identity(
               raw: raw,
               variant: selectedVariant,
               bleName: ""
           ) {
            accept(identity)
            return true
        }

        if allowPlainSerial,
           let identity = SibionicsQR.identity(fromSerial: raw, variant: selectedVariant) {
            accept(identity)
            return true
        }

        if allowPlainSerial, Self.looksLikeSerial(raw) {
            // A serial that the label's scan would turn into a different window
            // must never be paired silently. Ask for the label instead.
            errorMessage = SibionicsUILocalized.string(
                "onboarding.error.scanLabelInstead",
                fallback: "A typed serial cannot reproduce the sensor code printed on the label, so it could pair the sensor with the wrong sensitivity. Scan the label, or paste the full code from it."
            )
            return false
        }

        errorMessage = Self.rejectedQRMessage(for: raw)
        return false
    }

    /// Whether the text has the shape of a bare label serial, which is what the
    /// scanner's code path derives its identity from. Digits alone are included:
    /// ``SibionicsQR`` accepts an all-digit serial, so such a value must get the
    /// scan prompt rather than "not a sensor code". Used only to choose the right
    /// rejection message.
    private static func looksLikeSerial(_ raw: String) -> Bool {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return (10...20).contains(value.count)
            && value.allSatisfy { $0.isLetter || $0.isNumber }
            && !value.hasPrefix("01")
    }

    private func accept(_ identity: SibionicsIdentity) {
        self.identity = identity
        errorMessage = nil
        pairingWarnings = Self.warnings(for: identity)
        step = .review(identity)
    }

    /// The label facts a BLE-name pairing cannot supply. Both conditions mean
    /// ``SibionicsSensitivity/sensitivityFor`` falls back instead of reading this
    /// sensor's own token, so the user is told before pairing.
    private static func warnings(for identity: SibionicsIdentity) -> [String] {
        var warnings: [String] = []

        if !SibionicsSensitivity.decodes(identity.shortCode) {
            warnings.append(SibionicsUILocalized.string(
                "onboarding.review.sensitivityFallback",
                fallback: "No short code for this sensor could be read, so its sensitivity is the model default and accuracy may be lower. Scanning the label fixes this, and you can set it yourself later in Settings → Sensitivity."
            ))
        }

        if identity.variant == .sibionics2, identity.probeCode == nil {
            warnings.append(SibionicsUILocalized.string(
                "onboarding.review.probeCodeMissing",
                fallback: "This SiBionics 2 sensor was paired without its probe code, so its sensitivity is the model default and accuracy may be lower. Scanning the label fixes this, and you can set it yourself later in Settings → Sensitivity."
            ))
        }

        return warnings
    }

    private static func rejectedQRMessage(for raw: String) -> String {
        let cleaned = raw.uppercased()
            .replacingOccurrences(of: "]D2", with: "")
            .filter { $0.isLetter || $0.isNumber || $0 == "\u{1D}" }

        if cleaned.contains("0697283164") {
            return SibionicsUILocalized.string(
                "onboarding.error.qrIncomplete",
                fallback: "This SiBionics sensor code is incomplete or damaged. Scan the label again."
            )
        }
        if hasGS1Header(cleaned) {
            return SibionicsUILocalized.string(
                "onboarding.error.foreignGS1",
                fallback: "This is a GS1 label, but not a SiBionics sensor code. Check that you scanned the sensor's own label."
            )
        }
        return SibionicsUILocalized.string(
            "onboarding.error.notSensorCode",
            fallback: "That code is not a SiBionics sensor code. Scan the data-matrix label on the sensor package."
        )
    }

    private static func hasGS1Header(_ cleaned: String) -> Bool {
        var characters = Array(cleaned)
        if characters.first == "\u{1D}" {
            characters.removeFirst()
        }
        guard characters.count >= 16, characters[0] == "0", characters[1] == "1" else {
            return false
        }
        return characters[2..<16].allSatisfy { ("0"..."9").contains($0) }
    }

    // MARK: - Confirmation and pairing

    /// Accept the experimental-model warning. The caller pairs afterwards.
    public func confirmExperimentalVariant() {
        isExperimentalConfirmed = true
        showsExperimentalConfirmation = false
    }

    /// Create the manager for the reviewed identity.
    ///
    /// Returns false without a manager when the model is experimental and the
    /// user has not confirmed, or when there is no reviewed identity.
    @discardableResult
    public func pair() -> Bool {
        guard case let .review(identity) = step else { return false }

        // The QR describes calibration, not which nearby P### transmitter to
        // authenticate. Require an explicit local device choice before creating
        // a manager, opening GATT, or granting new-activation intent.
        if identity.variant == .sibionics2, selectedPeripheralIdentifier == nil {
            startSearch()
            return false
        }

        guard identity.variant.isHardwareVerified || isExperimentalConfirmed else {
            showsExperimentalConfirmation = true
            errorMessage = SibionicsUILocalized.string(
                "onboarding.error.experimentalConfirmation",
                fallback: "This sensor model is experimental. Confirm that you understand the risk before pairing."
            )
            return false
        }

        let sensitivity = SibionicsSensitivity.sensitivityFor(
            shortCode: identity.shortCode,
            variant: identity.variant,
            probeCode: identity.probeCode
        )
        guard identity.variant.isSupportedByHiro else { return false }
        let manager = usesInjectedManagerFactory
            ? makeManager(identity, sensitivity)
            : SibionicsCGMManager(
                identity: identity, sensitivity: sensitivity,
                peripheralIdentifier: selectedPeripheralIdentifier,
                activateNewSensor: activateNewSensor && identity.variant != .chinese
            )
        self.manager = manager
        self.identity = identity
        step = .progress
        activity = .connecting
        errorMessage = nil
        showsExperimentalConfirmation = false
        observeManager()
        refresh()
        return true
    }

    // MARK: - Manager activity

    /// Re-read the manager's state. The status observer calls this on every
    /// manager update; the view model also calls it when the screen appears.
    public func refresh() {
        guard let manager else {
            activity = nil
            return
        }
        refreshUpgradeNotice()

        if manager.isReplayingHistory {
            activity = .restoringHistory(progress: manager.historyReplayProgress)
            return
        }

        switch manager.connectionStatus {
        case .restoringHistory:
            activity = .restoringHistory(progress: manager.historyReplayProgress)
        case let .failed(failure):
            activity = .failed(Failure(failure))
        case .wrongVariant:
            activity = .failed(.wrongVariant)
        case .addressUnavailable:
            activity = .failed(.addressUnavailable)
        case .streaming:
            if manager.cgmManagerStatus.inSensorWarmup {
                activity = .warmUp(endsAt: warmupEnd(for: manager))
            } else {
                activity = .ready
            }
        case .idle, .scanning, .connecting, .authenticating, .syncing:
            activity = .connecting
        }

        if case .restoringHistory = activity, manager.lastReplayError != nil {
            activity = .failed(.historyRestoreTimedOut)
        }
    }

    private func warmupEnd(for manager: SibionicsCGMManager) -> Date? {
        guard let start = manager.currentState.sessionStart else { return nil }
        let end = start.addingTimeInterval(SibionicsCGMManager.warmupDuration)
        return end > now() ? end : nil
    }

    private func observeManager() {
        guard let manager, statusObserver == nil else { return }
        let observer = StatusObserver { [weak self] in
            self?.refresh()
        }
        manager.addStatusObserver(observer, queue: .main)
        statusObserver = observer
    }

    // MARK: - Upgrade notice

    /// Show the manager's calibration-drop notice. The manager persists the
    /// notice and its acknowledgement, independently of the wizard's own view
    /// model, so Home shows the highlight even if settings is never opened.
    private func refreshUpgradeNotice() {
        needsUpgradeNotice = manager?.needsUpgradeNotice ?? false
    }

    /// Acknowledge the notice and start the replay only when one is still
    /// needed. If the manager's own replay already completed, this must not
    /// clear and download the same journal again (R64).
    public func acknowledgeUpgradeNotice() {
        guard let manager else { return }
        manager.acknowledgeUpgradeNotice()
        if manager.needsUpgradeReplay {
            manager.startUpgradeReplay()
        }
        needsUpgradeNotice = manager.needsUpgradeNotice
        refresh()
    }

    private final class StatusObserver: CGMManagerStatusObserver {
        private let onChange: @MainActor () -> Void

        init(onChange: @escaping @MainActor () -> Void) {
            self.onChange = onChange
        }

        nonisolated func cgmManager(_: CGMManager, didUpdate _: CGMManagerStatus) {
            Task { @MainActor [onChange] in
                onChange()
            }
        }
    }
}

// MARK: - Settings screen

/// The settings screen's facts, all derived from the manager's persisted state
/// and the kit's own constants.
///
/// Nothing here is estimated: a field the kit cannot read is
/// ``SettingsValue/unavailable`` (battery, R66), and a start the sensor never
/// confirmed is ``SettingsValue/unknown`` rather than a date (R67). Age and
/// lifetime use the variant's **official** lifetime only; the longer expected
/// lifetime is not a number this screen may show.
public extension SibionicsSettingsViewModel {
    /// One settings value. The two absence cases are deliberate and distinct:
    /// `unavailable` means the kit has no data source at all, `unknown` means a
    /// source exists but has not produced a fact yet.
    enum SettingsValue: Equatable {
        case text(String)
        case unavailable
        case unknown

        public var displayText: String {
            switch self {
            case let .text(value):
                return value
            case .unavailable:
                return SibionicsUILocalized.string("settings.unavailable", fallback: "Not available")
            case .unknown:
                return SibionicsUILocalized.string("settings.unknown", fallback: "Unknown")
            }
        }
    }

    struct SettingsRow: Identifiable, Equatable {
        public let id: String
        public let title: String
        public let value: SettingsValue
        public let footnote: String?

        public init(id: String, title: String, value: SettingsValue, footnote: String? = nil) {
            self.id = id
            self.title = title
            self.value = value
            self.footnote = footnote
        }
    }

    /// The SIBIONICS2 maintenance reset, present only when the sensor and its
    /// policy both allow one (R68).
    struct ResetAction: Equatable {
        public let buttonTitle: String
        public let confirmationTitle: String
        /// The plain sentence the footer and the confirmation both show: this
        /// is the vendor app's own maintenance reset, and wear past the official
        /// window is unofficial.
        public let explanation: String
        /// The persisted last reset, when the manager has one.
        public let lastResetText: String?
    }

    /// Diagnostics export keeps the last 200 lines (R69).
    static let diagnosticsLineLimit = 200

    /// The vendor default, used only to seed the editor before a sensor is
    /// loaded. A paired sensor always supplies its own persisted value.
    static let defaultSensitivity: Float = 1.27

    /// The editor's granularity: the vendor's supported range is 0.80...2.50 and
    /// the label's codes resolve to two decimals.
    static let sensitivityStep: Float = 0.01

    /// The always-available destructive action at the bottom of the screen.
    /// The host app offers no delete button of its own for a plugin CGM, so
    /// this screen is where the user removes the sensor.
    struct DeleteAction: Equatable {
        public let buttonTitle: String
        public let confirmationTitle: String
        /// Plain copy for the confirmation and the section footer: it removes
        /// the sensor from the app and stops Bluetooth, and it does not reset
        /// the sensor.
        public let explanation: String
    }

    // MARK: Sensor

    var sensorRows: [SettingsRow] {
        guard let manager else { return [] }
        let state = manager.currentState
        return [
            SettingsRow(
                id: "settings.sensor.model",
                title: SibionicsUILocalized.string("settings.sensor.model", fallback: "Model"),
                value: .text(state.variant.displayName)
            ),
            SettingsRow(
                id: "settings.sensor.protocol",
                title: SibionicsUILocalized.string("settings.sensor.protocol", fallback: "Protocol"),
                value: .text(Self.protocolText(state.protocolMode))
            ),
            SettingsRow(
                id: "settings.sensor.serial",
                title: SibionicsUILocalized.string("settings.sensor.serial", fallback: "Sensor serial"),
                // The owner's own sensor: the serial is what support, warranty
                // and the applicator label need. Diagnostics and logs keep only
                // the hashed identifier (R69).
                value: .text(state.identity.serial)
            ),
            SettingsRow(
                id: "settings.sensor.shortCode",
                title: SibionicsUILocalized.string("settings.sensor.shortCode", fallback: "Short code"),
                value: .text(state.identity.shortCode)
            ),
        ]
    }

    // MARK: Status

    var statusRows: [SettingsRow] {
        guard let manager else { return [] }
        return [
            SettingsRow(
                id: "settings.status.state",
                title: SibionicsUILocalized.string("settings.status.state", fallback: "Status"),
                value: statusValue(for: manager)
            ),
            SettingsRow(
                id: "settings.status.battery",
                title: SibionicsUILocalized.string("settings.status.battery", fallback: "Battery"),
                // The kit does not read the standard Battery Level service in
                // v1: a percentage would be invented (R66).
                value: .unavailable
            ),
            SettingsRow(
                id: "settings.status.age",
                title: SibionicsUILocalized.string("settings.status.age", fallback: "Age"),
                value: sensorAge.map { .text(Self.durationText($0)) } ?? .unknown
            ),
            SettingsRow(
                id: "settings.status.lifetime",
                title: SibionicsUILocalized.string("settings.status.lifetime", fallback: "Official lifetime"),
                value: .text(Self.durationText(sensorLifetime))
            ),
            SettingsRow(
                id: "settings.status.sessionStart",
                title: SibionicsUILocalized.string("settings.status.sessionStart", fallback: "Session start"),
                value: sessionStart.map { .text(Self.dateText($0)) } ?? .unknown
            ),
            SettingsRow(
                id: "settings.status.lifeUsed",
                title: SibionicsUILocalized.string("settings.status.lifeUsed", fallback: "Lifetime used"),
                value: manager.cgmLifecycleProgress.map {
                    .text(Self.percentText($0.percentComplete))
                } ?? .unknown
            ),
        ]
    }

    /// There is no battery data source in v1 (R66).
    var batteryValue: SettingsValue { .unavailable }

    /// The age of the sensor, only from a start the sensor itself confirmed.
    var sensorAge: TimeInterval? {
        guard let start = sessionStart else { return nil }
        let age = now().timeIntervalSince(start)
        return age >= 0 ? age : nil
    }

    /// The variant's official lifetime. Zero when no sensor is loaded; the
    /// settings sections are empty in that case.
    var sensorLifetime: TimeInterval {
        manager?.currentState.variant.officialLifetime ?? 0
    }

    /// The session start only when it came from the sensor. A pairing-time
    /// guess is not a date the user may see (R67).
    var sessionStart: Date? {
        guard let manager else { return nil }
        let state = manager.currentState
        return state.sessionStartVerified ? state.sessionStart : nil
    }

    // MARK: History

    var historyRows: [SettingsRow] {
        guard let manager else { return [] }
        var rows: [SettingsRow] = []
        let state: SettingsValue
        if manager.isReplayingHistory {
            state = .text(SibionicsUILocalized.string(
                "settings.history.restoring",
                fallback: "Restoring history"
            ))
        } else if manager.lastReplayError != nil {
            state = .text(SibionicsUILocalized.string(
                "settings.history.failed",
                fallback: "History restore did not finish"
            ))
        } else {
            state = .text(SibionicsUILocalized.string("settings.history.idle", fallback: "Idle"))
        }
        rows.append(SettingsRow(
            id: "settings.history.state",
            title: SibionicsUILocalized.string("settings.history.state", fallback: "Restore"),
            value: state
        ))
        if manager.isReplayingHistory, let progress = manager.historyReplayProgress {
            rows.append(SettingsRow(
                id: "settings.history.progress",
                title: SibionicsUILocalized.string(
                    "settings.history.progress",
                    fallback: "Restore progress"
                ),
                value: .text(Self.percentText(progress))
            ))
        }
        return rows
    }

    var isReplayingHistory: Bool { manager?.isReplayingHistory ?? false }

    var historyReplayProgress: Double? { manager?.historyReplayProgress }

    var lastReplayError: String? { manager?.lastReplayError }

    /// A restore action is offered after a failed replay or for a migrated
    /// sensor whose journal is missing. The manager refuses a repeat of a
    /// completed replay.
    var canRestoreHistory: Bool {
        guard let manager else { return false }
        return !manager.isReplayingHistory
            && (manager.lastReplayError != nil || manager.needsUpgradeReplay)
    }

    func restoreHistory() {
        guard let manager, canRestoreHistory else { return }
        manager.startUpgradeReplay()
        refresh()
    }

    // MARK: Sensitivity

    /// The sensitivity editor's constants and copy. The bounds and step are the
    /// kit's, not the view's: a control cannot offer a value the manager rejects.
    struct SensitivityEditor: Equatable {
        public let currentValue: Float
        public let source: SibionicsSensitivitySource
        public let sourceText: String
        public let minimum: Float
        public let maximum: Float
        public let step: Float
        public let changeTitle: String
        public let confirmationTitle: String
        public let confirmationMessage: String
        public let applyTitle: String

        /// The value a control may hand to the manager: clamped into the vendor's
        /// supported range. The 0.01 granularity is the control's step, so an
        /// untouched editor value is applied exactly, not re-snapped.
        public func clamped(_ value: Float) -> Float {
            guard value.isFinite else { return currentValue }
            return min(max(value, minimum), maximum)
        }

        /// Three decimals, the precision the settings row shows.
        public static func formatted(_ value: Float) -> String {
            String(format: "%.3f", value)
        }
    }

    var sensitivityRows: [SettingsRow] {
        guard let manager else { return [] }
        let state = manager.currentState
        var rows = [SettingsRow(
            id: "settings.sensitivity.value",
            title: SibionicsUILocalized.string(
                "settings.sensitivity.value",
                fallback: "Sensitivity"
            ),
            value: .text(SensitivityEditor.formatted(state.sensitivity)),
            footnote: Self.sensitivitySourceText(state.sensitivitySource)
        )]
        if let observation = manager.latestObservation,
           let active = observation.activeSensitivity
        {
            rows.append(SettingsRow(
                id: "settings.sensitivity.active",
                title: SibionicsUILocalized.string(
                    "settings.sensitivity.active",
                    fallback: "Active sensitivity"
                ),
                value: .text(SensitivityEditor.formatted(active)),
                footnote: SibionicsUILocalized.string(
                    "settings.sensitivity.active.footnote",
                    fallback: "The vendor core's running estimate. This is what currently scales the sensor signal, and it drifts away from the seeded value."
                )
            ))
        }
        return rows
    }

    var sensitivityEditor: SensitivityEditor? {
        guard let manager else { return nil }
        let state = manager.currentState
        return SensitivityEditor(
            currentValue: state.sensitivity,
            source: state.sensitivitySource,
            sourceText: Self.sensitivitySourceText(state.sensitivitySource),
            minimum: SibionicsSensitivity.minSensitivity,
            maximum: SibionicsSensitivity.maxSensitivity,
            step: Self.sensitivityStep,
            changeTitle: SibionicsUILocalized.string(
                "settings.sensitivity.change",
                fallback: "Change sensitivity"
            ),
            confirmationTitle: SibionicsUILocalized.string(
                "settings.sensitivity.confirmationTitle",
                fallback: "Change sensitivity?"
            ),
            confirmationMessage: SibionicsUILocalized.string(
                "settings.sensitivity.confirmationMessage",
                fallback: "Readings are recalculated from the sensor history stored on this phone using the new value. Change it only when you know the sensor's real sensitivity: a wrong value makes every reading wrong."
            ),
            applyTitle: SibionicsUILocalized.string(
                "settings.sensitivity.apply",
                fallback: "Change sensitivity"
            )
        )
    }

    /// Three-decimal text for the editor's working value.
    var sensitivityDraftText: String {
        SensitivityEditor.formatted(sensitivityDraft)
    }

    /// Clamp the working value into the supported range. The editor never holds
    /// a value the manager would reject.
    func setSensitivityDraft(_ value: Float) {
        guard let editor = sensitivityEditor else { return }
        sensitivityDraft = editor.clamped(value)
        sensitivityMessage = nil
    }

    /// Apply the editor's value through the manager. Nothing is written until
    /// the caller has shown the confirmation.
    func applySensitivityDraft() {
        sensitivityMessage = nil
        guard let manager, let editor = sensitivityEditor else { return }
        switch manager.setSensitivity(editor.clamped(sensitivityDraft)) {
        case .updated:
            sensitivityDraft = manager.currentState.sensitivity
        case .unchanged:
            sensitivityMessage = SibionicsUILocalized.string(
                "settings.sensitivity.unchanged",
                fallback: "That is already the current sensitivity."
            )
        case .unsupported:
            sensitivityMessage = SibionicsUILocalized.string(
                "settings.sensitivity.unsupported",
                fallback: "Sensitivity must be between 0.80 and 2.50."
            )
        case .replayInProgress:
            sensitivityMessage = SibionicsUILocalized.string(
                "settings.sensitivity.replayInProgress",
                fallback: "Wait for the history restore to finish before changing sensitivity."
            )
        }
        refresh()
    }

    // MARK: References

    /// One stored reference, as the screen lists it.
    struct ReferenceEntry: Identifiable, Equatable {
        public let id: Date
        public let date: Date
        public let referenceMgdl: Float
        public let sensorMgdl: Float

        /// Whether the reference replaced the sensor's value or raised it.
        public var offsetMgdl: Float { referenceMgdl - sensorMgdl }
    }

    /// The add-reference sheet's defaults. The value is seeded from the last
    /// observed display value so the user edits a familiar number, never a
    /// blank field; it is still their input that is stored.
    struct ReferenceEditor: Equatable {
        public let suggestedDate: Date
        public let suggestedMgdl: Float
        public let minimumMgdl: Float
        public let maximumMgdl: Float
    }

    var referenceEntries: [ReferenceEntry] {
        guard let manager else { return [] }
        return manager.calibration.anchors.map { anchor in
            ReferenceEntry(
                id: anchor.date,
                date: anchor.date,
                referenceMgdl: anchor.referenceMgdl,
                sensorMgdl: anchor.sensorMgdl
            )
        }
    }

    /// True when a reference row can be offered at all.
    var canAddReference: Bool { manager != nil }

    /// The reference set's current correction at the newest anchor, already
    /// rounded for display. Nil when no reference is active.
    var referenceOffsetText: String? {
        guard let offset = manager?.calibration.baselineOffsetMgdl else { return nil }
        let format = SibionicsUILocalized.string(
            "settings.reference.offset",
            fallback: "%+.1f mg/dL"
        )
        return String(format: format, Double(offset))
    }

    var referenceEditor: ReferenceEditor? {
        guard let manager else { return nil }
        let display = manager.latestObservation?.displayMgdl
            ?? manager.currentState.lastGlucoseMgdl
            ?? 100
        return ReferenceEditor(
            suggestedDate: now(),
            suggestedMgdl: display,
            minimumMgdl: 18,
            maximumMgdl: 630
        )
    }

    /// Store one reference through the manager. The manager resolves the
    /// sensor's own display value for that minute and rebuilds the pipeline.
    func addReference(date: Date, mgdl: Float) {
        referenceMessage = nil
        guard let manager else { return }
        switch manager.addReference(at: date, mgdl: mgdl) {
        case .updated:
            referenceMessage = nil
        case .unchanged:
            referenceMessage = SibionicsUILocalized.string(
                "settings.reference.unchanged",
                fallback: "That reference is already stored."
            )
        case .noSensorValue:
            referenceMessage = SibionicsUILocalized.string(
                "settings.reference.noSensorValue",
                fallback: "No sensor reading is close enough to that time. Add the reference while a current reading is shown, or restore the sensor history first."
            )
        case .unsupportedValue:
            referenceMessage = SibionicsUILocalized.string(
                "settings.reference.unsupportedValue",
                fallback: "A reference must be between 18 and 630 mg/dL."
            )
        case .replayInProgress:
            referenceMessage = SibionicsUILocalized.string(
                "settings.reference.replayInProgress",
                fallback: "Wait for the history restore to finish before adding a reference."
            )
        }
        refresh()
    }

    func removeReference(at date: Date) {
        referenceMessage = nil
        guard let manager else { return }
        _ = manager.removeReference(at: date)
        refresh()
    }

    func clearReferences() {
        referenceMessage = nil
        guard let manager else { return }
        _ = manager.clearReferences()
        refresh()
    }

    private static func sensitivitySourceText(
        _ source: SibionicsSensitivitySource
    ) -> String {
        switch source {
        case .shortCode:
            return SibionicsUILocalized.string(
                "settings.sensitivity.source.shortCode",
                fallback: "From the sensor's short code"
            )
        case .probeCode:
            return SibionicsUILocalized.string(
                "settings.sensitivity.source.probeCode",
                fallback: "From the probe code"
            )
        case .variantDefault:
            return SibionicsUILocalized.string(
                "settings.sensitivity.source.variantDefault",
                fallback: "Model default — no sensor code was read"
            )
        case .manual:
            return SibionicsUILocalized.string(
                "settings.sensitivity.source.manual",
                fallback: "Set manually"
            )
        }
    }

    // MARK: Reset

    /// The reset row exists only for SIBIONICS2 with the policy enabled (R68).
    /// Every other variant normalizes to the disabled sentinel, but the variant
    /// check is explicit so a forged persisted day count cannot enable one.
    var resetAction: ResetAction? {
        guard let manager else { return nil }
        let state = manager.currentState
        guard state.variant == .sibionics2,
              SibionicsResetPolicy.isEnabled(state.autoResetDays)
        else { return nil }

        let explanation = SibionicsUILocalized.string(
            "settings.reset.explanation",
            fallback: "This is the same maintenance reset the vendor app performs: it restarts the sensor's wear cycle, and wearing the sensor past its official lifetime is unofficial and not supported by the manufacturer."
        )
        return ResetAction(
            buttonTitle: SibionicsUILocalized.string(
                "settings.reset.action",
                fallback: "Reset sensor now"
            ),
            confirmationTitle: SibionicsUILocalized.string(
                "settings.reset.title",
                fallback: "Reset the sensor?"
            ),
            explanation: explanation,
            lastResetText: Self.lastResetText(for: state)
        )
    }

    /// Write the reset. The manager's comfort gate decides whether the packet
    /// actually goes out.
    @discardableResult
    func performReset() -> Bool {
        resetMessage = nil
        guard let manager, resetAction != nil else { return false }
        let sent = manager.executeReset()
        refresh()
        if !sent {
            resetMessage = SibionicsUILocalized.string(
                "settings.reset.notSent",
                fallback: "The reset was not sent. The sensor must be connected with a current reading, and a recent reset blocks another one."
            )
        }
        return sent
    }

    /// Whether the reset controls exist at all: only SIBIONICS2 has a reset path.
    var isResetSettingsVisible: Bool {
        manager?.currentState.variant == .sibionics2
    }

    /// Whether the automatic maintenance reset is on. A fresh SIBIONICS2 state
    /// starts disabled, so this is false until the user turns it on.
    var isAutomaticResetEnabled: Bool {
        manager?.isAutomaticResetEnabled ?? false
    }

    /// Persist the user's choice. With the reset off nothing irreversible can
    /// happen; with it on the policy's reminder and comfort gate take over.
    func setAutomaticResetEnabled(_ enabled: Bool) {
        guard let manager, isResetSettingsVisible else { return }
        manager.setAutomaticResetEnabled(enabled)
        refresh()
    }

    /// Whether the manager wants the user reminded that the reset is due.
    var isResetReminderDue: Bool {
        manager?.isResetReminderDue ?? false
    }

    /// Move the reminder two hours out. Returns false when nothing was due.
    @discardableResult
    func postponeResetReminder() -> Bool {
        guard let manager, manager.postponeResetReminder() else { return false }
        refresh()
        return true
    }

    // MARK: Deletion

    /// Remove the sensor from the app. The host owns the manager's lifecycle;
    /// this only asks the manager to tear down and notify, and clears the
    /// discovery state this screen holds. The journal is untouched: the
    /// manager's own deletion path owns it.
    var deleteAction: DeleteAction? {
        guard manager != nil, !didDelete else { return nil }
        return DeleteAction(
            buttonTitle: SibionicsUILocalized.string(
                "settings.delete.action",
                fallback: "Delete CGM"
            ),
            confirmationTitle: SibionicsUILocalized.string(
                "settings.delete.title",
                fallback: "Delete this sensor?"
            ),
            explanation: SibionicsUILocalized.string(
                "settings.delete.explanation",
                fallback: "This removes the sensor from the app and stops its Bluetooth connection. The sensor itself is not reset and keeps running until its wear ends."
            )
        )
    }

    /// Whether the delete row is enabled. A second tap while the first delete
    /// runs is ignored.
    var canDelete: Bool { deleteAction != nil && !isDeleting }

    /// Stop discovery, drop the pairing state this screen holds, then let the
    /// manager delete exactly once.
    func performDelete() async {
        guard let manager, deleteAction != nil else { return }
        isDeleting = true
        stopSearch()
        discoveredSensors = []
        pairingWarnings = []
        errorMessage = nil
        needsUpgradeNotice = false
        activity = nil
        await manager.delete()
        isDeleting = false
        didDelete = true
    }

    // MARK: Diagnostics

    /// The last 200 log lines with the sensor serial and every Bluetooth
    /// address replaced by their hashed identifiers (R69).
    var diagnosticsLines: [String] {
        let state = manager?.currentState
        return SibionicsLogger.recentLines(limit: Self.diagnosticsLineLimit).map {
            Self.redactedLine($0, state: state)
        }
    }

    /// The copyable/shareable diagnostics text. It is the same lines the screen
    /// shows, in the same order.
    var diagnosticsText: String {
        diagnosticsLines.joined(separator: "\n")
    }

    // MARK: Formatting

    private func statusValue(for manager: SibionicsCGMManager) -> SettingsValue {
        if let highlight = manager.cgmStatusHighlight {
            return .text(highlight.localizedMessage)
        }
        return .text(Self.connectionText(manager.connectionStatus))
    }

    private static func protocolText(_ mode: SibionicsProtocolMode) -> String {
        switch mode {
        case .unknown:
            return SibionicsUILocalized.string("settings.protocol.unknown", fallback: "Not identified")
        case .chinese:
            return SibionicsUILocalized.string("settings.protocol.chinese", fallback: "Chinese")
        case .v120:
            return SibionicsUILocalized.string("settings.protocol.v120", fallback: "V120")
        }
    }

    private static func connectionText(_ status: SibionicsSessionStatus) -> String {
        switch status {
        case .idle:
            return SibionicsUILocalized.string("settings.connection.idle", fallback: "Idle")
        case .scanning:
            return SibionicsUILocalized.string(
                "settings.connection.scanning",
                fallback: "Searching for sensor"
            )
        case .connecting:
            return SibionicsUILocalized.string("settings.connection.connecting", fallback: "Connecting")
        case .authenticating:
            return SibionicsUILocalized.string(
                "settings.connection.authenticating",
                fallback: "Authenticating"
            )
        case .syncing:
            return SibionicsUILocalized.string("settings.connection.syncing", fallback: "Syncing")
        case .streaming:
            return SibionicsUILocalized.string("settings.connection.streaming", fallback: "Streaming")
        case .restoringHistory:
            return SibionicsUILocalized.string(
                "settings.connection.restoringHistory",
                fallback: "Restoring history"
            )
        case .wrongVariant:
            return SibionicsUILocalized.string(
                "settings.connection.wrongVariant",
                fallback: "Wrong sensor model"
            )
        case .addressUnavailable:
            return SibionicsUILocalized.string(
                "settings.connection.addressUnavailable",
                fallback: "Sensor address unavailable"
            )
        case let .failed(failure):
            return failure.localizedMessage
        }
    }

    private static func lastResetText(for state: SibionicsState) -> String? {
        guard let date = state.lastResetAt else { return nil }
        // Only `sent` is written today. A future value is not shown raw: the
        // screen says a reset was recorded rather than inventing a status name.
        let result = state.lastResetResult == SibionicsCGMManager.resetResultSent
            ? SibionicsUILocalized.string("settings.reset.result.sent", fallback: "Sent")
            : SibionicsUILocalized.string("settings.reset.result.recorded", fallback: "Recorded")
        let format = SibionicsUILocalized.string(
            "settings.reset.lastReset",
            fallback: "Last reset: %@"
        )
        return String(format: format, "\(dateText(date)) · \(result)")
    }

    private static func durationText(_ interval: TimeInterval) -> String {
        let days = Int(interval / (24 * 60 * 60))
        if days >= 1 {
            let format = SibionicsUILocalized.string(
                days == 1 ? "settings.duration.day" : "settings.duration.days",
                fallback: days == 1 ? "%ld day" : "%ld days"
            )
            return String(format: format, days)
        }
        let hours = Int(interval / (60 * 60))
        if hours >= 1 {
            let format = SibionicsUILocalized.string(
                hours == 1 ? "settings.duration.hour" : "settings.duration.hours",
                fallback: hours == 1 ? "%ld hour" : "%ld hours"
            )
            return String(format: format, hours)
        }
        let minutes = max(Int(interval / 60), 0)
        let format = SibionicsUILocalized.string(
            minutes == 1 ? "settings.duration.minute" : "settings.duration.minutes",
            fallback: minutes == 1 ? "%ld minute" : "%ld minutes"
        )
        return String(format: format, minutes)
    }

    private static func percentText(_ fraction: Double) -> String {
        let percent = Int((min(max(fraction, 0), 1) * 100).rounded())
        let format = SibionicsUILocalized.string("settings.percent", fallback: "%ld%%")
        return String(format: format, percent)
    }

    private static func dateText(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .shortened)
    }

    // MARK: Diagnostics redaction

    /// The address shapes a log line may carry: colon-, dash- or
    /// space-separated hex bytes.
    private static let addressPattern = try? NSRegularExpression(
        pattern: "[0-9A-Fa-f]{2}(?:[: -][0-9A-Fa-f]{2}){5}"
    )

    private static func redactedLine(_ line: String, state: SibionicsState?) -> String {
        var result = line
        if let state {
            let serial = state.identity.serial
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !serial.isEmpty {
                result = result.replacingOccurrences(
                    of: serial,
                    with: SibionicsLogger.identifier(serial),
                    options: .caseInsensitive
                )
            }
            if let address = state.address, let formatted = macText(address) {
                result = result.replacingOccurrences(
                    of: formatted,
                    with: SibionicsLogger.identifier(formatted),
                    options: .caseInsensitive
                )
            }
        }
        return redactAddresses(in: result)
    }

    private static func macText(_ bytes: [UInt8]) -> String? {
        guard bytes.count == 6 else { return nil }
        return bytes.map { String(format: "%02X", $0) }.joined(separator: ":")
    }

    private static func redactAddresses(in line: String) -> String {
        guard let pattern = addressPattern else { return line }
        let matches = pattern.matches(in: line, range: NSRange(line.startIndex..., in: line))
        var result = line
        for match in matches.reversed() {
            guard let range = Range(match.range, in: result) else { continue }
            let address = String(result[range])
            result.replaceSubrange(range, with: SibionicsLogger.identifier(address))
        }
        return result
    }
}
