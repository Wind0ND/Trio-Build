import CryptoKit
import Foundation
import HealthKit
import LoopKit

/// One status message the kit asks LoopKit to show.
public struct SibionicsStatusHighlight: DeviceStatusHighlight, Equatable {
    public let localizedMessage: String
    public let imageName: String
    public let state: DeviceStatusHighlightState

    public init(
        localizedMessage: String,
        imageName: String,
        state: DeviceStatusHighlightState
    ) {
        self.localizedMessage = localizedMessage
        self.imageName = imageName
        self.state = state
    }
}

/// The share of the sensor's official lifetime that has elapsed.
public struct SibionicsLifecycleProgress: DeviceLifecycleProgress, Equatable {
    public let percentComplete: Double
    public let progressState: DeviceLifecycleProgressState

    public init(
        percentComplete: Double,
        progressState: DeviceLifecycleProgressState
    ) {
        self.percentComplete = percentComplete
        self.progressState = progressState
    }
}

/// The kit's `CGMManager`.
///
/// It owns the persisted ``SibionicsState``, the stock pipeline snapshot, the
/// append-only sample journal and the pure ``SibionicsConnectionSession``. The
/// transport is the only CoreBluetooth-facing dependency and is injected so the
/// whole reading path can run against a fake in tests (R51).
///
/// Publication rules (R52/R53): a value reaches LoopKit only when the pipeline
/// produced a finite value inside 39...500 mg/dL, the sensor is past its
/// warm-up, the session is not restoring history, and no history replay is in
/// flight. No trend is invented; `trend` and `trendRate` are always nil.
///
/// **History replay.** A restart, a journal gap or an upgrade rebuilds the
/// vendor pipeline from the first minute: the journal is replayed in ascending
/// contiguous order through a fresh pipeline, and nothing from that replay is
/// published (R58). The replay ends only when the journal is contiguous from
/// its first minute, every sample has been fed, and a page continues the series
/// up to the live frontier. The frontier is an index, not a timestamp: the
/// persisted live watermark, which is the highest index ever observed on an
/// arriving page and never lowered by a history request, so a cursor wound back
/// to a hole cannot open the gate early. A sensor whose clock lags the phone does
/// not stall the transfer, and a replay started by a restart (whose wear begins
/// again at index 1) uses the freshness window instead. Readings at or below the
/// pipeline frontier are dropped before the pipeline sees them, so a re-delivered
/// page - including the same minutes under a refined sync epoch - is never
/// published twice. A page buys another 180 s only when the journal actually
/// grows, and ``maximumReplayDuration`` caps the whole transfer on the monotonic
/// clock. `isReplayingHistory` and `historyReplayProgress` are the public seams
/// the UI uses to show progress instead of a reading.
///
/// **Fresh pairing.** A state with neither a cursor nor a start was just paired,
/// and the sensor answers from its first minute. When that page is already days
/// old the manager asks once for the index that corresponds to now instead of
/// draining the whole wear; whatever the sensor still flushes from the old
/// series is journaled but not published, and the first page inside the recent
/// window publishes normally. A pairing with a cursor keeps the replay path
/// untouched.
///
/// **Reset.** The SIBIONICS2 maintenance reset is off for a sensor this build
/// has never driven: a fresh state starts with
/// ``SibionicsResetPolicy/defaultDays`` and only an explicit settings toggle
/// persists a day count. When it is enabled, ``SibionicsResetPolicy`` decides
/// when the reset is due; a due reminder is persisted, published as a CGM event
/// and shown in `cgmStatusHighlight`, and it can be postponed for
/// ``SibionicsResetPolicy/postpone``. An automatic write happens only when the
/// comfort gate allows it, followed by a post-reset notification guard and a
/// six-hour automatic backoff. A decision the policy marks `forced` is never
/// written automatically: it becomes a visible, persistent warning for the user
/// to act on. The sent date, result and reminder dates are persisted for the
/// settings screen; the log carries the hashed identifier, never the serial.
///
/// **Two start anchors.** Warm-up may use an approximate start — a persisted
/// unverified start, a reading-derived start, or the clock-filled start of a
/// confirmed restart whose page carries no event time — because suppressing a
/// warming sensor's values for an approximately correct window is safer than
/// publishing them. Lifetime progress and the 22-day reset may only use a start
/// that came from sensor samples.
///
/// Every state write goes through ``mutate(samples:_:)`` (R54), which persists
/// through LoopKit's `rawState` and appends the page's source samples to the
/// journal in the same call. The journal directory is created here; the file
/// name is the hashed identifier carried by the state (R48).
public final class SibionicsCGMManager: CGMManager {
    /// Kept identical to the previous manager so an existing Trio configuration
    /// resolves to this type after the upgrade (R55).
    public static let pluginIdentifier = "SiBionicsCGMManager"

    public static let localizedTitle = "SiBionics"

    /// The site warm-up the previous SiBionics driver suppressed readings for.
    /// Every variant shares it; it is only applied when the sensor's own start
    /// is verified, never to a pairing-time guess.
    public static let warmupDuration: TimeInterval = 120 * 60

    /// A glucose value older than this is not a current value: it may not move
    /// the reset comfort gate (Task 17 residual). Fifteen minutes is three
    /// reading intervals and two missed pages.
    public static let maximumReadingAge: TimeInterval = 15 * 60

    /// Values outside this range are dropped before they can reach Trio's loop.
    public static let minimumGlucoseMgdl: Float = 39
    public static let maximumGlucoseMgdl: Float = 500

    private let lock = NSRecursiveLock()
    private var state: SibionicsState
    private var pipeline: SibionicsStockPipeline
    private let journal: SibionicsSampleJournal
    private let journalURL: URL
    let session: SibionicsConnectionSession
    private let transport: SibionicsTransporting
    private let now: () -> Date
    private let uptime: () -> TimeInterval
    private let sampleIdentifierPrefix: String

    private let delegate = WeakSynchronizedDelegate<CGMManagerDelegate>()
    private final class StatusObserver {
        weak var observer: (any CGMManagerStatusObserver)?
        let queue: DispatchQueue

        init(observer: any CGMManagerStatusObserver, queue: DispatchQueue) {
            self.observer = observer
            self.queue = queue
        }
    }

    private var statusObservers: [StatusObserver] = []
    private var pendingSamples: [NewGlucoseSample] = []
    private var wearPreferenceObserver: NSObjectProtocol?
    private var lastGS1WearExtensionEnabled = SibionicsGS1WearExtension.isEnabled()
    private var lastReportedGS1SessionValidity: Bool?
    private var recentReadings: [(mgdl: Float, at: Date)] = []
    private var lastCommunicationDate: Date?
    private var deadlineWorkItem: DispatchWorkItem?
    private var maintenanceWorkItem: DispatchWorkItem?

    /// Active history transfer, if any. Non-nil is the publish gate: nothing
    /// from a replayed page may reach the delegate while this is set.
    private var historyReplay: SibionicsHistoryReplay?
    /// The highest index already fed to the live pipeline. A page that repeats
    /// an index at or below it is a duplicate, not a reading.
    private(set) var pipelineFrontier: Int?
    /// Indices already delivered to LoopKit/HealthKit for the current sensor
    /// session. Cleared on a restart, kept when a clock-filled sync epoch is
    /// refined by sensor evidence.
    private var publishedIndices: Set<Int> = []
    /// When the active replay must be finished or abandoned.
    private var replayDeadline: Date?
    /// When the active replay began, on the monotonic clock. The absolute cap
    /// stops a sensor that keeps serving pages without ever closing the series;
    /// a wall-clock jump must not end a healthy transfer.
    private var replayStartedUptime: TimeInterval?
    /// The last index asked for during a replay, so a repeated page does not
    /// produce an identical request storm.
    private var lastRequestedHistoryIndex: Int?
    /// The error the last replay ended with, for the settings screen.
    public private(set) var lastReplayError: String?
    /// A reading was published in this run. The calibration-drop notice is
    /// surfaced with it, so Home shows the notice without opening settings.
    /// A restart clears it: the new session's warm-up must win again.
    private var hasPublishedReading = false
    /// The launch found a saved cursor but no journal behind it, which is what a
    /// migration from the previous driver leaves. The first successful
    /// connection rebuilds the wear from the sensor's first minute; until that
    /// replay is contiguous nothing may be published from the cold pipeline.
    private var pendingUpgradeReplay = false
    /// A fresh pairing has no cursor and no start, so the sensor answers from
    /// its first minute. That is a legitimate wear only when it is recent; a
    /// days-old page may be skipped once, to the index that corresponds to now.
    private var mayFastForwardFreshPairing = false
    /// The one jump a fresh pairing is allowed has been sent. A later page,
    /// including one the launch replay asked for, must not request it again.
    private var hasFastForwardedBackfill = false
    /// How many contiguous minutes the fast-forward jump leaves below "now".
    /// The vendor core stays cold with a single-page run-up: the first page
    /// after the jump must already be a series for it to produce a value.
    static let fastForwardRunUp = 8
    /// The fast-forward was sent and the sensor is still flushing the wear's
    /// beginning. Those pages are journaled but never published.
    private var suppressingBackfillPages = false

    /// The highest index seen on any arriving page, monotone for one wear and
    /// persisted. It is never lowered by a history request, so it is where the
    /// wear was last observed live; nil before the first page of a fresh or
    /// restarted wear.
    private var liveWatermarkIndex: Int?
    /// The index the active replay must reach: ``liveWatermarkIndex`` as it stood
    /// when the replay began. Captured so the replay's own pages cannot raise the
    /// bar under itself, and nil when there was no watermark - the freshness
    /// window is then the only bound.
    private var replayFrontierIndex: Int?
    /// A reset was sent for the current policy decision. Prevents the same
    /// still-true decision from writing the packet again on every tick.
    private var resetInFlight = false
    private var resetNotBefore: Date?
    /// Echoes of a pre-reset page must not reach the pipeline: the sensor is
    /// rebooting and those samples describe the old session.
    private var discardUntilDisconnect = false
    private var postResetGuardDeadline: Date?

    /// How long after a reset the sensor's pre-reset notifications are ignored.
    static let postResetDiscardTimeout: TimeInterval = 15

    /// How long a sent reset suppresses another automatic attempt. A reset that
    /// took moves the session start and is not due again for weeks; one the
    /// sensor ignored must not be re-sent every maintenance check.
    static let autoResetBackoff: TimeInterval = 6 * 60 * 60

    /// How often the automatic reset gate is re-evaluated while the manager is
    /// running. Matches the vendor driver's comfort re-check.
    static let resetComfortRecheck: TimeInterval = 15 * 60

    /// The hard ceiling on one history replay. The per-page window is re-armed
    /// only when the journal actually grows; this cap bounds a sensor that
    /// keeps serving new pages and a page loop that keeps the window alive.
    /// A full wear is ~18 k samples and replays in minutes, not hours.
    public static let maximumReplayDuration: TimeInterval = 15 * 60

    /// The message the session and the manager publish for an unfinished
    /// transfer. A single string keeps the status and ``lastReplayError`` in
    /// agreement.
    public static let replayTimeoutMessage = "History restore timed out"

    /// The value recorded in ``SibionicsState/lastResetResult`` when the reset
    /// packet reached the transport.
    public static let resetResultSent = "sent"

    // MARK: - Construction

    /// Build a manager from persisted state.
    ///
    /// - Parameters:
    ///   - state: the decoded state. Its pipeline snapshot is bound to the
    ///     identity serial and the state's sensitivity; a foreign or damaged
    ///     snapshot is dropped and the pipeline cold-starts.
    ///   - transport: the transport to drive. Nil builds the CoreBluetooth
    ///     transport from the identity; tests pass a fake.
    ///   - journalDirectory: the directory that holds the state's journal file.
    ///     Nil uses `Application Support/HiroSibionicsKit`; tests pass a temporary
    ///     directory.
    ///   - now: the clock. Tests inject a mutable one.
    public init(
        state: SibionicsState,
        activateNewSensor: Bool = false,
        transport: SibionicsTransporting? = nil,
        journalDirectory: URL? = nil,
        now: @escaping () -> Date = Date.init,
        uptime: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    ) {
        var restoredState = state
        let pipeline = SibionicsStockPipeline(
            sensorID: state.identity.serial,
            variant: state.variant,
            sensitivity: state.sensitivity,
            calibration: state.calibration ?? .none
        )
        if let snapshot = state.pipeline, !pipeline.restore(snapshot) {
            // The bytes belong to another sensor or sensitivity. Keep the
            // pipeline cold rather than reporting a value from foreign state.
            restoredState.pipeline = nil
            SibionicsLogger.warning(
                "pipeline snapshot rejected for \(SibionicsLogger.identifier(state.identity.serial)); cold start"
            )
        }

        let directory = Self.journalDirectory(journalDirectory)
        do {
            try FileManager.default.createDirectory(
                at: directory,
                withIntermediateDirectories: true
            )
        } catch {
            SibionicsLogger.error("journal directory could not be created")
        }

        let digest = SHA256.hash(data: Data(
            state.identity.serial
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .uppercased()
                .utf8
        ))
        self.state = restoredState
        self.pipeline = pipeline
        let journalURL = directory.appendingPathComponent(restoredState.journalFile)
        self.journalURL = journalURL
        self.journal = SibionicsSampleJournal(url: journalURL)
        self.session = SibionicsConnectionSession(
            identity: restoredState.identity,
            protocolMode: restoredState.protocolMode,
            // An unverified start is a pairing-time guess. The session must
            // derive the start from the sensor's own first reading instead of
            // trusting it, or the warm-up gate silently disappears.
            sessionStart: restoredState.sessionStartVerified ? restoredState.sessionStart : nil,
            activateNewSensor: activateNewSensor,
            now: now
        )
        self.now = now
        self.uptime = uptime
        self.sampleIdentifierPrefix = digest.prefix(8)
            .map { String(format: "%02x", $0) }
            .joined()

        let configuration = Self.transportConfiguration(for: restoredState)
        let transport = transport ?? SibionicsCentralTransport(
            restoreIdentifier: configuration.restoreIdentifier,
            matcher: configuration.matcher,
            peripheralIdentifier: restoredState.peripheralIdentifier
        )
        self.transport = transport

        let journalSamples = self.journal.samples
        if journalSamples.isEmpty, (restoredState.lastIndex ?? 0) > 0 {
            // A completed replay marker belongs to the journal it completed. A
            // container change can leave the state but not the file; the
            // restore action must be usable again instead of being a permanent
            // no-op behind a stale marker.
            self.state.historyReplayCompleted = nil
        }
        if let last = journalSamples.last?.index {
            self.pipelineFrontier = last
        } else if let next = restoredState.lastIndex, next > 0 {
            self.pipelineFrontier = next - 1
        }
        // The persisted cursor is where paging resumes, not where the wear was
        // last seen: a replay may have wound it back to a hole. The live
        // watermark is the monotone record of observed pages and is the only
        // thing an upgrade replay may use as its frontier.
        self.liveWatermarkIndex = restoredState.liveWatermarkIndex
        // A cursor with no journal is the upgrade path (or a container that lost
        // the journal). The saved pipeline state cannot cover those minutes, so
        // the first connection downloads the wear from its first minute.
        self.pendingUpgradeReplay = journalSamples.isEmpty
            && (restoredState.lastIndex ?? 0) > 0
        // Without a cursor or a known start this is a fresh pairing: it alone
        // may skip the wear's beginning for the current index instead of
        // draining it. A persisted start means the wear is already tracked and
        // its replay is the legitimate path.
        self.mayFastForwardFreshPairing = restoredState.lastIndex == nil
            && restoredState.sessionStart == nil

        // A reset sent shortly before this launch is still inside its backoff;
        // relaunching the app must not write it again.
        if let sent = restoredState.lastResetAt,
           now().timeIntervalSince(sent) < Self.autoResetBackoff {
            resetInFlight = true
            resetNotBefore = sent.addingTimeInterval(Self.autoResetBackoff)
        }

        session.setLastIndex(restoredState.lastIndex ?? 0)
        transport.onEvent = { [weak self] event in
            self?.receive(event)
        }

        SibionicsLogger.info(
            "manager started for \(SibionicsLogger.identifier(restoredState.identity.serial)), "
                + "variant \(restoredState.variant.rawValue)"
        )

        lock.lock()
        // A journal with a hole, a cursor ahead of the journal, or a journal
        // ahead of the saved cursor means the saved pipeline state no longer
        // matches the stored series. Rebuild it from the first minute before
        // any live value may be published.
        let journalHasGap = !journalSamples.isEmpty && !self.journal.hasContiguousBeginning()
        let cursorFrontier = (restoredState.lastIndex ?? 0) - 1
        let journalLast = journalSamples.last?.index ?? 0
        let journalBehindCursor = !journalSamples.isEmpty && cursorFrontier > journalLast
        let journalAheadOfCursor = !journalSamples.isEmpty
            && (restoredState.lastIndex == nil || journalLast > cursorFrontier)
        if journalHasGap || journalBehindCursor || journalAheadOfCursor {
            beginHistoryReplay(clearJournal: false, reason: "launch gap")
            persistReplayProgress()
            requestNextReplayPage()
        }
        scheduleDeadline()
        lock.unlock()

        if SibionicsGS1WearExtension.applies(to: state.variant) {
            let observerGate = NSLock()
            var cachedEnabled = SibionicsGS1WearExtension.isEnabled()
            wearPreferenceObserver = NotificationCenter.default.addObserver(
                forName: UserDefaults.didChangeNotification, object: nil, queue: nil
            ) { [weak self] _ in
                let latest = SibionicsGS1WearExtension.isEnabled()
                let didFlip: Bool = observerGate.withLock {
                    guard latest != cachedEnabled else { return false }
                    cachedEnabled = latest
                    return true
                }
                guard didFlip else { return }
                // Never enter the manager lock on a defaults writer's thread.
                DispatchQueue.global(qos: .userInitiated).async { [weak self] in self?.wearPreferenceChanged() }
            }
        }
        transport.connect(after: 0)
        scheduleMaintenanceCheck()
    }

    /// How the manager builds its CoreBluetooth transport.
    ///
    /// The matcher is built from the persisted identity and address so a scan
    /// keeps looking past another sensor advertising FF30. There is no other
    /// persisted sensor in a one-sensor manager, so `otherBoundNames` is empty.
    /// CoreBluetooth hides the advertised MAC, so the transport passes nil for
    /// the address and the decision rests on the advertised name; the persisted
    /// address stays available for a platform or caller that does expose it.
    public static func transportConfiguration(
        for state: SibionicsState
    ) -> (restoreIdentifier: String, matcher: ((String?, String?) -> Bool)?) {
        let identity = state.identity
        let knownAddress = addressString(state.address)
        let matcher: (String?, String?) -> Bool = { advertisedName, address in
            SibionicsDiscovery.matches(
                advertisedName: advertisedName,
                address: address,
                identity: identity,
                knownAddress: knownAddress,
                otherBoundNames: []
            )
        }
        return (
            restoreIdentifier: SibionicsCentralTransport.restoreIdentifier(
                forSensor: state.identity.serial
            ),
            matcher: matcher
        )
    }

    /// The persisted `AA:BB:CC:DD:EE:FF` form of a six-byte sensor address.
    static func addressString(_ bytes: [UInt8]?) -> String? {
        guard let bytes, bytes.count == 6 else { return nil }
        return bytes.map { String(format: "%02X", $0) }.joined(separator: ":")
    }

    /// Restore a manager from LoopKit's `rawState`. A state that cannot be
    /// decoded, including the previous manager's legacy dictionary, returns nil
    /// only when it carries no usable sensor identity.
    public convenience init?(rawState: RawStateValue) {
        guard let state = SibionicsStateDecoder.decode(rawState) else { return nil }
        self.init(state: state)
    }

    /// Build a manager for a sensor selected during onboarding.
    public convenience init(
        identity: SibionicsIdentity,
        variant: SibionicsVariant? = nil,
        sensitivity: Float,
        peripheralIdentifier: UUID? = nil,
        activateNewSensor: Bool = false,
        transport: SibionicsTransporting? = nil,
        journalDirectory: URL? = nil,
        now: @escaping () -> Date = Date.init
    ) {
        self.init(
            state: SibionicsState(
                identity: identity,
                variant: variant,
                sensitivity: sensitivity,
                peripheralIdentifier: peripheralIdentifier
            ),
            activateNewSensor: activateNewSensor,
            transport: transport,
            journalDirectory: journalDirectory,
            now: now
        )
    }

    deinit {
        if let wearPreferenceObserver { NotificationCenter.default.removeObserver(wearPreferenceObserver) }
        deadlineWorkItem?.cancel()
        maintenanceWorkItem?.cancel()
        transport.stop()
    }

    // MARK: - CGMManager

    public var pluginIdentifier: String { Self.pluginIdentifier }

    public var localizedTitle: String { Self.localizedTitle }

    public weak var cgmManagerDelegate: CGMManagerDelegate? {
        get { delegate.delegate }
        set { delegate.delegate = newValue }
    }

    public var delegateQueue: DispatchQueue! {
        get { delegate.queue }
        set { delegate.queue = newValue }
    }

    public var appURL: URL? { nil }

    public var providesBLEHeartbeat: Bool { true }

    public var providesOwnGlucoseAlerts: Bool { false }

    public var managedDataInterval: TimeInterval? { nil }

    public static var healthKitStorageDelay: TimeInterval { 0 }

    /// Ask the host to keep its configured remote glucose upload route enabled.
    public var shouldSyncToRemoteService: Bool { true }

    /// The vendor pipeline supplies factory-calibrated values; there is no
    /// manual calibration surface (R53).
    public var supportsManualCalibration: Bool { false }

    /// One reading per minute, not LoopKit's five-minute default.
    public var expectedGlucoseSampleInterval: TimeInterval {
        SibionicsSessionPolicy.readingInterval
    }

    public var glucoseDisplay: GlucoseDisplayable? {
        // No trend is invented and the kit has no display-specific thresholds.
        nil
    }

    public var isOnboarded: Bool { true }

    public var inSignalLoss: Bool {
        withLock {
            guard let at = state.lastReadingAt else { return false }
            return now().timeIntervalSince(at) > Self.maximumReadingAge
        }
    }

    /// Sensor evidence only: host summaries must not use pairing time as age.
    public var sensorStartedAt: Date? { withLock { lifetimeAnchor() } }
    public var sensorExpirationDate: Date? {
        withLock { lifetimeAnchor()?.addingTimeInterval(lifetimeForDisplay()) }
    }
    public var sensorWarmupEndDate: Date? {
        withLock { lifetimeAnchor()?.addingTimeInterval(Self.warmupDuration) }
    }
    public var sensorIdentifier: String? { withLock { state.identity.serial } }

    public var isInoperable: Bool {
        withLock { Self.isTerminal(session.status) }
    }

    public var localizedInoperableDescription: String? {
        withLock {
            switch session.status {
            case .wrongVariant:
                return SibionicsLocalized.string(
                    "status.inoperable.wrongVariant",
                    fallback: "The sensor is not answering with the configured model."
                )
            case .addressUnavailable:
                return SibionicsLocalized.string(
                    "status.inoperable.addressUnavailable",
                    fallback: "The sensor's Bluetooth address could not be read."
                )
            default:
                return Self.isTerminal(session.status)
                    ? SibionicsLocalized.string(
                        "status.inoperable.fallback",
                        fallback: "The sensor is not available."
                    )
                    : nil
            }
        }
    }

    public var rawState: RawStateValue {
        withLock { state.rawState }
    }

    /// The decoded state, for settings and for the history-replay task.
    public var currentState: SibionicsState {
        withLock { state }
    }

    public var cgmManagerStatus: CGMManagerStatus {
        withLock {
            let terminal = Self.isTerminal(session.status)
            let warming = isWarmingUp(now: now())
            return CGMManagerStatus(
                hasValidSensorSession: !terminal && hasSensorLife(now: now()),
                inSensorWarmup: !terminal && warming,
                isInoperable: terminal,
                lastCommunicationDate: lastCommunicationDate,
                device: device
            )
        }
    }

    public var cgmStatusHighlight: DeviceStatusHighlight? {
        withLock {
            // A failure or an inoperable sensor outranks every advisory: the user
            // must see why no readings are arriving, not that a reset is due.
            switch session.status {
            case .wrongVariant, .addressUnavailable, .failed:
                return Self.statusHighlight(
                    for: session.status,
                    warmingUp: isWarmingUp(now: now())
                )
            default:
                break
            }
            if let reset = resetStatusHighlightLocked() {
                return reset
            }
            if needsUpgradeNoticeLocked, hasPublishedReading, session.status == .streaming {
                return SibionicsStatusHighlight(
                    localizedMessage: SibionicsLocalized.string(
                        "status.calibrationDropped",
                        fallback: "Calibration points dropped"
                    ),
                    imageName: "exclamationmark.triangle.fill",
                    state: .warning
                )
            }
            return Self.statusHighlight(
                for: session.status,
                warmingUp: isWarmingUp(now: now())
            )
        }
    }

    /// The maintenance-reset highlight, or nil when the reset is disabled or not
    /// due. A forced decision is the policy's "the wear is past its expected end"
    /// verdict; it is a warning here, never an automatic write.
    private func resetStatusHighlightLocked() -> DeviceStatusHighlight? {
        guard state.variant == .sibionics2,
              SibionicsResetPolicy.isEnabled(state.autoResetDays),
              !resetInFlight
        else { return nil }

        let at = now()
        if let start = lifetimeAnchor(), at >= SibionicsResetPolicy.hardDeadline(start: start) {
            return SibionicsStatusHighlight(
                localizedMessage: SibionicsLocalized.string(
                    "status.maintenanceResetOverdue",
                    fallback: "Maintenance reset overdue"
                ),
                imageName: "exclamationmark.triangle.fill",
                state: .critical
            )
        }
        guard isResetReminderWindowOpenLocked(now: at) else { return nil }
        return SibionicsStatusHighlight(
            localizedMessage: SibionicsLocalized.string(
                "status.maintenanceResetDue",
                fallback: "Maintenance reset due"
            ),
            imageName: "arrow.triangle.2.circlepath",
            state: .warning
        )
    }

    public var cgmLifecycleProgress: DeviceLifecycleProgress? {
        withLock {
            guard let start = lifetimeAnchor() else { return nil }

            let lifetime = lifetimeForDisplay()
            guard lifetime > 0 else { return nil }
            let age = now().timeIntervalSince(start)
            guard age >= 0 else { return nil }

            let fraction = min(max(age / lifetime, 0), 1)
            let progressState: DeviceLifecycleProgressState
            if fraction >= 1 {
                progressState = .critical
            } else if fraction >= 0.8 {
                progressState = .warning
            } else {
                progressState = .normalCGM
            }
            return SibionicsLifecycleProgress(
                percentComplete: fraction,
                progressState: progressState
            )
        }
    }

    public var device: HKDevice? {
        withLock {
            HKDevice(
                name: Self.localizedTitle,
                manufacturer: "SiBionics",
                model: state.variant.displayName,
                hardwareVersion: nil,
                firmwareVersion: nil,
                softwareVersion: nil,
                localIdentifier: "sibionics-\(sampleIdentifierPrefix)",
                udiDeviceIdentifier: nil
            )
        }
    }

    /// Readings are buffered as they arrive and handed to LoopKit here, one
    /// minute apart. Data that predates the delegate's filter date is dropped.
    public func fetchNewDataIfNeeded(_ completion: @escaping (CGMReadingResult) -> Void) {
        let threshold = cgmManagerDelegate?.startDateToFilterNewData(for: self)
        lock.lock()
        var samples = pendingSamples
        pendingSamples.removeAll()
        if SibionicsGS1WearExtension.applies(to: state.variant), !hasSensorLife(now: now()) {
            samples.removeAll()
        }
        lock.unlock()

        if let threshold {
            samples = samples.filter { $0.date >= threshold }
        }
        completion(samples.isEmpty ? .noData : .newData(samples))
    }

    public func addStatusObserver(_ observer: CGMManagerStatusObserver, queue: DispatchQueue) {
        lock.lock()
        statusObservers.removeAll { $0.observer == nil || $0.observer === observer }
        statusObservers.append(StatusObserver(observer: observer, queue: queue))
        lock.unlock()
    }

    public func removeStatusObserver(_ observer: CGMManagerStatusObserver) {
        lock.lock()
        statusObservers.removeAll { $0.observer == nil || $0.observer === observer }
        lock.unlock()
    }

    public func delete() async {
        deadlineWorkItem?.cancel()
        deadlineWorkItem = nil
        maintenanceWorkItem?.cancel()
        maintenanceWorkItem = nil
        transport.stop()
        removeJournalFile()
        await cgmManagerDelegate?.cgmManagerWantsDeletion(self)
    }

    /// Remove this sensor's journal so a later pairing of the same sensor does
    /// not see the previous wear's file and replay it. Only the file this
    /// manager owns is touched; a failure is logged, never thrown.
    private func removeJournalFile() {
        do {
            try FileManager.default.removeItem(at: journalURL)
        } catch let error as NSError where error.domain == NSCocoaErrorDomain
            && error.code == NSFileNoSuchFileError {
            // Already gone: nothing to remove.
        } catch {
            SibionicsLogger.error(
                "journal file could not be removed for "
                    + "\(SibionicsLogger.identifier(state.identity.serial))"
            )
        }
    }

    // MARK: - Pluggable and alerts

    public func initializationComplete(for _: [Pluggable]) {}

    public func markAsDepedency(_: Bool) {}

    public func acknowledgeAlert(alertIdentifier _: Alert.AlertIdentifier) async throws {}

    public func getSoundBaseURL() -> URL? { nil }

    public func getSounds() -> [Alert.Sound] { [] }

    public var debugDescription: String {
        withLock {
            """
            ## \(String(describing: type(of: self)))
            * sensor: \(SibionicsLogger.identifier(state.identity.serial))
            * variant: \(state.variant.rawValue)
            * protocol: \(state.protocolMode)
            * session: \(session.status)
            * lastIndex: \(state.lastIndex.map(String.init) ?? "unknown")
            * lastReading: \(state.lastReadingAt.map(String.init(describing:)) ?? "none")
            """
        }
    }

    // MARK: - Transport events and the session

    private func receive(_ event: SibionicsTransportEvent) {
        lock.lock()
        if Self.isCommunication(event) {
            lastCommunicationDate = now()
        }

        // A sent reset reboots the sensor. Until the link drops (or the guard's
        // short timeout expires) the notifications still in flight describe the
        // pre-reset session and must not reach the pipeline. The timer is
        // checked here as well as in the tick, because a quiet stream may never
        // arm a session deadline.
        if discardUntilDisconnect, let deadline = postResetGuardDeadline, now() >= deadline {
            discardUntilDisconnect = false
            postResetGuardDeadline = nil
        }
        if discardUntilDisconnect {
            if case .disconnected = event {
                discardUntilDisconnect = false
                postResetGuardDeadline = nil
            } else if case .notification = event {
                lock.unlock()
                return
            }
        }

        let wasRestoring = session.status == .restoringHistory
        let actions = session.handle(event)
        var statusChanged = apply(actions)

        // The upgrade starts at the first connect, before any page can reach the
        // live pipeline: the journal is empty, so a cold core would publish a
        // backlog it never saw the beginning of. The gate stays closed until a
        // contiguous replay reaches the live frontier.
        if case .connected = event, pendingUpgradeReplay {
            pendingUpgradeReplay = false
            if historyReplay == nil, state.historyReplayCompleted != true {
                beginUpgradeReplayLocked()
                // The link is up, so the session's own restore window starts
                // here rather than from the launch.
                _ = apply(session.beginHistoryRestore(armDeadline: true))
                statusChanged = true
            }
        }

        // A launch-gap replay waits for the link before its timeout starts: a
        // slow connect is not an unfinished history transfer.
        if case .connected = event, historyReplay != nil, replayDeadline == nil {
            replayDeadline = now().addingTimeInterval(SibionicsSessionTiming.restoreHistoryWindow)
        }

        if case let .notification(tag, data) = event,
           tag == SibionicsTransportCharacteristic.notifyFF31 {
            statusChanged = ingest(data, history: wasRestoring) || statusChanged
        }

        if replayTimedOut(now: now()) {
            statusChanged = endTimedOutReplay() || statusChanged
        }

        persistRuntimeState()
        maybeReconnect()
        scheduleDeadline()
        statusChanged = gs1SessionValidityChanged() || statusChanged
        if statusChanged {
            SibionicsLogger.info("session \(session.status)")
        }
        lock.unlock()

        if statusChanged {
            notifyStatus()
        }
    }

    private func deadlineFired() {
        lock.lock()
        var statusChanged = apply(session.tick())

        if replayTimedOut(now: now()) {
            statusChanged = endTimedOutReplay() || statusChanged
        }

        updateResetGuard(now: now())
        updatePostResetGuard(now: now())
        persistRuntimeState()
        maybeReconnect()
        scheduleDeadline()
        statusChanged = gs1SessionValidityChanged() || statusChanged
        let mayReset = historyReplay == nil
            && !Self.isTerminal(session.status)
            && session.status == .streaming
        lock.unlock()

        if mayReset {
            maybeExecuteAutomaticReset()
            surfaceResetReminder(now: now())
        }
        if statusChanged {
            notifyStatus()
        }
    }

    /// Evaluate the session's armed windows on the injected clock. Production
    /// reaches this through the scheduled deadline; tests call it directly.
    func tick() {
        deadlineFired()
    }

    /// Execute session actions and report whether the visible status changed.
    @discardableResult
    private func apply(_ actions: [SibionicsSessionAction]) -> Bool {
        var statusChanged = false
        for action in actions {
            switch action {
            case .publishStatus:
                statusChanged = true
            case let .requestHistory(from):
                requestHistory(from: from)
            case .write, .enableNotify, .resolveAddress, .disconnect:
                transport.send(action)
            }
        }
        return statusChanged
    }

    /// Ask the sensor for the page at `from`.
    ///
    /// The transport deliberately drops `.requestHistory`; the manager turns it
    /// into the protocol's own data request. Paging during a replay is driven
    /// from here as well: the session's restore deadline bounds a transfer that
    /// stops making progress.
    private func requestHistory(from index: Int) {
        let index = max(index, 0)
        session.setLastIndex(index)

        let packet: [UInt8]
        switch session.protocolMode {
        case .chinese:
            packet = SibionicsHandshake.chineseDataRequest(
                lastIndex: index,
                address: session.resolvedAddress
            )
        case .unknown, .v120:
            packet = SibionicsHandshake.dataRequest(lastIndex: index)
        }
        transport.send(.write(SibionicsTransportCharacteristic.writeFF32, Data(packet)))
        SibionicsLogger.info("history page requested at index \(index)")
    }

    // MARK: - Reading path

    /// Decode one notification and feed it to the session, the replay and the
    /// pipeline.
    ///
    /// Publication rule during a replay: **nothing is published until the
    /// journal is contiguous from its first minute, every stored sample has
    /// been fed to the pipeline, and an incoming page continues that series at
    /// the live frontier.** A replay page is journalled and fed, never
    /// published — not a best-effort value and not its newest entry.
    ///
    /// A fresh pairing (no persisted cursor) has no such frontier, so its first
    /// page can be the wear's first minute, days old. Asking for that whole
    /// backfill would take minutes and chart nothing: the manager jumps once to
    /// the index that corresponds to now (``SibionicsSessionPolicy/estimatedCurrentIndex(newestIndex:newestEventTime:now:)``),
    /// journals whatever the sensor still flushes from the old series without
    /// publishing it, and resumes publication on the first page inside the
    /// recent window. A pairing with a cursor is the gap/upgrade replay path and
    /// is left untouched.
    ///
    /// A launch replay inherits the same rule: when the journal belongs to an
    /// earlier pairing, its first page may start anywhere in the ring and gets
    /// the one jump as well.
    ///
    /// Returns true when a published reading changed the visible status.
    @discardableResult
    private func ingest(_ data: Data, history: Bool) -> Bool {
        let now = now()
        guard let readings = SibionicsDecoder.readings(
            from: [UInt8](data),
            variant: state.variant,
            history: history,
            now: now
        ), !readings.isEmpty
        else { return false }

        // The pipeline requires ascending contiguous input; a page may arrive
        // in wire order or descending, and may repeat an index.
        let ordered = SibionicsReadingOrder.orderedUnique(readings)
        let replayActiveBefore = historyReplay != nil
        let wasRestoring = session.status == .restoringHistory
        // While the manager owns a replay, the page is history even if it
        // touches the current minute: the session must not leave `.restoring`
        // on a history page, or the next page would be mistaken for a restart.
        let pageIsLive = !replayActiveBefore
            && (!wasRestoring || ordered.contains { Self.isFresh($0.eventTime, now: now) })

        var statusChanged = apply(session.handleReadings(ordered, live: pageIsLive))

        // A page that proved a session restart starts a new sensor session: its
        // journal and pipeline describe the old one and cannot be reused. The
        // old watermark belongs to the previous wear, and the new wear starts at
        // index 1, so there is no index anchor for its replay.
        if !wasRestoring, session.status == .restoringHistory {
            mayFastForwardFreshPairing = false
            liveWatermarkIndex = nil
            beginHistoryReplay(clearJournal: true, reason: "restart")
            publishedIndices.removeAll()
            lastReplayError = nil
        }
        // Every page, including one the replay asked for, is evidence of where
        // the wear has got to. A maximum can only make a later replay stricter;
        // this replay's own frontier was captured when it began.
        if let newest = ordered.last?.index {
            liveWatermarkIndex = max(liveWatermarkIndex ?? newest, newest)
        }
        refineSessionStartFromReplay(ordered, now: now)

        // A fresh pairing asked from index 0, so the sensor answered with the
        // beginning of its wear. Those minutes are days old: request the index
        // that corresponds to now once, and consume nothing from the backfill.
        // A page that starts mid-series is handled by the replay below, which
        // applies the same jump.
        if historyReplay == nil, fastForwardFreshPairingIfNeeded(ordered, now: now) {
            // The jump armed the suppression; the branch below journals this
            // page and every queued page that is still stale.
        }

        // Pages the sensor had already queued still describe the abandoned
        // backfill. Keep them for the journal, publish none of them, and resume
        // normal publication on the page that reaches the recent window.
        if suppressingBackfillPages {
            journalPage(ordered)
            if let newest = ordered.last,
               !SibionicsSessionPolicy.isStaleBackfill(eventTime: newest.eventTime, now: now) {
                suppressingBackfillPages = false
                pipelineFrontier = (ordered.first?.index ?? newest.index) - 1
                statusChanged = process(ordered, now: now) || statusChanged
            }
            return statusChanged
        }

        if historyReplay != nil {
            statusChanged = ingestReplayPage(ordered, now: now) || statusChanged
        } else if beginGapReplayIfNeeded(ordered, now: now) {
            statusChanged = ingestReplayPage(ordered, now: now) || statusChanged
        } else {
            statusChanged = process(ordered, now: now) || statusChanged
        }
        // A gap backfill entered `.restoringHistory` inside this call; the UI
        // must see the gate, not wait for the next page.
        if !replayActiveBefore, historyReplay != nil {
            statusChanged = true
        }
        return statusChanged
    }

    /// Jump a fresh pairing from the wear's old beginning to the index that
    /// corresponds to now.
    ///
    /// The first page may start anywhere in the sensor's ring: a journal left
    /// by an earlier pairing makes the launch replay ask from an old index, so
    /// the page's start is not a condition. Only the page's staleness is. The
    /// jump is sent once per run; the abandoned backfill stays in the journal
    /// but is suppressed from publication until a page inside the window.
    ///
    /// - Returns: true when the request was sent.
    private func fastForwardFreshPairingIfNeeded(
        _ ordered: [SibionicsReading],
        now: Date
    ) -> Bool {
        guard mayFastForwardFreshPairing,
              !hasFastForwardedBackfill,
              let newest = ordered.last,
              SibionicsSessionPolicy.isStaleBackfill(eventTime: newest.eventTime, now: now)
        else { return false }

        let target = SibionicsSessionPolicy.estimatedCurrentIndex(
            newestIndex: newest.index,
            newestEventTime: newest.eventTime,
            now: now
        )
        guard target > newest.index else { return false }

        // The vendor core derives its state from the index sequence and needs a
        // contiguous run-up before it emits a value. Landing the jump exactly on
        // "now" left it cold and published nothing, so ask for the minutes just
        // below the estimate instead.
        let requested = max(target - Self.fastForwardRunUp, newest.index + 1)
        hasFastForwardedBackfill = true
        requestHistory(from: requested)
        pipelineFrontier = requested - 1
        suppressingBackfillPages = true
        SibionicsLogger.info("fast-forwarded history to index \(requested)")
        return true
    }

    /// Journal a replay page, feed the pipeline and ask for the next hole.
    ///
    /// The replay ends only on a page that continues a contiguous series up to
    /// the live frontier. That page is processed normally afterwards, so its
    /// readings are fed exactly once and the pipeline warmed by the replay
    /// carries straight into live publication.
    private func ingestReplayPage(_ ordered: [SibionicsReading], now: Date) -> Bool {
        guard let replay = historyReplay else { return process(ordered, now: now) }

        // A launch replay on a fresh state can be answering from a journal the
        // previous pairing left behind: its first page is then days old and may
        // start anywhere in the ring. Jump to now instead of draining it; the
        // stale page and the sensor's queued ones are journaled, not published.
        // A state with a cursor or a start never reaches this branch, so the
        // legitimate gap/upgrade replay is untouched.
        if fastForwardFreshPairingIfNeeded(ordered, now: now) {
            journalPage(ordered)
            return clearActiveReplay(reason: "fresh pairing fast-forward")
        }

        if replay.isContiguous, let next = replay.nextExpectedIndex {
            let continuation = ordered.filter { $0.index >= next }
            let startsAtNext = continuation.first?.index == next
            let gapless = zip(continuation, continuation.dropFirst())
                .allSatisfy { $1.index == $0.index + 1 }
            if startsAtNext, gapless, reachesLiveFrontier(continuation, now: now) {
                lastReplayError = nil
                let statusChanged = clearActiveReplay(reason: "complete")
                return process(continuation, now: now) || statusChanged
            }
            if continuation.isEmpty, reachesLiveFrontier(ordered, now: now) {
                // The live page re-delivered minutes the replay already holds.
                // The series is complete; nothing new is publishable.
                lastReplayError = nil
                return clearActiveReplay(reason: "complete")
            }
        }

        let recordsBefore = journal.samples.count
        historyReplay?.ingest(ordered)
        if let fedTo = historyReplay?.lastReplayedIndex {
            pipelineFrontier = max(pipelineFrontier ?? fedTo, fedTo)
        }
        persistReplayProgress()

        // Only progress buys more time. A repeated page or a sensor that will
        // not serve the missing index must not keep the replay alive forever.
        if journal.samples.count > recordsBefore {
            replayDeadline = now.addingTimeInterval(SibionicsSessionTiming.restoreHistoryWindow)
        }
        requestNextReplayPage()
        return false
    }

    /// Start a replay for a mid-session gap: a page jumped past the pipeline
    /// frontier because the app missed minutes. The journal is kept (it holds
    /// the series before the hole) and the pipeline is rebuilt from minute one.
    ///
    /// A nil frontier (fresh state, no journal, no cursor) is the same case: an
    /// index above 1 means the sensor's session began before this manager could
    /// see it, and feeding that page into a cold pipeline would be numerically
    /// wrong. It replays from the start instead.
    private func beginGapReplayIfNeeded(_ readings: [SibionicsReading], now _: Date) -> Bool {
        guard historyReplay == nil else { return false }
        let frontier = pipelineFrontier
        let fresh = frontier.map { boundary in
            readings.filter { $0.index > boundary }
        } ?? readings
        guard let first = fresh.first?.index else { return false }
        if let frontier {
            guard first > frontier + 1 else { return false }
        } else {
            guard first > 1 else { return false }
        }
        beginHistoryReplay(clearJournal: false, reason: "journal gap")
        return true
    }

    /// Ask for the next page a replay still needs: the first hole below the
    /// live cursor, or the cursor itself once the journal is contiguous.
    private func requestNextReplayPage() {
        guard historyReplay != nil else { return }
        let target = max(session.lastIndex, (historyReplay?.lastReplayedIndex ?? 0) + 1)
        guard target > 0 else { return }

        let missing = journal.firstMissingIndex(from: 1, until: target)
        let index = SibionicsSessionPolicy.dataRequestIndex(
            lastIndex: target,
            journalGapIndex: missing ?? 0,
            backfillTurn: true
        )
        guard index != lastRequestedHistoryIndex else { return }
        lastRequestedHistoryIndex = index
        requestHistory(from: index)
    }

    /// Append one page to the journal without feeding the pipeline or
    /// publishing it. The fast-forward path uses it for the abandoned backfill,
    /// which a later rebuild still needs.
    private func journalPage(_ readings: [SibionicsReading]) {
        guard !readings.isEmpty else { return }
        let sources = readings.map { reading in
            SibionicsSourceSample(
                index: reading.index,
                timestamp: reading.eventTime,
                rawMmol: reading.rawMmol,
                temperatureC: reading.temperatureC,
                impedance: reading.impedance,
                variant: state.variant
            )
        }
        mutate(samples: sources) { _ in }
    }

    /// Feed one page to the live pipeline and publish what the rules allow.
    ///
    /// Readings at or below the pipeline frontier are dropped before the
    /// pipeline sees them. That is what keeps a re-delivered page (or the same
    /// minutes under a refined sync epoch) from reaching the delegate twice.
    private func process(_ readings: [SibionicsReading], now: Date) -> Bool {
        let fresh = readings.filter { reading in
            guard let frontier = pipelineFrontier else { return true }
            return reading.index > frontier
        }
        guard !fresh.isEmpty else { return false }

        let warmingUp = isWarmingUp(now: now)
        let wearStart = lifetimeAnchor()
        let wearExtensionEnabled = SibionicsGS1WearExtension.isEnabled()
        let pageNewest = fresh.map(\.eventTime).max() ?? now
        var sources: [SibionicsSourceSample] = []
        sources.reserveCapacity(fresh.count)

        var published: [(index: Int, mgdl: Float, at: Date)] = []
        for reading in fresh {
            if let value = pipeline.process(reading),
               !warmingUp,
               SibionicsGS1WearExtension.permitsPublication(
                   variant: state.variant, start: wearStart, enabled: wearExtensionEnabled,
                   eventTime: reading.eventTime, now: now, maximumAge: Self.maximumReadingAge
               ),
               let mgdl = Self.publishableGlucose(value),
               !publishedIndices.contains(reading.index) {
                published.append((reading.index, mgdl, reading.eventTime))
            }
            sources.append(
                SibionicsSourceSample(
                    index: reading.index,
                    timestamp: reading.eventTime,
                    rawMmol: reading.rawMmol,
                    temperatureC: reading.temperatureC,
                    impedance: reading.impedance,
                    variant: state.variant
                )
            )
        }
        pipelineFrontier = fresh.last?.index

        let snapshot = SibionicsPipelineSnapshot(
            sensitivity: state.sensitivity,
            data: pipeline.snapshot()
        )

        mutate(samples: sources) { state in
            for sample in published {
                state.lastGlucoseMgdl = sample.mgdl
                state.lastReadingAt = sample.at
            }
            state.pipeline = snapshot.data
        }

        for sample in published {
            publishedIndices.insert(sample.index)
            recentReadings.append((sample.mgdl, sample.at))
        }
        if recentReadings.count > 2 {
            recentReadings.removeFirst(recentReadings.count - 2)
        }

        guard !published.isEmpty else { return false }
        // A healthy live value supersedes an earlier replay failure; the
        // settings screen must not keep showing a stale error.
        lastReplayError = nil
        hasPublishedReading = true
        SibionicsLogger.info("published \(published.count) reading(s)")

        let samples = published.map { sample in
            NewGlucoseSample(
                date: sample.at,
                quantity: LoopQuantity(
                    unit: .milligramsPerDeciliter,
                    doubleValue: Double(sample.mgdl)
                ),
                condition: nil,
                trend: nil,
                trendRate: nil,
                isDisplayOnly: false,
                wasUserEntered: false,
                syncIdentifier: syncIdentifierLocked(index: sample.index),
                syncVersion: 1,
                device: device,
                isBackfill: Self.isBackfill(sample.at, pageNewest: pageNewest)
            )
        }

        lock.lock()
        pendingSamples.append(contentsOf: samples)
        lock.unlock()

        delegate.notify { [weak self] delegate in
            guard let self else { return }
            let allowed = self.withLock {
                !SibionicsGS1WearExtension.applies(to: self.state.variant) || self.hasSensorLife(now: self.now())
            }
            guard allowed else { return }
            delegate?.cgmManager(self, hasNew: .newData(samples))
        }

        // The migration notice rides with the first published reading: LoopKit
        // persists the event, and Home shows the status highlight. The user
        // does not have to open settings to learn that old calibration points
        // were dropped.
        let epoch = sessionEpochLocked()
        if needsUpgradeNoticeLocked,
           delegate.delegate != nil,
           state.upgradeNoticeEventEpoch != epoch
        {
            let event = PersistedCgmEvent(
                date: now,
                type: .sensorIssue,
                deviceIdentifier: "sibionics-\(sampleIdentifierPrefix)",
                error: CgmEventError(
                    code: "calibrationPointsDropped",
                    // No English prose: the code is the stable, localisable
                    // detail a host can render from its own copy.
                    message: nil,
                    isFatal: false
                )
            )
            mutate { $0.upgradeNoticeEventEpoch = epoch }
            delegate.notify { [weak self] delegate in
                guard let self else { return }
                delegate?.cgmManager(self, hasNew: [event])
            }
        }
        return true
    }

    private func persistReplayProgress() {
        let snapshot = SibionicsPipelineSnapshot(
            sensitivity: state.sensitivity,
            data: pipeline.snapshot()
        )
        mutate { state in
            state.pipeline = snapshot.data
        }
    }

    // MARK: - Replay lifecycle

    /// Begin a replay from the journal's first minute with a fresh pipeline.
    ///
    /// - Parameters:
    ///   - clearJournal: true for a restart or an upgrade, whose stored samples
    ///     describe another session; false for a gap backfill, which must keep
    ///     the series it already holds.
    ///   - reason: a short log tag, never the serial.
    private func beginHistoryReplay(clearJournal: Bool, reason: String) {
        clearReplayState()
        // A replay owns the reading path from here: the fast-forward's page
        // suppression must not outrank it.
        suppressingBackfillPages = false
        // The current replay may only end at a frontier that predates it: the
        // pages it fetches must not raise their own bar. With no persisted
        // watermark (fresh state, restarted wear) there is nothing to compare
        // with and the freshness window bounds the transfer instead.
        replayFrontierIndex = liveWatermarkIndex
        lastReplayError = nil
        if reason == "restart" {
            // A new session's warm-up must win over a pending migration
            // notice, which is surfaced only with a published reading.
            hasPublishedReading = false
        }
        if clearJournal {
            journal.clear()
        }
        pipeline = SibionicsStockPipeline(
            sensorID: state.identity.serial,
            variant: state.variant,
            sensitivity: state.sensitivity,
            calibration: state.calibration ?? .none
        )
        pipelineFrontier = nil
        mutate {
            $0.pipeline = nil
            $0.historyReplayCompleted = nil
        }

        historyReplay = SibionicsHistoryReplay(journal: journal, pipeline: pipeline)
        let connected = Self.isConnected(session.status)
        replayStartedUptime = uptime()
        // A launch replay waits for the link: a slow connect must not consume
        // the transfer window before the first page can arrive.
        replayDeadline = connected
            ? now().addingTimeInterval(SibionicsSessionTiming.restoreHistoryWindow)
            : nil
        lastRequestedHistoryIndex = nil

        if session.status != .restoringHistory {
            _ = apply(session.beginHistoryRestore(armDeadline: connected))
        }

        // A gap backfill re-feeds what the journal already holds; a restart or
        // an upgrade starts with an empty one.
        let fed = historyReplay?.ingest([]) ?? []
        if let last = fed.last?.index {
            pipelineFrontier = last
        }

        SibionicsLogger.info(
            "history replay started (\(reason)) for "
                + "\(SibionicsLogger.identifier(state.identity.serial))"
        )
    }

    /// End the active replay, leaving the visible status in streaming.
    @discardableResult
    private func clearActiveReplay(reason: String) -> Bool {
        let wasRestoring = session.status == .restoringHistory
        SibionicsLogger.info(
            "history replay ended (\(reason)) for "
                + "\(SibionicsLogger.identifier(state.identity.serial))"
        )
        if reason == "complete" {
            mutate { $0.historyReplayCompleted = true }
        }
        clearReplayState()
        guard wasRestoring else { return false }
        return apply(session.finishHistoryRestore())
    }

    private func clearReplayState() {
        historyReplay = nil
        replayDeadline = nil
        replayStartedUptime = nil
        lastRequestedHistoryIndex = nil
        replayFrontierIndex = nil
    }

    /// Whether a history transfer may keep the session restoring.
    private static func isConnected(_ status: SibionicsSessionStatus) -> Bool {
        switch status {
        case .idle, .scanning, .connecting:
            return false
        case .authenticating, .syncing, .streaming, .restoringHistory,
             .wrongVariant, .addressUnavailable, .failed:
            return true
        }
    }

    /// The per-page window, or the absolute ceiling on one transfer.
    private func replayTimedOut(now: Date) -> Bool {
        guard historyReplay != nil else { return false }
        if let started = replayStartedUptime,
           uptime() - started >= Self.maximumReplayDuration {
            return true
        }
        if let deadline = replayDeadline, now >= deadline {
            return true
        }
        return false
    }

    @discardableResult
    private func endTimedOutReplay() -> Bool {
        lastReplayError = Self.replayTimeoutMessage
        SibionicsLogger.error(
            "history replay timed out for \(SibionicsLogger.identifier(state.identity.serial))"
        )
        return clearActiveReplay(reason: "timeout")
    }

    /// Replace a clock-filled start with one the sensor's own replay samples
    /// prove, keeping the published-index set. A refined epoch changes the
    /// sync identifiers of later samples; indices already delivered must not be
    /// delivered again under the new identifier.
    private func refineSessionStartFromReplay(_ samples: [SibionicsReading], now: Date) {
        guard !session.sessionStartVerified,
              let claimed = session.sessionStart,
              let first = samples
                  .filter({ $0.eventTime.timeIntervalSince1970 > 0 })
                  .min(by: { $0.index < $1.index })
        else { return }

        let implied = SibionicsSessionPolicy.impliedStart(
            index: first.index,
            eventTime: first.eventTime
        )
        // A restart is detected at or after its session began. A sample that
        // places the start after the detection instant is a later page whose
        // index/event pairing does not describe the session start; the sensor
        // clock may lead the phone by a few minutes, no more.
        guard implied.timeIntervalSince1970 > 0,
              implied <= now.addingTimeInterval(5 * 60),
              implied <= claimed.addingTimeInterval(5 * 60)
        else { return }

        session.adoptVerifiedSessionStart(implied)
        persistRuntimeState()
        SibionicsLogger.info(
            "session start refined from replay for "
                + "\(SibionicsLogger.identifier(state.identity.serial))"
        )
    }

    /// The test and UI seam for a sensor-derived start that replaces a
    /// clock-filled one. Production calls the private form during replay.
    func refineSessionStartFromReplay(_ samples: [SibionicsReading]) {
        lock.lock()
        refineSessionStartFromReplay(samples, now: now())
        lock.unlock()
    }

    // MARK: - Upgrade path

    /// Download the sensor's history from index 1 and replay it before the
    /// first live value.
    ///
    /// The upgrade from the previous driver cannot restore the vendor core's
    /// index-derived state, so the journal and pipeline are rebuilt. Safe to
    /// call more than once: an active replay is left alone, and a replay that
    /// already completed is not repeated - tapping "Restore history" after the
    /// manager's own replay must not clear and download the same wear again.
    public func startUpgradeReplay() {
        lock.lock()
        guard historyReplay == nil, state.historyReplayCompleted != true else {
            lock.unlock()
            return
        }
        beginUpgradeReplayLocked()
        lock.unlock()

        notifyStatus()
    }

    /// The upgrade replay body, with the caller's lock already held. The first
    /// connect uses it so the journal and pipeline are rebuilt before a single
    /// page is processed.
    private func beginUpgradeReplayLocked() {
        beginHistoryReplay(clearJournal: true, reason: "upgrade")
        requestHistory(from: 0)
        persistRuntimeState()
        persistReplayProgress()
    }

    // MARK: - Persistence

    /// Bring the persisted fields the runtime learned back into the state.
    private func persistRuntimeState() {
        mutate { state in
            state.protocolMode = session.protocolMode
            if let address = session.resolvedAddress {
                state.address = address
            }
            if state.lastIndex != session.lastIndex {
                state.lastIndex = session.lastIndex
            }
            // The fetch cursor above may be a hole the replay is paging through;
            // the watermark is monotone and is what gates publication.
            if state.liveWatermarkIndex != liveWatermarkIndex {
                state.liveWatermarkIndex = liveWatermarkIndex
            }
            if let start = session.sessionStart {
                if start != state.sessionStart {
                    // A new tracked session (a restart, or the first reading of
                    // a fresh sensor) replaces the stored start. Its verified
                    // flag is the session's, so a clock-filled start stays
                    // unverified.
                    state.sessionStart = start
                    state.sessionStartVerified = session.sessionStartVerified
                } else if session.sessionStartVerified {
                    state.sessionStartVerified = true
                }
            }
        }
    }

    /// The single state write path (R54): one change, one raw-state
    /// notification, one journal append.
    private func mutate(samples: [SibionicsSourceSample] = [], _ change: (inout SibionicsState) -> Void) {
        lock.lock()
        let before = state
        change(&state)
        let changed = state != before
        if !samples.isEmpty {
            journal.append(contentsOf: samples)
        }
        lock.unlock()

        guard changed || !samples.isEmpty else { return }
        delegate.notify { [weak self] delegate in
            guard let self else { return }
            delegate?.cgmManagerDidUpdateState(self)
        }
    }

    // MARK: - Status and timing

    private func maybeReconnect() {
        guard !Self.isTerminal(session.status), let delay = session.reconnectDelay else { return }
        transport.connect(after: delay)
    }

    private func scheduleDeadline() {
        deadlineWorkItem?.cancel()
        // The session's windows are not the only ones that expire: a replay and
        // the post-reset guard must also wake the manager when a quiet stream
        // arms no session deadline.
        let wearDeadline = Self.isTerminal(session.status) ? nil : SibionicsGS1WearExtension.nextWearDeadline(
            variant: state.variant, start: lifetimeAnchor(), enabled: SibionicsGS1WearExtension.isEnabled(), now: now()
        )
        let candidates = [session.nextDeadline, replayDeadline, postResetGuardDeadline, wearDeadline]
            .compactMap { $0 }
        guard let next = candidates.min() else {
            deadlineWorkItem = nil
            return
        }
        let interval = max(next.timeIntervalSince(now()), 0.05)
        let work = DispatchWorkItem { [weak self] in
            self?.deadlineFired()
        }
        deadlineWorkItem = work
        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + interval, execute: work)
    }

    /// The reset gate needs a clock of its own: a quiet V120 stream arms no
    /// session deadline, and the maintenance window must still be evaluated.
    /// The first check is one interval after launch, then one per interval
    /// while the manager lives.
    private func scheduleMaintenanceCheck() {
        lock.lock()
        let variant = state.variant
        lock.unlock()
        guard variant == .sibionics2 else { return }

        maintenanceWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.maintenanceFired()
        }
        maintenanceWorkItem = work
        DispatchQueue.global(qos: .utility).asyncAfter(
            deadline: .now() + Self.resetComfortRecheck,
            execute: work
        )
    }

    private func maintenanceFired() {
        lock.lock()
        let mayReset = historyReplay == nil
            && !Self.isTerminal(session.status)
            && session.status == .streaming
        lock.unlock()
        if mayReset {
            maybeExecuteAutomaticReset()
            surfaceResetReminder(now: now())
        }
        scheduleMaintenanceCheck()
    }

    private func notifyStatus() {
        lock.lock()
        let status = cgmManagerStatus
        if SibionicsGS1WearExtension.applies(to: state.variant) {
            lastReportedGS1SessionValidity = status.hasValidSensorSession
        }
        let observers = statusObservers
        lock.unlock()

        for entry in observers {
            guard let observer = entry.observer else { continue }
            entry.queue.async { [weak self] in
                guard let self else { return }
                observer.cgmManager(self, didUpdate: status)
            }
        }

        delegate.notify { [weak self] delegate in
            guard let self else { return }
            delegate?.cgmManager(self, didUpdate: status)
        }
    }

    private func isWarmingUp(now: Date) -> Bool {
        // Approximate is enough: never publish a warming sensor's values.
        guard let start = warmupAnchor() else { return false }
        let age = now.timeIntervalSince(start)
        return age >= 0 && age < Self.warmupDuration
    }

    private func hasSensorLife(now: Date) -> Bool {
        guard let start = lifetimeAnchor() else { return true }
        let age = now.timeIntervalSince(start)
        return age < SibionicsGS1WearExtension.lifetime(
            for: state.variant, enabled: SibionicsGS1WearExtension.isEnabled()
        )
    }

    /// Called under the recursive manager lock, independently of sample output.
    private func gs1SessionValidityChanged() -> Bool {
        SibionicsGS1WearExtension.applies(to: state.variant)
            && lastReportedGS1SessionValidity != cgmManagerStatus.hasValidSensorSession
    }

    private func lifetimeForDisplay() -> TimeInterval {
        guard SibionicsGS1WearExtension.applies(to: state.variant) else { return state.variant.officialLifetime }
        return SibionicsGS1WearExtension.lifetime(for: state.variant, enabled: SibionicsGS1WearExtension.isEnabled())
    }

    private func wearPreferenceChanged() {
        let enabled = SibionicsGS1WearExtension.isEnabled()
        let changed: Bool = withLock {
            guard enabled != lastGS1WearExtensionEnabled else { return false }
            lastGS1WearExtensionEnabled = enabled
            if !hasSensorLife(now: now()) { pendingSamples.removeAll() }
            scheduleDeadline()
            return true
        }
        if changed { notifyStatus() }
    }

    /// The approximate start warm-up may use: a verified start when there is
    /// one, otherwise the unverified start the session or state carries (for
    /// example, the clock-filled start of a restart whose page has no event
    /// time). Suppressing for an approximate window is safer than publishing.
    private func warmupAnchor() -> Date? {
        lifetimeAnchor() ?? session.sessionStart ?? state.sessionStart
    }

    /// The start lifetime progress and the reset may use: sensor-derived only.
    private func lifetimeAnchor() -> Date? {
        if state.sessionStartVerified, let start = state.sessionStart {
            return start
        }
        if session.sessionStartVerified, let start = session.sessionStart {
            return start
        }
        return nil
    }

    private static func isCommunication(_ event: SibionicsTransportEvent) -> Bool {
        switch event {
        case .connected, .disconnected, .notification, .writeCompleted:
            return true
        case .servicesResolved, .addressResolved, .centralStateChanged:
            return false
        }
    }

    /// Whether a published sample is a backlog record rather than the newest
    /// minute of the page that carried it.
    ///
    /// The page itself is already known to be a live page (the replay gate and
    /// the live frontier decide that). Labelling is then relative to the sensor's
    /// own newest minute, which is the offset the session observes: a sensor whose
    /// clock lags the phone by several minutes keeps every index/time pairing
    /// consistent, so comparing against `now()` with a fixed 90-second window
    /// would mark every reading of the whole wear as backfill.
    private static func isBackfill(_ date: Date, pageNewest: Date) -> Bool {
        date < pageNewest.addingTimeInterval(-SibionicsSessionPolicy.readingInterval)
    }

    /// Whether a page has reached the index the wear was observed at.
    ///
    /// The frontier is an index, never a timestamp: a sensor whose clock runs
    /// behind the phone still serves the minutes the wear has reached. It is the
    /// live watermark captured when the replay began - the highest index ever
    /// observed on an arriving page, which a history request never lowers - so a
    /// fetch cursor wound back to a hole cannot open the gate early, and the
    /// replay's own pages cannot raise the bar under themselves. A page far below
    /// it is backlog however recent its event time.
    ///
    /// A replay started by a restart has no watermark: the new wear's indices
    /// begin at 1 and the wire carries no "this is the current record" marker for
    /// a first page that is already hours old. Only there does the old freshness
    /// window remain, so that an un-replayed wear cannot publish.
    private func reachesLiveFrontier(_ readings: [SibionicsReading], now: Date) -> Bool {
        if let frontier = replayFrontierIndex {
            return readings.contains { $0.index >= frontier }
        }
        return readings.contains { Self.isFresh($0.eventTime, now: now) }
    }

    /// Whether a sample is close to the phone clock. Used only where the sensor
    /// publishes no index to anchor on (see ``reachesLiveFrontier``) and to
    /// decide whether a page received while a session-level restore is running
    /// is the live page.
    private static func isFresh(_ date: Date, now: Date) -> Bool {
        let delta = date.timeIntervalSince(now)
        return delta >= -90 && delta <= 10 * 60
    }

    private static func isTerminal(_ status: SibionicsSessionStatus) -> Bool {
        switch status {
        case .wrongVariant, .addressUnavailable:
            return true
        default:
            return false
        }
    }

    private static func statusHighlight(
        for status: SibionicsSessionStatus,
        warmingUp: Bool
    ) -> DeviceStatusHighlight? {
        switch status {
        case .wrongVariant:
            return SibionicsStatusHighlight(
                localizedMessage: SibionicsLocalized.string(
                    "status.wrongVariant",
                    fallback: "Wrong sensor model"
                ),
                imageName: "exclamationmark.circle.fill",
                state: .critical
            )
        case .addressUnavailable:
            return SibionicsStatusHighlight(
                localizedMessage: SibionicsLocalized.string(
                    "status.addressUnavailable",
                    fallback: "Sensor address unavailable"
                ),
                imageName: "exclamationmark.circle.fill",
                state: .critical
            )
        case let .failed(failure):
            return SibionicsStatusHighlight(
                localizedMessage: failure.localizedMessage,
                imageName: "exclamationmark.circle.fill",
                state: .warning
            )
        case .restoringHistory:
            return SibionicsStatusHighlight(
                localizedMessage: SibionicsLocalized.string(
                    "status.restoringHistory",
                    fallback: "Restoring history"
                ),
                imageName: "arrow.clockwise",
                state: .normalCGM
            )
        case .streaming:
            return warmingUp ? warmupHighlight : nil
        case .scanning, .connecting, .authenticating, .syncing:
            return warmingUp
                ? warmupHighlight
                : SibionicsStatusHighlight(
                    localizedMessage: SibionicsLocalized.string(
                        "status.connecting",
                        fallback: "Connecting"
                    ),
                    imageName: "dot.radiowaves.left.and.right",
                    state: .normalCGM
                )
        case .idle:
            return nil
        }
    }

    private static var warmupHighlight: SibionicsStatusHighlight {
        SibionicsStatusHighlight(
            localizedMessage: SibionicsLocalized.string(
                "status.warmUp",
                fallback: "Sensor warm-up"
            ),
            imageName: "clock",
            state: .normalCGM
        )
    }

    // MARK: - Sensitivity

    /// The outcome of ``setSensitivity(_:)``. A typed result keeps the settings
    /// screen from having to compare English strings or guess why nothing was
    /// written.
    public enum SibionicsSensitivityUpdateResult: Equatable {
        /// The value was persisted and the pipeline rebuilt from
        /// `rebuiltSamples` journal records before the next live value.
        case updated(rebuiltSamples: Int)
        /// The state already carried this value; nothing was written.
        case unchanged
        /// Outside `SibionicsSensitivity.minSensitivity...maxSensitivity`.
        case unsupported
        /// A history replay owns the pipeline; retry when it finishes.
        case replayInProgress
    }

    /// Replace the sensor's sensitivity and rebuild the pipeline from the
    /// journal at the new value.
    ///
    /// The vendor core bakes sensitivity into its state and the persisted
    /// snapshot is bound to the value it was taken at, so simply storing the new
    /// number would discard the snapshot and make a cold core publish a warm-up
    /// of wrong values. Instead the stored samples are fed, in ascending
    /// contiguous order, through a fresh ``SibionicsStockPipeline`` at the new
    /// sensitivity (the same replay the launch gap uses), the snapshot is
    /// persisted and live publication continues from the next index. Samples
    /// already published are not rewritten or delivered again.
    ///
    /// A journal that starts mid-series cannot be replayed from its beginning:
    /// that case pages the sensor from its first minute as the launch path does.
    /// A hole after the beginning rebuilds from the first contiguous run and
    /// logs it; the next live page asks the sensor for the missing minutes.
    ///
    /// - Parameter value: the new sensitivity, in the vendor's supported range.
    /// - Returns: what happened. Only `.updated` writes; every other result
    ///   leaves the state untouched.
    @discardableResult
    public func setSensitivity(_ value: Float) -> SibionicsSensitivityUpdateResult {
        guard SibionicsSensitivity.isSupported(value) else { return .unsupported }

        lock.lock()
        guard historyReplay == nil else {
            lock.unlock()
            return .replayInProgress
        }
        guard state.sensitivity != value else {
            lock.unlock()
            return .unchanged
        }

        let identifier = SibionicsLogger.identifier(state.identity.serial)
        // Persist the value before rebuilding: every read below works at it.
        mutate { state in
            state.sensitivity = value
            state.sensitivitySource = .manual
            state.pipeline = nil
        }
        let rebuilt = rebuildPipelineFromJournal(reason: "sensitivity change")
        lock.unlock()

        SibionicsLogger.info(
            "sensitivity set to \(String(format: "%.3f", value))"
                + " (\(rebuilt) journal record(s) replayed) for \(identifier)"
        )
        notifyStatus()
        return .updated(rebuiltSamples: rebuilt)
    }

    /// Re-feed the journal through a fresh pipeline at the state's current
    /// sensitivity. The caller holds the lock.
    ///
    /// - Returns: the number of journal records fed.
    private func rebuildPipelineFromJournal(reason: String) -> Int {
        pipeline = SibionicsStockPipeline(
            sensorID: state.identity.serial,
            variant: state.variant,
            sensitivity: state.sensitivity,
            calibration: state.calibration ?? .none
        )
        pipelineFrontier = nil
        recentReadings.removeAll()
        lastReplayError = nil

        var replay = SibionicsHistoryReplay(journal: journal, pipeline: pipeline)
        let fed = replay.ingest([])
        let contiguous = replay.isContiguous
        if let last = replay.lastReplayedIndex {
            pipelineFrontier = last
        }

        let samples = journal.samples
        if fed.isEmpty, let first = samples.first?.index, first > 1 {
            // No contiguous beginning: the core cannot recover from a
            // mid-series start, so ask the sensor for its first minute exactly
            // as a launch gap does.
            SibionicsLogger.warning(
                "\(reason): the journal has no beginning; replaying from the sensor"
            )
            beginHistoryReplay(clearJournal: false, reason: reason)
            requestNextReplayPage()
            return 0
        }
        if !samples.isEmpty, !contiguous {
            SibionicsLogger.warning(
                "\(reason): the journal has a hole; rebuilt from its first contiguous run"
            )
        }
        persistReplayProgress()
        return fed.count
    }

    // MARK: - Reference readings

    /// The outcome of ``addReference(at:mgdl:)``. Like the sensitivity result,
    /// the settings screen reads a case instead of comparing messages.
    public enum SibionicsReferenceUpdateResult: Equatable {
        /// The anchor was stored and the pipeline rebuilt from
        /// `rebuiltSamples` journal records.
        case updated(rebuiltSamples: Int)
        /// A reference within a minute of this date already held this value;
        /// nothing was written.
        case unchanged
        /// No processed minute is close enough to the reference's date to know
        /// what the sensor displayed then. Enter the value while a reading is
        /// current, or restore history first.
        case noSensorValue
        /// Outside the vendor's own 1...35 mmol/L (18...630 mg/dL) anchor range.
        case unsupportedValue
        /// A history replay owns the pipeline; retry when it finishes.
        case replayInProgress
    }

    /// The persisted reference set. Empty means the factory value is published
    /// unchanged.
    public var calibration: SibionicsCalibration {
        withLock { state.calibration ?? .none }
    }

    /// The last processed minute with the vendor's own sensor state beside it.
    /// Diagnostics only: nothing downstream reads this to produce a value.
    public var latestObservation: SibionicsPipelineObservation? {
        withLock { pipeline.latestObservation }
    }

    /// Record a reference reading for the minute nearest `date`.
    ///
    /// The sensor value behind the anchor is the **display** value of that
    /// minute, before any reference was applied — the same number a fingerstick
    /// is compared against in the vendor app, and the stage JugglucoNG's
    /// `applyIntegratedCalibration` corrects. The pipeline is then rebuilt from
    /// the journal, exactly as a sensitivity change is, so the stored series and
    /// the next live minute agree.
    ///
    /// This never invents a sensor value: when no processed minute lies within
    /// ten minutes of `date` the call fails instead of anchoring the reference
    /// to an unrelated number.
    @discardableResult
    public func addReference(
        at date: Date,
        mgdl: Float
    ) -> SibionicsReferenceUpdateResult {
        // The Kotlin anchor range, in mg/dL.
        guard mgdl.isFinite, mgdl >= 18, mgdl <= 630 else { return .unsupportedValue }

        lock.lock()
        guard historyReplay == nil else {
            lock.unlock()
            return .replayInProgress
        }

        if pipeline.displayMgdl(nearest: date) == nil, !journal.samples.isEmpty {
            // A relaunch restores the snapshot without its recent minutes. The
            // journal still holds them, and the same replay a rebuild uses
            // repopulates the window.
            _ = rebuildPipelineFromJournal(reason: "resolve reference")
            guard historyReplay == nil else {
                lock.unlock()
                return .replayInProgress
            }
        }

        guard let sensorMgdl = pipeline.displayMgdl(nearest: date) else {
            lock.unlock()
            return .noSensorValue
        }

        var anchors = (state.calibration ?? .none).anchors
        if let existing = anchors.first(where: {
            abs($0.date.timeIntervalSince(date)) < 60
        }), existing.referenceMgdl == mgdl {
            lock.unlock()
            return .unchanged
        }
        // One reference per minute: re-entering the same minute replaces it.
        anchors.removeAll { abs($0.date.timeIntervalSince(date)) < 60 }
        anchors.append(SibionicsCalibrationAnchor(
            date: date,
            referenceMgdl: mgdl,
            sensorMgdl: sensorMgdl
        ))
        anchors.sort { $0.date < $1.date }

        mutate { $0.calibration = SibionicsCalibration(anchors: anchors) }
        let rebuilt = rebuildPipelineFromJournal(reason: "reference change")
        let offset = pipeline.latestObservation?.referenceOffsetMgdl
        let identifier = SibionicsLogger.identifier(state.identity.serial)
        lock.unlock()

        let description = offset.map { String(format: "%.1f", Double($0)) } ?? "n/a"
        SibionicsLogger.info(
            "reference added: \(anchors.count) active, offset \(description) mg/dL"
                + " (\(rebuilt) journal record(s) replayed) for \(identifier)"
        )
        notifyStatus()
        return .updated(rebuiltSamples: rebuilt)
    }

    /// Remove the reference taken at `date` (within a second). Returns whether
    /// anything changed.
    @discardableResult
    public func removeReference(at date: Date) -> Bool {
        lock.lock()
        guard historyReplay == nil else {
            lock.unlock()
            return false
        }
        var anchors = (state.calibration ?? .none).anchors
        let before = anchors.count
        anchors.removeAll { abs($0.date.timeIntervalSince(date)) < 1 }
        guard anchors.count != before else {
            lock.unlock()
            return false
        }
        mutate {
            $0.calibration = anchors.isEmpty ? nil : SibionicsCalibration(anchors: anchors)
        }
        _ = rebuildPipelineFromJournal(reason: "reference removed")
        let identifier = SibionicsLogger.identifier(state.identity.serial)
        lock.unlock()
        SibionicsLogger.info(
            "reference removed: \(anchors.count) active for \(identifier)"
        )
        notifyStatus()
        return true
    }

    /// Drop every reference. The published value returns to the factory
    /// pipeline from the next rebuilt minute.
    @discardableResult
    public func clearReferences() -> Bool {
        lock.lock()
        guard historyReplay == nil else {
            lock.unlock()
            return false
        }
        guard state.calibration?.isEmpty == false else {
            lock.unlock()
            return false
        }
        mutate { $0.calibration = nil }
        _ = rebuildPipelineFromJournal(reason: "references cleared")
        let identifier = SibionicsLogger.identifier(state.identity.serial)
        lock.unlock()
        SibionicsLogger.info("references cleared for \(identifier)")
        notifyStatus()
        return true
    }

    // MARK: - Reset settings and reminder

    /// Whether the automatic maintenance reset is on for this sensor. Only a
    /// SIBIONICS2 sensor can have one.
    public var isAutomaticResetEnabled: Bool {
        withLock {
            state.variant == .sibionics2 && SibionicsResetPolicy.isEnabled(state.autoResetDays)
        }
    }

    /// Persist the user's choice for the automatic maintenance reset.
    ///
    /// Only SIBIONICS2 has a reset path; every other variant is normalized to the
    /// disabled sentinel, so a forged call cannot enable one.
    public func setAutomaticResetEnabled(_ enabled: Bool) {
        let variant = withLock { state.variant }
        let days = SibionicsResetPolicy.normalizedDays(
            variant: variant,
            persistedDays: enabled
                ? SibionicsResetPolicy.enabledDays
                : SibionicsResetPolicy.disabledDays,
            hasPersistedSetting: true
        )
        mutate { $0.autoResetDays = days }
        SibionicsLogger.info("automatic maintenance reset \(enabled ? "enabled" : "disabled")")
        notifyStatus()
    }

    /// Whether the policy wants the user reminded about the reset right now.
    ///
    /// This is the *window*, not the throttled event: the notice stays visible
    /// for the whole four-hour lead so the user can postpone at any point, while
    /// ``surfaceResetReminder(now:)`` persists and emits the event at most once
    /// per ``SibionicsResetPolicy/postpone``.
    public var isResetReminderDue: Bool {
        withLock { isResetReminderWindowOpenLocked(now: now()) }
    }

    private func isResetReminderWindowOpenLocked(now at: Date) -> Bool {
        guard state.variant == .sibionics2,
              SibionicsResetPolicy.isEnabled(state.autoResetDays),
              !resetInFlight,
              let start = lifetimeAnchor(),
              at < SibionicsResetPolicy.hardDeadline(start: start)
        else { return false }
        // A past the hard deadline is the forced warning, not a reminder.
        return SibionicsResetPolicy.isReminderWindowOpen(
            now: at,
            start: start,
            autoResetDays: state.autoResetDays,
            postponedUntil: state.postponedUntil
        )
    }

    /// Move the reminder - and the automatic reset window - `postpone` into the
    /// future. Returns false when no reminder is due, so a stale button cannot
    /// invent a postponement.
    @discardableResult
    public func postponeResetReminder() -> Bool {
        lock.lock()
        let at = now()
        guard isResetReminderWindowOpenLocked(now: at) else {
            lock.unlock()
            return false
        }
        let until = at.addingTimeInterval(SibionicsResetPolicy.postpone)
        mutate { state in
            state.lastReminderAt = at
            state.postponedUntil = until
        }
        lock.unlock()
        SibionicsLogger.info("maintenance reset reminder postponed")
        notifyStatus()
        return true
    }

    // MARK: - Reset execution

    /// Write the SIBIONICS2 maintenance reset once for the current decision.
    ///
    /// The comfort gate has the last word: a decision that is not `resetNow`
    /// writes nothing. So does a policy that is switched off: a host call cannot
    /// turn a disabled setting into a write. After a write the guard suppresses
    /// another automatic attempt for ``autoResetBackoff`` and discards pre-reset
    /// notifications until the link drops, because the sensor is rebooting. The
    /// reset's date and result are persisted (hashed identifier only, never the
    /// serial) so the settings screen can show them.
    ///
    /// - Returns: true when the packet was sent.
    @discardableResult
    public func executeReset() -> Bool {
        lock.lock()
        guard !resetInFlight,
              historyReplay == nil,
              SibionicsResetPolicy.isEnabled(state.autoResetDays)
        else {
            lock.unlock()
            return false
        }
        let at = now()
        let decision = resetDecision(now: at)
        guard decision.resetNow else {
            lock.unlock()
            return false
        }

        resetInFlight = true
        resetNotBefore = at.addingTimeInterval(Self.autoResetBackoff)
        discardUntilDisconnect = true
        postResetGuardDeadline = at.addingTimeInterval(Self.postResetDiscardTimeout)
        let identifier = SibionicsLogger.identifier(state.identity.serial)
        lock.unlock()

        transport.send(.write(
            SibionicsTransportCharacteristic.writeFF32,
            Data(SibionicsHandshake.reset())
        ))
        mutate { state in
            state.lastResetAt = at
            state.lastResetResult = Self.resetResultSent
        }
        lock.lock()
        scheduleDeadline()
        lock.unlock()
        SibionicsLogger.info("maintenance reset sent for \(identifier)")
        notifyStatus()
        return true
    }

    /// The automatic writer: called after a session tick. The guard inside
    /// ``executeReset()`` is what makes a still-true decision free.
    ///
    /// Two decisions are deliberately not written here:
    ///
    /// - A `forced` decision. The policy marks it forced only when the wear is
    ///   past the point where a reset can still be attempted before the sensor
    ///   expires; that is a moment for the user to see a warning and decide, not
    ///   for an unattended write.
    /// - A decision that opened with the reminder less than
    ///   ``SibionicsResetPolicy/postpone`` ago. The window opens with the notice,
    ///   so waiting that long is what makes the notice visible before the write
    ///   and what makes "remind me in 2 hours" mean something. A user who
    ///   postpones moves `postponedUntil` and the write waits for that instead.
    private func maybeExecuteAutomaticReset() {
        let at = now()
        updateResetGuard(now: at)
        let decision = resetDecision(now: at)
        guard !resetInFlight, decision.resetNow, !decision.forced else { return }
        guard isResetReminderWindowOpenLocked(now: at) else { return }
        let remindedAt = withLock { state.lastReminderAt }
        guard let remindedAt,
              at.timeIntervalSince(remindedAt) >= SibionicsResetPolicy.postpone
        else { return }
        executeReset()
    }

    /// Persist and surface a due reminder, once per policy interval.
    ///
    /// ``SibionicsResetPolicy`` throttles the reminder through `lastReminderAt`,
    /// so the write here both records that the user was told and starts the
    /// `postpone` clock. The CGM event carries a stable code, never the serial,
    /// and is emitted only while the link is streaming and no reset is in
    /// flight.
    private func surfaceResetReminder(now at: Date) {
        guard historyReplay == nil, !resetInFlight else { return }
        let variant = withLock { state.variant }
        guard variant == .sibionics2, isResetReminderWindowOpenLocked(now: at) else { return }
        let decision = resetDecision(now: at)
        guard decision.showReminder, !decision.forced else { return }

        mutate { $0.lastReminderAt = at }
        SibionicsLogger.info("maintenance reset reminder surfaced")
        let event = PersistedCgmEvent(
            date: at,
            type: .sensorIssue,
            deviceIdentifier: "sibionics-\(sampleIdentifierPrefix)",
            error: CgmEventError(
                code: "maintenanceResetDue",
                message: nil,
                isFatal: false
            )
        )
        delegate.notify { [weak self] delegate in
            guard let self else { return }
            delegate?.cgmManager(self, hasNew: [event])
        }
        notifyStatus()
    }

    /// Let a sent reset's guard expire. The backoff is absolute: whether the
    /// sensor took the reset or ignored it, no second packet is written for
    /// six hours. A decision that is still true afterwards is a retry, not a
    /// duplicate.
    private func updateResetGuard(now: Date) {
        guard resetInFlight, let resetNotBefore, now >= resetNotBefore else { return }
        resetInFlight = false
        self.resetNotBefore = nil
    }

    private func updatePostResetGuard(now: Date) {
        guard discardUntilDisconnect, let deadline = postResetGuardDeadline, now >= deadline else {
            return
        }
        discardUntilDisconnect = false
        postResetGuardDeadline = nil
    }

    // MARK: - Reset input

    /// The comfort-gate glucose, only while it is a current value.
    func freshGlucoseForReset(now: Date) -> Float? {
        withLock {
            guard let value = state.lastGlucoseMgdl, let at = state.lastReadingAt else {
                return nil
            }
            let age = now.timeIntervalSince(at)
            guard age >= 0, age <= Self.maximumReadingAge else { return nil }
            return Self.publishableGlucose(value)
        }
    }

    /// The reset decision for one moment. Task 19 performs the reset; this only
    /// feeds `SibionicsResetPolicy` values the manager can justify: an unverified
    /// start decides nothing, a stale reading is no value, and a rate that was
    /// not measured is no rate.
    func resetDecision(now: Date) -> SibionicsResetPolicy.Decision {
        withLock {
            guard state.variant == .sibionics2, let start = lifetimeAnchor() else {
                return SibionicsResetPolicy.Decision()
            }

            let glucose: Float = freshGlucoseForReset(now: now) ?? .nan
            let rate: Float = rateForReset(now: now) ?? .nan
            return SibionicsResetPolicy.evaluate(
                now: now,
                start: start,
                autoResetDays: state.autoResetDays,
                postponedUntil: state.postponedUntil,
                lastReminderAt: state.lastReminderAt,
                glucoseMgdl: glucose,
                rateMgdlPerMin: rate
            )
        }
    }

    private func rateForReset(now: Date) -> Float? {
        guard recentReadings.count >= 2 else { return nil }
        let last = recentReadings[recentReadings.count - 1]
        let previous = recentReadings[recentReadings.count - 2]
        let age = now.timeIntervalSince(last.at)
        guard age >= 0, age <= Self.maximumReadingAge else { return nil }
        let minutes = last.at.timeIntervalSince(previous.at) / 60
        guard minutes > 0, minutes <= 5 else { return nil }
        return (last.mgdl - previous.mgdl) / Float(minutes)
    }

    // MARK: - Helpers

    /// Whether a history transfer is in flight. While true the publish gate is
    /// closed: no replayed reading reaches the delegate.
    public var isReplayingHistory: Bool {
        withLock { historyReplay != nil }
    }

    /// The connection state the UI reads to explain what it is waiting for.
    /// It is the session's own status, not the published highlight: a string
    /// message cannot be switched on.
    public var connectionStatus: SibionicsSessionStatus {
        withLock { session.status }
    }

    /// Whether a stored cursor has no journal behind it, which is what a
    /// migration from the previous driver leaves: the cursor survives but the
    /// vendor pipeline state cannot be restored. Onboarding shows the
    /// calibration-drop notice once and starts ``startUpgradeReplay()``.
    public var needsUpgradeReplay: Bool {
        withLock {
            historyReplay == nil
                && (state.lastIndex ?? 0) > 0
                && journal.samples.isEmpty
        }
    }

    /// Whether this sensor was migrated from the previous TrioSensorKit driver
    /// and the calibration-drop notice has not been acknowledged for this
    /// session. The notice is independent of the replay: it remains pending
    /// when the replay starts or finishes automatically.
    public var needsUpgradeNotice: Bool {
        withLock { needsUpgradeNoticeLocked }
    }

    private var needsUpgradeNoticeLocked: Bool {
        state.migratedFromLegacy == true
            && state.legacyNoticeAcknowledgedEpoch != sessionEpochLocked()
    }

    /// Record that the user saw the calibration-drop notice. The highlight
    /// clears; it is not tied to clearing or rebuilding the journal.
    public func acknowledgeUpgradeNotice() {
        lock.lock()
        guard needsUpgradeNoticeLocked else {
            lock.unlock()
            return
        }
        let epoch = sessionEpochLocked()
        mutate { $0.legacyNoticeAcknowledgedEpoch = epoch }
        lock.unlock()
        notifyStatus()
    }

    /// Progress through the active replay, in `0...1`, or `nil` when no replay
    /// is running. The UI shows this instead of a reading (R58).
    public var historyReplayProgress: Double? {
        withLock {
            guard let replay = historyReplay else { return nil }
            let total = journal.samples.count
            guard total > 0 else { return 0 }
            return min(max(Double(replay.replayedCount) / Double(total), 0), 1)
        }
    }

    /// Whether the active replay covers a gapless series from its first minute
    /// and has fed all of it.
    var isHistoryReplayContiguous: Bool {
        withLock { historyReplay?.isContiguous ?? false }
    }

    /// The number of records in the sensor's journal, for tests and diagnostics.
    var journalSampleCount: Int {
        journal.samples.count
    }

    /// Whether pre-reset notifications are being discarded until the link drops.
    var isPostResetGuardActive: Bool {
        withLock { discardUntilDisconnect }
    }

    /// The publication gate (R53): non-finite and out-of-range values never
    /// leave the manager.
    static func publishableGlucose(_ value: Float?) -> Float? {
        guard let value,
              value.isFinite,
              value >= minimumGlucoseMgdl,
              value <= maximumGlucoseMgdl
        else { return nil }
        return value
    }

    /// The sample identity LoopKit and HealthKit de-duplicate on.
    ///
    /// A sensor restart resets its index to 1, so the index alone would make the
    /// new session collide with records the previous session already wrote. The
    /// epoch is the tracked session start's whole-second timestamp: it changes
    /// on every restart and is persisted with the session, so a relaunch of the
    /// same session keeps the same identifiers.
    func syncIdentifier(index: Int) -> String {
        withLock { syncIdentifierLocked(index: index) }
    }

    private func syncIdentifierLocked(index: Int) -> String {
        "sibionics-\(sampleIdentifierPrefix)-\(sessionEpochLocked())-\(index)"
    }

    /// The tracked session's whole-second start, or `"unknown"` before any
    /// start is known. Used as the sync epoch and as the key that scopes the
    /// calibration-drop acknowledgement to one session.
    private func sessionEpochLocked() -> String {
        let start = session.sessionStart ?? state.sessionStart
        return start.map { String(Int($0.timeIntervalSince1970.rounded())) } ?? "unknown"
    }

    private func withLock<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    private static func journalDirectory(_ provided: URL?) -> URL {
        if let provided { return provided }
        let base = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("HiroSibionicsKit", isDirectory: true)
    }
}
