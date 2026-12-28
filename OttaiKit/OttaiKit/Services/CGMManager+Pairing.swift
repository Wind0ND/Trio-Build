//
//  CGMManager+Pairing.swift
//  OttaiKit
//
//  Copyright (c) 2026 Nightscout Foundation.
//  Licensed under the MIT License. See LICENSE in the project root.
//

import Foundation
@preconcurrency import LoopKit

public extension OttaiCGMManager {
    func activateSensor(
        preselectedMAC: String? = nil,
        programNewSensorLifetime: Bool = false,
        onStage: @Sendable @escaping (OttaiPairingService.Stage) -> Void = { _ in }
    ) async throws {
        #if targetEnvironment(simulator)
            let pendingLifetime = try OttaiLifetimeActivationStore().load()
            if programNewSensorLifetime || pendingLifetime?.applies(to: preselectedMAC) == true {
                throw OttaiPairingService.Failure.underlying("Lifetime programming requires a physical sensor. The simulator has not verified a device lifetime.")
            }
            try await simulateActivation(mac: preselectedMAC, onStage: onStage)
        #else
        guard let sensorKit, let calibrationProvider else { throw AttachError.notConfigured }
        await MainActor.run { self.prepareForPairing() }

        let service = OttaiPairingService(
            sensorKit: sensorKit,
            calibrationProvider: calibrationProvider,
            binder: makeServerDeviceBinder(),
            boundSensorLookup: makeBoundSensorLookup()
        )
        do {
            let lifetimeStore = OttaiLifetimeActivationStore()
            let pendingLifetime = try? lifetimeStore.load()
            if programNewSensorLifetime || pendingLifetime?.applies(to: preselectedMAC) == true {
                let targetMAC = preselectedMAC ?? pendingLifetime?.mac
                let days = programNewSensorLifetime ? UserDefaults.standard.integer(forKey: OttaiWearExtension.defaultsKey) : nil
                do {
                    let outcome = try await service.activateWithLifetime(
                        preselectedIdentity: targetMAC.map { OttaiSensorIdentity(mac: $0) }, extraDays: days,
                        store: lifetimeStore, onStage: onStage)
                    // Save the verified record before clearing the recoverable intent.
                    await MainActor.run { self.applyAttachOutcome(outcome) }
                    guard let verified = outcome.deviceInfo.verifiedDeviceDurationSeconds else {
                        throw OttaiActivationSequence.LifetimeError.invalidReadback
                    }
                    // setState's history mirror is nonthrowing; independently confirm
                    // its durable result before dropping the only recoverable intent.
                    guard OttaiSensorHistoryStore.load().contains(where: {
                        $0.mac == outcome.mac && $0.deviceInfo.verifiedDeviceDurationSeconds == verified
                    }) else { throw FailureToPersistLifetime() }
                    try lifetimeStore.clear()
                    return
                } catch {
                    // Never let an unstarted lifetime write block standard activation,
                    // except permanent account/server refusals.
                    if let failure = error as? OttaiPairingService.Failure {
                        switch failure {
                        case .accountLoggedOutElsewhere, .pairingRefused:
                            throw failure
                        default:
                            break
                        }
                    }
                    let after = try? lifetimeStore.load()
                    if let targetMAC, after?.activationAttemptedAt == nil, after?.keyGroup == nil {
                        logger.warning("Ottai lifetime activation failed before cloud bind/cmdActivate (\(error)); clearing lock and falling back to standard activation")
                        _ = try? lifetimeStore.abandonUnstarted(mac: targetMAC)
                    } else {
                        throw error
                    }
                }
            }
            let pendingBind = state.sensors.pendingBind
            let outcome = try await service.activate(
                preselectedIdentity: preselectedMAC.map { OttaiSensorIdentity(mac: $0) },
                pendingBind: { mac in pendingBind?.mac == mac ? pendingBind : nil },
                onActivated: { [weak self] pending in
                    Task { @MainActor in
                        guard let self else { return }
                        var updated = self.state
                        updated.sensors.setPendingBind(pending)
                        self.setState(updated)
                    }
                },
                onStage: onStage
            )
            await MainActor.run { self.applyAttachOutcome(outcome) }
        } catch let failure as OttaiPairingService.Failure {
            throw AttachError.service(failure)
        }
        #endif
    }

    /// Read-only pairability check for an applicator-scanned MAC that local
    /// history flags as used. The server, not the local record, is the arbiter
    /// of "can never pair again": it refuses a truly used sensor at
    /// `validateDeviceByMacV3`, before any activation write.
    func validateSensor(mac: String) async throws {
        #if targetEnvironment(simulator)
            return
        #else
        guard let calibrationProvider else { throw AttachError.notConfigured }
        _ = try await calibrationProvider.validate(mac: mac)
        #endif
    }

    @MainActor func applyAttachOutcome(_ outcome: OttaiPairingService.AttachOutcome) {
        logger.debug("attach outcome: mac=\(OttaiRedact.mac(outcome.mac)) peripheral=\(outcome.peripheralID.uuidString)")
        var newState = state
        newState.resetSensorSession()
        plausibilityGuard = OttaiPlausibilityGuard()
        newState.sensors.adopt(
            outcome.deviceInfo, keyGroup: outcome.keyGroup,
            peripheralID: outcome.peripheralID, activatedAt: outcome.activatedAt
        )

        if let methodBlob = outcome.methodBlob {
            newState.sensors.setMethodBlob(methodBlob)
        }

        setState(newState)

        emitSensorStartEvent(for: newState)

        adopt(monitor: outcome.monitor)
    }

    @MainActor func emitSensorStartEvent(for newState: OttaiCGMManagerState) {
        guard let mac = newState.mac,
              let activeDuration = newState.activeDuration,
              let preheatDuration = newState.preheatDuration
        else { return }
        let event = PersistedCgmEvent(
            date: newState.activatedAt ?? Date(),
            type: .sensorStart,
            deviceIdentifier: mac,
            expectedLifetime: activeDuration,
            warmupPeriod: preheatDuration
        )
        logger.debug("emitting CgmEvent .sensorStart deviceIdentifier=\(OttaiRedact.mac(mac))")
        delegateQueue?.async { [weak self] in
            guard let self else { return }
            self.cgmManagerDelegate?.cgmManager(self, hasNew: [event])
        }
    }
}

private struct FailureToPersistLifetime: LocalizedError {
    var errorDescription: String? { "The verified sensor record could not be saved. The pending activation was kept; retry to recover it." }
}
