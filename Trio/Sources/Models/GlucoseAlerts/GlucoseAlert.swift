import Foundation

/// A single configurable glucose alarm. Multiple entries of the same type are
/// allowed — e.g. a Low alarm `active: .day` at 80 mg/dL plus a second Low
/// `active: .night` at 70 mg/dL.
struct GlucoseAlert: Identifiable, Codable, Equatable {
    var id: UUID
    var type: GlucoseAlertType
    var name: String
    /// Earlier releases persisted the English rate labels even on Chinese devices.
    var displayName: String {
        switch (type, name) {
        case (_, ""), (.fallingFast, "Falling Fast"), (.risingFast, "Rising Fast"):
            return type.displayName
        default: return name
        }
    }
    var isEnabled: Bool
    var thresholdMgDL: Decimal
    /// Rate alarms only: Falling Fast fires at or below, Rising Fast at or
    /// above this glucose. Nil for level types.
    var glucoseLimitMgDL: Decimal?
    var soundFilename: String
    /// When false, the alarm fires the banner / notification but no sound.
    /// iOS still drives haptics from the interruption level.
    var playsSound: Bool
    /// When true, this alarm bypasses Focus Mode / silent switch
    /// modes. Maps to `Alert.InterruptionLevel.critical` and triggers the
    /// in-process `CriticalAlertAudioPlayer` fallback for builds without the
    /// Critical Alerts entitlement.
    var overridesSilenceAndDND: Bool
    // Keep the original boolean for existing alarms and older builds. The
    // optional time qualifier does not change when the condition is evaluated.
    private var overridePeriod: ActiveOption?
    var focusWindow: HiroFocusWindow {
        get {
            guard overridesSilenceAndDND else { return .off }
            switch overridePeriod ?? .always {
            case .day: return .day
            case .night: return .night
            case .always: return .always
            }
        }
        set {
            overridesSilenceAndDND = newValue != .off
            switch newValue {
            case .day: overridePeriod = .day
            case .night: overridePeriod = .night
            case .always, .off: overridePeriod = nil
            }
        }
    }
    var activeOption: ActiveOption
    /// Per-alarm snooze. Distinct from the global mute on `AlertMuter`.
    var snoozedUntil: Date?

    init(type: GlucoseAlertType, units: GlucoseUnits = .mgdL) {
        id = UUID()
        self.type = type
        name = type.displayName
        isEnabled = true
        thresholdMgDL = type.defaultThresholdMgDL(for: units)
        glucoseLimitMgDL = type.defaultGlucoseLimitMgDL(for: units)
        soundFilename = type.defaultSoundFilename
        playsSound = true
        overridesSilenceAndDND = type.defaultOverridesSilenceAndDND
        activeOption = .always
        snoozedUntil = nil
    }

    /// Whether the coordinator should fire this alarm when a reading breaches.
    /// Urgent-low is the safety floor — the editor hides the Enabled toggle so
    /// the user can't accidentally turn it off, and stored `isEnabled = false`
    /// from a prior install is ignored here.
    var shouldEvaluate: Bool {
        type == .urgentLow || isEnabled
    }

    var shortSnoozeOnly: Bool { type.isCurrentLow || overridesSilenceAndDND }

    func snoozeEnd(_ requested: Date, now: Date) -> Date {
        shortSnoozeOnly ? min(requested, now.addingTimeInterval(HiroAlarmControls.glucoseRepeatInterval)) : requested
    }

    // MARK: - Codable

    private enum CodingKeys: String, CodingKey {
        case id
        case type
        case name
        case isEnabled
        case thresholdMgDL
        case glucoseLimitMgDL
        case soundFilename
        case playsSound
        case overridesSilenceAndDND
        case overridePeriod
        case activeOption
        case snoozedUntil
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        type = try container.decode(GlucoseAlertType.self, forKey: .type)
        name = try container.decode(String.self, forKey: .name)
        isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        thresholdMgDL = try container.decode(Decimal.self, forKey: .thresholdMgDL)
        glucoseLimitMgDL = try container.decodeIfPresent(Decimal.self, forKey: .glucoseLimitMgDL) ?? type.defaultGlucoseLimitMgDL
        soundFilename = try container.decodeIfPresent(String.self, forKey: .soundFilename) ?? type.defaultSoundFilename
        playsSound = try container.decodeIfPresent(Bool.self, forKey: .playsSound) ?? true
        overridesSilenceAndDND = try container.decodeIfPresent(
            Bool.self,
            forKey: .overridesSilenceAndDND
        ) ?? type.defaultOverridesSilenceAndDND
        overridePeriod = try container.decodeIfPresent(ActiveOption.self, forKey: .overridePeriod)
        activeOption = try container.decodeIfPresent(ActiveOption.self, forKey: .activeOption) ?? .always
        snoozedUntil = try container.decodeIfPresent(Date.self, forKey: .snoozedUntil)
    }
}
