#if canImport(SibionicsCore)
import SibionicsCore
#endif
import Foundation

/// The connection half of the transport: a pure function of
/// `(event, clock) -> actions`.
///
/// The caller owns CoreBluetooth, scanning, connecting and any scheduling. This
/// type only decides what to do next and when a timeout has expired. It starts
/// no timers: every window is a `SibionicsSessionDeadline` the caller reads,
/// waits for on its own clock, and hands back through `tick()`.
///
/// It never decodes a glucose page. Notifications are classified only as far as
/// the handshake (`authRequired`, `handshake`, `echo`, `data(family)`); decoded
/// readings are handed back by the caller through `handleReadings`.
///
/// Sequencing ported from `SibionicsBleManager.kt`: probe, authenticate,
/// activate, time sync, data request, stream, restart-driven history. The
/// Android GATT plumbing, notification dispatcher and UI signals are not.
public final class SibionicsConnectionSession {
    public let identity: SibionicsIdentity
    private let now: () -> Date

    /// Last published state. `.wrongVariant` and `.addressUnavailable` are
    /// terminal until `reset()`.
    public private(set) var status: SibionicsSessionStatus = .idle

    /// The next index to request from the sensor (the cursor after the last
    /// accepted reading).
    public private(set) var lastIndex: Int = 0

    /// Armed windows, earliest first. More than one can be in flight: an
    /// accepted auth arms both the step timeout and the longer no-stream
    /// evidence window, and both must be observable.
    public private(set) var deadlines: [SibionicsSessionDeadline] = []

    /// The earliest armed window, if any.
    public var deadline: SibionicsSessionDeadline? { deadlines.first }

    /// The next instant `tick()` has work, if any.
    public var nextDeadline: Date? { deadline?.date }

    /// Delay the caller should wait before the next connect attempt. Non-nil
    /// only after a disconnect, and nil for terminal states.
    public private(set) var reconnectDelay: TimeInterval?

    /// The address last reported by GATT, kept for the next packet and cleared
    /// when it is unusable.
    public private(set) var resolvedAddress: [UInt8]?

    /// The protocol family this sensor speaks. Seeded from persisted state by
    /// Task 17, then confirmed by traffic. Never revised by the AA55 framing
    /// alone, and never used to change the setup-time variant.
    public private(set) var protocolMode: SibionicsProtocolMode

    /// Explicit one-shot onboarding intent. Never inferred from absent App state,
    /// never restored, and never re-armed by reconnect/reset().
    private var activationRequested: Bool
    private var terminal = false
    private var centralOn = true
    private var servicesReady = false
    private var protocolStarted = false
    private var keyGroups: [SibionicsVariant]
    private var keyGroupIndex = 0
    private var rotateKeyOnNextConnection = false
    private var backoff = SibionicsReconnectBackoff()
    /// The tracked session start, adopted by the manager for lifetime and
    /// warm-up arithmetic. A reading-derived start is the sensor's own.
    public private(set) var sessionStart: Date?
    /// Whether ``sessionStart`` came from sensor samples. A confirmed restart
    /// whose sample has no usable event time falls back to the caller's clock;
    /// that value is not a sensor start and must not be treated as one.
    public private(set) var sessionStartVerified = false
    private var lastSeen: Date?
    private var restoringHistory = false
    private var requestedData = false
    private var authAccepted = false
    private var awaitingAuthAccept = false
    private var noDataAuthAccepts = 0
    private var pendingDisconnect = false

    /// Three accepted-auth connections that never delivered a data frame are the
    /// wrong-variant evidence when the sensor drops the link before the 30 s
    /// window can expire (Kotlin's wrong key drops about 30 s after the ACK).
    private static let maximumAuthAcceptsWithoutData = 3

    /// - Parameters:
    ///   - protocolMode: the mode restored from the caller's state. A seeded
    ///     `.chinese` sensor skips the five-second probe and asks for data
    ///     straight away.
    ///   - sessionStart: the tracked session start restored from the caller's
    ///     state, so restart detection does not have to re-learn it.
    public init(
        identity: SibionicsIdentity,
        protocolMode: SibionicsProtocolMode = .unknown,
        sessionStart: Date? = nil,
        activateNewSensor: Bool = false,
        now: @escaping () -> Date
    ) {
        self.identity = identity
        self.protocolMode = protocolMode
        self.sessionStart = sessionStart
        self.activationRequested = activateNewSensor
        self.now = now
        self.keyGroups = Self.keyGroups(for: identity.variant)
    }

    /// Re-seed the cursor after the caller restores persisted state.
    public func setLastIndex(_ index: Int) {
        lastIndex = max(index, 0)
        if lastIndex > 0 { activationRequested = false }
    }

    /// Enter a caller-driven history restore, as the upgrade path and a
    /// journal-gap backfill need.
    ///
    /// A restart already enters this state from ``handleReadings(_:live:)``;
    /// this entry point exists for a transfer the caller starts itself. It
    /// publishes `.restoringHistory`, arms the bounded restore window and keeps
    /// the visible status there until the caller calls
    /// ``finishHistoryRestore()`` or a live reading arrives.
    /// - Parameter armDeadline: false while the link is not up yet. The caller
    ///   arms the window from `handleConnected` instead, so a slow connect is
    ///   not reported as a history timeout.
    public func beginHistoryRestore(armDeadline: Bool = true) -> [SibionicsSessionAction] {
        guard !terminal else { return [] }
        if restoringHistory {
            if armDeadline {
                arm(.restoreHistory, after: SibionicsSessionTiming.restoreHistoryWindow)
            }
            return []
        }
        restoringHistory = true
        if armDeadline {
            arm(.restoreHistory, after: SibionicsSessionTiming.restoreHistoryWindow)
        }
        return transition(.restoringHistory).map { [$0] } ?? []
    }

    /// Leave a caller-driven history restore after the series became
    /// contiguous. Nothing is published by the session itself.
    public func finishHistoryRestore() -> [SibionicsSessionAction] {
        guard restoringHistory else { return [] }
        restoringHistory = false
        clear(.restoreHistory)
        return transition(.streaming).map { [$0] } ?? []
    }

    /// Replace a clock-filled start with one the sensor's own samples prove.
    ///
    /// A restart whose page carries no event time falls back to the caller's
    /// clock. That start is only an age estimate; once replay pages carry real
    /// event times for the same session, the sensor-derived start is the one
    /// lifetime and sample identity must use. Callers must not refine a start
    /// that is already verified.
    public func adoptVerifiedSessionStart(_ start: Date) {
        guard !terminal else { return }
        sessionStart = start
        sessionStartVerified = true
        activationRequested = false
    }

    /// Leave a terminal or failed state after the caller handled it. Keeps the
    /// cursor, session identity and protocol mode; clears per-connection and
    /// backoff state.
    public func reset() {
        terminal = false
        status = .idle
        deadlines = []
        reconnectDelay = nil
        servicesReady = false
        protocolStarted = false
        keyGroupIndex = 0
        rotateKeyOnNextConnection = false
        backoff.reset()
        resolvedAddress = nil
        restoringHistory = false
        requestedData = false
        authAccepted = false
        awaitingAuthAccept = false
        noDataAuthAccepts = 0
        pendingDisconnect = false
    }

    // MARK: - Events

    public func handle(_ event: SibionicsTransportEvent) -> [SibionicsSessionAction] {
        guard identity.variant.isSupportedByHiro else {
            terminal = true
            return transition(.wrongVariant).map { [$0, .disconnect] } ?? []
        }
        switch event {
        case let .centralStateChanged(on):
            return handleCentralState(on)
        case .connected:
            return handleConnected()
        case .disconnected:
            return handleDisconnected()
        case .servicesResolved:
            return handleServicesResolved()
        case let .addressResolved(bytes):
            return handleAddressResolved(bytes)
        case let .notification(tag, data):
            return handleNotification(tag: tag, data: data)
        case .writeCompleted:
            return []
        }
    }

    /// Feed decoded readings back. `live` marks the current reading, as opposed
    /// to a historical page. This is where restart detection and the cursor
    /// live; the session never calls the decoder itself.
    public func handleReadings(
        _ readings: [SibionicsReading],
        live: Bool
    ) -> [SibionicsSessionAction] {
        guard !terminal, !readings.isEmpty else { return [] }
        guard status == .syncing || status == .streaming || status == .restoringHistory else {
            return []
        }

        clear(.noStream)
        clear(.handshakeStep)
        activationRequested = false
        backoff.reset()
        noDataAuthAccepts = 0

        // A replay is already under way: any live index below the old cursor is
        // the restarted session, not new evidence. Asking for history again
        // would restart the transfer the caller is already serving.
        if restoringHistory {
            updateLastSeen(readings)
            advanceCursor(readings)
            guard live else {
                arm(.restoreHistory, after: SibionicsSessionTiming.restoreHistoryWindow)
                return []
            }
            restoringHistory = false
            clear(.restoreHistory)
            return transition(.streaming).map { [$0] } ?? []
        }

        let samples = readings.map {
            SibionicsSessionPolicy.Sample(
                index: $0.index,
                eventTime: $0.eventTime,
                live: live
            )
        }

        if let newStart = SibionicsSessionPolicy.restartedSessionStart(
            samples: samples,
            knownStart: sessionStart,
            lastSeen: lastSeen,
            previousNextIndex: lastIndex,
            isRehydrating: restoringHistory,
            now: now()
        ) {
            sessionStart = newStart
            sessionStartVerified = Self.isSensorDerived(start: newStart, readings: readings)
            lastIndex = 0
            restoringHistory = true
            updateLastSeen(readings)
            arm(.restoreHistory, after: SibionicsSessionTiming.restoreHistoryWindow)
            var actions: [SibionicsSessionAction] = [.requestHistory(from: 0)]
            if let published = transition(.restoringHistory) {
                actions.append(published)
            }
            return actions
        }

        if sessionStart == nil, let first = readings.min(by: { $0.index < $1.index }) {
            sessionStart = SibionicsSessionPolicy.impliedStart(
                index: first.index,
                eventTime: first.eventTime
            )
            sessionStartVerified = first.eventTime.timeIntervalSince1970 > 0
        }
        updateLastSeen(readings)
        advanceCursor(readings)
        return transition(.streaming).map { [$0] } ?? []
    }

    /// Evaluate armed windows against the injected clock. Call when
    /// `nextDeadline` has passed (or periodically); returns no actions while
    /// every window is still in the future.
    public func tick() -> [SibionicsSessionAction] {
        let current = now()
        var expired = deadlines.filter { $0.date <= current }
        guard !expired.isEmpty else { return [] }

        // A restore is not a variant failure. Reconnecting in the middle of a
        // replay arms the normal auth windows, and the no-stream evidence must
        // not turn an unfinished transfer into a terminal verdict.
        if restoringHistory {
            clear(.noStream)
            expired.removeAll { $0.kind == .noStream }
            guard !expired.isEmpty else { return [] }
        }

        // The no-stream evidence outranks every step window: a late tick must
        // not turn a wrong variant into one more auth retry.
        if expired.contains(where: { $0.kind == .noStream }) {
            deadlines = []
            return declareWrongVariant()
        }
        if expired.contains(where: { $0.kind == .restoreHistory }) {
            deadlines = []
            restoringHistory = false
            return failConnection(.historyTimeout)
        }

        let next = expired.min { $0.date < $1.date }!
        clear(next.kind)

        switch next.kind {
        case .setup:
            return failConnection(.setupTimeout)
        case .chineseProbe:
            protocolMode = .v120
            keyGroupIndex = 0
            guard let address = resolvedAddress else { return addressUnavailable() }
            return beginAuthentication(address: address)
        case .authentication:
            return rotateKeyGroup()
        case .handshakeStep:
            guard let address = resolvedAddress else { return addressUnavailable() }
            requestedData = false
            authAccepted = false
            return beginAuthentication(address: address)
        case .dataRequest:
            return requestChinesePage()
        case .v120DataPoll:
            return requestV120Page()
        case .reconnect:
            return []
        case .noStream, .restoreHistory:
            return []
        }
    }

    // MARK: - Link lifecycle

    private func handleCentralState(_ on: Bool) -> [SibionicsSessionAction] {
        centralOn = on
        guard on else {
            deadlines = []
            reconnectDelay = nil
            pendingDisconnect = false
            requestedData = false
            authAccepted = false
            awaitingAuthAccept = false
            servicesReady = false
            protocolStarted = false
            noDataAuthAccepts = 0
            // A history replay survives the radio going off: the caller still
            // has the gate closed, and dropping the visible state here would
            // let the next page publish as if the series were complete.
            guard !terminal else { return [] }
            if restoringHistory {
                guard status != .restoringHistory else { return [] }
                status = .restoringHistory
                return [.publishStatus(.restoringHistory)]
            }
            guard status != .idle else { return [] }
            status = .idle
            return [.publishStatus(.idle)]
        }
        guard !terminal else { return [] }
        return transition(.scanning).map { [$0] } ?? []
    }

    private func handleConnected() -> [SibionicsSessionAction] {
        guard !terminal else { return [] }
        deadlines = []
        reconnectDelay = nil
        pendingDisconnect = false
        servicesReady = false
        protocolStarted = false
        requestedData = false
        authAccepted = false
        awaitingAuthAccept = false
        if !rotateKeyOnNextConnection {
            keyGroupIndex = 0
        }
        // A replay keeps its own status until the first live reading: the link
        // dropping in the middle of a history transfer is not the end of it.
        guard !restoringHistory else {
            arm(.restoreHistory, after: SibionicsSessionTiming.restoreHistoryWindow)
            return []
        }
        status = .connecting
        return [.publishStatus(.connecting)]
    }

    private func handleServicesResolved() -> [SibionicsSessionAction] {
        guard !terminal, !servicesReady else { return [] }
        servicesReady = true

        let actions: [SibionicsSessionAction] = [
            .resolveAddress,
            .enableNotify(SibionicsTransportCharacteristic.notifyFF31),
        ]
        arm(.setup, after: SibionicsSessionTiming.gattSetupWindow)

        // The address is resolved and validated on every connection, so a
        // cached value can never hide a short or zero address (R39). The
        // protocol starts from `.addressResolved`.
        return actions
    }

    private func handleAddressResolved(_ bytes: [UInt8]) -> [SibionicsSessionAction] {
        guard !terminal else { return [] }
        guard isUsableAddress(bytes) else { return addressUnavailable() }
        resolvedAddress = bytes

        guard servicesReady, !protocolStarted else { return [] }
        return startProtocol(address: bytes)
    }

    private func handleDisconnected() -> [SibionicsSessionAction] {
        guard !terminal else {
            reconnectDelay = nil
            return []
        }

        // `failConnection`, `addressUnavailable` and `declareWrongVariant` already
        // asked for this disconnect. The status, the reconnect delay and the
        // armed reconnect window are the ones they published; consuming a second
        // backoff step here doubled the first retry and erased `.failed`.
        if pendingDisconnect {
            pendingDisconnect = false
            return []
        }

        // `.failed` survives until `.connected`; a duplicate delegate callback
        // must not overwrite it or consume another backoff step.
        if case .failed = status {
            return []
        }

        guard centralOn else {
            deadlines = []
            reconnectDelay = nil
            servicesReady = false
            protocolStarted = false
            requestedData = false
            authAccepted = false
            awaitingAuthAccept = false
            // The radio went off mid-replay. Keep the restore marker and the
            // visible state so the caller's gate and the UI stay consistent.
            status = restoringHistory ? .restoringHistory : .idle
            return []
        }

        let acceptedWithoutData = isArmed(.noStream)
        deadlines = []
        servicesReady = false
        protocolStarted = false
        requestedData = false
        authAccepted = false
        awaitingAuthAccept = false

        if acceptedWithoutData && !restoringHistory && !activationRequested {
            noDataAuthAccepts += 1
            if noDataAuthAccepts >= Self.maximumAuthAcceptsWithoutData {
                return declareWrongVariant(disconnect: false)
            }
            advanceKeyGroup()
            rotateKeyOnNextConnection = true
        } else {
            keyGroupIndex = 0
            rotateKeyOnNextConnection = false
        }

        // A failed link is not a success: the backoff only resets once data
        // arrives. Backlog transfers reconnect quickly by nature; the caller
        // may shorten this delay for its own transfer bookkeeping.
        let delay = backoff.nextDelay()
        reconnectDelay = delay
        arm(.reconnect, after: delay)

        guard !restoringHistory else { return [] }
        status = .connecting
        return [.publishStatus(.connecting)]
    }

    // MARK: - Protocol

    private func startProtocol(address: [UInt8]) -> [SibionicsSessionAction] {
        protocolStarted = true
        clear(.setup)

        switch protocolMode {
        case .chinese:
            var actions = publishRequestChinesePage(
                address: address,
                wait: SibionicsSessionTiming.chineseDataWindow
            )
            if let published = transition(.syncing) {
                actions.append(published)
            }
            return actions
        case .v120:
            if !rotateKeyOnNextConnection {
                keyGroupIndex = 0
            }
            return beginAuthentication(address: address)
        case .unknown:
            guard identity.variant.prefersChineseProbe else {
                keyGroupIndex = 0
                return beginAuthentication(address: address)
            }
            var actions: [SibionicsSessionAction] = [
                .write(
                    SibionicsTransportCharacteristic.writeFF32,
                    Data(SibionicsHandshake.chineseDataRequest(lastIndex: lastIndex, address: address))
                ),
            ]
            if let published = transition(.syncing) {
                actions.append(published)
            }
            arm(.chineseProbe, after: SibionicsSessionTiming.chineseProbeWindow)
            return actions
        }
    }

    private func beginAuthentication(address: [UInt8]) -> [SibionicsSessionAction] {
        clear(.authentication)
        clear(.handshakeStep)
        clear(.chineseProbe)
        clear(.dataRequest)
        authAccepted = false
        awaitingAuthAccept = true
        requestedData = false
        rotateKeyOnNextConnection = false

        let variant = keyGroups[min(keyGroupIndex, keyGroups.count - 1)]
        let packet = SibionicsHandshake.auth(
            address: address,
            sessionKey: SibionicsKeys.key(for: variant)
        )

        var actions: [SibionicsSessionAction] = [
            .write(SibionicsTransportCharacteristic.writeFF32, Data(packet)),
        ]
        if let published = transition(.authenticating) {
            actions.append(published)
        }
        arm(.authentication, after: SibionicsSessionTiming.authenticationWindow)
        return actions
    }

    private func rotateKeyGroup() -> [SibionicsSessionAction] {
        keyGroupIndex += 1
        guard keyGroupIndex < keyGroups.count else {
            keyGroupIndex = 0
            return failConnection(.authenticationFailed)
        }
        guard let address = resolvedAddress else { return addressUnavailable() }
        return beginAuthentication(address: address)
    }

    private func advanceKeyGroup() {
        keyGroupIndex = (keyGroupIndex + 1) % keyGroups.count
    }

    private func handleNotification(tag: UInt8, data: Data) -> [SibionicsSessionAction] {
        guard !terminal, tag == SibionicsTransportCharacteristic.notifyFF31 else { return [] }

        switch SibionicsIncomingFrames.classify([UInt8](data)) {
        case .authRequired:
            guard status == .syncing || status == .authenticating else { return [] }
            guard let address = resolvedAddress else { return addressUnavailable() }
            protocolMode = .v120
            keyGroupIndex = 0
            return beginAuthentication(address: address)

        case .echo:
            guard status == .syncing, !authAccepted else { return [] }
            protocolMode = .chinese
            clear(.chineseProbe)
            arm(.dataRequest, after: SibionicsSessionTiming.chineseDataWindow)
            return []

        case let .handshake(opcode):
            return handleHandshake(opcode)

        case let .data(family):
            return handleDataFrame(family)

        case .unrecognized:
            return []
        }
    }

    private func handleHandshake(_ opcode: UInt8) -> [SibionicsSessionAction] {
        switch opcode {
        case 0x01:
            guard awaitingAuthAccept else { return [] }
            awaitingAuthAccept = false
            protocolMode = .v120
            authAccepted = true
            requestedData = false
            clear(.authentication)
            clear(.handshakeStep)
            clear(.chineseProbe)
            arm(.handshakeStep, after: SibionicsSessionTiming.handshakeStepWindow)
            if !isArmed(.noStream) {
                arm(.noStream, after: SibionicsSessionTiming.noStreamWindow)
            }

            // A reconnect to a tracked wear must not write another activation.
            // Keep `activationRequested` armed until the sensor confirms activation
            // (`0x07`, `0x03`, `0x08`, or a valid glucose frame) so a mid-flight BLE
            // drop doesn't silently downgrade a new sensor to timeSync forever.
            let shouldActivate = activationRequested && lastIndex == 0 && sessionStart == nil
            let packet = shouldActivate
                ? SibionicsHandshake.activation(unixSeconds: unixSeconds())
                : SibionicsHandshake.timeSync(unixSeconds: unixSeconds())
            var actions: [SibionicsSessionAction] = [
                .write(SibionicsTransportCharacteristic.writeFF32, Data(packet)),
            ]
            if let published = transition(.syncing) {
                actions.append(published)
            }
            return actions

        case 0x07:
            guard authAccepted, status != .streaming else { return [] }
            activationRequested = false
            arm(.handshakeStep, after: SibionicsSessionTiming.handshakeStepWindow)
            let packet = SibionicsHandshake.timeSync(unixSeconds: unixSeconds())
            return [.write(SibionicsTransportCharacteristic.writeFF32, Data(packet))]

        case 0x03:
            // `authAccepted` rather than the visible status: a reconnect during a
            // history replay keeps `.restoringHistory` visible while the V120
            // handshake still runs underneath.
            guard authAccepted, status != .streaming else { return [] }
            activationRequested = false
            // The sensor repeats DATA_REQUESTED when our write never arrived;
            // answering every repeat is the 51-requests-in-3.7 s storm.
            guard !requestedData else { return [] }
            requestedData = true
            arm(.handshakeStep, after: SibionicsSessionTiming.handshakeStepWindow)
            let packet = SibionicsHandshake.dataRequest(lastIndex: lastIndex)
            return [.write(SibionicsTransportCharacteristic.writeFF32, Data(packet))]

        case 0x08:
            guard authAccepted, status != .streaming else { return [] }
            activationRequested = false
            clear(.handshakeStep)
            return transition(.streaming).map { [$0] } ?? []

        default:
            return []
        }
    }

    private func handleDataFrame(_ family: SibionicsFrameFamily) -> [SibionicsSessionAction] {
        guard status == .syncing || status == .authenticating
            || status == .streaming || status == .restoringHistory
        else { return [] }

        switch family {
        case .chinese:
            // A page can answer the probe before any echo does. It is stronger
            // evidence than the probe timeout, which must not fire mid-stream.
            protocolMode = .chinese
            clear(.chineseProbe)
            clear(.dataRequest)
            arm(.dataRequest, after: SibionicsSessionTiming.chinesePollInterval)
        case .v120:
            protocolMode = .v120
            armV120Poll()
        }

        clear(.noStream)
        clear(.handshakeStep)
        activationRequested = false
        backoff.reset()
        noDataAuthAccepts = 0

        if restoringHistory {
            arm(.restoreHistory, after: SibionicsSessionTiming.restoreHistoryWindow)
            return []
        }
        return transition(.streaming).map { [$0] } ?? []
    }

    private func requestChinesePage() -> [SibionicsSessionAction] {
        guard let address = resolvedAddress, protocolMode == .chinese else { return [] }
        let wait = status == .streaming
            ? SibionicsSessionTiming.chinesePollInterval
            : SibionicsSessionTiming.chineseDataWindow
        return publishRequestChinesePage(address: address, wait: wait)
    }

    /// One poll at a time: `arm` replaces an armed kind, so the deadline itself
    /// is the outstanding-request guard. Only the V120 sensor is polled here;
    /// the Chinese path keeps its own `.dataRequest` cadence.
    private func armV120Poll() {
        guard protocolMode == .v120 else { return }
        arm(.v120DataPoll, after: SibionicsSessionTiming.v120PollInterval)
    }

    /// The sensor serves one page per request and never pushes unprompted. The
    /// poll asks for the next page and re-arms itself so a quiet stream keeps
    /// producing minutes; a page also re-arms it, and duplicate indices are
    /// dropped by the caller.
    private func requestV120Page() -> [SibionicsSessionAction] {
        guard status == .streaming, protocolMode == .v120 else { return [] }
        armV120Poll()
        let packet = SibionicsHandshake.dataRequest(lastIndex: lastIndex)
        return [.write(SibionicsTransportCharacteristic.writeFF32, Data(packet))]
    }

    private func publishRequestChinesePage(
        address: [UInt8],
        wait: TimeInterval
    ) -> [SibionicsSessionAction] {
        let packet = SibionicsHandshake.chineseDataRequest(lastIndex: lastIndex, address: address)
        arm(.dataRequest, after: wait)
        return [.write(SibionicsTransportCharacteristic.writeFF32, Data(packet))]
    }

    // MARK: - Terminal and failure states

    private func addressUnavailable() -> [SibionicsSessionAction] {
        deadlines = []
        reconnectDelay = nil
        terminal = true
        protocolStarted = false
        resolvedAddress = nil
        restoringHistory = false
        authAccepted = false
        awaitingAuthAccept = false
        status = .addressUnavailable
        return [.publishStatus(.addressUnavailable), .disconnect]
    }

    private func declareWrongVariant(disconnect: Bool = true) -> [SibionicsSessionAction] {
        deadlines = []
        reconnectDelay = nil
        terminal = true
        restoringHistory = false
        status = .wrongVariant
        return disconnect
            ? [.publishStatus(.wrongVariant), .disconnect]
            : [.publishStatus(.wrongVariant)]
    }

    private func failConnection(_ failure: SibionicsFailure) -> [SibionicsSessionAction] {
        let delay = backoff.nextDelay()
        reconnectDelay = delay
        deadlines = []
        pendingDisconnect = true
        restoringHistory = false
        requestedData = false
        authAccepted = false
        awaitingAuthAccept = false
        arm(.reconnect, after: delay)
        status = .failed(failure)
        SibionicsLogger.error("connection failed: \(failure.diagnosticDescription)")
        return [.publishStatus(.failed(failure)), .disconnect]
    }

    // MARK: - Helpers

    private func isUsableAddress(_ bytes: [UInt8]) -> Bool {
        bytes.count == 6 && bytes.contains { $0 != 0 }
    }

    private func unixSeconds() -> UInt32 {
        UInt32(clamping: Int(now().timeIntervalSince1970))
    }

    private func arm(_ kind: SibionicsSessionDeadline.Kind, after interval: TimeInterval) {
        deadlines.removeAll { $0.kind == kind }
        deadlines.append(
            SibionicsSessionDeadline(kind: kind, date: now().addingTimeInterval(interval))
        )
        deadlines.sort { $0.date < $1.date }
    }

    private func clear(_ kind: SibionicsSessionDeadline.Kind) {
        deadlines.removeAll { $0.kind == kind }
    }

    private func isArmed(_ kind: SibionicsSessionDeadline.Kind) -> Bool {
        deadlines.contains { $0.kind == kind }
    }

    private func advanceCursor(_ readings: [SibionicsReading]) {
        guard let maximum = readings.map(\.index).max(), maximum >= 0 else { return }
        lastIndex = max(lastIndex, maximum + 1)
    }

    /// Whether a start the policy returned can be reproduced from a reading's
    /// own event time. `restartedSessionStart` substitutes the caller's clock
    /// for a confirmed restart whose event time is zero or negative; that
    /// substitute is not a sensor start.
    private static func isSensorDerived(
        start: Date,
        readings: [SibionicsReading]
    ) -> Bool {
        readings.contains { reading in
            reading.eventTime.timeIntervalSince1970 > 0
                && SibionicsSessionPolicy.impliedStart(
                    index: reading.index,
                    eventTime: reading.eventTime
                ) == start
        }
    }

    private func updateLastSeen(_ readings: [SibionicsReading]) {
        guard let latest = readings.map(\.eventTime).max() else { return }
        lastSeen = max(lastSeen ?? .distantPast, latest)
    }

    @discardableResult
    private func transition(
        _ newStatus: SibionicsSessionStatus
    ) -> SibionicsSessionAction? {
        // While a replay is in flight the visible status is `.restoringHistory`
        // until a live reading arrives. Step states still change internally, but
        // publishing them would tell the caller the replay ended.
        if restoringHistory, newStatus != .restoringHistory, !isTerminalStatus(newStatus) {
            return nil
        }
        guard status != newStatus else { return nil }
        status = newStatus
        if newStatus == .streaming {
            armV120Poll()
        }
        return .publishStatus(newStatus)
    }

    private func isTerminalStatus(_ value: SibionicsSessionStatus) -> Bool {
        switch value {
        case .idle, .wrongVariant, .addressUnavailable, .failed:
            return true
        default:
            return false
        }
    }

    /// The locked variant leads; the remaining groups are tried only when its
    /// auth gets no answer or an accepted auth never streams. The list is frozen
    /// for the life of the session so rotating indices stay valid.
    private static func keyGroups(for locked: SibionicsVariant) -> [SibionicsVariant] {
        var seen = Set<String>()
        return ([locked] + SibionicsVariantLock.defaultKeyOrder).filter { variant in
            let identity = variant.appID + "|" + variant.registrationKeyHex
            return seen.insert(identity).inserted
        }
    }
}
