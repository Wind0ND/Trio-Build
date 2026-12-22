import AccuChekKit
import CryptoKit
import EversenseKit
import Foundation
import G6SensorCore
import G6SensorKit
import G7SensorKit
import HiroSibionicsKit
import LibreLoop
import LibreTransmitter
import LoopKit
import MedtrumKit
import MedtrumLifecycleKit
import OttaiKit
import SwiftUI
import SyaiKit

protocol HiroNonFatalDeliveryError: Error {
    var isPulsePreflightFailure: Bool { get }
}

extension MedtrumBasalPulseError: HiroNonFatalDeliveryError {
    var isPulsePreflightFailure: Bool { true }
}

struct HiroAutomaticBolusContext: Equatable {
    let sessionID: Data?
    let sessionStartedAt: Date?
    let allowsAutomaticBolus: Bool
    let restrictionReason: String
}

struct HiroShortTempBasalSummary: Equatable {
    let endDate: Date
    let awaitingConfirmation: Bool
    let cancellationFailed: Bool
}

protocol HiroPumpCapabilities: AnyObject {
    var hiroSupportsAutomaticBasalPulse: Bool { get }
    var hiroIsExtendedPulseWindow: Bool { get }
    var hiroAutomaticBolusContext: HiroAutomaticBolusContext { get }
    var hiroLastBasalPulseAt: Date? { get }
    var hiroHasActiveBasalPulse: Bool { get }
    func hiroPermitsProtectivePulseInterruption(rate: Double, duration: TimeInterval) -> Bool
    func hiroEnactAutomaticBasalPulse(
        units: Double,
        companionRate: Double?,
        companionMinutes: Int?,
        deliverAt: Date,
        durationInSeconds: TimeInterval?,
        isValid: @escaping () -> Bool
    ) async throws
    func hiroEnactGuardedAutomaticTempBasal(
        unitsPerHour: Double,
        duration: TimeInterval,
        isValid: @escaping () -> Bool
    ) async throws
    func hiroEnactGuardedAutomaticBolus(units: Double, isValid: @escaping () -> Bool) async throws
    var hiroPumpConfirmationKey: String? { get }
    var hiroLastConfirmedSyncAt: Date? { get }
    var hiroIsInoperablePump: Bool { get }
    var hiroShortTempBasalSummary: HiroShortTempBasalSummary? { get }
    var hiroSupportsManualTempBasal: Bool { get }
    @MainActor func hiroMakeManualTempBasalView(onDismiss: @escaping () -> Void) -> AnyView?
    var hiroUsesUnboundedPumpTempBasal: Bool { get }
    func hiroObserveBasalPulseHistory()
    func hiroObserveBasalPulseHistory(rawState: PumpManager.RawStateValue)
    var hiroAbnormalPumpStateSummary: [String] { get }
    func hiroEmergencyClearAbnormalStates() async throws -> String
}

extension HiroPumpCapabilities {
    var hiroAbnormalPumpStateSummary: [String] { [] }
    func hiroEmergencyClearAbnormalStates() async throws -> String {
        String(localized: "No pump-specific locks to clear.")
    }
}

extension MedtrumPumpManager: HiroPumpCapabilities {
    var hiroSupportsAutomaticBasalPulse: Bool { supportsAutomaticBasalPulse }
    var hiroIsExtendedPulseWindow: Bool { isExtendedPulseWindow() }

    var hiroAutomaticBolusContext: HiroAutomaticBolusContext {
        let context = automaticBolusContext()
        return HiroAutomaticBolusContext(
            sessionID: context.sessionID,
            sessionStartedAt: context.sessionStartedAt,
            allowsAutomaticBolus: context.allowsAutomaticBolus,
            restrictionReason: context.restrictionReason
        )
    }

    var hiroLastBasalPulseAt: Date? { lastBasalPulseAt }
    var hiroHasActiveBasalPulse: Bool { hasActiveBasalPulse }

    func hiroPermitsProtectivePulseInterruption(rate: Double, duration: TimeInterval) -> Bool {
        MedtrumBasalPulsePlan.permitsProtectiveInterruption(
            rate: rate,
            duration: duration,
            scheduledRate: basalPulseScheduledRate,
            pulseRate: basalPulseCurrentRate
        )
    }

    func hiroEnactAutomaticBasalPulse(
        units: Double,
        companionRate: Double?,
        companionMinutes: Int?,
        deliverAt: Date,
        durationInSeconds: TimeInterval?,
        isValid: @escaping () -> Bool
    ) async throws {
        guard let maximum = manualTempBasalMaximum,
              var plan = MedtrumBasalPulsePlan.make(
                  units: units,
                  companionRate: companionRate ?? basalPulseCurrentRate,
                  companionMinutes: companionMinutes ?? basalPulseCurrentMinutes,
                  supportedRates: supportedBasalRates,
                  maximumRate: maximum
              )
        else {
            throw MedtrumBasalPulseError.cannotRepresent
        }
        if let durationInSeconds {
            plan.companionEnd = durationInSeconds > 0 ? deliverAt.addingTimeInterval(durationInSeconds) : nil
        } else {
            plan.companionEnd = basalPulseCurrentEnd
        }
        guard plan.companionEnd.map({ $0 > Date().addingTimeInterval(Double(plan.minutes) * 60) }) ?? true else {
            throw MedtrumBasalPulseError.cannotRepresent
        }
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            enactAutomaticBasalPulse(plan, isValid: isValid) { error in
                if let error { continuation.resume(throwing: error) } else { continuation.resume() }
            }
        }
    }

    func hiroEnactGuardedAutomaticTempBasal(
        unitsPerHour: Double,
        duration: TimeInterval,
        isValid: @escaping () -> Bool
    ) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            enactGuardedAutomaticTempBasal(unitsPerHour: unitsPerHour, duration: duration, isValid: isValid) { error in
                if let error { continuation.resume(throwing: error) } else { continuation.resume() }
            }
        }
    }

    func hiroEnactGuardedAutomaticBolus(units: Double, isValid: @escaping () -> Bool) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            enactGuardedAutomaticBolus(units: units, isValid: isValid) { error in
                if let error { continuation.resume(throwing: error) } else { continuation.resume() }
            }
        }
    }

    var hiroPumpConfirmationKey: String? {
        let serial = state.pumpSN
        guard !serial.isEmpty else { return nil }
        return "Medtrum." + SHA256.hash(data: serial).map { String(format: "%02x", $0) }.joined()
    }

    var hiroLastConfirmedSyncAt: Date? { state.lastSync }
    var hiroIsInoperablePump: Bool { isInoperable }

    var hiroShortTempBasalSummary: HiroShortTempBasalSummary? {
        shortTempBasalStatus.map {
            HiroShortTempBasalSummary(
                endDate: $0.endDate,
                awaitingConfirmation: $0.awaitingConfirmation,
                cancellationFailed: $0.cancellationFailed
            )
        }
    }

    var hiroSupportsManualTempBasal: Bool { true }

    @MainActor func hiroMakeManualTempBasalView(onDismiss: @escaping () -> Void) -> AnyView? {
        AnyView(MedtrumManualTempBasalView(pumpManager: self, onDismiss: onDismiss))
    }

    var hiroUsesUnboundedPumpTempBasal: Bool { true }

    func hiroObserveBasalPulseHistory() {
        MedtrumBasalPulseHistory.shared.observe(rawState: rawState)
    }

    func hiroObserveBasalPulseHistory(rawState: PumpManager.RawStateValue) {
        MedtrumBasalPulseHistory.shared.observe(rawState: rawState)
    }

    var hiroAbnormalPumpStateSummary: [String] {
        deliveryLock.withLock {
            var items: [String] = []
            if state.bolusDeliveryUncertain {
                items.append(String(localized: "大剂量输注状态不确定"))
            }
            if state.awaitingBolusReply {
                items.append(String(localized: "正在等待大剂量回执"))
            }
            if state.basalDeliveryUncertain {
                items.append(String(localized: "基础率输注状态不确定"))
            }
            if state.awaitingBasalReply {
                items.append(String(localized: "正在等待基础率回执"))
            }
            if state.shortTempBasal != nil || !state.unresolvedShortTempBasals.isEmpty {
                items.append(String(localized: "存在未结算的短时临时基础率"))
            }
            return items
        }
    }

    func hiroEmergencyClearAbnormalStates() async throws -> String {
        let summary = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<MedtrumPumpManager.MedtrumEmergencyResetSummary, Error>) in
            emergencyClearAbnormalStates { result in
                continuation.resume(with: result)
            }
        }
        var parts: [String] = []
        if summary.clearedBolusUncertainty { parts.append(String(localized: "大剂量锁定")) }
        if summary.clearedBasalUncertainty { parts.append(String(localized: "基础率锁定")) }
        if summary.clearedShortTempBasals { parts.append(String(localized: "短时临时基础率")) }
        if summary.rebasedPatchActivation { parts.append(String(localized: "激活时间基线已重对齐")) }
        if summary.syncedFromPump { parts.append(String(localized: "已实时同步泵状态")) }
        if parts.isEmpty {
            return String(localized: "已完成软件侧检查，未发现残留泵锁定")
        }
        return parts.joined(separator: "、")
    }
}

protocol HiroCGMCapabilities: AnyObject {
    var hiroWarmupDates: (start: Date?, end: Date)? { get }
    var hiroSensorExpirationDate: Date? { get }
    var hiroConfirmsWarmup: Bool { get }
    var hiroRecordsLibreCalibration: Bool { get }
    func hiroRecordAcceptedReadings(at timestamps: Set<Date>)
}

extension HiroCGMCapabilities {
    var hiroWarmupDates: (start: Date?, end: Date)? { nil }
    var hiroSensorExpirationDate: Date? { nil }
    var hiroRecordsLibreCalibration: Bool { false }
    func hiroRecordAcceptedReadings(at timestamps: Set<Date>) {}
}

extension HiroCGMCapabilities where Self: CGMManager {
    var hiroConfirmsWarmup: Bool {
        let status = cgmManagerStatus
        return status.inSensorWarmup && !status.isInoperable
    }
}

extension G7CGMManager: HiroCGMCapabilities {
    var hiroWarmupDates: (start: Date?, end: Date)? {
        sensorFinishesWarmupAt.map { (sensorActivatedAt, $0) }
    }

    var hiroSensorExpirationDate: Date? {
        // Once a G7 enters grace period, `sensorExpiresAt` is in the past
        // and would collapse the bobble countdown to "<1m" while the arc
        // (driven by lifecycle.percentComplete against `sensorEndsAt`) is
        // still mid-progress. Fall back to `sensorEndsAt` so bobble and
        // arc agree, and the user sees grace-period time remaining.
        if let exp = sensorExpiresAt, exp > Date.now {
            return exp
        }
        return sensorEndsAt ?? sensorExpiresAt
    }

    var hiroConfirmsWarmup: Bool {
        if case .warmup = lifecycleState { return true }
        return false
    }
}

extension G6SensorKit.G6CGMManager: HiroCGMCapabilities {
    var hiroWarmupDates: (start: Date?, end: Date)? {
        state.warmupEndDate.map { (state.sensorStartDate, $0) }
    }

    var hiroSensorExpirationDate: Date? { state.sensorExpirationDate }
}

extension LibreLoopCGMManager: HiroCGMCapabilities {
    var hiroWarmupDates: (start: Date?, end: Date)? {
        guard case let .warmup(_, remaining) = sensorLifecycle, remaining > 0 else { return nil }
        return (state.activatedAt, Date().addingTimeInterval(remaining))
    }

    var hiroSensorExpirationDate: Date? {
        if case let .active(remaining, _) = sensorLifecycle, remaining > 0 {
            return Date().addingTimeInterval(remaining)
        }
        // Warmup / initializing / expired: no meaningful expiry yet.
        return nil
    }

    var hiroRecordsLibreCalibration: Bool { true }
}

extension LibreTransmitterManagerV3: HiroCGMCapabilities {
    var hiroSensorExpirationDate: Date? { sensorInfoObservable.expiresAt }
    var hiroRecordsLibreCalibration: Bool { true }
}

extension EversenseCGMManager: HiroCGMCapabilities {
    var hiroSensorExpirationDate: Date? { state.expiresAt }
}

extension AccuChekCgmManager: HiroCGMCapabilities {
    var hiroWarmupDates: (start: Date?, end: Date)? {
        guard state.calibrationPhase != .done, let end = state.cgmWarmupCompleted else { return nil }
        return (state.cgmStartTime, end)
    }

    var hiroSensorExpirationDate: Date? { state.cgmEndTime }

    var hiroConfirmsWarmup: Bool {
        state.onboarded && !state.readingsUnavailable
    }
}

extension OttaiKit.OttaiCGMManager: HiroCGMCapabilities {
    var hiroWarmupDates: (start: Date?, end: Date)? {
        sensorWarmupEndDate.map { (state.activatedAt, $0) }
    }

    var hiroSensorExpirationDate: Date? { sensorExpirationDate }
}

extension HiroAiDEXCGMManager: HiroCGMCapabilities {
    var hiroWarmupDates: (start: Date?, end: Date)? {
        sensorWarmupEndDate.map { (sensorStartedAt, $0) }
    }

    var hiroSensorExpirationDate: Date? { sensorExpirationDate }

    func hiroRecordAcceptedReadings(at timestamps: Set<Date>) {
        recordAcceptedReadings(at: timestamps)
    }
}

extension SibionicsCGMManager: HiroCGMCapabilities {
    var hiroWarmupDates: (start: Date?, end: Date)? {
        sensorWarmupEndDate.map { (sensorStartedAt, $0) }
    }

    var hiroSensorExpirationDate: Date? { sensorExpirationDate }
}

extension SyaiKit.SyaiCGMManager: HiroCGMCapabilities {
    var hiroWarmupDates: (start: Date?, end: Date)? {
        sensorWarmupEndDate.map { (state.activatedAt, $0) }
    }

    var hiroSensorExpirationDate: Date? { sensorExpirationDate }
}
