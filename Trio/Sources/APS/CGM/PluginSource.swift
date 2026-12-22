import AccuChekKit
import Combine
import EversenseKit
import Foundation
import G6SensorCore
import G6SensorKit
import G7SensorKit
import LibreLoop
import LibreTransmitter
import LoopKit
import LoopKitUI
import OttaiKit
import HiroSibionicsKit
import SyaiKit

/// Home and the interruption watchdog use the same sensor clocks. A countdown
/// without a verified start can be displayed but cannot defer an alert.
enum CGMWarmup {
    static func dates(manager: CGMManagerUI?, source: GlucoseSource?) -> (start: Date?, end: Date)? {
        let start: Date?
        let end: Date?
        if let source = source as? AppGroupSource {
            let info = source.xDrip4iOSCGMState.value
            guard info?.presentation(at: Date())?.isWarmingUp == true else { return nil }
            start = info?.sensor?.startedAt
            end = info?.sensor?.warmupEndsAt
        } else if let capabilities = manager as? HiroCGMCapabilities, let dates = capabilities.hiroWarmupDates {
            start = dates.start
            end = dates.end
        } else {
            return nil
        }
        guard let end, end > Date() else { return nil }
        return (start, end)
    }

    static func confirmed(for provider: FetchGlucoseManager) -> DateInterval? {
        let manager = provider.cgmManager
        let source = provider.glucoseSource
        if provider.cgmGlucoseSourceType == .plugin {
            guard let capabilities = manager as? HiroCGMCapabilities, source is PluginSource else { return nil }
            guard capabilities.hiroConfirmsWarmup else { return nil }
        } else if !(source is AppGroupSource) {
            return nil
        }
        guard let dates = dates(manager: manager, source: source), let start = dates.start, start < dates.end else { return nil }
        return DateInterval(start: start, end: dates.end)
    }
}

/// Thread-safe one-shot Combine publisher that invokes `action` only after downstream demand
/// and completes without emitting a value. Avoids `Combine.Future`'s eager cross-queue race
/// between `promise(.success([]))` and `Future.Conduit.subscribe`/`request`.
struct PluginFetchPublisher: Publisher {
    typealias Output = [BloodGlucose]
    typealias Failure = Never

    let queue: DispatchQueue
    let action: (@escaping @Sendable () -> Void) -> Void

    func receive<S>(subscriber: S) where S: Subscriber, Never == S.Failure, [BloodGlucose] == S.Input {
        let subscription = PluginFetchSubscription(subscriber: subscriber, queue: queue, action: action)
        subscriber.receive(subscription: subscription)
    }

    private final class PluginFetchSubscription<S: Subscriber>: Subscription, @unchecked Sendable
        where S.Input == [BloodGlucose], S.Failure == Never
    {
        private let lock = NSLock()
        private let queue: DispatchQueue
        private var subscriber: S?
        private var action: ((@escaping @Sendable () -> Void) -> Void)?
        private var started = false
        private var cancelled = false

        init(subscriber: S, queue: DispatchQueue, action: @escaping (@escaping @Sendable () -> Void) -> Void) {
            self.subscriber = subscriber
            self.queue = queue
            self.action = action
        }

        func request(_ demand: Subscribers.Demand) {
            guard demand > .none else { return }
            let work: ((@escaping @Sendable () -> Void) -> Void)?
            lock.lock()
            if started || cancelled {
                work = nil
            } else {
                started = true
                work = action
                action = nil
            }
            lock.unlock()

            guard let work else { return }
            queue.async { [weak self] in
                guard let self, !self.isCancelled() else { return }
                work { [weak self] in
                    self?.finish()
                }
            }
        }

        func cancel() {
            lock.lock()
            cancelled = true
            subscriber = nil
            action = nil
            lock.unlock()
        }

        private func isCancelled() -> Bool {
            lock.lock()
            defer { lock.unlock() }
            return cancelled
        }

        private func finish() {
            let target: S?
            lock.lock()
            if cancelled {
                target = nil
            } else {
                cancelled = true
                target = subscriber
                subscriber = nil
            }
            lock.unlock()
            target?.receive(completion: .finished)
        }
    }
}

final class PluginSource: GlucoseSource {
    private let processQueue = DispatchQueue(label: "CGMPluginSource.processQueue")
    private let glucoseStorage: GlucoseStorage!
    private let deviceLogStore: DeviceLogStore
    var glucoseManager: FetchGlucoseManager?

    let cgmDisplayState = CurrentValueSubject<CgmDisplayState?, Never>(nil)
    let cgmProgressHighlight = CurrentValueSubject<DeviceLifecycleProgress?, Never>(nil)

    var cgmManager: CGMManagerUI? {
        didSet { publishCGMStatus() }
    }

    var cgmHasValidSensorSession: Bool = false

    init(glucoseStorage: GlucoseStorage, glucoseManager: FetchGlucoseManager, deviceLogStore: DeviceLogStore) {
        self.glucoseStorage = glucoseStorage
        self.deviceLogStore = deviceLogStore
        self.glucoseManager = glucoseManager

        cgmManager = glucoseManager.cgmManager
        cgmManager?.delegateQueue = processQueue
        cgmManager?.cgmManagerDelegate = self
        // didSet doesn't fire from the defining class's own init.
        publishCGMStatus()
    }

    /// Republishes the manager's lifecycle/highlight to the subjects.
    /// Called from `cgmManager.didSet` and after delegate state updates.
    func publishCGMStatus() {
        if let highlight = cgmManager?.cgmStatusHighlight {
            cgmDisplayState.value = CgmDisplayState(
                localizedMessage: highlight.localizedMessage,
                imageName: highlight.imageName,
                status: CgmDisplayStatus.from(highlight.state)
            )
        } else {
            cgmDisplayState.value = nil
        }
        cgmProgressHighlight.value = cgmManager?.cgmLifecycleProgress
    }

    /// Function that fetches blood glucose data
    /// This function combines two data fetching mechanisms (`callBLEFetch` and `fetchIfNeeded`) into a single publisher.
    /// It returns the first non-empty result from either of the sources within a 5-minute timeout period.
    /// If no valid data is fetched within the timeout, it returns an empty array.
    ///
    /// - Parameter timer: An optional `DispatchTimer` (not used in the function but can be used to trigger fetch logic).
    /// - Returns: An `AnyPublisher` that emits an array of `BloodGlucose` values or an empty array if an error occurs or the timeout is reached.
    func fetch(_: DispatchTimer?) -> AnyPublisher<[BloodGlucose], Never> {
        fetchIfNeeded()
            .timeout(60 * 5, scheduler: processQueue, options: nil, customError: nil)
            .replaceError(with: [])
            .eraseToAnyPublisher()
    }

    func fetchIfNeeded() -> AnyPublisher<[BloodGlucose], Never> {
        PluginFetchPublisher(queue: processQueue) { [weak self] done in
            guard let manager = self?.cgmManager else { done(); return }
            // Native plugin CGMs deliver readings via the identity-checked delegate.
            manager.fetchNewDataIfNeeded { _ in done() }
        }
        .eraseToAnyPublisher()
    }

    deinit {
        // dexcomManager.transmitter.stopScanning()
    }
}

extension PluginSource: CGMManagerDelegate {
    func deviceManager(
        _ manager: LoopKit.DeviceManager,
        logEventForDeviceIdentifier deviceIdentifier: String?,
        type: LoopKit.DeviceLogEntryType,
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

    /// Forwards CGMManager-issued alerts into the unified `TrioAlertManager`
    /// pipeline so they get the same in-app banner + UN scheduling + history
    /// logging treatment as everything else. Used to be a no-op; on
    /// dev-libre3 / LibreLoop builds that meant CGM-issued alerts (sensor
    /// failure, signal loss, expiry, etc.) silently dropped.
    nonisolated func issueAlert(_ alert: LoopKit.Alert) {
        processQueue.async { self.glucoseManager?.trioAlertManager?.issueAlert(alert) }
    }

    nonisolated func retractAlert(identifier: LoopKit.Alert.Identifier) {
        processQueue.async { self.glucoseManager?.trioAlertManager?.retractAlert(identifier: identifier) }
    }

    /// LoopKit asks this on reconnect to avoid re-issuing an alert that's
    /// still live. `TrioAlertManager` deduplicates downstream via its own
    /// throttler and live-alert table, so answering "no" here is safe — at
    /// worst we get one duplicate banner, which the throttler suppresses.
    func doesIssuedAlertExist(identifier _: LoopKit.Alert.Identifier) async throws -> Bool {
        false
    }

    func lookupAllUnretracted(managerIdentifier _: String) async throws -> [LoopKit.PersistedAlert] {
        []
    }

    func lookupAllUnacknowledgedUnretracted(managerIdentifier _: String) async throws -> [LoopKit.PersistedAlert] {
        []
    }

    /// LoopKit calls this when a manager itself decides an alert is no
    /// longer relevant. Mirror the action on our pipeline so the in-app
    /// banner, scheduled UN, and history all clear.
    nonisolated func recordRetractedAlert(_ alert: LoopKit.Alert, at _: Date) async throws {
        processQueue.async { self.glucoseManager?.trioAlertManager?.retractAlert(identifier: alert.identifier) }
    }

    /// Trio's watch reads a CGM itself from its shared configuration (`WatchCGMHost`), so the CGM may offer
    /// Read on Apple Watch.
    func supportsWatchDirectRead(for _: CGMManager) -> Bool { true }

    func cgmManagerWantsDeletion(_ manager: CGMManager) async {
        info(.cgm, "CGM \(manager.pluginIdentifier) requested removal")
        let revision = glucoseManager?.recoverySourceRevision
        await glucoseManager?.deleteGlucoseSource(ifManager: ObjectIdentifier(manager as AnyObject), source: ObjectIdentifier(self), revision: revision)
    }

    func cgmManager(_ manager: CGMManager, hasNew readingResult: CGMReadingResult) {
        let revision = glucoseManager?.recoverySourceRevision
        processQueue.async { [weak self] in
            guard let self, let current = self.cgmManager, let glucoseManager = self.glucoseManager,
                  ObjectIdentifier(current as AnyObject) == ObjectIdentifier(manager as AnyObject),
                  let source = glucoseManager.glucoseSource,
                  ObjectIdentifier(source as AnyObject) == ObjectIdentifier(self),
                  let revision, revision == glucoseManager.recoverySourceRevision else { return }

            dispatchPrecondition(condition: .onQueue(self.processQueue))

            switch self.readCGMResult(readingResult: readingResult) {
            case let .success(glucose):
                self.glucoseManager?.newGlucoseFromCgmManager(newGlucose: glucose, revision: revision) { settled in
                    guard settled, let ottai = manager as? OttaiKit.OttaiCGMManager,
                          case let .newData(samples) = readingResult else { return }
                    let identifiers = samples.map(\.syncIdentifier)
                    Task { @MainActor in ottai.acknowledgeHistoryGrid(syncIdentifiers: identifiers) }
                }
            case let .failure(error):
                debug(.cgm, "CGM reading not usable: \(error.localizedDescription)")
            }

            self.glucoseManager?.reportCGMSensorObservation(self.currentSensorObservation())

            self.publishCGMStatus()
        }
    }

    func cgmManager(_ manager: LoopKit.CGMManager, hasNew events: [LoopKit.PersistedCgmEvent]) {
        let revision = glucoseManager?.recoverySourceRevision
        processQueue.async { [weak self] in
            guard let self = self else { return }

            dispatchPrecondition(condition: .onQueue(self.processQueue))

            guard let current = self.cgmManager,
                  ObjectIdentifier(current as AnyObject) == ObjectIdentifier(manager as AnyObject),
                  revision == self.glucoseManager?.recoverySourceRevision,
                  let source = self.glucoseManager?.glucoseSource,
                  ObjectIdentifier(source as AnyObject) == ObjectIdentifier(self) else { return }
            // TODO: Events in APS ?
            // currently only display in log the date of the event
            events.forEach { event in
                debug(.cgm, "CGM event \(event.type) at \(event.date)")

                if event.type == .sensorStart {
                    info(.cgm, "Sensor started")
                    self.glucoseManager?.startCGMSensorSession(startedAt: event.date)
                    // A new sensor resets the UKF's learned noise, as AAPS does on a sensor change
                    BaseFetchGlucoseManager.notifySensorChange()
                }
            }
        }
    }

    func startDateToFilterNewData(for _: CGMManager) -> Date? {
        dispatchPrecondition(condition: .onQueue(processQueue))

        return glucoseStorage.lastGlucoseDate()
    }

    func cgmManagerDidUpdateState(_ cgmManager: CGMManager) {
        let revision = glucoseManager?.recoverySourceRevision
        processQueue.async { [weak self] in
            guard let self = self else { return }

            dispatchPrecondition(condition: .onQueue(self.processQueue))

            guard let fetchGlucoseManager = self.glucoseManager else {
                debug(.cgm, "CGM state update ignored: no glucose manager")
                return
            }
            guard let current = self.cgmManager,
                  ObjectIdentifier(current as AnyObject) == ObjectIdentifier(cgmManager as AnyObject),
                  let source = fetchGlucoseManager.glucoseSource,
                  ObjectIdentifier(source as AnyObject) == ObjectIdentifier(self),
                  revision == fetchGlucoseManager.recoverySourceRevision else { return }
            // Adjust app-specific NS Upload setting value when CGM setting is changed
            fetchGlucoseManager.settingsManager.settings.uploadGlucose = cgmManager.shouldSyncToRemoteService

            fetchGlucoseManager.updateGlucoseSource(
                cgmGlucoseSourceType: fetchGlucoseManager.settingsManager.settings.cgm,
                cgmGlucosePluginId: fetchGlucoseManager.settingsManager.settings.cgmPluginIdentifier,
                newManager: cgmManager as? CGMManagerUI
            )

            self.publishCGMStatus()
        }
    }

    func credentialStoragePrefix(for _: CGMManager) -> String {
        // return string unique to this instance of the CGMManager
        UUID().uuidString
    }

    func cgmManager(_: CGMManager, didUpdate status: CGMManagerStatus) {
        debug(.cgm, "CGM status: valid sensor session \(status.hasValidSensorSession)")
        processQueue.async { [weak self] in
            guard let self = self else { return }

            dispatchPrecondition(condition: .onQueue(self.processQueue))

            if self.cgmHasValidSensorSession != status.hasValidSensorSession {
                info(.cgm, status.hasValidSensorSession ? "Sensor session started" : "Sensor session ended")
                self.cgmHasValidSensorSession = status.hasValidSensorSession
            }
        }
    }

    // The live reading carries the sensor state; a backfill's .newData says nothing about it.
    private func currentSensorObservation() -> CGMSensorObservation {
        if let cgmTransmitterManager = cgmManager as? G7CGMManager {
            return cgmTransmitterManager.latestReading?.algorithmState.observation ?? .unavailable
        } else if let cgmTransmitterManager = cgmManager as? G6SensorKit.G6CGMManager {
            return cgmTransmitterManager.state.algorithmStateRawValue.map {
                CalibrationState(rawValue: $0).observation
            } ?? .unavailable
        }
        return .unavailable
    }

    private func readCGMResult(readingResult: CGMReadingResult) -> Result<[BloodGlucose], Error> {
        if glucoseManager?.glucoseSource == nil {
            debug(.cgm, "CGM reading received with no glucose source set")
        }

        switch readingResult {
        case let .newData(values):

            var sensorActivatedAt: Date?
            var sensorStartDate: Date?
            var sensorTransmitterID: String?

            /// SAGE
            if let cgmTransmitterManager = cgmManager as? LibreTransmitterManagerV3 {
                let sensorInfo = cgmTransmitterManager.sensorInfoObservable
                sensorActivatedAt = sensorInfo.activatedAt
                sensorStartDate = sensorInfo.activatedAt
                sensorTransmitterID = sensorInfo.sensorSerial
            } else if let cgmTransmitterManager = cgmManager as? G6SensorKit.G6CGMManager {
                sensorActivatedAt = cgmTransmitterManager.state.transmitterStartDate
                sensorStartDate = cgmTransmitterManager.state.sensorStartDate
                sensorTransmitterID = cgmTransmitterManager.state.transmitterID
            } else if let cgmTransmitterManager = cgmManager as? G7CGMManager {
                sensorActivatedAt = cgmTransmitterManager.sensorActivatedAt
                sensorStartDate = cgmTransmitterManager.sensorActivatedAt
                sensorTransmitterID = cgmTransmitterManager.sensorName
            } else if let cgmTransmitterManager = cgmManager as? LibreLoopCGMManager {
                sensorActivatedAt = cgmTransmitterManager.state.activatedAt
                sensorStartDate = cgmTransmitterManager.state.activatedAt
                sensorTransmitterID = cgmTransmitterManager.state.sensorSerial
            } else if let cgmTransmitterManager = cgmManager as? AccuChekCgmManager {
                sensorActivatedAt = cgmTransmitterManager.state.cgmStartTime
                sensorStartDate = cgmTransmitterManager.state.cgmStartTime
                sensorTransmitterID = cgmTransmitterManager.state.sensorInfo?.serialNumber
            } else if let cgmTransmitterManager = cgmManager as? EversenseCGMManager {
                sensorActivatedAt = cgmTransmitterManager.state.activatedAt
                sensorStartDate = cgmTransmitterManager.state.activatedAt
                sensorTransmitterID = cgmTransmitterManager.state.bleNameString
            } else if let cgmTransmitterManager = cgmManager as? OttaiKit.OttaiCGMManager {
                sensorActivatedAt = cgmTransmitterManager.state.activatedAt
                sensorStartDate = cgmTransmitterManager.state.activatedAt
                sensorTransmitterID = cgmTransmitterManager.state.mac
            } else if let cgmTransmitterManager = cgmManager as? SibionicsCGMManager {
                sensorActivatedAt = cgmTransmitterManager.sensorStartedAt
                sensorStartDate = cgmTransmitterManager.sensorStartedAt
                sensorTransmitterID = cgmTransmitterManager.sensorIdentifier
            } else if let cgmTransmitterManager = cgmManager as? HiroAiDEXCGMManager {
                sensorActivatedAt = cgmTransmitterManager.sensorStartedAt
                sensorStartDate = cgmTransmitterManager.sensorStartedAt
                sensorTransmitterID = nil
            } else if let cgmTransmitterManager = cgmManager as? SyaiKit.SyaiCGMManager {
                sensorActivatedAt = cgmTransmitterManager.state.activatedAt
                sensorStartDate = cgmTransmitterManager.state.activatedAt
                sensorTransmitterID = cgmTransmitterManager.state.mac
            }

            let bloodGlucose = values.compactMap { newGlucoseSample -> BloodGlucose? in
                if newGlucoseSample.isDisplayOnly, cgmManager is LibreLoopCGMManager {
                    debug(.cgm, "Libre display-only reading at \(newGlucoseSample.date) withheld from glucose storage")
                    return nil
                }

                let quantity = newGlucoseSample.quantity

                let value = Int(quantity.doubleValue(for: .milligramsPerDeciliter))

                if newGlucoseSample.wasUserEntered {
                    // Store the calibration for the sensor as manual glucose
                    return BloodGlucose(
                        id: UUID().uuidString,
                        mbg: value,
                        date: Decimal(Int(newGlucoseSample.date.timeIntervalSince1970 * 1000)),
                        dateString: newGlucoseSample.date,
                        filtered: nil,
                        noise: nil,
                        glucose: value,
                        type: "mbg",
                        activationDate: sensorActivatedAt,
                        sessionStartDate: sensorStartDate,
                        transmitterID: sensorTransmitterID
                    )
                }

                return BloodGlucose(
                    id: UUID().uuidString,
                    sgv: value,
                    direction: .init(trendType: newGlucoseSample.trend),
                    date: Decimal(Int(newGlucoseSample.date.timeIntervalSince1970 * 1000)),
                    dateString: newGlucoseSample.date,
                    unfiltered: Decimal(value),
                    filtered: nil,
                    noise: nil,
                    glucose: value,
                    type: "sgv",
                    activationDate: sensorActivatedAt,
                    sessionStartDate: sensorStartDate,
                    transmitterID: sensorTransmitterID
                )
            }
            return .success(bloodGlucose)
        case .unreliableData:
            // loopManager.receivedUnreliableCGMReading()
            return .failure(GlucoseDataError.unreliableData)
        case .noData:
            return .failure(GlucoseDataError.noData)
        case let .error(error):
            return .failure(error)
        }
    }
}

extension PluginSource {
    func sourceInfo() -> [String: Any]? {
        [GlucoseSourceKey.description.rawValue: "Plugin CGM source"]
    }
}
