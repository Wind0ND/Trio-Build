//
//  OttaiSettingsViewModel.swift
//  OttaiKitUI
//
//  Copyright (c) 2026 Nightscout Foundation.
//  Licensed under the MIT License. See LICENSE in the project root.
//

import Combine
import SwiftUI
import OttaiKit

/// One `Identifiable` alert state for the whole screen: stacking several
/// `.actionSheet`/`.alert` modifiers on one view means only the first ever
/// presents, and `ActionSheet` renders as a broken popover here since this
/// screen is hosted inside Trio's `.sheet`-presented CGM flow.
enum OttaiSettingsAlert: Identifiable {
    case deleteConfirm
    case endSensorConfirm
    case endSensorForceConfirm
    case endSensorError
    var id: Self { self }
}

@MainActor final class OttaiSettingsViewModel: ObservableObject, OttaiStateObserver {
    @Published var cgmState: OttaiCGMState = .warmingUp
    @Published var connected = false
    @Published var mac = ""
    /// Was a hardcoded `X1`; a mainland sensor is an Ottai M8.
    var sensorModel: String { cgmManager.brandModel }

    /// Artwork asset matching the configured sensor.
    var sensorArtworkName: String { cgmManager.brandArtwork }
    @Published var recentSamples: [GlucoseSample] = []
    @Published var sensorStartedAt = ""
    @Published var sensorEndsAt = ""
    @Published var sensorWarmupProgress: Double = 0
    @Published var sensorWarmupMinutes: Double = 0
    @Published var sensorAgeProgress: Double = 0
    @Published var sensorAgeDays: Double = 0
    @Published var sensorAgeHours: Double = 0

    @Published var isSharePresented = false
    @Published var activeAlert: OttaiSettingsAlert?

    @Published var showingEndSensorButton = false
    var canResumeUnactivatedPairing: Bool { cgmManager.canResumeUnactivatedPairing }
    @Published var isEndingSensor = false
    @Published var endSensorStatusText = ""
    @Published var endSensorError: String?

    @Published var accountEmail = ""
    @Published var accountLoggedIn = false
    @Published var accountLockedOutElsewhere = false
    @Published var needsOfficialAppClosed = false

    private let dateTimeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    private let logger = OttaiLogger(category: "SettingsViewModel")
    private let cgmManager: OttaiCGMManager
    let deleteCGM: () -> Void
    let showSensorHistory: () -> Void
    let showAccount: () -> Void
    let showLogin: () -> Void
    let showSampleDetail: (GlucoseSample) -> Void
    let showAllReadings: () -> Void
    let pairNewSensor: () -> Void

    init(
        _ cgmManager: OttaiCGMManager,
        deleteCGM: @escaping () -> Void,
        showSensorHistory: @escaping () -> Void,
        showAccount: @escaping () -> Void,
        showLogin: @escaping () -> Void,
        showSampleDetail: @escaping (GlucoseSample) -> Void,
        showAllReadings: @escaping () -> Void,
        pairNewSensor: @escaping () -> Void
    ) {
        self.cgmManager = cgmManager
        self.deleteCGM = deleteCGM
        self.showSensorHistory = showSensorHistory
        self.showAccount = showAccount
        self.showLogin = showLogin
        self.showSampleDetail = showSampleDetail
        self.showAllReadings = showAllReadings
        self.pairNewSensor = pairNewSensor
        refresh(state: cgmManager.state)
        cgmManager.addStateObserver(self)
    }

    var sensorStatus: OttaiSensorStatusDisplay {
        guard cgmManager.sensorLifecycle != .noSensor else { return .noSensor }
        if !connected { return .connecting }
        switch cgmManager.sensorLifecycle {
        case .expired: return .expired
        case .warmup: return .warmingUp
        case .signalLost:
            // Right after a (re)connect the newest reading is almost always
            // >6 min stale: that's the backfill catch-up window, not signal
            // loss. Keep showing "Connecting" while the link is young; only
            // raise Signal Lost once a sustained link still brings nothing.
            if let connectedAt = cgmManager.connectedAt,
               Date().timeIntervalSince(connectedAt) < Self.signalLostGracePeriod
            {
                return .connecting
            }
            return .signalLost
        case .failed: return .malfunction
        case .unactivated: return .notActivated
        case .noSensor: return .noSensor
        case .active: return .ok
        }
    }

    var hasSensor: Bool { cgmManager.sensorLifecycle != .noSensor }

    private static let signalLostGracePeriod: TimeInterval = 3 * 60

    func endSensor(force: Bool = false) {
        guard !isEndingSensor else { return }
        isEndingSensor = true
        endSensorError = nil
        endSensorStatusText = Self.text(for: .confirmingShutdown)
        Task { @MainActor in
            do {
                try await cgmManager.endSensor(force: force, onStage: { [weak self] stage in
                    Task { @MainActor in self?.endSensorStatusText = Self.text(for: stage) }
                })
                isEndingSensor = false
            } catch OttaiCGMManager.EndSensorError.shutdownNotConfirmed {
                isEndingSensor = false
                activeAlert = .endSensorForceConfirm
            } catch {
                logger.error("end sensor failed: \(error.localizedDescription)")
                endSensorError = error.localizedDescription
                activeAlert = .endSensorError
                isEndingSensor = false
            }
        }
    }

    private static func text(for stage: OttaiCGMManager.EndSensorStage) -> String {
        switch stage {
        case .confirmingShutdown:
            return String(localized: "Confirming sensor shutdown…", bundle: .ottaiUI, comment: "end sensor stage: confirming shutdown")
        case .releasingAccount:
            return String(localized: "Releasing from your account…", bundle: .ottaiUI, comment: "end sensor stage: releasing account")
        }
    }

    func getLogs() -> [URL] {
        logger.info(cgmManager.state.debugDescription)
        return logger.getDebugLogs()
    }

    nonisolated func ottaiCGMManager(_: OttaiCGMManager, didUpdate state: OttaiCGMManagerState, latestSample _: GlucoseSample?) {
        Task { @MainActor in self.refresh(state: state) }
    }

    private func refresh(state: OttaiCGMManagerState) {
        connected = cgmManager.connectionStatus == .connected
        mac = state.mac ?? ""
        accountEmail = cgmManager.account?.email ?? ""
        accountLoggedIn = cgmManager.account != nil
        accountLockedOutElsewhere = state.accountLockedOutElsewhere
        recentSamples = cgmManager.recentSamples
        showingEndSensorButton = cgmManager.canEndSensor
        needsOfficialAppClosed = cgmManager.needsOfficialAppClosed

        guard let activatedAt = state.activatedAt,
              let duration = state.lifecycleDuration,
              let preheatDuration = state.preheatDuration,
              let age = cgmManager.sensorAge
        else {
            cgmState = .noSensor
            return
        }

        // Every decision below is made from `age`, which comes from the
        // sensor's own clock. The two formatted dates are the anchor and the
        // anchor plus the wear window — display only, and self-consistent.
        sensorStartedAt = dateTimeFormatter.string(from: activatedAt)
        sensorEndsAt = dateTimeFormatter.string(from: activatedAt.addingTimeInterval(duration))

        if age >= duration {
            cgmState = .expired
        } else if age < preheatDuration {
            cgmState = .warmingUp
            sensorWarmupProgress = min(age / preheatDuration, 1)
            sensorWarmupMinutes = max((preheatDuration - age) / 60, 0)
        } else {
            cgmState = .active
            sensorAgeProgress = min(age / duration, 1)
            let remaining = duration - age
            sensorAgeDays = max(floor(remaining / 86400), 0)
            sensorAgeHours = max(remaining.truncatingRemainder(dividingBy: 86400) / 3600, 0)
        }
    }
}
