//
//  OttaiPairingService.swift
//  OttaiKit
//
//  Copyright (c) 2026 Nightscout Foundation.
//  Licensed under the MIT License. See LICENSE in the project root.
//

import CoreBluetooth
import Foundation

public final class OttaiPairingService {
    public enum Stage: Sendable, Equatable {
        case discoveringSensor
        case sensorFound(mac: String)
        case bleSearching
        case bleConnecting
        case handshaking
        case resolvingCalibration
        case binding
        case activating
    }

    public enum Failure: Error, CustomStringConvertible {
        case noKeyGroup
        case bleNoSensorDiscovered
        /// The sensor may be in a firmware-idle power state (no interaction for ~2h
        /// drops the BLE radio). The real kit should throw this once it can
        /// tell "no advertisement seen, possibly dormant" apart from a generic scan
        /// timeout.
        case sensorDormantNeedsNFC
        /// The BLE link dropped after a successful connect (mid-auth or mid-GATT),
        /// as opposed to never finding/connecting the sensor at all. A much stronger
        /// "it's right here" signal than a scan/connect miss, so callers (e.g.
        /// `scheduleReconnect`) retry this near-continuously instead of backing off.
        case droppedAfterConnect(String)
        /// The sensor's firmware produces readings OttaiKit can't decode. Raised
        /// before any activation write, so the sensor is left untouched.
        case unsupportedFirmware(String)
        /// The sensor is activated but its own coefficients/keys couldn't be
        /// fetched yet. Pairing resumes from the bind on the next attempt.
        case awaitingSensorRecord(String)
        /// The post-bind coefficients disagree with the ones the server gave
        /// before activation. Refused rather than guessing which set is real.
        case calibrationMismatch
        /// The account session was revoked server-side by a login elsewhere. Not
        /// retryable and not silently re-loginable; the user must sign in again.
        case accountLoggedOutElsewhere
        /// The server permanently refused this MAC (ended, already activated, or
        /// past shelf life). Retrying it can never succeed; callers should stop
        /// offering this sensor for pairing.
        case pairingRefused(code: String)
        case underlying(String)

        public var description: String {
            switch self {
            case .noKeyGroup:
                return String(localized: "Missing the sensor key group. Please try again.", bundle: .ottaiKit)
            case .bleNoSensorDiscovered:
                return String(localized: "Couldn't find the sensor over Bluetooth. Make sure it's active and nearby.", bundle: .ottaiKit)
            case .sensorDormantNeedsNFC:
                return String(localized: "Sensor is out of range or not advertising. Keep it nearby; \(String(describing: Bundle.main.ottaiHostAppName)) will keep trying.", bundle: .ottaiKit)
            case .droppedAfterConnect:
                return String(localized: "Lost the connection, reconnecting…", bundle: .ottaiKit)
            case let .unsupportedFirmware(version):
                return String(localized: "This sensor's firmware (\(String(describing: version))) isn't supported yet. It hasn't been activated, so it can still be used with the official Ottai app.", bundle: .ottaiKit)
            case let .awaitingSensorRecord(detail):
                return String(localized: "The sensor is activated, but Ottai hasn't provided its calibration yet (\(String(describing: detail))). Try again; pairing will pick up where it left off.", bundle: .ottaiKit)
            case .calibrationMismatch:
                return String(localized: "Ottai returned two different calibrations for this sensor, so \(String(describing: Bundle.main.ottaiHostAppName)) won't use it. Please report this with your logs.", bundle: .ottaiKit)
            case .accountLoggedOutElsewhere:
                return String(localized: "Your Ottai account was signed in on another device, which ended this session. Sign in again to continue.", bundle: .ottaiKit)
            case let .pairingRefused(code):
                return OttaiServerCalibrationProvider.ServerError.describeBusiness(code: code)
            case let .underlying(m):
                return m
            }
        }
    }

    public struct AttachOutcome: Sendable {
        public let mac: String
        public let peripheralID: UUID
        public let monitor: OttaiSensorMonitor
        public let deviceInfo: DeviceInfo
        public let keyGroup: OttaiKeyGroup
        public let activatedAt: Date?
        public let methodBlob: String?
    }

    private let logger = OttaiLogger(category: "PairingService")

    private let sensorKit: OttaiBLE
    private let calibrationProvider: CalibrationProvider

    /// Account-backed binder and bound-sensor lookup. Required on the
    /// `activate` path (the bind is what hands out the sensor's keys), unused
    /// by `reconnect`.
    private let binder: OttaiServerDeviceBinder?
    private let boundSensorLookup: OttaiBoundSensorLookup?

    public init(
        sensorKit: OttaiBLE,
        calibrationProvider: CalibrationProvider,
        binder: OttaiServerDeviceBinder? = nil,
        boundSensorLookup: OttaiBoundSensorLookup? = nil
    ) {
        self.sensorKit = sensorKit
        self.calibrationProvider = calibrationProvider
        self.binder = binder
        self.boundSensorLookup = boundSensorLookup
    }

    /// Reconnect an already-persisted sensor: no server round-trip, the mac +
    /// keyGroup + device record all come from the persisted `OttaiSensorRecord`.
    public func reconnect(
        mac: String,
        keyGroup: OttaiKeyGroup,
        deviceInfo: DeviceInfo,
        expectedPeripheralID: UUID?,
        onStage: @Sendable @escaping (Stage) -> Void = { _ in }
    ) async throws -> AttachOutcome {
        let identity = OttaiSensorIdentity(mac: mac)
        let session = try await connect(
            identity: identity, keyGroup: keyGroup, expectedPeripheralID: expectedPeripheralID, onStage: onStage
        )
        return makeOutcome(mac: identity.mac, session: session, deviceInfo: deviceInfo, activatedAt: nil)
    }

    /// Activation (primary pairing path), following the official app:
    ///
    /// 1. `validateDeviceByMacV3` confirms the sensor may be started.
    /// 2. Over BLE, the server answers the sensor's auth challenge and supplies
    ///    the encrypted activation frames (`OttaiBLE.activateRemotely`).
    /// 3. `bindV3` registers the sensor; its response carries the sensor's own
    ///    coefficients and key group, with `getBindDevice`/`authInfo` as the
    ///    fallback source.
    /// 4. A fresh, locally authenticated connection starts streaming.
    ///
    /// The phone holds no key group until step 3, so a sensor activated but
    /// not yet bound can't be read at all. `onActivated` fires the moment the
    /// activate command lands so the manager can persist a pending-bind marker;
    /// `pendingBind` hands it back on the next attempt, which then skips
    /// straight to step 3 instead of trying to activate the sensor again.
    public func activate(
        preselectedIdentity: OttaiSensorIdentity? = nil,
        pendingBind: (@Sendable(String) -> OttaiPendingBind?)? = nil,
        onActivated: (@Sendable(OttaiPendingBind) -> Void)? = nil,
        onStage: @Sendable @escaping (Stage) -> Void = { _ in }
    ) async throws -> AttachOutcome {
        logger.info("pairing start app=\(OttaiDiagnostics.appVersionStamp) verbose=\(OttaiDiagnostics.verboseBLELogging)")
        var pairMAC: String?
        var pairSucceeded = false
        defer {
            if pairSucceeded {
                logger.info("pairing end result=success mac=\(OttaiRedact.mac(pairMAC))")
            } else {
                logger.error("pairing end result=failed mac=\(OttaiRedact.mac(pairMAC))")
            }
        }

        guard let binder else { throw Failure.underlying(String(localized: "Log in to Ottai first.", bundle: .ottaiKit)) }

        // A picker-selected identity skips BLE discovery.
        let identity = try await resolveIdentity(knownIdentity: preselectedIdentity, onStage: onStage)
        pairMAC = identity.mac

        let pending: OttaiPendingBind
        var expectedCoefficients: [Double]?
        var activationPeripheralID: UUID?
        if let resumed = pendingBind?(identity.mac) {
            logger.info("resuming pairing for \(OttaiRedact.mac(identity.mac)): sensor already activated, going straight to the bind")
            pending = resumed
        } else {
            onStage(.resolvingCalibration)
            let validation: OttaiSensorValidation
            do {
                validation = try await calibrationProvider.validate(mac: identity.mac)
            } catch let error as OttaiEnvelopedClient.TransportError where error.isAccountLoggedInElsewhere {
                throw Failure.accountLoggedOutElsewhere
            } catch let error as OttaiServerCalibrationProvider.ServerError {
                if case let .business(code) = error, Self.isPermanentPairingRefusal(code) {
                    // Rescue path: if a prior lifetime-activation attempt already bound this
                    // sensor to the user's account before `cmdActivate` ran, hardware is still
                    // strictly unactivated (`cmd == 2`) and `boundSensorLookup` holds its keys.
                    if let bound = try? await boundSensorLookup?.boundSensor(),
                       bound.mac.uppercased() == identity.mac.uppercased(),
                       bound.keyGroup.raw.count == 96,
                       bound.deviceInfo.activeDuration > 0
                    {
                        logger.info("rescuing standard activation for bound unactivated sensor \(OttaiRedact.mac(identity.mac))")
                        onStage(.activating)
                        var activatedAt = Date()
                        let peripheralID = try await sensorKit.programLifetime(
                            identity: identity,
                            keyGroup: bound.keyGroup,
                            coefficients: bound.deviceInfo.coefficients,
                            requestedSeconds: UInt32(bound.deviceInfo.activeDuration),
                            activationMayHaveStarted: false,
                            expectedPeripheralID: nil,
                            beforeActivation: { activatedAt = Date() }
                        )
                        let session = try await connect(
                            identity: identity, keyGroup: bound.keyGroup,
                            expectedPeripheralID: peripheralID, onStage: onStage
                        )
                        pairSucceeded = true
                        return makeOutcome(
                            mac: identity.mac,
                            session: session,
                            deviceInfo: bound.deviceInfo,
                            activatedAt: activatedAt,
                            methodBlob: nil
                        )
                    }
                    throw Failure.pairingRefused(code: code)
                }
                throw Failure.underlying(String(localized: "Could not check this sensor with Ottai: \(String(describing: error.localizedDescription))", bundle: .ottaiKit))
            } catch {
                // Prefer the error's own description: `localizedDescription` on a Swift
                // error without LocalizedError is the generic "The operation couldn't
                // be completed.", which is all a user would see.
                let detail = (error as? CustomStringConvertible)?.description ?? error.localizedDescription
                throw Failure.underlying(String(localized: "Could not check this sensor with Ottai: \(String(describing: detail))", bundle: .ottaiKit))
            }
            expectedCoefficients = validation.coefficients

            onStage(.bleSearching)
            onStage(.handshaking)
            onStage(.activating)
            let provider = calibrationProvider
            var activateAttemptedAt: Date?
            var attempt = 0
            var outcome: OttaiBLE.RemoteActivationOutcome?
            while outcome == nil {
                attempt += 1
                do {
                    outcome = try await sensorKit.activateRemotely(identity: identity) { authDev, authFlag in
                        try await provider.authorizeActivation(mac: identity.mac, authDev: authDev, authFlag: authFlag)
                    }
                } catch {
                    if let transport = error as? OttaiEnvelopedClient.TransportError, transport.isAccountLoggedInElsewhere {
                        throw Failure.accountLoggedOutElsewhere
                    }
                    if case OttaiActivationSequence.ActivationError.interrupted(at: .activate, _) = error {
                        // The activate command may have landed; the cmd gate on the next attempt tells.
                        activateAttemptedAt = activateAttemptedAt ?? Date()
                    }
                    guard Self.isRetryableActivationFailure(error), attempt < Self.maxActivationAttempts else {
                        if let activateAttemptedAt {
                            onActivated?(OttaiPendingBind(
                                mac: identity.mac, deviceVersion: validation.deviceVersion, activatedAt: activateAttemptedAt
                            ))
                        }
                        if let failure = error as? Failure { throw failure }
                        throw Failure.underlying(String(localized: "Activation failed: \(String(describing: error.localizedDescription))", bundle: .ottaiKit))
                    }
                    logger.warning("activation attempt \(attempt) failed (\(error)); reconnecting for attempt \(attempt + 1)")
                    try await Task.sleep(nanoseconds: Self.activationRetryDelayNanos)
                }
            }
            guard let outcome else { throw Failure.underlying(String(localized: "Activation failed.", bundle: .ottaiKit)) }
            if !outcome.didActivate, activateAttemptedAt == nil {
                logger.warning("sensor was already activated before this attempt; binding with the current time as its start")
            }
            activationPeripheralID = outcome.peripheralID
            let deviceVersion = validation.deviceVersion.isEmpty
                ? Self.deviceVersion(fromFirmware: outcome.firmwareVersion)
                : validation.deviceVersion
            // Started on this attempt → now; already active after an interrupted
            // activate write on an earlier attempt → that write's time.
            let activatedAt = outcome.didActivate ? Date() : (activateAttemptedAt ?? Date())
            pending = OttaiPendingBind(mac: identity.mac, deviceVersion: deviceVersion, activatedAt: activatedAt)
            onActivated?(pending)
        }

        onStage(.binding)
        let (provisioning, methodBlob) = try await bindAndProvision(
            pending, binder: binder, expectedCoefficients: expectedCoefficients
        )

        let session = try await connect(
            identity: identity, keyGroup: provisioning.keyGroup,
            expectedPeripheralID: activationPeripheralID, onStage: onStage
        )

        pairSucceeded = true
        return makeOutcome(
            mac: identity.mac,
            session: session,
            deviceInfo: provisioning.deviceInfo,
            activatedAt: pending.activatedAt,
            methodBlob: methodBlob
        )
    }

    /// Explicit new-sensor path. The ordinary remote-frame activation above is
    /// unchanged. Pending credentials allow resume without validation/bind again.
    public func activateWithLifetime(
        preselectedIdentity: OttaiSensorIdentity?, extraDays: Int?,
        store: OttaiLifetimeActivationStore = OttaiLifetimeActivationStore(),
        onStage: @Sendable @escaping (Stage) -> Void = { _ in }
    ) async throws -> AttachOutcome {
        guard let binder else { throw Failure.underlying("Log in to Ottai first.") }
        let identity = try await resolveIdentity(knownIdentity: preselectedIdentity, onStage: onStage)
        var intent: OttaiLifetimeActivationIntent
        var knownPeripheralID: UUID?
        if let pending = try store.load() {
            guard pending.mac == identity.mac else {
                throw Failure.underlying("Resume the pending lifetime activation with the same sensor before selecting another sensor.")
            }
            intent = pending
        } else {
            guard let extraDays, extraDays > 0 else { throw OttaiActivationSequence.LifetimeError.invalidRequest }
            onStage(.resolvingCalibration)
            do {
                let validation = try await calibrationProvider.validate(mac: identity.mac)
                guard validation.mac.uppercased() == identity.mac.uppercased() else {
                    throw Failure.underlying("Ottai validated a different sensor. Activation stopped.")
                }
                intent = OttaiLifetimeActivationIntent(mac: identity.mac, deviceVersion: validation.deviceVersion, extraDays: extraDays)
                intent.expectedCoefficients = validation.coefficients
                try store.save(intent)
            } catch let error as OttaiServerCalibrationProvider.ServerError {
                if case let .business(code) = error, Self.isPermanentPairingRefusal(code),
                   let bound = try? await boundSensorLookup?.boundSensor(),
                   bound.mac.uppercased() == identity.mac.uppercased(),
                   bound.keyGroup.raw.count == 96
                {
                    // Rescue path: cloud already bound this sensor on an earlier attempt before
                    // hardware activation succeeded. Restore credentials from the user's own account;
                    // `runLifetime` still strictly enforces `cmdState == 2` on the sensor hardware.
                    logger.info("resuming lifetime activation for bound unactivated sensor \(OttaiRedact.mac(identity.mac)) from account record")
                    var rescued = OttaiLifetimeActivationIntent(
                        mac: identity.mac,
                        deviceVersion: bound.deviceInfo.deviceVersion,
                        extraDays: extraDays
                    )
                    rescued.deviceInfo = bound.deviceInfo
                    rescued.keyGroup = bound.keyGroup
                    rescued.requestedSeconds = try OttaiLifetimeActivationIntent.targetSeconds(
                        rated: bound.deviceInfo.activeDuration, extraDays: extraDays
                    )
                    try store.save(rescued)
                    intent = rescued
                } else if case let .business(code) = error, Self.isPermanentPairingRefusal(code) {
                    throw Failure.pairingRefused(code: code)
                } else {
                    throw error
                }
            }
        }
        try Task.checkCancellation()
        if intent.deviceInfo == nil || intent.keyGroup == nil {
            // Authentication only: no coefficient/duration/RTC/cmd write.
            onStage(.handshaking)
            let provider = calibrationProvider
            let remote = try await sensorKit.activateRemotely(identity: identity, authenticateOnly: true) { authDev, authFlag in
                try await provider.authorizeActivation(mac: identity.mac, authDev: authDev, authFlag: authFlag)
            }
            knownPeripheralID = remote.peripheralID
            onStage(.binding)
            let version = intent.deviceVersion.isEmpty ? Self.deviceVersion(fromFirmware: remote.firmwareVersion) : intent.deviceVersion
            let (provisioning, method) = try await bindAndProvision(
                OttaiPendingBind(mac: identity.mac, deviceVersion: version, activatedAt: Date()),
                binder: binder, expectedCoefficients: intent.expectedCoefficients)
            guard provisioning.keyGroup.raw.count == 96 else { throw Failure.noKeyGroup }
            intent.deviceInfo = provisioning.deviceInfo
            intent.keyGroup = provisioning.keyGroup
            intent.methodBlob = method
            intent.requestedSeconds = try OttaiLifetimeActivationIntent.targetSeconds(
                rated: provisioning.deviceInfo.activeDuration, extraDays: intent.extraDays)
            try store.save(intent)
        }
        guard let deviceInfo = intent.deviceInfo, let keyGroup = intent.keyGroup,
              let requested = intent.requestedSeconds,
              requested == (try OttaiLifetimeActivationIntent.targetSeconds(rated: deviceInfo.activeDuration, extraDays: intent.extraDays))
        else { throw Failure.underlying("Pending lifetime activation has incomplete credentials or target. No activation was attempted.") }
        onStage(.activating)
        let peripheralID = try await sensorKit.programLifetime(
            identity: identity, keyGroup: keyGroup, coefficients: deviceInfo.coefficients,
            requestedSeconds: requested, activationMayHaveStarted: intent.activationAttemptedAt != nil,
            expectedPeripheralID: knownPeripheralID,
            beforeActivation: {
                intent.activationAttemptedAt = Date()
                try store.save(intent)
            })
        guard let activatedAt = intent.activationAttemptedAt else {
            throw Failure.underlying("No durable activation timestamp exists. Activation has not been verified.")
        }
        let verifiedInfo = deviceInfo.withVerifiedLifetime(requested: requested, verified: requested)
        intent.deviceInfo = verifiedInfo
        try store.save(intent)
        let session = try await connect(identity: identity, keyGroup: keyGroup, expectedPeripheralID: peripheralID, onStage: onStage)
        return makeOutcome(mac: identity.mac, session: session, deviceInfo: verifiedInfo, activatedAt: activatedAt, methodBlob: intent.methodBlob)
    }

    /// Binds the activated sensor and resolves its own record: the bind
    /// response first, then the bound-sensor lookup. A failed bind is not
    /// fatal by itself, since the sensor may already be bound from an earlier
    /// attempt; only ending up with no record is.
    private func bindAndProvision(
        _ pending: OttaiPendingBind,
        binder: OttaiServerDeviceBinder,
        expectedCoefficients: [Double]?
    ) async throws -> (OttaiProvisioning, String?) {
        let mac = pending.mac
        await Self.attemptMarkDeviceStatus(binder: binder, mac: mac, inProgress: true)
        defer {
            Task { await Self.attemptMarkDeviceStatus(binder: binder, mac: mac, inProgress: false) }
        }

        var bindResult: OttaiBindResult?
        var lastProblem = "no bind response"
        do {
            let result = try await binder.bind(
                mac: mac, deviceVersion: pending.deviceVersion, activatedAt: pending.activatedAt
            )
            logger.info("registering sensor: \(result.code)")
            bindResult = result
            lastProblem = "bind answered \(result.code)"
        } catch {
            logger.warning("registering sensor failed: \(error.localizedDescription)")
            lastProblem = error.localizedDescription
        }

        var provisioning: OttaiProvisioning?
        if let bindResult, bindResult.isSuccess {
            do {
                provisioning = try binder.provisioning(from: bindResult, mac: mac)
            } catch {
                logger.warning("bind response has no usable sensor record: \(error)")
                lastProblem = "\(error)"
            }
        }
        if provisioning == nil, let boundSensorLookup {
            do {
                if let bound = try await boundSensorLookup.boundSensor(),
                   bound.mac.uppercased() == mac.uppercased()
                {
                    logger.info("sensor record resolved from the bound-sensor lookup")
                    provisioning = OttaiProvisioning(deviceInfo: bound.deviceInfo, keyGroup: bound.keyGroup)
                } else {
                    lastProblem = "the account has no record of this sensor yet"
                }
            } catch {
                logger.warning("bound-sensor lookup failed: \(error.localizedDescription)")
                lastProblem = error.localizedDescription
            }
        }
        guard let provisioning else { throw Failure.awaitingSensorRecord(lastProblem) }

        if let expectedCoefficients,
           !Self.coefficientsMatch(expectedCoefficients, provisioning.deviceInfo.coefficients)
        {
            logger.error("post-bind coefficients differ from the pre-activation set; refusing the sensor")
            throw Failure.calibrationMismatch
        }
        return (provisioning, bindResult?.methodBlob)
    }

    /// Activation attempts per pairing. Each one is a fresh connection with a
    /// fresh server answer, since the frames are only valid for the link they
    /// were made for.
    static let maxActivationAttempts = 3
    static let activationRetryDelayNanos: UInt64 = 2_000_000_000

    /// Server refusals that can never succeed for this MAC: an ended,
    /// already-activated, or shelf-life-expired sensor stays unpairable forever.
    static func isPermanentPairingRefusal(_ code: String) -> Bool {
        code == "AppDevice_EndUsing" || code == "AppDevice_AlreadyUsed" || code == "AppDevice_OutOfProduceTime"
    }

    /// A dropped link or an interrupted write is worth another connection; the
    /// cmd-state gate keeps a retry from re-activating a sensor that got there.
    /// Server refusals, missing frames and unsupported firmware are final.
    static func isRetryableActivationFailure(_ error: Error) -> Bool {
        switch error {
        case Failure.droppedAfterConnect: return true
        case OttaiActivationSequence.ActivationError.interrupted: return true
        default: return false
        }
    }

    static func coefficientsMatch(_ a: [Double], _ b: [Double]) -> Bool {
        guard a.count == b.count else { return false }
        return zip(a, b).allSatisfy { abs($0 - $1) <= 1e-9 * max(1, abs($0), abs($1)) }
    }

    /// The server-style firmware version (`V1.7.SH22601.3`) out of the BLE
    /// version string (`E2.0.3(V1.7.SH22601.3),STDRD`), for a bind whose
    /// validate answer didn't carry one.
    static func deviceVersion(fromFirmware firmware: String) -> String {
        guard let open = firmware.firstIndex(of: "("),
              let close = firmware[open...].firstIndex(of: ")"),
              firmware.index(after: open) < close
        else { return firmware.trimmingCharacters(in: .whitespaces) }
        return String(firmware[firmware.index(after: open) ..< close])
    }

    private func resolveIdentity(
        knownIdentity: OttaiSensorIdentity?,
        onStage: @Sendable @escaping (Stage) -> Void
    ) async throws -> OttaiSensorIdentity {
        if let knownIdentity { return knownIdentity }
        onStage(.discoveringSensor)
        let identity: OttaiSensorIdentity
        do {
            identity = try await sensorKit.readMAC()
        } catch let failure as Failure {
            throw failure
        } catch {
            throw Failure.underlying(String(localized: "Sensor discovery failed: \(String(describing: error.localizedDescription))", bundle: .ottaiKit))
        }
        guard !identity.mac.isEmpty else { throw Failure.bleNoSensorDiscovered }
        logger.info("discovered sensor \(OttaiRedact.mac(identity.mac))")
        onStage(.sensorFound(mac: identity.mac))
        return identity
    }

    private func connect(
        identity: OttaiSensorIdentity,
        keyGroup: OttaiKeyGroup?,
        expectedPeripheralID: UUID?,
        onStage: @Sendable @escaping (Stage) -> Void
    ) async throws -> OttaiSensorSession {
        onStage(.bleSearching)
        onStage(.bleConnecting)
        onStage(.handshaking)
        do {
            return try await sensorKit.connectAndAuthenticate(
                identity: identity, keyGroup: keyGroup, expectedPeripheralID: expectedPeripheralID
            )
        } catch let failure as Failure {
            throw failure
        } catch {
            throw Failure.underlying(String(localized: "BLE connect/auth failed: \(String(describing: error.localizedDescription))", bundle: .ottaiKit))
        }
    }

    private func makeOutcome(
        mac: String, session: OttaiSensorSession, deviceInfo: DeviceInfo, activatedAt: Date?,
        methodBlob: String? = nil
    ) -> AttachOutcome {
        let monitor = OttaiSensorMonitor.make(session: session, sensorKit: sensorKit, calibration: deviceInfo.calibration)
        return AttachOutcome(
            mac: mac,
            peripheralID: session.peripheralID,
            monitor: monitor,
            deviceInfo: deviceInfo,
            keyGroup: session.keyGroup,
            activatedAt: activatedAt,
            methodBlob: methodBlob
        )
    }

    private static func attemptMarkDeviceStatus(binder: OttaiServerDeviceBinder, mac: String, inProgress: Bool) async {
        do {
            try await binder.markDeviceStatus(mac: mac, inProgress: inProgress)
        } catch {
            OttaiLogger(category: "PairingService").debug(
                "could not send markDeviceStatus(\(inProgress)): \(error.localizedDescription)"
            )
        }
    }
}
