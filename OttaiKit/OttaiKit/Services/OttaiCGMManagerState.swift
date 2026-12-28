//
//  OttaiCGMManagerState.swift
//  OttaiKit
//
//  Copyright (c) 2026 Nightscout Foundation.
//  Licensed under the MIT License. See LICENSE in the project root.
//

import Foundation

public struct OttaiCGMManagerState: RawRepresentable, Equatable {
    public typealias RawValue = [String: Any]

    public var sensors = OttaiSensorStore()

    public var latestReadingTimestamp: Date?
    public var lastGridSequence: UInt16?
    /// Grid positions not yet processed by host storage. Unlike the receive watermark,
    /// this survives process termination, including while a delegate batch is in flight.
    var pendingHistoryGrid = Set<UInt16>()
    var historyCursor: UInt16? {
        pendingHistoryGrid.min().map { $0 == 0 ? 0 : $0 - 1 }
    }

    mutating func observeGrid(_ sequence: UInt16, firstUsable: UInt16) {
        guard sequence >= firstUsable, sequence > (lastGridSequence ?? 0) else { return }
        let step = Int(OttaiCGMManager.forwardGridStep)
        let lower = max(Int(firstUsable), lastGridSequence.map { Int($0) + 1 } ?? Int(sequence))
        let start = (lower + step - 1) / step * step
        for value in stride(from: start, through: Int(sequence), by: step) {
            pendingHistoryGrid.insert(UInt16(value))
        }
        lastGridSequence = sequence
    }

    /// The sensor's own elapsed-seconds field for the newest live record, and
    /// the wall-clock instant that record arrived. Sensor age is
    /// `elapsed + (now - receivedAt)`: the sensor accounts for everything up to
    /// its last word and the phone clock only spans the silence since, so
    /// warmup and expiry don't depend on `activatedAt` being right. Only live
    /// records update this — a backfilled record's arrival time is when we
    /// asked for history, not when the reading was taken.
    public var latestElapsedSeconds: TimeInterval?
    public var latestElapsedReceivedAt: Date?

    public var mac: String? { sensors.activeMAC }
    public var peripheralID: UUID? { sensors.current()?.peripheralID }
    public var activatedAt: Date? { sensors.current()?.activatedAt }
    public var activeDuration: TimeInterval? { sensors.current()?.deviceInfo.activeDuration }
    public var lifecycleDuration: TimeInterval? { sensors.current()?.deviceInfo.lifecycleDuration }
    public var preheatDuration: TimeInterval? { sensors.current()?.deviceInfo.preheatDuration }

    public var latestSample: GlucoseSample?
    public var recentSamples: [GlucoseSample] = []
    public static let recentSamplesPersistenceCap = 12

    public var latestForwardedToLoopAt: Date?
    var lastGridSubmissionAt: Date?

    public var sensorFault: OttaiSensorFault.Kind?
    public var sensorNeedsReplacement: Bool { sensorFault != nil }

    /// True when the sensor has reached cloud-rated `activeDuration` (where firmware flips
    /// `cmdState >= 4` on reconnect) while still inside a user-configured extended wear window.
    /// Mid-life hardware faults and default (non-extended) sensors always return `false`.
    public func isInConfiguredExtendedWear(at now: Date = Date()) -> Bool {
        guard let activatedAt, let rated = activeDuration, let lifecycle = lifecycleDuration,
              lifecycle > rated else { return false }
        let age = now.timeIntervalSince(activatedAt)
        return age >= rated - 300 && age < lifecycle
    }

    public var telemetryTier: OttaiTelemetryTier = .full
    public var telemetryDisclosureShown: Bool = false
    public var telemetryQueue: [OttaiUploadRecord] = []

    /// Set when the account session was invalidated by a login elsewhere (e.g. the official
    /// Ottai app on another device); telemetry is paused until it clears.
    public var accountLockedOutElsewhere: Bool = false

    public mutating func resetSensorSession() {
        latestReadingTimestamp = nil
        lastGridSequence = nil
        pendingHistoryGrid.removeAll()
        latestElapsedSeconds = nil
        latestElapsedReceivedAt = nil
        latestSample = nil
        recentSamples = []
        latestForwardedToLoopAt = nil
        lastGridSubmissionAt = nil
        sensorFault = nil
        telemetryQueue = []
    }

    public init() {}

    public init?(rawValue: RawValue) {
        if let sensorsRaw = rawValue["sensors"] as? [String: Any],
           let sensors = OttaiSensorStore(rawValue: sensorsRaw)
        {
            self.sensors = sensors
        }
        latestReadingTimestamp = rawValue["latestReadingTimestamp"] as? Date
        lastGridSequence = (rawValue["lastGridSequence"] as? Int).map { UInt16(clamping: $0) }
        pendingHistoryGrid = Set((rawValue["pendingHistoryGrid"] as? [Int] ?? []).compactMap { UInt16(exactly: $0) })
        latestElapsedSeconds = rawValue["latestElapsedSeconds"] as? Double
        latestElapsedReceivedAt = rawValue["latestElapsedReceivedAt"] as? Date
        if let latestRaw = rawValue["latestSample"] as? [String: Any] {
            latestSample = GlucoseSample(rawValue: latestRaw)
        }
        if let recentRaw = rawValue["recentSamples"] as? [[String: Any]] {
            recentSamples = recentRaw.compactMap(GlucoseSample.init(rawValue:))
        }
        latestForwardedToLoopAt = rawValue["latestForwardedToLoopAt"] as? Date
        lastGridSubmissionAt = rawValue["lastGridSubmissionAt"] as? Date
        if let kindTag = rawValue["sensorFaultKind"] as? String,
           let state = rawValue["sensorFaultState"] as? Int
        {
            switch kindTag {
            case "obsolete": sensorFault = .deviceStateObsolete(state: state)
            case "unactivated": sensorFault = .deviceStateUnactivated(state: state)
            default: sensorFault = nil
            }
        } else if rawValue["sensorFaultKind"] as? String == "implausible" {
            sensorFault = .signalImplausible
        }

        // Pre-tier installs persisted a single `telemetryEnabled` Bool, written
        // only when false. Honour that explicit "no" as `.minimal` instead of
        // letting the missing tier key fall through to `.full`: the user
        // already has `telemetryDisclosureShown`, so they would never be asked
        // again and would silently start uploading glucose they had declined.
        // The tier key always wins once it exists.
        if let tag = rawValue["telemetryTier"] as? String {
            telemetryTier = OttaiTelemetryTier(persistedTag: tag)
        } else if rawValue["telemetryEnabled"] as? Bool == false {
            telemetryTier = .minimal
        } else {
            telemetryTier = .full
        }
        telemetryDisclosureShown = rawValue["telemetryDisclosureShown"] as? Bool ?? false
        if let queueRaw = rawValue["telemetryQueue"] as? [[String: Any]] {
            telemetryQueue = queueRaw.compactMap(OttaiUploadRecord.init(plistRawValue:))
        }
        accountLockedOutElsewhere = rawValue["accountLockedOutElsewhere"] as? Bool ?? false
    }

    public var rawValue: RawValue {
        var raw: RawValue = [:]
        raw["sensors"] = sensors.rawValue
        raw["latestReadingTimestamp"] = latestReadingTimestamp
        raw["lastGridSequence"] = lastGridSequence.map { Int($0) }
        if !pendingHistoryGrid.isEmpty { raw["pendingHistoryGrid"] = pendingHistoryGrid.sorted().map { Int($0) } }
        raw["latestElapsedSeconds"] = latestElapsedSeconds
        raw["latestElapsedReceivedAt"] = latestElapsedReceivedAt
        raw["latestSample"] = latestSample?.rawValue
        if !recentSamples.isEmpty {
            raw["recentSamples"] = recentSamples.prefix(Self.recentSamplesPersistenceCap).map(\.rawValue)
        }
        raw["latestForwardedToLoopAt"] = latestForwardedToLoopAt
        raw["lastGridSubmissionAt"] = lastGridSubmissionAt

        switch sensorFault {
        case let .deviceStateObsolete(state):
            raw["sensorFaultKind"] = "obsolete"
            raw["sensorFaultState"] = state
        case let .deviceStateUnactivated(state):
            raw["sensorFaultKind"] = "unactivated"
            raw["sensorFaultState"] = state
        case .signalImplausible:
            raw["sensorFaultKind"] = "implausible"
        case .errorInfo,
             nil:
            break
        }

        if telemetryTier != .full {
            raw["telemetryTier"] = telemetryTier.persistedTag
        }
        if telemetryDisclosureShown {
            raw["telemetryDisclosureShown"] = true
        }
        if !telemetryQueue.isEmpty {
            raw["telemetryQueue"] = telemetryQueue.map(\.plistRawValue)
        }
        if accountLockedOutElsewhere {
            raw["accountLockedOutElsewhere"] = true
        }
        return raw
    }

    public var debugDescription: String {
        [
            "* mac: \(OttaiRedact.mac(mac))",
            "* peripheralID: \(String(describing: peripheralID))",
            "* activatedAt: \(String(describing: activatedAt))",
            "* latestReadingTimestamp: \(String(describing: latestReadingTimestamp))",
            "* lastGridSequence: \(String(describing: lastGridSequence))",
            "* latestElapsedSeconds: \(String(describing: latestElapsedSeconds))",
            "* activeDuration: \(String(describing: activeDuration))",
            "* sensorHistory.count: \(sensors.history().count)",
            "* latestSample: \(String(describing: latestSample))",
            "* recentSamples.count: \(recentSamples.count)",
            "* latestForwardedToLoopAt: \(String(describing: latestForwardedToLoopAt))",
            "* sensorFault: \(String(describing: sensorFault))",
            "* accountLockedOutElsewhere: \(accountLockedOutElsewhere)"
        ].joined(separator: "\n")
    }
}
