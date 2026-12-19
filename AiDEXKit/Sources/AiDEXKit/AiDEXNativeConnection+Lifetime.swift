#if os(iOS)
import CoreBluetooth
import CryptoKit
import Foundation

extension AiDEXNativeConnection {
    /// Explicit settings action only. Never called by startup/reconnect.
    public func readLifetimeParameters() -> Bool {
        guard running, !blocked, !lifetimeBusy, sessionKey != nil, let startDate,
              Date().timeIntervalSince(startDate) < TimeInterval(AiDEXProtocol.maximumActiveMinutes) * 60,
              pendingCommand == nil, commands.isEmpty else { return false }
        lifetimeStatus = AiDEXLifetimeExperimentStatus()
        lifetimeStatus.stage = .reading
        lifetimeBaselineStart = startDate
        lifetimeOriginal = nil
        lifetimePlan = nil
        lifetimeTransfer = nil
        lifetimeAllACKs = false
        lifetimePhase = .metadata
        publishLifetime()
        sendLifetime(AiDEXNativeProtocol.command(0x10)!)
        return true
    }

    /// The target is intentionally not persisted as a retry intent.
    public func writeExperimentalLifetime(targetDays: Int) -> Bool {
        guard running, !blocked, lifetimePhase == .ready, pendingCommand == nil, commands.isEmpty,
              let original = lifetimeOriginal, let info = lifetimeStatus.deviceInfo,
              let baseline = lifetimeBaselineStart, startDate == baseline, sessionKey != nil, let peripheral,
              Date().timeIntervalSince(baseline) < TimeInterval(AiDEXProtocol.maximumActiveMinutes) * 60,
              let characteristic = characteristics[Self.bond] else { return false }
        let type: CBCharacteristicWriteType = characteristic.properties.contains(.write) ? .withResponse : .withoutResponse
        guard let plan = AiDEXLifetimeWritePlan(
            original: original,
            deviceInfo: info,
            targetDays: targetDays,
            maximumWriteLength: peripheral.maximumWriteValueLength(for: type)
        ) else { return false }
        lifetimePlan = plan
        lifetimeTransfer = AiDEXLifetimeWriteTransfer(plan: plan)
        lifetimeStatus.targetDays = targetDays
        lifetimeStatus.candidateHash = hash(plan.candidate)
        lifetimeStatus.reportedDays = nil
        lifetimeStatus.stage = .writing
        lifetimePhase = .writing
        lifetimeAllACKs = false
        publishLifetime()
        sendNextLifetimeChunk()
        return true
    }

    func beginActivationLifetime() {
        guard preparingActivationLifetime, sessionKey != nil, pendingCommand == nil else {
            finishLifetime(.interrupted)
            return
        }
        lifetimeStatus = AiDEXLifetimeExperimentStatus()
        lifetimeStatus.stage = .reading
        lifetimeReader = AiDEXLifetimeParameterReader()
        lifetimeAllACKs = false
        lifetimePhase = .metadata
        publishLifetime()
        sendLifetime(AiDEXNativeProtocol.command(0x10)!)
    }

    func lifetimeTimedOut(_ opcode: UInt8) {
        lifetimeOpcode = nil
        if opcode == 0x30 {
            // Never resend a possibly accepted block or send remaining blocks.
            beginLifetimeReadback(allAcknowledged: false)
        } else if lifetimePhase == .reported {
            finishLifetime(lifetimeAllACKs ? .savedOnly : .interrupted)
        } else {
            finishLifetime(.interrupted)
        }
    }

    func receivedLifetimeResponse(_ plain: Data) {
        guard let phase = lifetimePhase else { return }
        pendingCommand = nil
        lifetimeOpcode = nil
        watchdog?.cancel()
        switch phase {
        case .metadata:
            guard let info = AiDEXLifetimeDeviceInfo(response: plain), info.isGX01S else {
                finishLifetime(.unsupported)
                return
            }
            lifetimeStatus.deviceInfo = info
            lifetimeStatus.reportedDays = info.reportedDays
            if preparingActivationLifetime {
                lifetimePhase = .original
                lifetimeReader = AiDEXLifetimeParameterReader()
                sendLifetime(AiDEXLifetimeParameterReader.command(startIndex: 1)!)
                return
            }
            lifetimePhase = .historyBefore
            requestLifetimeHistory()
        case .historyBefore:
            guard AiDEXLifetimeWritePlan.historyRange(plain) != nil else {
                finishLifetime(.unsupported)
                return
            }
            lifetimeBaselineHistory = plain
            lifetimePhase = .original
            lifetimeReader = AiDEXLifetimeParameterReader()
            sendLifetime(AiDEXLifetimeParameterReader.command(startIndex: 1)!)
        case .original, .readback:
            guard lifetimeReader.append(plain) else {
                finishLifetime(.failed)
                return
            }
            guard let complete = lifetimeReader.completeData else {
                guard let query = AiDEXLifetimeParameterReader.command(startIndex: lifetimeReader.nextStartIndex) else {
                    finishLifetime(.failed)
                    return
                }
                sendLifetime(query)
                return
            }
            if phase == .original {
                guard let info = lifetimeStatus.deviceInfo,
                      AiDEXLifetimeWritePlan.supports(complete, deviceInfo: info),
                      preserveLifetimeOriginal?(complete) == true else {
                    finishLifetime(.unsupported)
                    return
                }
                lifetimeOriginal = complete
                lifetimeStatus.originalDays = AiDEXLifetimeWritePlan.days(in: complete)
                lifetimeStatus.originalHash = hash(complete)
                if preparingActivationLifetime {
                    writeActivationLifetime(original: complete, info: info)
                    return
                }
                lifetimeStatus.stage = .ready
                lifetimePhase = .ready
                publishLifetime()
            } else {
                guard let plan = lifetimePlan, plan.candidate == complete else {
                    finishLifetime(.failed)
                    return
                }
                lifetimePhase = .clock
                sendLifetime(AiDEXNativeProtocol.command(0x21)!)
            }
        case .writing:
            guard lifetimeTransfer?.acknowledge(plain) == true else {
                // Negative/corrupt ACK aborts remaining writes. Read-only inspection
                // may reveal partial application, but this attempt cannot succeed.
                beginLifetimeReadback(allAcknowledged: false)
                return
            }
            if lifetimeTransfer?.allAcknowledged == true {
                beginLifetimeReadback(allAcknowledged: true)
            } else {
                sendNextLifetimeChunk()
            }
        case .clock:
            if preparingActivationLifetime {
                guard let plan = lifetimePlan, let readback = lifetimeReader.completeData,
                      activationSession.confirmLifetimePreparation(
                          plan: plan,
                          readback: readback,
                          clock: plain,
                          allAcknowledged: lifetimeAllACKs
                      ) else {
                    finishLifetime(.failed)
                    return
                }
                // Parameter storage is verified, firmware adoption is not. Only
                // this live preparation may now proceed to the one-time activation.
                preparingActivationLifetime = false
                finishLifetime(.savedOnly)
                acceptStart(plain)
                sendNextCommand()
                return
            }
            guard let baseline = lifetimeBaselineStart, let plan = lifetimePlan,
                  let readback = lifetimeReader.completeData,
                  plan.verifies(
                      readback: readback,
                      originalStart: baseline,
                      confirmedStart: AiDEXNativeProtocol.sessionStart(plain)
                  ) else {
                finishLifetime(.failed)
                // Retain the original host timeline; don't deliver from a changed clock.
                fail(.unsupported, block: true)
                return
            }
            lifetimePhase = .historyAfter
            requestLifetimeHistory()
        case .historyAfter:
            guard let baseline = lifetimeBaselineHistory,
                  AiDEXLifetimeWritePlan.historyPreserved(before: baseline, after: plain) else {
                finishLifetime(.failed)
                return
            }
            lifetimePhase = .reported
            sendLifetime(AiDEXNativeProtocol.command(0x10)!)
        case .reported:
            let info = AiDEXLifetimeDeviceInfo(response: plain)
            lifetimeStatus.reportedDays = info?.reportedDays
            guard lifetimeAllACKs else {
                finishLifetime(.interrupted)
                return
            }
            if let info, let previous = lifetimeStatus.deviceInfo,
               info.model != previous.model || info.firmware != previous.firmware {
                finishLifetime(.failed)
                return
            }
            finishLifetime(info?.reportedDays == lifetimeStatus.targetDays ? .verified : .savedOnly)
        case .ready:
            break
        }
    }

    private func hash(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    private func publishLifetime() {
        onEvent?(.lifetime(lifetimeStatus))
    }

    private func sendLifetime(_ command: Data) {
        guard let opcode = command.first, pendingCommand == nil, sessionKey != nil else {
            finishLifetime(.interrupted)
            return
        }
        lifetimeOpcode = opcode
        commands.insert((opcode, command), at: 0)
        sendNextCommand()
    }

    private func finishLifetime(_ stage: AiDEXLifetimeExperimentStatus.Stage) {
        let wasPreparingBeforeWrite = preparingActivationLifetime && lifetimePlan == nil && lifetimeTransfer == nil
        lifetimePhase = nil
        lifetimeOpcode = nil
        lifetimeTransfer = nil
        lifetimeStatus.stage = stage
        publishLifetime()
        if preparingActivationLifetime {
            preparingActivationLifetime = false
            if wasPreparingBeforeWrite && [.unsupported, .failed, .interrupted].contains(stage) {
                // No 0x30 block was sent yet: fall back seamlessly to standard activation on this live link.
                activationSession.disableLifetimePreparation()
                enqueue(0x21)
                return
            }
            fail(.activationUnconfirmed, block: true)
            return
        }
        sendNextCommand()
    }

    private func writeActivationLifetime(original: Data, info: AiDEXLifetimeDeviceInfo) {
        guard let originalDays = AiDEXLifetimeWritePlan.days(in: original), let peripheral,
              let characteristic = characteristics[Self.bond] else {
            finishLifetime(.unsupported)
            return
        }
        let type: CBCharacteristicWriteType = characteristic.properties.contains(.write) ? .withResponse : .withoutResponse
        let target = min(30, originalDays + activationSession.lifetimeExtraDays)
        guard let plan = AiDEXLifetimeWritePlan(
            original: original,
            deviceInfo: info,
            targetDays: target,
            maximumWriteLength: peripheral.maximumWriteValueLength(for: type)
        ) else {
            finishLifetime(.unsupported)
            return
        }
        // Metadata/backup failures have not written anything. Persist ambiguity
        // only once we are about to send the first possibly accepted DP block.
        guard persistLifetimePreparationAttempt?() == true else {
            finishLifetime(.interrupted)
            return
        }
        lifetimePlan = plan
        lifetimeTransfer = AiDEXLifetimeWriteTransfer(plan: plan)
        lifetimeStatus.targetDays = target
        lifetimeStatus.candidateHash = hash(plan.candidate)
        lifetimeStatus.stage = .writing
        lifetimePhase = .writing
        publishLifetime()
        sendNextLifetimeChunk()
    }

    private func sendNextLifetimeChunk() {
        guard lifetimePhase == .writing, let command = lifetimeTransfer?.takeNextCommand() else {
            finishLifetime(.failed)
            return
        }
        sendLifetime(command)
    }

    private func beginLifetimeReadback(allAcknowledged: Bool) {
        lifetimeAllACKs = allAcknowledged
        lifetimeTransfer = nil
        lifetimePhase = .readback
        lifetimeStatus.stage = .verifying
        lifetimeReader = AiDEXLifetimeParameterReader()
        publishLifetime()
        sendLifetime(AiDEXLifetimeParameterReader.command(startIndex: 1)!)
    }

    private func requestLifetimeHistory() {
        sendLifetime(AiDEXLifetimeWritePlan.withCRC(Data([0x22])))
    }
}
#endif
