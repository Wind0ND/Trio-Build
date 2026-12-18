import LoopKit

extension DosingMode {
    func effectiveForPump(_ pump: PumpManager?) -> Self {
        let capabilities = pump as? HiroPumpCapabilities
        if usesBasalPulse, capabilities?.hiroSupportsAutomaticBasalPulse != true { return .basalOnly }
        let restricted = capabilities?.hiroAutomaticBolusContext.restrictionReason == "basal_only"
        return effectiveForDevice(
            basalOnly: restricted,
            pulseAvailable: capabilities?.hiroIsExtendedPulseWindow == true
                && capabilities?.hiroSupportsAutomaticBasalPulse == true
        )
    }
}
