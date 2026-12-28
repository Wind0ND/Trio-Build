import Combine
import CoreData
import Foundation
import LoopKit
import LoopKitUI
import MockKit
import SwiftDate
import Swinject
import UIKit

protocol APSManager {
    func heartbeat(date: Date)
    /// Mark the next loop attempt as user-initiated (e.g. force-loop button).
    /// Surfaces transient errors immediately instead of waiting for the
    /// usual dwell threshold — when the user explicitly asks for a loop,
    /// they want feedback even if the underlying error is "transient".
    func markNextLoopUserInitiated()
    /// Reports whether the bolus was enacted, failed, or may have been delivered.
    func enactBolus(amount: Double, isSMB: Bool, completion: ((BolusEnactmentResult) -> Void)?) async
    var pumpManager: PumpManagerUI? { get set }
    var bluetoothManager: BluetoothStateManager? { get }
    var pumpDisplayState: CurrentValueSubject<PumpDisplayState?, Never> { get }
    var pumpName: CurrentValueSubject<String, Never> { get }
    var isLooping: CurrentValueSubject<Bool, Never> { get }
    var lastLoopDate: Date { get }
    var lastLoopDateSubject: PassthroughSubject<Date, Never> { get }
    var bolusProgress: CurrentValueSubject<Decimal?, Never> { get }
    var pumpExpiresAtDate: CurrentValueSubject<Date?, Never> { get }
    var pumpActivatedAtDate: CurrentValueSubject<Date?, Never> { get }
    var isManualTempBasal: Bool { get }
    var isSuspended: Bool { get }
    /// Runs a determination outside the loop, after a treatment or adjustment changed what the
    /// algorithm reads. Waits for a loop in flight to finish first, since that loop determined
    /// before the change landed. Concurrent calls collapse into the one already running. Algorithm
    /// errors propagate to the caller.
    func determineBasalSync() async throws
    func beginTherapyProfileMutation() async
    func endTherapyProfileMutation() async
    func simulateDetermineBasal(
        simulatedCarbsAmount: Decimal,
        simulatedBolusAmount: Decimal,
        simulatedCarbsDate: Date?
    ) async -> Determination?
    func roundBolus(amount: Decimal) -> Decimal
    var lastError: CurrentValueSubject<Error?, Never> { get }
    func cancelBolus(_ callback: ((Bool, String) -> Void)?) async
    var iobFileDidUpdate: PassthroughSubject<Void, Never> { get }
}

extension APSManager {
    // Test/dry-run APS implementations do not dispatch pump commands.
    func beginTherapyProfileMutation() async {}
    func endTherapyProfileMutation() async {}

    /// `enactBolus(amount:isSMB:completion:)`, reporting success and the message.
    func enactBolus(amount: Double, isSMB: Bool, callback: ((Bool, String) -> Void)?) async {
        await enactBolus(amount: amount, isSMB: isSMB) { (result: BolusEnactmentResult) in
            callback?(result.isSuccess, result.message)
        }
    }
}

enum BolusEnactmentResult {
    case enacted(message: String)
    /// Nothing was delivered. `error` is the pump's error when the pump refused the bolus.
    case failed(message: String, error: Error?)
    /// The command was sent to the pump without a confirmation; the bolus may have been delivered.
    case uncertainDelivery(message: String, error: Error)

    var isSuccess: Bool {
        if case .enacted = self { return true }
        return false
    }

    var message: String {
        switch self {
        case let .enacted(message),
             let .failed(message, _),
             let .uncertainDelivery(message, _):
            return message
        }
    }

    /// The result of a bolus that threw `error`.
    static func failure(message: String, error: Error) -> BolusEnactmentResult {
        if case PumpManagerError.uncertainDelivery = error {
            return .uncertainDelivery(message: message, error: error)
        }
        if case let APSError.pumpError(pumpError) = error, case PumpManagerError.uncertainDelivery = pumpError {
            return .uncertainDelivery(message: message, error: error)
        }
        return .failed(message: message, error: error)
    }
}

/// Notified after a bolus-related failure so observing UI (e.g. the
/// treatment screen's bolus state) can clean up state. Broadcast by
/// `APSManager` from `enactBolus` / `cancelBolus` error paths.
protocol BolusFailureObserver {
    func bolusDidFail()
}

enum APSError: LocalizedError {
    case pumpError(Error)
    case invalidPumpState(message: String)
    case manualBolusInProgress
    case glucoseError(message: String)
    case apsError(message: String)
    case manualBasalTemp(message: String)

    static func forActiveBolus(_ state: PumpManagerStatus.BolusState) -> Self {
        if case let .inProgress(dose) = state, dose.automatic == false {
            return .manualBolusInProgress
        }
        return .invalidPumpState(message: "Pump delivery state changed")
    }

    var errorDescription: String? {
        switch self {
        case let .pumpError(error):
            if case PumpManagerError.uncertainDelivery = error,
               let episode = try? HiroDeliveryConfirmationWindow.shared.current(), episode.deadline > Date() {
                return String(localized: "Reconnecting and verifying pump delivery…")
            }
            return String(localized: "Pump Error (\(error.localizedDescription)).")
        case let .invalidPumpState(message):
            return String(localized: "Invalid Pump State (\(message)).")
        case .manualBolusInProgress:
            return String(localized: "The pump is delivering a manual bolus. This loop skipped automatic delivery.")
        case let .glucoseError(message):
            return String(localized: "Invalid Glucose (\(message)).")
        case let .apsError(message):
            return String(localized: "Invalid Algorithm Response (\(message)).")
        case let .manualBasalTemp(message):
            return String(localized: "Manual Temporary Basal Rate (\(message)). Looping suspended.")
        }
    }
}

// MARK: - Thread-safe loop serialization

/// Ensures only one loop runs at a time via actor isolation
struct LoopRetryLease: Sendable {
    let end: @Sendable () async -> Void
    static let none = LoopRetryLease(end: {})
}

actor LoopGuard {
    private var isRunning = false
    private var isChangingTherapy = false
    private var therapyWaiters: [CheckedContinuation<Void, Never>] = []
    private var isDeterminingStandalone = false
    private var loopWaiters: [CheckedContinuation<Void, Never>] = []
    private(set) var pendingRetryDate: Date?
    private let retrySleep: @Sendable (TimeInterval) async throws -> Void
    private let makeRetryLease: @Sendable () async -> LoopRetryLease
    private var pendingRetry: Task<Void, Never>?
    private var pendingRetryID: UUID?
    private var pendingLease: LoopRetryLease?
    private var activeRetryLease: LoopRetryLease?
    private var lastAdmittedStart: Date?
    private var lastSuccessfulCompletion: Date?
    private var retryLeaseWaiters: [CheckedContinuation<Void, Never>] = []

    init(retrySleep: @escaping @Sendable (TimeInterval) async throws -> Void = { interval in
        try await Task.sleep(nanoseconds: UInt64(max(0, interval) * 1_000_000_000))
    }, makeRetryLease: @escaping @Sendable () async -> LoopRetryLease = { .none }) {
        self.retrySleep = retrySleep
        self.makeRetryLease = makeRetryLease
    }

    deinit {
        pendingRetry?.cancel()
        retryLeaseWaiters.forEach { $0.resume() }
        loopWaiters.forEach { $0.resume() }
        therapyWaiters.forEach { $0.resume() }
        let pending = pendingLease, active = activeRetryLease
        Task { await pending?.end(); await active?.end() }
    }

    func requestStart(minInterval: TimeInterval, lastLoopDate: Date, lastLoopStartDate: Date,
                      now: Date = Date(), retry: @escaping @Sendable (UUID) -> Void, allowsRetry: Bool = true,
                      retryID: UUID? = nil) -> Bool {
        if let retryID {
            guard pendingRetryID == retryID else { return false }
            guard allowsRetry else { cancelPendingRetry(id: retryID); return false }
        }
        if !allowsRetry { cancelPendingRetry() }
        guard !isRunning, !isChangingTherapy else {
            if let retryID { cancelPendingRetry(id: retryID) }
            return false
        }
        let previousStart = max(lastLoopStartDate, lastAdmittedStart ?? .distantPast)
        let previousSuccess = max(lastLoopDate, lastSuccessfulCompletion ?? .distantPast)
        if previousSuccess > previousStart {
            let earliest = previousStart.addingTimeInterval(minInterval)
            if earliest > now {
                // A wall-clock correction can make a dispatched callback early again.
                if allowsRetry, pendingRetryDate != earliest || (retryID != nil && pendingRetry == nil) {
                    cancelPendingRetry()
                    let id = UUID()
                    pendingRetryID = id
                    pendingRetryDate = earliest
                    let sleep = retrySleep
                    let makeLease = makeRetryLease
                    let delay = earliest.timeIntervalSince(now)
                    pendingRetry = Task { [weak self] in
                        let lease = await makeLease()
                        guard await self?.installLease(lease, id: id) == true else { await lease.end(); return }
                        do { try await sleep(delay) }
                        catch { await self?.cancelPendingRetry(id: id); return }
                        await self?.fireRetry(id: id, retry: retry)
                    }
                    debug(.loop, "Loop request deferred until \(earliest)")
                    DiagnosticEventStore.shared.record(feature: "loop", stage: "request", outcome: "deferred")
                }
                return false
            }
        }
        // Transfer any waiting grant through the whole admitted loop. A competing
        // ordinary start also invalidates the old token without creating a grant gap.
        activeRetryLease = pendingLease
        pendingLease = nil
        cancelPendingRetry()
        lastAdmittedStart = now
        isRunning = true
        return true
    }

    private func installLease(_ lease: LoopRetryLease, id: UUID) -> Bool {
        guard pendingRetryID == id else { return false }
        pendingLease = lease
        resumeRetryLeaseWaiters()
        return true
    }

    func waitForPendingLease() async {
        guard pendingRetryID != nil, pendingLease == nil else { return }
        await withCheckedContinuation { retryLeaseWaiters.append($0) }
    }

    private func resumeRetryLeaseWaiters() {
        let waiters = retryLeaseWaiters
        retryLeaseWaiters.removeAll()
        waiters.forEach { $0.resume() }
    }

    func cancelPendingRetry(id: UUID? = nil) {
        if let id, pendingRetryID != id { return }
        let hadPending = pendingRetryID != nil
        let lease = pendingLease
        pendingLease = nil
        pendingRetryID = nil
        pendingRetryDate = nil
        pendingRetry?.cancel()
        pendingRetry = nil
        resumeRetryLeaseWaiters()
        if let lease { Task { await lease.end() } }
        if hadPending { DiagnosticEventStore.shared.record(feature: "loop", stage: "request", outcome: "cancelled") }
    }

    func isPendingRetry(id: UUID) -> Bool { pendingRetryID == id }

    private func fireRetry(id: UUID, retry: @Sendable (UUID) -> Void) {
        guard pendingRetryID == id else { return }
        pendingRetry = nil
        guard !isRunning else {
            cancelPendingRetry(id: id)
            return
        }
        DiagnosticEventStore.shared.record(feature: "loop", stage: "request", outcome: "retried")
        retry(id)
    }

    func finish(succeeded: Bool = false, at date: Date = Date()) {
        if succeeded { lastSuccessfulCompletion = date }
        let lease = activeRetryLease
        activeRetryLease = nil
        isRunning = false
        if let lease { Task { await lease.end() } }
        let waiters = loopWaiters
        loopWaiters.removeAll()
        waiters.forEach { $0.resume() }
        resumeTherapyWaiters()
    }

    func beginTherapyProfileMutation() async {
        while isRunning || isDeterminingStandalone || isChangingTherapy {
            await withCheckedContinuation { therapyWaiters.append($0) }
        }
        isChangingTherapy = true
    }

    func endTherapyProfileMutation() {
        isChangingTherapy = false
        resumeTherapyWaiters()
    }

    private func resumeTherapyWaiters() {
        let waiters = therapyWaiters
        therapyWaiters.removeAll()
        waiters.forEach { $0.resume() }
    }

    /// Returns once no loop is running.
    func waitForLoop() async {
        guard isRunning else { return }
        await withCheckedContinuation { loopWaiters.append($0) }
    }

    /// Claims the guard for a determination that runs outside the loop. Refuses while another one
    /// runs, since it computes the same state. `requestStart` ignores this claim: a skipped loop has a
    /// therapy cost, an overlapping determination only wastes work.
    func tryStartStandaloneDetermination() -> Bool {
        guard !isDeterminingStandalone, !isChangingTherapy else { return false }
        isDeterminingStandalone = true
        return true
    }

    func finishStandaloneDetermination() {
        isDeterminingStandalone = false
        resumeTherapyWaiters()
    }
}

/// A finite OS execution grant while an early request waits. Expiration releases the grant;
/// the deferred request still rechecks all guards if iOS later resumes the process.
@MainActor private final class LoopRetryBackgroundLease {
    private var identifier: UIBackgroundTaskIdentifier = .invalid

    init(name: String = "Loop request retry") {
        identifier = UIApplication.shared.beginBackgroundTask(withName: name) { [weak self] in
            Task { @MainActor in
                DiagnosticEventStore.shared.record(feature: "loop", stage: "execution", outcome: "expired")
                self?.end()
            }
        }
    }

    func end() {
        guard identifier != .invalid else { return }
        UIApplication.shared.endBackgroundTask(identifier)
        identifier = .invalid
    }
}

struct AutomaticDeliveryContext: Equatable {
    var mode: DosingMode
    let modeRevision: UUID
    let sourceRevision: UUID
    let pumpID: ObjectIdentifier?
    let simulatorSource: Bool
    let mockPump: Bool
    var automaticBolusAllowed = true
    var pumpSessionID: Data?
    var pumpSessionStartedAt: Date?
    var therapyRevision: UUID?

    func canResumeDeferredRequest(current: Self, refreshedAt: Date?, now: Date, deliveryIsUncertain: Bool) -> Bool {
        guard self == current, pumpID != nil, mode.automation != .off, !deliveryIsUncertain, let refreshedAt else { return false }
        let age = now.timeIntervalSince(refreshedAt)
        return age.isFinite && age >= 0 && age <= 4.5 * 60
    }

    /// Retry only a known capability transition on the same patch, mode and glucose source.
    func canRecalculateBasalOnly(current: Self) -> Bool {
        var expected = self
        expected.automaticBolusAllowed = false
        expected.mode = mode.effectiveForDevice(basalOnly: true)
        return automaticBolusAllowed && !current.automaticBolusAllowed && expected == current
    }

    func permitsDelivery(current: Self, deliverAt: Date, now: Date) -> Bool {
        self == current && pumpID != nil && mode.automation != .off &&
            (!simulatorSource || mockPump) && (0 ... 30 * 60).contains(now.timeIntervalSince(deliverAt))
    }
}

private enum AutomaticDeliveryInvalidation: LocalizedError {
    case contextChanged
    var errorDescription: String? { String(localized: "Delivery settings changed before the command was sent.") }
}

final class BaseAPSManager: APSManager, Injectable {
    private let processQueue = DispatchQueue(label: "BaseAPSManager.processQueue")
    private let therapyProfileManagerLock = NSLock()
    private var resolvedTherapyProfileManager: TherapyProfileManager?
    @Injected() private var storage: FileStorage!
    @Injected() private var pumpHistoryStorage: PumpHistoryStorage!
    @Injected() private var carbsStorage: CarbsStorage!
    @Injected() private var glucoseStorage: GlucoseStorage!
    @Injected() private var deviceDataManager: DeviceDataManager!
    @Injected() private var settingsManager: SettingsManager!
    @Injected() private var tddStorage: TDDStorage!
    @Injected() private var broadcaster: Broadcaster!
    @Injected() private var trioAlertManager: TrioAlertManager!
    @Persisted(key: "lastLoopStartDate") private var lastLoopStartDate: Date = .distantPast
    private var lastDosingMode: DosingMode?
    @SyncAccess private var therapyDeliveryRevision = UUID()
    @Persisted(key: "lastLoopDate") var lastLoopDate: Date = .distantPast {
        didSet {
            lastLoopDateSubject.send(lastLoopDate)
        }
    }

    private var openAPS: OpenAPS!

    private var lifetime = Lifetime()

    private let loopGuard = LoopGuard(makeRetryLease: {
        let lease = await LoopRetryBackgroundLease()
        return LoopRetryLease(end: { await lease.end() })
    })
    /// All reads/writes are dispatched onto `processQueue` so the bolus
    /// trigger sink, `cancelBolus`, and the `DoseProgressReporter`
    /// callback (which the pump manager already invokes on
    /// `processQueue`) all serialize through one queue
    private var bolusReporter: DoseProgressReporter?

    /// Set when the user adds a pump; the app's launch sets the pump on the device data manager.
    var pumpManager: PumpManagerUI? {
        get { deviceDataManager.pumpManager }
        set {
            deviceDataManager.pumpManager = newValue
            if newValue != nil {
                therapyProfileManager?.alertProfilesNotActivatableWithPump()
            }
        }
    }

    var bluetoothManager: BluetoothStateManager? { deviceDataManager.bluetoothManager }

    @Persisted(key: "isManualTempBasal") var isManualTempBasal: Bool = false

    @Persisted(key: "isSuspended") var isSuspended: Bool = false

    let isLooping = CurrentValueSubject<Bool, Never>(false)
    let lastLoopDateSubject = PassthroughSubject<Date, Never>()
    let lastError = CurrentValueSubject<Error?, Never>(nil)
    let iobFileDidUpdate = PassthroughSubject<Void, Never>()

    let bolusProgress = CurrentValueSubject<Decimal?, Never>(nil)

    var pumpDisplayState: CurrentValueSubject<PumpDisplayState?, Never> {
        deviceDataManager.pumpDisplayState
    }

    var pumpName: CurrentValueSubject<String, Never> {
        deviceDataManager.pumpName
    }

    var pumpExpiresAtDate: CurrentValueSubject<Date?, Never> {
        deviceDataManager.pumpExpiresAtDate
    }

    var pumpActivatedAtDate: CurrentValueSubject<Date?, Never> {
        deviceDataManager.pumpActivatedAtDate
    }

    var settings: TrioSettings {
        get { settingsManager.settings }
        set { settingsManager.settings = newValue }
    }

    /// The profile manager depends on this manager, so it is resolved on first use instead of injected.
    private var therapyProfileManager: TherapyProfileManager? {
        therapyProfileManagerLock.lock()
        defer { therapyProfileManagerLock.unlock() }
        if resolvedTherapyProfileManager == nil {
            resolvedTherapyProfileManager = TrioApp.resolver.resolve(TherapyProfileManager.self)
        }
        return resolvedTherapyProfileManager
    }

    init(resolver: Resolver) {
        injectServices(resolver)
        openAPS = OpenAPS(storage: storage, tddStorage: tddStorage, glucoseStorage: glucoseStorage, carbsStorage: carbsStorage)
        lastDosingMode = settingsManager.settings.dosingMode
        broadcaster.register(SettingsObserver.self, observer: self)
        subscribe()
        lastLoopDateSubject.send(lastLoopDate)

        isLooping
            .weakAssign(to: \.deviceDataManager.loopInProgress, on: self)
            .store(in: &lifetime)
    }

    private func subscribe() {
        if settingsManager.settings.units == .mmolL {
            let wasParsed = storage.parseOnFileSettingsToMgdL()
            if wasParsed {
                Task {
                    do {
                        try await openAPS.createProfiles(for: self.settingsManager.settings.dosingMode)
                    } catch {
                        warning(.algorithm, "Creating profiles after unit conversion failed", error: error)
                    }
                }
            }
        }

        deviceDataManager.recommendsLoop
            .receive(on: processQueue)
            .sink { [weak self] in
                self?.loop()
            }
            .store(in: &lifetime)

        Foundation.NotificationCenter.default.publisher(for: HiroPumpDeliveryConfirmation.resolvedNotification)
            .receive(on: processQueue)
            .sink { [weak self] _ in
                guard let self, let error = self.lastError.value,
                      TrioAlertClassifier.categorize(error: error) == .deliveryUncertain,
                      let pump = self.pumpManager,
                      (pump as? HiroPumpCapabilities)?.hiroIsInoperablePump != true,
                      !pump.status.deliveryIsUncertain else { return }
                do {
                    if try HiroDeliveryConfirmationWindow.shared.current() == nil { self.lastError.send(nil) }
                } catch {
                    warning(.alerts, "Could not verify resolved delivery episode", error: error)
                }
            }
            .store(in: &lifetime)

        deviceDataManager.errorSubject
            .map { [weak self] error in
                (APSError.pumpError(error), Date(), self?.pumpManager.flatMap(HiroPumpDeliveryConfirmation.pumpKey))
            }
            .receive(on: processQueue)
            .sink { [weak self] event in
                self?.processError(event.0, observedAt: event.1, originPump: event.2)
            }
            .store(in: &lifetime)

        deviceDataManager.bolusTrigger
            .receive(on: processQueue)
            .sink { [weak self] bolusState in
                switch bolusState {
                case .initiating,
                     .inProgress:
                    self?.createBolusReporter()
                case .canceling:
                    // The same delivery can resume after a failed cancellation.
                    break
                case .noBolus:
                    self?.clearBolusReporter()
                }
            }
            .store(in: &lifetime)

        deviceDataManager.suspended
            .receive(on: DispatchQueue.main)
            .sink { [weak self] suspended in
                self?.isSuspended = suspended
                if suspended { Task { await self?.loopGuard.cancelPendingRetry() } }
            }
            .store(in: &lifetime)

        // manage a manual Temp Basal from PumpManager - force loop() after manual temp basal is cancelled or finishes
        deviceDataManager.manualTempBasal
            .receive(on: DispatchQueue.main)
            .sink { [weak self] manualBasal in
                if manualBasal {
                    self?.isManualTempBasal = true
                    Task { await self?.loopGuard.cancelPendingRetry() }
                } else {
                    if self?.isManualTempBasal == true {
                        self?.isManualTempBasal = false
                        self?.loop()
                    }
                }
            }
            .store(in: &lifetime)
    }

    func heartbeat(date: Date) {
        deviceDataManager.heartbeat(date: date)
    }

    // Loop entry point
    private func loop(retryID: UUID? = nil, expectedContext: AutomaticDeliveryContext? = nil) {
        Task { [weak self] in
            guard let self else { return }
            let isDeferred = retryID != nil
            if let retryID, !(await loopGuard.isPendingRetry(id: retryID)) { return }

            // Consume the user-initiated flag unconditionally — it was set
            // for the loop the user just triggered. If the guards below block
            // (suspended, too-soon, no pump), the next scheduled tick must
            // not inherit it and bypass dwell suppression for an error the
            // user didn't request.
            let userInitiated = isDeferred ? false : self.nextLoopUserInitiated
            if !isDeferred { self.nextLoopUserInitiated = false }
            let automaticRecoveryAllowed = !isManualTempBasal && !isSuspended && settings.dosingMode.automation != .off
            if isDeferred, !automaticRecoveryAllowed {
                await loopGuard.cancelPendingRetry(id: retryID)
                return
            }

            // Don't try to run a loop while pump setup / pod pairing is in
            // progress — `verifyStatus` would throw `invalidPumpState("Pump
            // not set")` and surface a modal banner on top of the pod
            // activation sheet, closing the sheet (reported by tester during
            // O5 pairing).
            guard let pump = self.pumpManager else {
                await loopGuard.cancelPendingRetry(id: retryID)
                debug(.loop, "Loop skipped: no pump configured")
                return
            }

            // Before the loop starts, so the loop doses with the new profile.
            await self.therapyProfileManager?.runDueScheduledSwitch()
            let executionLease = await LoopRetryBackgroundLease(name: "Loop starting")
            if let retryID {
                guard let expectedContext, expectedContext == automaticDeliveryContext else {
                    await loopGuard.cancelPendingRetry(id: retryID)
                    await executionLease.end()
                    return
                }
                let refreshedAt: Date? = await withCheckedContinuation { continuation in
                    pump.ensureCurrentPumpData { continuation.resume(returning: $0) }
                }
                let currentContext = automaticDeliveryContext
                guard await loopGuard.isPendingRetry(id: retryID),
                      expectedContext.canResumeDeferredRequest(current: currentContext, refreshedAt: refreshedAt,
                                                               now: Date(), deliveryIsUncertain: pump.status.deliveryIsUncertain),
                      let observed = ConfirmedPumpDeliveryObservation.confirmed(basal: pump.status.basalDeliveryState,
                          uncertain: pump.status.deliveryIsUncertain, isCurrentPump: currentContext.pumpID == ObjectIdentifier(pump)),
                      observed.permitsAutomaticDelivery(manualFlag: isManualTempBasal)
                else {
                    await loopGuard.cancelPendingRetry(id: retryID)
                    await executionLease.end()
                    return
                }
            }
            let requestContext = automaticDeliveryContext

            // Atomic check-and-set via actor — eliminates the race between
            // checking isLooping.value and sending isLooping(true).
            guard await loopGuard.requestStart(
                minInterval: Config.loopInterval,
                lastLoopDate: lastLoopDate,
                lastLoopStartDate: lastLoopStartDate,
                retry: { [weak self] token in self?.loop(retryID: token, expectedContext: requestContext) },
                allowsRetry: automaticRecoveryAllowed,
                retryID: retryID
            ) else {
                await loopGuard.waitForPendingLease()
                await executionLease.end()
                debug(.loop, "Loop skipped: already running or too soon")
                return
            }

            // Affects whether transient errors surface immediately instead of
            // dwell-suppressed (see `surfaceErrorIfNeeded`).
            self.currentLoopUserInitiated = userInitiated
            defer { self.currentLoopUserInitiated = false }

            isLooping.send(true)
            info(.loop, "Loop started, mode \(automaticDeliveryContext.mode.rawValue), selected \(settings.dosingMode.rawValue)\(userInitiated ? ", requested by user" : "")")

            let loopStartDate = Date()
            lastLoopStartDate = loopStartDate
            let interval = await calculateLoopInterval(loopStartDate: loopStartDate)

            var loopStatRecord = LoopStats(
                start: loopStartDate,
                loopStatus: "Starting",
                interval: interval
            )

            do {
                try await executeLoop(loopStatRecord: &loopStatRecord, expectedContext: expectedContext)
                requestNightscoutUpload(
                    [.carbs, .pumpHistory, .overrides, .tempTargets, .profiles],
                    source: "APSManager"
                )
                await finalizeLoop(loopStatRecord: loopStatRecord)
            } catch {
                let endDate = Date()
                loopStatRecord.end = endDate
                loopStatRecord.duration = roundDouble((endDate - loopStatRecord.start).timeInterval / 60, 2)
                loopStatRecord.loopStatus = error.localizedDescription
                await finalizeLoop(error: error, loopStatRecord: loopStatRecord)
            }

            await executionLease.end()
        }
    }

    private var automaticDeliveryContext: AutomaticDeliveryContext {
        let pump = pumpManager
        let settings = settingsManager.settings
        let capability = (pump as? HiroPumpCapabilities)?.hiroAutomaticBolusContext
        return AutomaticDeliveryContext(
            mode: settings.dosingMode.effectiveForPump(pump),
            modeRevision: settingsManager.dosingModeRevision,
            sourceRevision: deviceDataManager.glucoseSourceRevision,
            pumpID: pump.map { ObjectIdentifier($0) },
            simulatorSource: settings.cgm == .simulator,
            mockPump: pump is MockPumpManager,
            automaticBolusAllowed: capability?.allowsAutomaticBolus ?? true,
            pumpSessionID: capability?.sessionID,
            pumpSessionStartedAt: capability?.sessionStartedAt,
            therapyRevision: therapyDeliveryRevision
        )
    }

    private func executeLoop(loopStatRecord: inout LoopStats, expectedContext: AutomaticDeliveryContext? = nil) async throws {
        let initialInputs = automaticDeliveryContext
        if let expectedContext, initialInputs != expectedContext { throw AutomaticDeliveryInvalidation.contextChanged }
        for attempt in 0 ... 1 {
            let inputs = attempt == 0 ? initialInputs : automaticDeliveryContext
            if attempt > 0, !initialInputs.canRecalculateBasalOnly(current: inputs) { throw AutomaticDeliveryInvalidation.contextChanged }
            if let pumpCapabilities = pumpManager as? HiroPumpCapabilities {
                DiagnosticEventStore.shared.record(feature: "medtrum", stage: "automatic_mode",
                                                   outcome: pumpCapabilities.hiroAutomaticBolusContext.restrictionReason)
            }
            let determinationID = try await calculateDetermination(
                for: inputs.mode, simulatedPump: inputs.mockPump, automaticBolusAllowed: inputs.automaticBolusAllowed
            )
            if inputs.mode.automation == .off { break }
            if isPumpReplacementOrNoActiveSession(pumpManager) {
                trioAlertManager?.retractAlert(
                    identifier: Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: TrioAlertCategory.hardwareFault.alertIdentifier)
                )
                debug(.loop, "Enact skipped: pump replacement in progress or no active pump session")
                break
            }
            // Recalculate only before entering any driver. Once a command has been attempted,
            // confirmed-event persistence may still be asynchronous; the next normal loop handles it.
            if attempt == 0, inputs.canRecalculateBasalOnly(current: automaticDeliveryContext) {
                await reportEnacted(determinationID, wasEnacted: false)
                DiagnosticEventStore.shared.record(feature: "medtrum", stage: "delivery_guard", outcome: "invalidated")
                continue
            }
            do {
                let enacted = try await enactDetermination(determinationID, inputs: inputs)
                await reportEnacted(determinationID, wasEnacted: enacted)
                break
            } catch {
                await reportEnacted(determinationID, wasEnacted: false)
                if inputs.mode.usesBasalPulse, Self.isPulsePreflightFailure(error) {
                    // Only a proven no-write preflight refusal may recalculate through pure basal.
                    let fallbackID = try await calculateDetermination(for: .basalOnly,
                        simulatedPump: inputs.mockPump, automaticBolusAllowed: false)
                    let enacted = try await enactDetermination(fallbackID, inputs: inputs)
                    await reportEnacted(fallbackID, wasEnacted: enacted)
                    info(.loop, "Pulse preflight unavailable; enacted a fresh native basal-only determination")
                    break
                }
                throw error
            }
        }

        let endDate = Date()
        loopStatRecord.end = endDate
        loopStatRecord.duration = roundDouble((endDate - loopStatRecord.start).timeInterval / 60, 2)
        loopStatRecord.loopStatus = "Success"
    }

    static func isPulsePreflightFailure(_ error: Error) -> Bool {
        if let deliveryError = error as? HiroNonFatalDeliveryError {
            return deliveryError.isPulsePreflightFailure
        }
        if let pumpError = error as? PumpManagerError, case let .configuration(cause) = pumpError {
            return (cause as? HiroNonFatalDeliveryError)?.isPulsePreflightFailure == true
        }
        return false
    }

    private func calculateLoopInterval(loopStartDate: Date) async -> Double? {
        let context = CoreDataStack.shared.newTaskContext()
        context.name = "calculateLoopInterval"
        do {
            return try await context.perform { [weak self] in
                guard let self else { return nil }
                let requestStats = LoopStatRecord.fetchRequest() as NSFetchRequest<LoopStatRecord>
                let sortStats = NSSortDescriptor(key: "end", ascending: false)
                requestStats.sortDescriptors = [sortStats]
                requestStats.fetchLimit = 1
                let previousLoop = try context.fetch(requestStats)

                if (previousLoop.first?.end ?? .distantFuture) < loopStartDate {
                    return self.roundDouble(
                        (loopStartDate - (previousLoop.first?.end ?? Date())).timeInterval / 60,
                        1
                    )
                }
                return nil
            }
        } catch {
            warning(.storage, "Fetching the last loop for its interval failed", error: error)
            return nil
        }
    }

    /// Single exit point for loop — replaces the old `loopCompleted()`.
    private func finalizeLoop(error: Error? = nil, loopStatRecord: LoopStats) async {
        if let error = error {
            warning(.loop, "Loop failed", error: error)
            processError(error)
        } else {
            info(.loop, "Loop finished in \(String(format: "%.1f", Date().timeIntervalSince(loopStatRecord.start))) s")
            lastLoopDate = Date()
            lastError.send(nil)
            transientCategoryFirstSeen.removeAll()
            transientCategoryCount.removeAll()
        }

        isLooping.send(false)
        await loopGuard.finish(succeeded: error == nil, at: error == nil ? lastLoopDate : Date())

        loopStats(loopStatRecord: loopStatRecord)

    }

    private func verifyStatus() -> Error? {
        guard let pump = pumpManager else {
            return APSError.invalidPumpState(message: String(localized: "Pump not set"))
        }
        guard !pump.status.deliveryIsUncertain else { return PumpManagerError.uncertainDelivery }
        let status = pump.status.pumpStatus

        guard !status.bolusing else {
            return APSError.invalidPumpState(message: String(localized: "Pump is bolusing"))
        }

        guard !status.suspended else {
            return APSError.invalidPumpState(message: String(localized: "Pump suspended"))
        }

        return nil
    }

    func autosense() async throws -> Bool {
        try await autosense(simulatedPump: pumpManager is MockPumpManager)
    }

    private func autosense(simulatedPump: Bool) async throws -> Bool {
        guard let autosense = await storage.retrieveAsync(OpenAPS.Settings.autosenseCache(simulated: simulatedPump), as: Autosens.self),
              (autosense.timestamp ?? .distantPast).addingTimeInterval(30.minutes.timeInterval) > Date()
        else {
            let result = try await openAPS.autosense(
                shouldSmoothGlucose: settingsManager.settings.smoothGlucose, simulatedPump: simulatedPump
            )
            return result != nil
        }

        return false
    }

    /// Calculates and stores the Total Daily Dose (TDD)
    private func calculateAndStoreTDD() async throws {
        guard let pumpManager else { return }

        let basalProfile = storage.retrieve(OpenAPS.Settings.basalProfile, as: [BasalProfileEntry].self) ?? []

        // Calculate TDD; uncovered gaps are inferred from the basal profile in memory
        let tddResult = try await tddStorage.calculateTDD(
            pumpManager: pumpManager,
            pumpHistory: pumpHistoryStorage.getPumpHistory(simulated: pumpManager is MockPumpManager),
            basalProfile: basalProfile
        )

        // Store TDD in Core Data
        await tddStorage.storeTDD(tddResult, simulated: pumpManager is MockPumpManager)
    }

    func determineBasal() async throws {
        let inputs = automaticDeliveryContext
        _ = try await calculateDetermination(for: inputs.mode, simulatedPump: inputs.mockPump,
                                             automaticBolusAllowed: inputs.automaticBolusAllowed)
    }

    static func validationGlucosePredicate(simulated: Bool, now: Date) -> NSPredicate {
        NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "date >= %@ AND date <= %@", now.addingTimeInterval(-3600) as NSDate,
                        now.addingTimeInterval(300) as NSDate),
            BaseGlucoseStorage.provenancePredicate(simulated: simulated)
        ])
    }

    /// Historical noise is absent from the algorithm snapshot. A current fault marker
    /// still needs the algorithm's explicit protection path after the original raw-row checks.
    static func hasRequiredGlucose(_ readings: [BloodGlucose], now: Date) -> Bool {
        guard let latest = readings.first,
              (-300.0 ... 720.0).contains(now.timeIntervalSince(latest.dateString)) else { return false }
        if (latest.noise ?? 0) >= 3 || latest.isSensorError { return true }
        return readings.lazy.filter {
            ($0.noise ?? 0) < 3 && (-300.0 ... 3600.0).contains(now.timeIntervalSince($0.dateString))
        }.prefix(3).count == 3
    }

    private func calculateDetermination(for mode: DosingMode, simulatedPump: Bool,
                                        automaticBolusAllowed: Bool) async throws -> NSManagedObjectID {
        try await calculateAndStoreTDD()

        var invalidGlucoseError: String?

        // Fetch glucose and run validation on the same context to avoid cross-context property access.
        let validationContext = CoreDataStack.shared.newTaskContext()
        validationContext.name = "determineBasal.validation"

        let isValidGlucoseData = await validationContext.perform { [weak self] in
            guard let self else { return false }

            let glucose: [GlucoseStored]
            do {
                glucose = try self.fetchGlucose(
                    on: validationContext,
                    predicate: Self.validationGlucosePredicate(simulated: self.settings.cgm == .simulator, now: Date()),
                    fetchLimit: 6
                )
            } catch {
                warning(.loop, "Fetching glucose for validation failed", error: error)
                return false
            }

            guard glucose.count > 2 else {
                debug(.loop, "Glucose check failed: \(glucose.count) readings in the last hour, need 3")
                invalidGlucoseError =
                    String(
                        localized: "Not enough glucose data. You need at least three glucose readings in the last six hours to run the algorithm."
                    )
                return false
            }

            let dateOfLastGlucose = glucose.first?.date
            guard dateOfLastGlucose ?? Date() >= Date().addingTimeInterval(-12.minutes.timeInterval) else {
                debug(.loop, "Glucose check failed: latest reading older than 12 min")
                invalidGlucoseError =
                    String(localized: "Glucose data is stale. The most recent glucose reading is from more than 12 minutes ago.")
                return false
            }

            info(.loop, "Glucose ready: BG \(glucose.first?.glucose ?? 0) mg/dL, \(glucose.count) recent readings")
            return true
        }

        do {
            let now = Date()

            // put profile creation up front since autosens needs it
            try await openAPS.createProfiles(for: mode)
            let currentTemp = try await fetchCurrentTempBasal(date: now, simulatedPump: simulatedPump)
            _ = try await autosense(simulatedPump: simulatedPump)

            let (determination, storedID) = try await openAPS.determineBasal(
                for: mode,
                simulatedPump: simulatedPump,
                currentTemp: currentTemp,
                supportedBasalRates: supportedBasalRates,
                shouldSmoothGlucose: settingsManager.settings.smoothGlucose,
                automaticBolusAllowed: automaticBolusAllowed,
                lastBasalPulseAt: (pumpManager as? HiroPumpCapabilities)?.hiroLastBasalPulseAt,
                clock: now,
                validateGlucose: { readings in
                    guard isValidGlucoseData, Self.hasRequiredGlucose(readings, now: Date()) else {
                        throw APSError.glucoseError(message: "Glucose validation failed")
                    }
                }
            )
            iobFileDidUpdate.send(())

            guard let storedID else { throw APSError.apsError(message: "Determination was not saved") }
            let whyNoForecast = determination.eventualBG == nil ? ", reason: \(determination.reason)" : ""
            info(
                .loop,
                "Determination: eventual BG \(determination.eventualBG.map { "\($0) mg/dL" } ?? "none"), temp basal \(determination.rate.map { "\($0) U/h for \(determination.duration ?? 0) min" } ?? "none"), SMB \(determination.units ?? 0) U" +
                    whyNoForecast
            )
            // Capture weak self in closure
            await MainActor.run { [weak self] in
                guard let self else { return }
                self.broadcaster.notify(DeterminationObserver.self, on: .main) {
                    $0.determinationDidUpdate(determination)
                }
            }
            return storedID
        } catch {
            iobFileDidUpdate.send(())

            // if we have a glucose validation error we might still run
            // determineBasal to try to get IoB and CoB updates but we
            // know that it will fail, so the invalidGlucoseError always
            // takes priority
            if let invalidGlucoseError = invalidGlucoseError {
                throw APSError.apsError(message: invalidGlucoseError)
            } else {
                throw APSError.apsError(message: "Error determining basal: \(error.localizedDescription)")
            }
        }
    }

    func beginTherapyProfileMutation() async {
        await loopGuard.beginTherapyProfileMutation()
        therapyDeliveryRevision = UUID()
    }

    func endTherapyProfileMutation() async {
        therapyDeliveryRevision = UUID()
        await loopGuard.endTherapyProfileMutation()
    }

    func determineBasalSync() async throws {
        await loopGuard.waitForLoop()
        guard await loopGuard.tryStartStandaloneDetermination() else {
            debug(.loop, "Standalone determination skipped: one is already running")
            return
        }
        do {
            try await determineBasal()
        } catch {
            await loopGuard.finishStandaloneDetermination()
            throw error
        }
        await loopGuard.finishStandaloneDetermination()
    }

    func simulateDetermineBasal(
        simulatedCarbsAmount: Decimal,
        simulatedBolusAmount: Decimal,
        simulatedCarbsDate: Date? = nil
    ) async -> Determination? {
        do {
            let inputs = automaticDeliveryContext
            let simulatedPump = inputs.mockPump
            let temp = try await fetchCurrentTempBasal(date: Date.now, simulatedPump: simulatedPump)
            return try await openAPS.determineBasal(
                for: inputs.mode,
                simulatedPump: simulatedPump,
                currentTemp: temp,
                supportedBasalRates: supportedBasalRates,
                shouldSmoothGlucose: settingsManager.settings.smoothGlucose,
                automaticBolusAllowed: inputs.automaticBolusAllowed,
                clock: Date(),
                simulatedCarbsAmount: simulatedCarbsAmount,
                simulatedBolusAmount: simulatedBolusAmount,
                simulatedCarbsDate: simulatedCarbsDate,
                simulation: true
            ).determination
        } catch {
            warning(.algorithm, "Simulated determination failed", error: error)
            return nil
        }
    }

    /// The paired pump's deliverable basal rates, for the algorithm to round against.
    /// Rounded to 3 dp because the kits build their tables as `Double(n) / 20` and similar, and the
    /// resulting binary error would push an entry just above the clean rate it is meant to match.
    private var supportedBasalRates: [Decimal] {
        (pumpManager?.supportedBasalRates ?? []).map { Decimal($0).rounded(scale: 3) }
    }

    func roundBolus(amount: Decimal) -> Decimal {
        guard let pump = pumpManager else { return amount }
        let rounded = Decimal(pump.roundToSupportedBolusVolume(units: Double(amount)))
        let maxBolus = Decimal(pump.roundToSupportedBolusVolume(units: Double(settingsManager.pumpSettings.maxBolus)))
        return min(rounded, maxBolus)
    }

    func enactBolus(amount: Double, isSMB: Bool, completion: ((BolusEnactmentResult) -> Void)?) async {
        // Answer every caller: a silent return here left the watch waiting on "Processing…" forever
        guard amount > 0 else {
            warning(.bolus, "Bolus of \(amount) U not enacted, amount must be above 0")
            completion?(.failed(message: Self.invalidBolusAmountMessage, error: nil))
            return
        }

        if let error = verifyStatus() {
            warning(.bolus, "Bolus of \(amount) U not enacted", error: error)
            processError(error)
            // Capture broadcaster and queue before async context
            let broadcaster = self.broadcaster
            Task { @MainActor in
                broadcaster?.notify(BolusFailureObserver.self, on: .main) {
                    $0.bolusDidFail()
                }
            }
            completion?(.failed(
                message: String(localized: "Error! Failed to enact bolus.", comment: "Error message for enacting a bolus"),
                error: nil
            ))
            return
        }

        guard let pump = pumpManager else {
            completion?(.failed(
                message: String(localized: "Error! Failed to enact bolus.", comment: "Error message for enacting a bolus"),
                error: nil
            ))
            return
        }

        let roundedAmount = pump.roundToSupportedBolusVolume(units: amount)

        guard roundedAmount > 0 else {
            warning(.bolus, "Bolus of \(amount) U not enacted, rounds to 0 U on this pump")
            completion?(.failed(message: Self.invalidBolusAmountMessage, error: nil))
            return
        }

        debug(.bolus, "Enacting bolus \(roundedAmount) U, \(isSMB ? "automatic" : "manual")")

        do {
            try await pump.enactBolus(units: roundedAmount, automatic: isSMB)
            info(.bolus, "Bolus enacted: \(roundedAmount) U, \(isSMB ? "automatic" : "manual")")
            bolusProgress.send(0)
            completion?(.enacted(
                message: String(localized: "Bolus enacted successfully.", comment: "Success message for enacting a bolus")
            ))
            if !isSMB {
                do {
                    try await determineBasalSync()
                } catch {
                    warning(.loop, "Determination after manual bolus failed", error: error)
                }
            }
        } catch let bolusError {
            error(.bolus, "Bolus of \(roundedAmount) U failed", error: bolusError)
            lastError.send(APSError.pumpError(bolusError))
            issueAlertForCategory(
                .bolusFailed,
                title: String(localized: "Bolus failed"),
                body: String(localized: "Check pump history before repeating.")
                    + "\n\n\(bolusError.localizedDescription)"
            )
            if !isSMB {
                let broadcaster = self.broadcaster
                Task { @MainActor in
                    broadcaster?.notify(BolusFailureObserver.self, on: .main) {
                        $0.bolusDidFail()
                    }
                }
            }
            completion?(.failure(
                message: String(localized: "Error! Bolus failed with error: \(bolusError.localizedDescription)"),
                error: bolusError
            ))
        }
    }

    static let invalidBolusAmountMessage = String(
        localized: "Error! Bolus amount must be greater than 0 U.",
        comment: "Error message when a bolus of zero or less is requested"
    )

    func cancelBolus(_ callback: ((Bool, String) -> Void)?) async {
        guard let pump = pumpManager, pump.status.pumpStatus.bolusing else {
            callback?(false, String(localized: "No bolus is currently in progress."))
            return
        }
        debug(.bolus, "Cancelling bolus")
        do {
            _ = try await pump.cancelBolus()
            info(.bolus, "Bolus cancelled")
            clearBolusReporter()
            callback?(true, String(localized: "Bolus cancelled successfully.", comment: "Success message for canceling a bolus"))
        } catch let cancelError {
            error(.bolus, "Bolus cancellation failed", error: cancelError)
            lastError.send(APSError.pumpError(cancelError))
            issueAlertForCategory(
                .bolusFailed,
                title: String(localized: "Bolus cancellation failed"),
                body: String(localized: "Try again.") + "\n\n\(cancelError.localizedDescription)"
            )
            callback?(
                false,
                String(
                    localized: "Error! Bolus cancellation failed with error: \(cancelError.localizedDescription)",
                    comment: "Error message for canceling a bolus"
                )
            )
        }
    }

    private func fetchCurrentTempBasal(date: Date, simulatedPump: Bool) async throws -> TempBasal {
        let context = CoreDataStack.shared.newTaskContext()
        context.name = "fetchCurrentTempBasal"
        let results = try await CoreDataStack.shared.fetchEntitiesAsync(
            ofType: PumpEventStored.self,
            onContext: context,
            predicate: NSPredicate.forPump(.recentPumpHistory, simulated: simulatedPump),
            key: "timestamp",
            ascending: false,
            fetchLimit: 1,
            relationshipKeyPathsForPrefetching: ["tempBasal"]
        )

        let fetchedTempBasal = await context.perform {
            guard let fetchedResults = results as? [PumpEventStored],
                  let tempBasalEvent = fetchedResults.first,
                  let tempBasal = tempBasalEvent.tempBasal,
                  let eventTimestamp = tempBasalEvent.timestamp
            else {
                return TempBasal(duration: 0, rate: 0, temp: .absolute, timestamp: date)
            }

            let delta = Int((date.timeIntervalSince1970 - eventTimestamp.timeIntervalSince1970) / 60)
            let duration = max(0, Int(tempBasal.duration) - delta)
            let rate = tempBasal.rate as? Decimal ?? 0
            return TempBasal(duration: duration, rate: rate, temp: .absolute, timestamp: date)
        }

        guard let state = pumpManager?.status.basalDeliveryState else { return fetchedTempBasal }

        switch state {
        case .active,
             .pumpInoperable:
            return TempBasal(duration: 0, rate: 0, temp: .absolute, timestamp: date)
        case let .tempBasal(dose):
            let rate = Decimal(dose.unitsPerHour)
            let durationMin = max(0, Int((dose.endDate.timeIntervalSince1970 - date.timeIntervalSince1970) / 60))
            return TempBasal(duration: durationMin, rate: rate, temp: .absolute, timestamp: date)
        default:
            return fetchedTempBasal
        }
    }

    /// Genuine pump unavailability throws; a valid no-change determination completes successfully.
    private func enactDetermination(_ determinationID: NSManagedObjectID, inputs: AutomaticDeliveryContext) async throws -> Bool {
        guard let pump = pumpManager, ObjectIdentifier(pump) == inputs.pumpID else {
            throw APSError.apsError(message: "Pump changed during determination")
        }

        guard !pump.status.deliveryIsUncertain else { throw PumpManagerError.uncertainDelivery }
        guard let basalState = pump.status.basalDeliveryState,
              !basalState.isSuspended, basalState != .pumpInoperable, !pump.status.pumpStatus.suspended else {
            throw APSError.invalidPumpState(message: "Pump is suspended or unavailable")
        }

        // Unable to do temp basal during manual temp basal 😁
        if isManualTempBasal || basalState.isManualTempBasal {
            throw APSError.manualBasalTemp(message: "Loop not possible during the manual basal temp")
        }

        let (rateDecimal, durationInSeconds, smbToDeliver, deliverAt) = try await setValues(determinationID: determinationID)
        func checkDelivery(allowReservedBolus: Bool = false) throws {
            guard inputs.permitsDelivery(current: automaticDeliveryContext, deliverAt: deliverAt, now: Date()) else {
                throw AutomaticDeliveryInvalidation.contextChanged
            }
            let status = pump.status
            guard !status.deliveryIsUncertain else { throw PumpManagerError.uncertainDelivery }
            guard let basalState = status.basalDeliveryState,
                  !basalState.isSuspended, basalState != .pumpInoperable,
                  let observed = ConfirmedPumpDeliveryObservation.confirmed(basal: basalState, uncertain: status.deliveryIsUncertain, isCurrentPump: true),
                  observed.permitsAutomaticDelivery(manualFlag: isManualTempBasal), !status.pumpStatus.suspended else {
                throw APSError.invalidPumpState(message: "Pump delivery state changed")
            }
            guard allowReservedBolus || !status.pumpStatus.bolusing else {
                throw APSError.forActiveBolus(status.bolusState)
            }
        }
        try checkDelivery()
        func commandStillValid() -> Bool {
            do { try checkDelivery(allowReservedBolus: true); return true } catch { return false }
        }

        if inputs.mode.usesBasalPulse {
            guard let pulsePump = pump as? HiroPumpCapabilities, pulsePump.hiroSupportsAutomaticBasalPulse else {
                throw APSError.invalidPumpState(message: String(localized: "Basal pulse requires a supported Medtrum pump"))
            }
            if pulsePump.hiroHasActiveBasalPulse {
                if let rate = rateDecimal, let duration = durationInSeconds,
                   pulsePump.hiroPermitsProtectivePulseInterruption(rate: rate.doubleValue, duration: duration) {
                    try await performBasal(pump: pump, rate: rate, duration: duration, validation: commandStillValid)
                    return (smbToDeliver?.doubleValue ?? 0) <= 0 // A protective interruption does not execute a new SMB.
                }
                return false // Supervise the owned pulse; never label a second SMB suggestion as delivered.
            }
            if let smb = smbToDeliver, smb.doubleValue > 0 {
                try await pulsePump.hiroEnactAutomaticBasalPulse(
                    units: smb.doubleValue,
                    companionRate: rateDecimal?.doubleValue,
                    companionMinutes: durationInSeconds.map { Int($0 / 60) },
                    deliverAt: deliverAt,
                    durationInSeconds: durationInSeconds,
                    isValid: commandStillValid
                )
                info(.loop, "Native SMB plan accepted through basal pulse; delivery follows confirmed basal history")
            } else if let rate = rateDecimal, let duration = durationInSeconds {
                try await performBasal(pump: pump, rate: rate, duration: duration, validation: commandStillValid)
            }
            return true // The pulse route cannot fall through to performBolus, including on error.
        }

        if let rate = rateDecimal, let duration = durationInSeconds {
            try await performBasal(pump: pump, rate: rate, duration: duration, validation: commandStillValid)
            info(.loop, "Temp basal enacted: \(rate) U/h for \(Int(duration / 60)) min")
        }

        // only perform a bolus if smbToDeliver is > 0
        if let smb = smbToDeliver, smb.compare(NSDecimalNumber(value: 0)) == .orderedDescending {
            try checkDelivery()
            try await performBolus(pump: pump, smbToDeliver: smb, validation: commandStillValid)
            info(.loop, "SMB enacted: \(smb) U")
        }
        return true
    }

    private func setValues(determinationID: NSManagedObjectID) async throws
        -> (NSDecimalNumber?, TimeInterval?, NSDecimalNumber?, Date)
    {
        let context = CoreDataStack.shared.newTaskContext()
        context.name = "setValues"
        return try await context.perform {
            guard let determination = try context.existingObject(with: determinationID) as? OrefDetermination,
                  !determination.enacted, let deliverAt = determination.deliverAt
            else {
                throw APSError.apsError(message: "Determination is missing or already enacted")
            }
            let duration = determination.duration.map { TimeInterval(truncating: $0) * 60 }
            return (determination.rate, duration, determination.smbToDeliver, deliverAt)
        }
    }

    private func performBasal(pump: PumpManager, rate: NSDecimalNumber, duration: TimeInterval,
                              validation: @escaping () -> Bool) async throws {
        // the algorithm already floored this against the pump's own table, so don't floor it
        // again here: the Decimal -> Double hop can land a hair low and cost a whole increment
        let unitsPerHour = rate.decimalValue.nearestDouble
        if pump.roundToSupportedBasalRate(unitsPerHour: unitsPerHour) != unitsPerHour {
            debug(.pump, "Temp basal \(unitsPerHour) U/h is not on the pump's rate table")
        }
        if let guardedPump = pump as? HiroPumpCapabilities {
            try await guardedPump.hiroEnactGuardedAutomaticTempBasal(
                unitsPerHour: unitsPerHour,
                duration: duration,
                isValid: validation
            )
        } else {
            guard validation() else { throw AutomaticDeliveryInvalidation.contextChanged }
            try await pump.enactTempBasal(unitsPerHour: unitsPerHour, for: duration)
        }
    }

    private func performBolus(pump: PumpManager, smbToDeliver: NSDecimalNumber, validation: @escaping () -> Bool) async throws {
        guard !automaticDeliveryContext.mode.usesBasalPulse else { throw AutomaticDeliveryInvalidation.contextChanged }
        if let guardedPump = pump as? HiroPumpCapabilities {
            try await guardedPump.hiroEnactGuardedAutomaticBolus(
                units: smbToDeliver.decimalValue.nearestDouble,
                isValid: validation
            )
        } else {
            guard validation() else { throw AutomaticDeliveryInvalidation.contextChanged }
            try await pump.enactBolus(units: smbToDeliver.decimalValue.nearestDouble, automatic: true)
        }
        bolusProgress.send(0)
    }

    private func reportEnacted(_ determinationID: NSManagedObjectID, wasEnacted: Bool) async {
        do {
            let context = CoreDataStack.shared.newTaskContext()
            context.name = "reportEnacted"
            try await context.perform {
                guard let determinationUpdated = try context
                    .existingObject(with: determinationID) as? OrefDetermination
                else {
                    debug(.loop, "Determination to mark as enacted no longer exists")
                    return
                }

                determinationUpdated.timestamp = Date()
                determinationUpdated.enacted = wasEnacted
                determinationUpdated.isUploadedToNS = determinationUpdated.isSimulated?.boolValue == true

                guard context.hasChanges else { return }
                try context.save()
                debug(.loop, "Determination marked as \(wasEnacted ? "enacted" : "not enacted")")
            }
        } catch {
            warning(.storage, "Saving the enacted status failed", error: error)
        }
    }

    private func roundDouble(_ double: Double, _ digits: Double) -> Double {
        let rounded = round(Double(double) * pow(10, digits)) / pow(10, digits)
        return rounded
    }

    /// Synchronously fetches glucose on the given context. Must be called from within a `perform`/`performAndWait` block of that context
    private func fetchGlucose(
        on context: NSManagedObjectContext,
        predicate: NSPredicate,
        fetchLimit: Int? = nil,
        batchSize: Int? = nil
    ) throws -> [GlucoseStored] {
        let results = try CoreDataStack.shared.fetchEntities(
            ofType: GlucoseStored.self,
            onContext: context,
            predicate: predicate,
            key: "date",
            ascending: false,
            fetchLimit: fetchLimit,
            batchSize: batchSize
        )
        guard let glucoseResults = results as? [GlucoseStored] else {
            throw CoreDataError.fetchError(function: #function, file: #file)
        }
        return glucoseResults
    }

    private func loopStats(loopStatRecord: LoopStats) {
        let context = CoreDataStack.shared.newTaskContext()
        context.name = "loopStats.save"
        context.perform {
            let nLS = LoopStatRecord(context: context)
            nLS.start = loopStatRecord.start
            nLS.end = loopStatRecord.end ?? Date()
            nLS.loopStatus = loopStatRecord.loopStatus
            nLS.duration = loopStatRecord.duration ?? 0.0
            nLS.interval = loopStatRecord.interval ?? 0.0

            do {
                guard context.hasChanges else { return }
                try context.save()
            } catch {
                warning(.storage, "Saving loop statistics failed", error: error)
            }
        }
    }

    private var transientCategoryFirstSeen: [String: Date] = [:]
    private var transientCategoryCount: [String: Int] = [:]
    private static let transientDwellThreshold: TimeInterval = 60
    private static let transientCountThreshold = 2

    /// Set by `markNextLoopUserInitiated()` (e.g. force-loop button), consumed
    /// on the next entry into `loop()` so that errors during a user-initiated
    /// loop surface immediately instead of being suppressed by dwell logic.
    @SyncAccess private var nextLoopUserInitiated: Bool = false
    private var currentLoopUserInitiated: Bool = false

    func markNextLoopUserInitiated() {
        nextLoopUserInitiated = true
    }

    private func processError(_ error: Error, observedAt: Date = Date(), originPump: String? = nil) {
        if TrioAlertClassifier.categorize(error: error) == .deliveryUncertain,
           let originPump, pumpManager.flatMap(HiroPumpDeliveryConfirmation.pumpKey) != originPump {
            info(.alerts, "Ignoring detached pump delivery error")
            return
        }
        if TrioAlertClassifier.categorize(error: error) == .deliveryUncertain,
           let pump = pumpManager,
           let capabilities = pump as? HiroPumpCapabilities,
           !capabilities.hiroIsInoperablePump,
           let key = capabilities.hiroPumpConfirmationKey,
           let confirmedAt = capabilities.hiroLastConfirmedSyncAt {
            if confirmedAt >= observedAt, !pump.status.deliveryIsUncertain {
                info(.alerts, "Queued delivery error already resolved by fresh current-pump confirmation")
                (trioAlertManager as? HiroDeliveryConfirmationResolving)?.resolveDeliveryConfirmation(
                    pump: key, confirmedAt: confirmedAt, deliveryIsUncertain: false)
                return
            }
        }
        lastError.send(error)
        surfaceErrorIfNeeded(error, observedAt: observedAt)
    }

    static func shouldSuppressPumpFaultAlert(
        category: TrioAlertCategory,
        hasPumpManager: Bool,
        isOnboarded: Bool,
        hasNoActiveSession: Bool
    ) -> Bool {
        guard category == .hardwareFault || category == .suspendTimeExpired else { return false }
        return !hasPumpManager || !isOnboarded || hasNoActiveSession
    }

    private func isPumpReplacementOrNoActiveSession(_ pump: PumpManager?) -> Bool {
        guard let pump else { return true }
        if !pump.isOnboarded { return true }
        if (pump as? HiroPumpCapabilities)?.hiroHasNoActivePumpSession == true { return true }
        return false
    }

    private func surfaceErrorIfNeeded(_ error: Error, observedAt: Date) {
        let category = TrioAlertClassifier.categorize(error: error)
        if Self.shouldSuppressPumpFaultAlert(
            category: category,
            hasPumpManager: pumpManager != nil,
            isOnboarded: pumpManager?.isOnboarded ?? false,
            hasNoActiveSession: (pumpManager as? HiroPumpCapabilities)?.hiroHasNoActivePumpSession == true
        ) {
            debug(.alerts, "Suppressed \(category) alert while no active pump or patch session")
            return
        }
        let key = String(describing: category)

        if category.shouldFireImmediately || currentLoopUserInitiated {
            transientCategoryFirstSeen.removeValue(forKey: key)
            transientCategoryCount.removeValue(forKey: key)
            issueAlertForError(error, category: category, observedAt: observedAt)
            return
        }

        let now = Date()
        let firstSeen = transientCategoryFirstSeen[key] ?? now
        let count = (transientCategoryCount[key] ?? 0) + 1
        let dwellElapsed = now.timeIntervalSince(firstSeen)
        let dwellMet = dwellElapsed >= Self.transientDwellThreshold
        let countMet = count >= Self.transientCountThreshold

        if dwellMet || countMet {
            transientCategoryFirstSeen.removeValue(forKey: key)
            transientCategoryCount.removeValue(forKey: key)
            issueAlertForError(error, category: category, observedAt: observedAt)
        } else {
            transientCategoryFirstSeen[key] = firstSeen
            transientCategoryCount[key] = count
            debug(
                .alerts,
                "Alert for transient \(category) held back: \(count) of \(Self.transientCountThreshold) occurrences, \(Int(dwellElapsed)) of \(Int(Self.transientDwellThreshold)) s"
            )
        }
    }

    private func issueAlertForCategory(_ category: TrioAlertCategory, title: String, body: String) {
        let content = Alert.Content(
            title: title,
            body: body,
            acknowledgeActionButtonLabel: String(localized: "OK")
        )
        let alert = Alert(
            identifier: Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: category.alertIdentifier),
            foregroundContent: content,
            backgroundContent: content,
            trigger: .immediate,
            interruptionLevel: category.interruptionLevel
        )
        trioAlertManager?.issueAlert(alert)
    }

    private func issueAlertForError(_ error: Error, category: TrioAlertCategory, observedAt: Date) {
        let (title, body) = describeForAlert(error)
        let content = Alert.Content(
            title: title,
            body: body,
            acknowledgeActionButtonLabel: "OK"
        )
        var metadata: Alert.Metadata?
        if category == .deliveryUncertain, let pump = pumpManager,
           let capabilities = pump as? HiroPumpCapabilities,
           !capabilities.hiroIsInoperablePump,
           let key = capabilities.hiroPumpConfirmationKey {
            metadata = [HiroDeliveryConfirmationWindow.markerKey: .init(key),
                        HiroPumpDeliveryConfirmation.observedAtKey: .init(observedAt.timeIntervalSince1970)]
        }
        let alert = Alert(
            identifier: Alert.Identifier(managerIdentifier: "trio.aps", alertIdentifier: category.alertIdentifier),
            foregroundContent: content,
            backgroundContent: content,
            trigger: .immediate,
            interruptionLevel: category.interruptionLevel,
            metadata: metadata
        )
        trioAlertManager?.issueAlert(alert)
        // Confirmation may have arrived before this queued error established its window.
        if let pump = pumpManager,
           let capabilities = pump as? HiroPumpCapabilities,
           !capabilities.hiroIsInoperablePump,
           let key = metadata?[HiroDeliveryConfirmationWindow.markerKey]?.wrapped as? String,
           capabilities.hiroPumpConfirmationKey == key,
           let confirmedAt = capabilities.hiroLastConfirmedSyncAt {
            (trioAlertManager as? HiroDeliveryConfirmationResolving)?.resolveDeliveryConfirmation(
                pump: key, confirmedAt: confirmedAt, deliveryIsUncertain: pump.status.deliveryIsUncertain)
        }
    }

    private func describeForAlert(_ error: Error) -> (title: String, body: String) {
        if let apsError = error as? APSError {
            switch apsError {
            case let .pumpError(inner):
                return (
                    String(localized: "Pump Error"),
                    String(localized: "Trio could not communicate with the pump. Check the pump and try again.")
                        + "\n\n\(inner.localizedDescription)"
                )
            case let .invalidPumpState(message): return (String(localized: "Pump State Error"), message)
            case .manualBolusInProgress:
                return (String(localized: "Manual Bolus in Progress"), apsError.localizedDescription)
            case let .glucoseError(message): return (String(localized: "Glucose Error"), message)
            case let .apsError(message): return (String(localized: "Algorithm Error"), message)
            case let .manualBasalTemp(message): return (String(localized: "Manual Temp Basal Active"), message)
            }
        }
        return ("Trio", error.localizedDescription)
    }

    /// Called from the `bolusTrigger` Combine sink (already on
    /// `processQueue`) and from `doseProgressReporterDidUpdate` (the
    /// pump manager schedules the callback on `processQueue` too).
    /// Mutations are dispatched onto the queue regardless, so a future
    /// caller from another context (e.g. `cancelBolus`) stays safe.
    private func createBolusReporter() {
        if bolusReporter != nil {
            return
        }

        processQueue.async {
            self.bolusReporter = self.pumpManager?.createBolusProgressReporter(reportingOn: self.processQueue)
            self.bolusReporter?.addObserver(self)
        }
    }

    private func clearBolusReporter() {
        processQueue.async {
            self.bolusReporter?.removeObserver(self)
            self.bolusReporter = nil
            self.bolusProgress.send(nil)
        }
    }
}

private extension PumpManager {
    func enactTempBasal(unitsPerHour: Double, for duration: TimeInterval) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            self.enactTempBasal(decisionId: nil, unitsPerHour: unitsPerHour, for: duration) { error in
                if let error = error {
                    debug(.pump, "Temp basal command failed: \(unitsPerHour) U/h for \(Int(duration / 60)) min")
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    func enactBolus(units: Double, automatic: Bool) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            let automaticValue = automatic ? BolusActivationType.automatic : BolusActivationType.manualRecommendationAccepted

            self.enactBolus(decisionId: nil, units: units, activationType: automaticValue) { error in
                if let error = error {
                    debug(.pump, "Bolus command failed: \(units) U")
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    func cancelBolus() async throws -> DoseEntry? {
        try await withCheckedThrowingContinuation { continuation in
            self.cancelBolus { result in
                switch result {
                case let .success(dose):
                    continuation.resume(returning: dose)
                case let .failure(error):
                    continuation.resume(throwing: APSError.pumpError(error))
                }
            }
        }
    }
}

extension BaseAPSManager: SettingsObserver {
    func settingsDidChange(_ settings: TrioSettings) {
        let previous = lastDosingMode
        lastDosingMode = settings.dosingMode
        if settings.dosingMode.usesBasalPulse, previous != settings.dosingMode {
            Task { @MainActor in await CriticalAlertAlarmScheduler.requestAuthorization() }
        }
        if settings.dosingMode.automation == .off { Task { await loopGuard.cancelPendingRetry() } }

        // Only basal testing clears a running temp. Elsewhere it may be protecting against a low,
        // and dropping back to scheduled basal would remove that protection.
        guard settings.dosingMode == .basalTesting, previous != .basalTesting else { return }

        Task { await cancelAutomaticTempBasal() }
    }

    /// Clears a Trio-set temp so a basal test starts from the scheduled rate.
    private func cancelAutomaticTempBasal() async {
        guard let pump = pumpManager else { return }

        // A temp the user set on the pump is theirs to cancel.
        guard !isManualTempBasal else { return }
        guard case let .tempBasal(dose) = pump.status.basalDeliveryState, dose.automatic ?? true else { return }

        do {
            try await pump.enactTempBasal(unitsPerHour: 0, for: 0)
            info(.pump, "Temp basal cancelled for basal testing")
        } catch {
            warning(.pump, "Cancelling temp basal for basal testing failed", error: error)
            processError(APSError.pumpError(error))
        }
    }
}

extension BaseAPSManager: DoseProgressObserver {
    func doseProgressReporterDidUpdate(_ doseProgressReporter: DoseProgressReporter) {
        bolusProgress.send(Decimal(doseProgressReporter.progress.percentComplete))
        if doseProgressReporter.progress.isComplete {
            clearBolusReporter()
        }
    }
}

extension PumpManagerStatus {
    var pumpStatus: PumpStatus {
        let bolusing = bolusState != .noBolus
        // A halted patch or faulted pod reports .pumpInoperable; never loop against it.
        let suspended = basalDeliveryState.map { $0.isSuspended || $0 == .pumpInoperable } ?? true
        let type = suspended ? StatusType.suspended : (bolusing ? .bolusing : .normal)
        return PumpStatus(status: type, bolusing: bolusing, suspended: suspended, timestamp: Date())
    }
}
