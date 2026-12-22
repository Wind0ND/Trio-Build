import Combine
import CoreData
import DanaKit
import Foundation
import LoopKit
import LoopKitUI
import MedtrumKit
import MedtrumLifecycleKit
import MinimedKit
import MockKit
import MockKitUI
import OmnipodKit
import SwiftDate
import Swinject
import TandemKit
import UserNotifications

protocol DeviceDataManager: AnyObject {
    var glucoseSourceRevision: UUID { get set }
    var pumpManager: PumpManagerUI? { get set }
    var bluetoothManager: BluetoothStateManager { get }
    var loopInProgress: Bool { get set }
    var pumpDisplayState: CurrentValueSubject<PumpDisplayState?, Never> { get }
    var recommendsLoop: PassthroughSubject<Void, Never> { get }
    var bolusTrigger: CurrentValueSubject<BolusStatus, Never> { get }
    var manualTempBasal: PassthroughSubject<Bool, Never> { get }
    var suspended: PassthroughSubject<Bool, Never> { get }
    var errorSubject: PassthroughSubject<Error, Never> { get }
    var pumpName: CurrentValueSubject<String, Never> { get }
    var pumpExpiresAtDate: CurrentValueSubject<Date?, Never> { get }
    var pumpActivatedAtDate: CurrentValueSubject<Date?, Never> { get }

    func heartbeat(date: Date)
    func updatePumpBLEHeartbeat(lastCGMReadingDate: Date?, expectedCGMReadingInterval: TimeInterval?)
    func updateCGMHeartbeatCapability(providesBLEHeartbeat: Bool)
    func createBolusProgressReporter() -> DoseProgressReporter?
    var alertHistoryStorage: AlertHistoryStorage! { get }
}

private let accessLock = NSRecursiveLock(label: "BaseDeviceDataManager.accessLock")

struct ConfirmedPumpDeliveryObservation: Equatable {
    let manual: Bool
    let suspended: Bool

    static func confirmed(basal: PumpManagerStatus.BasalDeliveryState?, uncertain: Bool, isCurrentPump: Bool) -> Self? {
        guard isCurrentPump, !uncertain, let basal else { return nil }
        switch basal {
        case let .active(at):
            guard at != .distantPast else { return nil }
        case .tempBasal, .suspended: break
        default: return nil
        }
        return Self(manual: basal.isManualTempBasal, suspended: basal.isSuspended)
    }

    func permitsAutomaticDelivery(manualFlag: Bool) -> Bool { !manual && !manualFlag && !suspended }
}

final class BaseDeviceDataManager: DeviceDataManager, Injectable {
    private let processQueue = DispatchQueue.markedQueue(label: "BaseDeviceDataManager.processQueue", qos: .userInitiated)
    private static let legacyReservoirFile = "monitor/reservoir.json"
    @Injected() private var pumpHistoryStorage: PumpHistoryStorage!
    @Injected() private var pumpStatusStorage: PumpStatusStorage!
    @Injected() var alertHistoryStorage: AlertHistoryStorage!
    @Injected() private var storage: FileStorage!
    @Injected() private var broadcaster: Broadcaster!
    @Injected() private var glucoseStorage: GlucoseStorage!
    @Injected() private var settingsManager: SettingsManager!
    @Injected() private var bluetoothProvider: BluetoothStateManager!
    @Injected() private var trioAlertManager: TrioAlertManager!
    @Injected() private var deviceLogStore: DeviceLogStore!
    // lazy to avoid circular dependency (NightscoutManager → PumpHistoryStorage)
    private var resolver: Resolver?
    // serializes event batches: a PM may report again before the prior store finished
    private var pumpEventsTask: Task<Void, Never>?

    @Persisted(key: "BaseDeviceDataManager.lastSimulatorEventDate") var lastSimulatorEventDate: Date? = nil
    @Persisted(key: "BaseDeviceDataManager.lastEventDate") var lastEventDate: Date? = nil
    @SyncAccess(lock: accessLock) private var lastPumpEventQueryStart: Date? = nil
    @SyncAccess(lock: accessLock) @Persisted(key: "BaseDeviceDataManager.lastHeartBeatTime") var lastHeartBeatTime: Date =
        .distantPast

    let recommendsLoop = PassthroughSubject<Void, Never>()
    let bolusTrigger = CurrentValueSubject<BolusStatus, Never>(.noBolus)
    let errorSubject = PassthroughSubject<Error, Never>()
    let pumpNewStatus = PassthroughSubject<Void, Never>()
    let manualTempBasal = PassthroughSubject<Bool, Never>()
    let suspended = PassthroughSubject<Bool, Never>()

    @SyncAccess private var pumpUpdateCancellable: AnyCancellable?
    private var pumpUpdatePromise: Future<Bool, Never>.Promise?
    @SyncAccess var glucoseSourceRevision = UUID()
    @SyncAccess var loopInProgress: Bool = false

    var pumpManager: PumpManagerUI? {
        didSet {
            glucoseStorage.mockPumpConnected = pumpManager.map { $0 is MockPumpManager }
            lastPumpEventQueryStart = nil
            if let oldValue = oldValue {
                oldValue.pumpManagerDelegate = nil
                trioAlertManager?.unregister(managerIdentifier: oldValue.pluginIdentifier)
            }
            if let pumpManager = pumpManager {
                // Queue before delegate, so no delegate call lands on the default main queue
                pumpManager.delegateQueue = processQueue
                pumpManager.pumpManagerDelegate = self
                if let medtrum = pumpManager as? MedtrumPumpManager {
                    MedtrumBasalPulseHistory.shared.observe(rawState: medtrum.rawState)
                    medtrum.setHostRequiresAlarmAttachment(true)
                    medtrum.isCurrentBasalPulsePump = { [weak self, weak medtrum] in
                        guard let self, let medtrum else { return false }
                        return self.pumpManager === medtrum
                    }
                    medtrum.automaticBasalPulseEnabled = { [weak self, weak medtrum] in
                        guard let self, let medtrum else { return false }
                        return self.pumpManager === medtrum && self.settingsManager.settings.dosingMode.effectiveForPump(medtrum).usesBasalPulse
                    }
                    Task { @MainActor [weak self] in
                        HiroBasalPulseAlarms.shared.attach(medtrum,
                            issueAlert: { [weak self] alert in self?.trioAlertManager?.issueAlert(alert) },
                            retractAlert: { [weak self] identifier in self?.trioAlertManager?.retractAlert(identifier: identifier) })
                    }
                    medtrum.persistPendingDelivery = { [weak self, weak medtrum] in
                        guard let self, let medtrum else { throw CocoaError(.fileWriteUnknown) }
                        try self.processQueue.safeSync {
                            guard self.pumpManager === medtrum else { throw CocoaError(.fileWriteUnknown) }
                            try self._rawPumpManager.store(medtrum.rawValue)
                        }
                    }
                    medtrum.persistBasalRecovery = { [weak self, weak medtrum] transaction in
                        guard let self, let medtrum else { throw CocoaError(.fileWriteUnknown) }
                        try self.processQueue.safeSync {
                            guard self.pumpManager === medtrum else { throw CocoaError(.fileWriteUnknown) }
                            try transaction { candidate in
                                try self._rawPumpManager.store(["managerIdentifier": medtrum.pluginIdentifier, "state": candidate])
                            }
                        }
                    }
                }

                // Re-apply the latest CGM-aligned heartbeat request to a freshly set pump
                if let heartbeatRequest = lastPumpHeartbeatRequest {
                    pumpManager.setBLEHeartbeatRequest(heartbeatRequest)
                }

                trioAlertManager?.register(responder: pumpManager, for: pumpManager.pluginIdentifier)
                trioAlertManager?.register(soundVendor: pumpManager, for: pumpManager.pluginIdentifier)

                /// Since the pump manager has been successfully instantiated from its saved state,
                /// copy its rawValue to rawPumpManager which will be saved to persistant storage.
                processQueue.async {
                    guard self.pumpManager === pumpManager else { return }
                    self.rawPumpManager = pumpManager.rawValue
                    UserDefaults.standard.clearLegacyPumpManagerRawValue()
                }

                pumpDisplayState.value = PumpDisplayState(name: pumpManager.localizedTitle, image: pumpManager.smallImage)
                pumpName.send(pumpManager.localizedTitle)
                info(.pump, "Pump set: \(pumpManager.pluginIdentifier)")

                var modifiedPreferences = settingsManager.preferences
                let bolusIncrement = Decimal(
                    pumpManager.supportedBolusVolumes.first ??
                        Double(
                            settingsManager.preferences
                                .bolusIncrement
                        )
                )
                modifiedPreferences
                    .bolusIncrement = bolusIncrement > 0 ? bolusIncrement : 0.1
                storage.save(modifiedPreferences, as: OpenAPS.Settings.preferences)

                // Ensure the pump manager's delivery limits always reflect the user's
                // current settings. Without this, the active pump manager instance
                // may use a stale or default value from deserialized state
                // — silently rejecting temp basals that oref correctly
                // determines are within the user's configured maxBasal.
                let pumpSettings = settingsManager.pumpSettings
                let deliveryLimits = DeliveryLimits(
                    maximumBasalRate: LoopQuantity(unit: .internationalUnitsPerHour, doubleValue: Double(pumpSettings.maxBasal)),
                    maximumBolus: LoopQuantity(unit: .internationalUnit, doubleValue: Double(pumpSettings.maxBolus))
                )

                processQueue.async {
                    pumpManager.syncDeliveryLimits(limits: deliveryLimits) { result in
                        if case let .failure(error) = result {
                            warning(.pump, "Syncing delivery limits to the pump failed", error: error)
                        }
                    }
                }

                if let medtrumPump = pumpManager as? MedtrumPumpManager {
                    // Medtrum's state.patchExpiresAt is actually lifespan + grace
                    // keeping this in line with omnipod, we will use just the lifetime
                    // i.e., state.patchGracePeriodFrom
                    guard let endTime = medtrumPump.state.patchGracePeriodFrom else {
                        pumpExpiresAtDate.send(nil)
                        return
                    }
                    pumpExpiresAtDate.send(endTime)

                    switch medtrumPump.state.expiryMode {
                    case .default:
                        pumpActivatedAtDate.send(nil)
                    case .extended:
                        pumpActivatedAtDate.send(medtrumPump.state.patchActivatedAt)
                    }
                }
                if let omni = pumpManager as? OmniPumpManager {
                    guard let endTime = omni.state.podState?.expiresAt else {
                        pumpExpiresAtDate.send(nil)
                        return
                    }
                    pumpExpiresAtDate.send(endTime)
                }
                if let simulatorPump = pumpManager as? MockPumpManager {
                    pumpDisplayState.value = PumpDisplayState(name: simulatorPump.localizedTitle, image: simulatorPump.smallImage)
                    pumpName.send(simulatorPump.localizedTitle)
                    DispatchQueue.main.async {
                        self.broadcaster.notify(PumpReservoirObserver.self, on: .main) {
                            $0.pumpReservoirDidChange(Decimal(simulatorPump.state.reservoirUnitsRemaining))
                        }
                    }
                    // Seed the battery row so the simulator shows one before its first status
                    // update; `pumpManager(_:didUpdate:oldStatus:)` keeps it current from here.
                    storeBatteryStatus(simulatorPump.status)
                }
            } else {
                info(.pump, oldValue == nil ? "No pump configured" : "Pump removed")
                if oldValue != nil { pumpStatusStorage.storePumpRemoved() }
                pumpDisplayState.value = nil
                pumpExpiresAtDate.send(nil)
                pumpActivatedAtDate.send(nil)
                pumpName.send("")
                // Reset bolusIncrement setting to default value, which is 0.1 U
                var modifiedPreferences = settingsManager.preferences
                modifiedPreferences.bolusIncrement = 0.1
                storage.save(modifiedPreferences, as: OpenAPS.Settings.preferences)
                // Remove OpenAPS_Battery entries
                Task {
                    let context = CoreDataStack.shared.newTaskContext()
                    context.name = "deleteBatteryEntries"
                    await context.perform {
                        let fetchRequest: NSFetchRequest<OpenAPS_Battery> = OpenAPS_Battery.fetchRequest()

                        do {
                            let batteryEntries = try context.fetch(fetchRequest)

                            for entry in batteryEntries {
                                context.delete(entry)
                            }

                            guard context.hasChanges else { return }
                            try context.save()

                        } catch {
                            warning(.storage, "Deleting pump battery entries failed", error: error)
                        }
                    }
                }
            }
        }
    }

    @PersistedProperty(key: "PumpManagerState") var rawPumpManager: PumpManager.RawValue?

    /// The pump manager the user deleted, read and written on processQueue only. Its state updates
    /// can still arrive after deletion, and saving one would bring the pump back at the next launch.
    private weak var deletedPumpManager: AnyObject?

    @SyncAccess private var lastPumpHeartbeatRequest: PumpHeartbeatRequest?
    @SyncAccess private var cgmProvidesBLEHeartbeat = false
    private var appActiveCancellable: AnyCancellable?

    var bluetoothManager: BluetoothStateManager { bluetoothProvider }

    var hasBLEHeartbeat: Bool {
        (pumpManager as? MockPumpManager) == nil
    }

    let pumpDisplayState = CurrentValueSubject<PumpDisplayState?, Never>(nil)
    let pumpExpiresAtDate = CurrentValueSubject<Date?, Never>(nil)
    let pumpActivatedAtDate = CurrentValueSubject<Date?, Never>(nil)
    let pumpName = CurrentValueSubject<String, Never>("Pump")

    init(resolver: Resolver) {
        self.resolver = resolver
        injectServices(resolver)
        removeLegacyReservoirFile()
        setupPumpManager()
        UIDevice.current.isBatteryMonitoringEnabled = true

        // Refresh the pump's heartbeat schedule on foreground, matching Loop's didBecomeActive
        appActiveCancellable = Foundation.NotificationCenter.default
            .publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.updatePumpBLEHeartbeat(
                    lastCGMReadingDate: self.glucoseStorage.lastGlucoseDate(),
                    expectedCGMReadingInterval: self.lastPumpHeartbeatRequest?.expectedCGMReadingInterval
                )
            }
    }

    private func removeLegacyReservoirFile() { // FIXME: this can be removed in later releases
        storage.remove(Self.legacyReservoirFile)
    }

    func setupPumpManager() {
        let saved = rawPumpManager ?? UserDefaults.standard.legacyPumpManagerRawValue
        if let pumpManagerRawValue = saved {
            guard let restored = Self.pumpManagerFromRawValue(pumpManagerRawValue) else {
                warning(.pump, "Cannot restore the saved pump configuration; preserving it for recovery")
                return
            }
            pumpManager = restored
        } else {
            pumpManager = nil
        }
    }

    func createBolusProgressReporter() -> DoseProgressReporter? {
        pumpManager?.createBolusProgressReporter(reportingOn: processQueue)
    }

    func updateCGMHeartbeatCapability(providesBLEHeartbeat: Bool) {
        cgmProvidesBLEHeartbeat = providesBLEHeartbeat
        // A CGM with its own heartbeat relieves the pump; retract any standing request
        if providesBLEHeartbeat {
            lastPumpHeartbeatRequest = nil
            pumpManager?.setBLEHeartbeatRequest(nil)
        }
    }

    func updatePumpBLEHeartbeat(lastCGMReadingDate: Date?, expectedCGMReadingInterval: TimeInterval?) {
        guard !cgmProvidesBLEHeartbeat else {
            lastPumpHeartbeatRequest = nil
            pumpManager?.setBLEHeartbeatRequest(nil)
            return
        }
        // Tell the pump when the next CGM reading is due so it can align its BLE heartbeat (LoopKit#599)
        let request = PumpHeartbeatRequest(
            lastCGMReadingDate: lastCGMReadingDate,
            expectedCGMReadingInterval: expectedCGMReadingInterval ?? .minutes(5)
        )
        lastPumpHeartbeatRequest = request
        pumpManager?.setBLEHeartbeatRequest(request)
    }

    func heartbeat(date: Date) {
        guard pumpUpdateCancellable == nil else {
            debug(.pump, "Pump update skipped: one is already running")
            return
        }

        guard !loopInProgress else {
            debug(.pump, "Pump update skipped: loop is running")
            return
        }

        func update(_: Future<Bool, Never>.Promise?) {}

        processQueue.safeSync {
            lastHeartBeatTime = date
            updatePumpData()
        }
    }

    private func updatePumpData() {
        guard let pumpManager = pumpManager else {
            debug(.pump, "Pump update skipped: no pump configured")
            updateUpdateFinished(false)
            return
        }

        debug(.pump, "Updating pump data")
        processQueue.safeSync {
            pumpManager.ensureCurrentPumpData { _ in
                guard self.pumpManager.map({ ObjectIdentifier($0) }) == ObjectIdentifier(pumpManager) else { return }
                debug(.pump, "Pump data updated")
                self.updateUpdateFinished(true)
            }
        }
    }

    private func updateUpdateFinished(_ recommendsLoop: Bool) {
        pumpUpdateCancellable = nil
        pumpUpdatePromise = nil
        if !recommendsLoop {
            debug(.loop, "Requesting loop without fresh pump data")
        }
        self.recommendsLoop.send()
    }

    public func pumpManagerTypeByIdentifier(_ identifier: String) -> PumpManagerUI.Type? {
        DeviceCatalog.pumpManagersByIdentifier[identifier]
    }

    static func pumpManagerFromRawValue(_ rawValue: [String: Any]) -> PumpManagerUI? {
        guard let rawState = rawValue["state"] as? PumpManager.RawStateValue,
              let Manager = pumpManagerTypeFromRawValue(rawValue)
        else {
            return nil
        }

        return Manager.init(rawState: rawState) as? PumpManagerUI
    }

    private static func pumpManagerTypeFromRawValue(_ rawValue: [String: Any]) -> PumpManager.Type? {
        guard let managerIdentifier = rawValue["managerIdentifier"] as? String else {
            return nil
        }

        /// Falls back to `legacyIdentifierPrefixes`, which is how state persisted by the retired "Omnipod"
        /// (OmniKit) and "Omnipod-DASH" (OmniBLE) managers still resolves to the universal OmnipodKit manager.
        return DeviceCatalog.pumpEntry(forPersistedIdentifier: managerIdentifier)?.manager
    }
}

// MARK: - PumpManagerDelegate

extension BaseDeviceDataManager: PumpManagerDelegate {
    var automaticDosingEnabled: Bool {
        settingsManager.settings.dosingMode.automation != .off // Trio may command the pump
    }

    // Display-only hint for pump UIs; Trio doesn't report one.
    var automatedTreatmentState: AutomatedTreatmentState? { nil }

    func pumpManager(
        _: LoopKit.PumpManager,
        didRequestBasalRateScheduleChange _: LoopKit.BasalRateSchedule,
        completion _: @escaping (Error?) -> Void
    ) {
        debug(.pump, "Pump requested a basal schedule change; not supported")
    }

    func pumpManagerPumpWasReplaced(_: PumpManager) {
        info(.pump, "Pump replaced")
    }

    var detectedSystemTimeOffset: TimeInterval {
        // trustedTimeChecker.detectedSystemTimeOffset
        0
    }

    func pumpManager(_: PumpManager, didAdjustPumpClockBy adjustment: TimeInterval) {
        info(.pump, "Pump clock adjusted by \(Int(adjustment)) s")
    }

    func pumpManagerDidUpdateState(_ pumpManager: PumpManager) {
        if let deletedPumpManager, deletedPumpManager === (pumpManager as AnyObject) {
            debug(.pump, "Ignoring a state update from the deleted pump manager")
            return
        }
        guard self.pumpManager === pumpManager else { return }
        let raw = pumpManager.rawValue
        rawPumpManager = raw
        if let pulsePump = pumpManager as? HiroPumpCapabilities, let state = raw["state"] as? PumpManager.RawStateValue {
            pulsePump.hiroObserveBasalPulseHistory(rawState: state)
        }
        pumpName.send(pumpManager.localizedTitle)
    }

    /// heartbeat with pump occurs some issues in the backgroundtask - so never used
    func pumpManagerBLEHeartbeatDidFire(_: PumpManager) {
        debug(.pump, "Pump BLE heartbeat fired")
    }

    func pumpManagerMustProvideBLEHeartbeat(_: PumpManager) -> Bool {
        !cgmProvidesBLEHeartbeat
    }

    /// Persists the pump's battery level for the home-screen battery pill.
    ///
    /// Updates the most recent row from the last 30 minutes rather than appending one per status
    /// update. A pump that does not report a battery (e.g. a pod) still writes a row, with
    /// `display` false, which is what hides the pill.
    private func storeBatteryStatus(_ status: PumpManagerStatus) {
        let percent = Int((status.pumpBatteryChargeRemaining ?? 1) * 100)
        let display = status.pumpBatteryChargeRemaining != nil

        let context = CoreDataStack.shared.newTaskContext()
        context.name = "storeBatteryStatus"
        context.perform {
            let fetchRequest: NSFetchRequest<OpenAPS_Battery> = OpenAPS_Battery.fetchRequest()
            fetchRequest.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
            fetchRequest.predicate = NSPredicate.predicateFor30MinAgo
            fetchRequest.fetchLimit = 1

            do {
                let results = try context.fetch(fetchRequest)
                let batteryToStore: OpenAPS_Battery

                if let existingBattery = results.first {
                    batteryToStore = existingBattery
                } else {
                    batteryToStore = OpenAPS_Battery(context: context)
                    batteryToStore.id = UUID()
                }

                batteryToStore.date = Date()
                batteryToStore.percent = Double(percent)
                batteryToStore.voltage = nil
                batteryToStore.status = percent > 10 ? BatteryState.normal.rawValue : BatteryState.low.rawValue
                batteryToStore.display = display

                guard context.hasChanges else { return }
                try context.save()
            } catch {
                warning(.storage, "Saving pump battery status failed", error: error)
            }
        }
    }

    func pumpManager(_ pumpManager: PumpManager, didUpdate status: PumpManagerStatus, oldStatus: PumpManagerStatus) {
        dispatchPrecondition(condition: .onQueue(processQueue))
        guard self.pumpManager.map({ ObjectIdentifier($0) }) == ObjectIdentifier(pumpManager) else {
            debug(.pump, "Ignoring status from a detached pump")
            return
        }
        debug(
            .pump,
            "Pump status: bolusing \(status.bolusState != .noBolus), suspended \(status.basalDeliveryState?.isSuspended ?? false), battery \(status.pumpBatteryChargeRemaining.map { "\(Int($0 * 100))%" } ?? "n/a")"
        )
        if let isSuspended = status.basalDeliveryState?.isSuspended,
           isSuspended != oldStatus.basalDeliveryState?.isSuspended
        {
            info(.pump, isSuspended ? "Pump suspended" : "Pump resumed")
        }
        if status.deliveryIsUncertain, !oldStatus.deliveryIsUncertain {
            warning(.pump, "Pump delivery is uncertain")
        }

        if !status.deliveryIsUncertain, !pumpManager.status.deliveryIsUncertain {
            do {
                if let episode = try HiroDeliveryConfirmationWindow.shared.current(),
                   let capabilities = pumpManager as? HiroPumpCapabilities,
                   !capabilities.hiroIsInoperablePump,
                   let key = capabilities.hiroPumpConfirmationKey,
                   episode.pump == key,
                   let confirmedAt = capabilities.hiroLastConfirmedSyncAt {
                    (resolver?.resolve(TrioAlertManager.self) as? HiroDeliveryConfirmationResolving)?
                        .resolveDeliveryConfirmation(pump: key, confirmedAt: confirmedAt,
                            deliveryIsUncertain: pumpManager.status.deliveryIsUncertain)
                }
            } catch {
                warning(.alerts, "Could not inspect pending delivery confirmation", error: error)
            }
        }

        // Before any of the pump-specific branches below, which return early.
        storeBatteryStatus(status)
        pumpStatusStorage.storePumpStatus(status)

        bolusTrigger.send(BolusStatus(status.bolusState))

        let observed = ConfirmedPumpDeliveryObservation.confirmed(basal: status.basalDeliveryState,
            uncertain: status.deliveryIsUncertain, isCurrentPump: true)
        if let observed { suspended.send(observed.suspended) }

        if status.insulinType != oldStatus.insulinType {
            settingsManager.updateInsulinCurve(status.insulinType)
        }

        // Check if manual temp basal is active
        if let observed {
            if observed.manual { debug(.pump, "Manual temp basal active") }
            manualTempBasal.send(observed.manual)
        }

        if let medtrumPump = pumpManager as? MedtrumPumpManager {
            broadcaster.notify(PumpReservoirObserver.self, on: processQueue) {
                $0.pumpReservoirDidChange(medtrumPump.currentReservoir)
            }

            // Medtrum's state.patchExpiresAt is actually lifespan + grace
            // keeping this in line with omnipod, we will use just the lifetime
            // i.e., state.patchGracePeriodFrom
            guard let endTime = medtrumPump.state.patchGracePeriodFrom else {
                pumpExpiresAtDate.send(nil)
                return
            }
            pumpExpiresAtDate.send(endTime)

            switch medtrumPump.state.expiryMode {
            case .default:
                pumpActivatedAtDate.send(nil)
            case .extended:
                pumpActivatedAtDate.send(medtrumPump.state.patchActivatedAt)
            }
        }

        if let omni = pumpManager as? OmniPumpManager {
            broadcaster.notify(PumpReservoirObserver.self, on: processQueue) {
                $0.pumpReservoirDidChange(omni.currentReservoir)
            }

            guard let endTime = omni.state.podState?.expiresAt else {
                pumpExpiresAtDate.send(nil)
                return
            }
            pumpExpiresAtDate.send(endTime)

            if let startTime = omni.state.podState?.activatedAt {
                storage.save(startTime, as: OpenAPS.Monitor.podAge)
            }
        }

        if let simulatorPump = pumpManager as? MockPumpManager {
            broadcaster.notify(PumpReservoirObserver.self, on: processQueue) {
                $0.pumpReservoirDidChange(Decimal(simulatorPump.state.reservoirUnitsRemaining))
            }
        }
    }

    func pumpManagerWantsDeletion(_ pumpManager: PumpManager) async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            processQueue.async {
                defer { continuation.resume() }
                guard self.pumpManager === pumpManager else { return }
                do {
                    try self._rawPumpManager.remove()
                    UserDefaults.standard.clearLegacyPumpManagerRawValue()
                } catch {
                    warning(.storage, "Could not remove the saved pump configuration", error: error)
                    self.errorSubject.send(error)
                    return
                }
                self.deletedPumpManager = pumpManager as AnyObject
                self.pumpManager = nil
                // pumpManager's didSet keeps the saved state, so a manager that fails to decode at launch
                // is not wiped. A deletion is the one case that must clear it, or the pump comes back
                // at the next launch.
                self.rawPumpManager = nil
                UserDefaults.standard.clearLegacyPumpManagerRawValue()
                self.broadcaster.notify(PumpDeactivatedObserver.self, on: self.processQueue) {
                    $0.pumpDeactivatedDidChange()
                }
            }
        }
    }

    func pumpManager(_: PumpManager, didUpdatePumpRecordsBasalProfileStartEvents _: Bool) {}

    func pumpManager(_ reportingPump: PumpManager, didError error: PumpManagerError) {
        dispatchPrecondition(condition: .onQueue(processQueue))
        guard let current = pumpManager, ObjectIdentifier(current) == ObjectIdentifier(reportingPump) else { return }
        warning(.pump, "Pump error", description: error.failureReason, error: error)
        errorSubject.send(error)
    }

    func pumpManager(
        _ reportingPump: PumpManager,
        hasNewPumpEvents events: [NewPumpEvent],
        lastReconciliation _: Date?,
        replacePendingEvents: Bool,
        completion: @escaping (_ error: Error?) -> Void
    ) {
        dispatchPrecondition(condition: .onQueue(processQueue))

        // State notifications bounce through main; an event can arrive first.
        // Capture the locked source snapshot before this batch can reach storage.
        if let pulsePump = reportingPump as? HiroPumpCapabilities {
            pulsePump.hiroObserveBasalPulseHistory()
        }
        let coveredSince = lastPumpEventQueryStart
        pumpEventsTask = Task { [previousBatch = pumpEventsTask] in
            await previousBatch?.value
            do {
                // filter buggy TBRs > maxBasal from MDT
                let events = events.filter {
                    // type is optional...
                    guard let type = $0.type, type == .tempBasal else { return true }
                    return PumpEventAcceptance.acceptsTemporaryBasal(
                        rate: $0.dose?.unitsPerHour ?? 0,
                        configuredMaximum: Double(settingsManager.pumpSettings.maxBasal),
                        isMedtrum: (reportingPump as? HiroPumpCapabilities)?.hiroUsesUnboundedPumpTempBasal == true
                    )
                }
                debug(.pump, "Storing \(events.count) new pump events")
                let purgedUploadedIds = try await pumpHistoryStorage.storePumpEvents(
                    events,
                    replacePendingEvents: replacePendingEvents,
                    simulated: reportingPump is MockPumpManager,
                    coveredSince: coveredSince
                )
                if let queryDate = Self.pumpEventQueryDate(after: events) {
                    if reportingPump is MockPumpManager { lastSimulatorEventDate = queryDate }
                    else { lastEventDate = queryDate }
                }
                completion(nil)
                // the pump withdrew these events; remove their NS treatments
                if !purgedUploadedIds.isEmpty, let nightscoutManager = resolver?.resolve(NightscoutManager.self) {
                    // detached: remote cleanup must not delay the next event batch
                    Task {
                        for id in purgedUploadedIds {
                            await nightscoutManager.deleteInsulin(withID: id)
                        }
                    }
                }
            } catch {
                warning(.storage, "Storing pump events failed", error: error)
                completion(error)
            }
        }
    }

    func pumpManager(
        _: PumpManager,
        didReadReservoirValue units: Double,
        at _: Date,
        completion: @escaping (Result<
            (newValue: ReservoirValue, lastValue: ReservoirValue?, areStoredValuesContinuous: Bool),
            Error
        >) -> Void
    ) {
        dispatchPrecondition(condition: .onQueue(processQueue))
        debug(.pump, "Reservoir \(units) U")
        broadcaster.notify(PumpReservoirObserver.self, on: processQueue) {
            $0.pumpReservoirDidChange(Decimal(units))
        }

        completion(.success((
            newValue: Reservoir(startDate: Date(), unitVolume: units),
            lastValue: nil,
            areStoredValuesContinuous: true
        )))
    }

    func pumpManagerRecommendsLoop(_: PumpManager) {
        dispatchPrecondition(condition: .onQueue(processQueue))
        debug(.pump, "Pump recommends loop")
        guard let promise = pumpUpdatePromise else {
            debug(.pump, "Loop recommendation ignored: no pump update pending")
            return
        }
        promise(.success(true))
    }

    func startDateToFilterNewPumpEvents(for pump: PumpManager) -> Date {
        let last = pump is MockPumpManager ? lastSimulatorEventDate : lastEventDate
        let startDate = last?.addingTimeInterval(-15.minutes.timeInterval) ??
            Date().addingTimeInterval(-2.hours.timeInterval)
        lastPumpEventQueryStart = startDate
        return startDate
    }

    /// LoopKit DoseStore rule: advance only on finalized events, never past the earliest pending one
    static func pumpEventQueryDate(after events: [NewPumpEvent]) -> Date? {
        guard let lastFinalDate = events.filter({ $0.dose?.isMutable != true }).map(\.date).max() else { return nil }
        let firstMutableDate = events.filter({ $0.dose?.isMutable == true }).map(\.date).min()
        return min(firstMutableDate ?? lastFinalDate, lastFinalDate)
    }
}

// MARK: - DeviceManagerDelegate

extension BaseDeviceDataManager: DeviceManagerDelegate {
    nonisolated func issueAlert(_ alert: Alert) {
        debug(.alerts, "Pump alert issued: \(alert.identifier.alertIdentifier)")
        processQueue.async { self.trioAlertManager.issueAlert(alert) }
    }

    nonisolated func retractAlert(identifier: Alert.Identifier) {
        debug(.alerts, "Pump alert retracted: \(identifier.alertIdentifier)")
        processQueue.async { self.trioAlertManager.retractAlert(identifier: identifier) }
    }

    func doesIssuedAlertExist(identifier _: Alert.Identifier) async throws -> Bool { false }

    func lookupAllUnretracted(managerIdentifier _: String) async throws -> [PersistedAlert] { [] }

    func lookupAllUnacknowledgedUnretracted(managerIdentifier _: String) async throws -> [PersistedAlert] { [] }

    func recordRetractedAlert(_: Alert, at _: Date) async throws {}

    func removeNotificationRequests(for _: DeviceManager, identifiers: [String]) {
        DispatchQueue.main.async {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }

    func deviceManager(
        _ manager: DeviceManager,
        logEventForDeviceIdentifier deviceIdentifier: String?,
        type: DeviceLogEntryType,
        message: String,
        completion: ((Error?) -> Void)?
    ) {
        deviceLogStore.log(
            managerIdentifier: manager.pluginIdentifier,
            deviceIdentifier: deviceIdentifier,
            type: type,
            message: message,
            completion: completion
        )
    }
}

// extension BaseDeviceDataManager: AlertPresenter {
//    func issueAlert(_: Alert) {}
//    func retractAlert(identifier _: Alert.Identifier) {}
// }

// MARK: Others

extension PumpManager {
    /// The reservoir level held in the pump manager's own state, nil when it has none.
    /// 0xDEADBEEF stands for an Omnipod reading above 50 U.
    var currentReservoir: Decimal? {
        switch self {
        case let medtrum as MedtrumPumpManager:
            // MedtrumKit keeps the last patch's reservoir until a new patch is activated
            return medtrum.state.patchSessionEnded ? nil : Decimal(medtrum.state.reservoir)
        case let omni as OmniPumpManager:
            guard let podState = omni.state.podState else { return nil }
            guard let level = podState.lastInsulinMeasurements?.reservoirLevel, level <= 50 else { return 0xDEAD_BEEF }
            return Decimal(level)
        case let dana as DanaKitPumpManager:
            // pumpTime is set on the first sync, after the same connection has read the reservoir
            return dana.state.pumpTime == nil ? nil : Decimal(dana.state.reservoirLevel)
        case let minimed as MinimedPumpManager:
            return minimed.state.lastReservoirReading.map { Decimal($0.units) }
        case let tandem as TandemPumpManager:
            return tandem.reservoirLevel.map { Decimal($0.unitVolume) }
        case let mock as MockPumpManager:
            return Decimal(mock.state.reservoirUnitsRemaining)
        default:
            return nil
        }
    }
}

protocol PumpReservoirObserver {
    func pumpReservoirDidChange(_ reservoir: Decimal?)
}

protocol PumpDeactivatedObserver {
    func pumpDeactivatedDidChange()
}
