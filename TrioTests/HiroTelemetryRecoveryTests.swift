import DeviceCheck
import Foundation
import Testing
@testable import Trio

@Suite("telemetry credential recovery classification") struct HiroTelemetryRecoveryTests {
    @Test("DeviceCheck error two is invalid input and can renew a telemetry assertion") func loggedError() {
        #expect(DCError.Code.invalidInput.rawValue == 2)
        for code in [DCError.Code.invalidInput, .invalidKey] {
            let error = NSError(domain: "com.apple.devicecheck.error", code: code.rawValue)
            #expect(TelemetryAttestor.shouldRenewRegistration(AppAttestClient.AttestError.assertionFailed(error)))
        }
    }
    @Test("transient forbidden and unrelated errors never discard telemetry credentials") func preserves() {
        let transient = NSError(domain: "com.apple.devicecheck.error", code: DCError.Code.serverUnavailable.rawValue)
        #expect(!TelemetryAttestor.shouldRenewRegistration(AppAttestClient.AttestError.assertionFailed(transient)))
        #expect(!TelemetryAttestor.shouldRenewRegistration(AppAttestClient.AttestError.forbidden))
        #expect(!TelemetryAttestor.shouldRenewRegistration(AppAttestClient.AttestError.assertionFailed(URLError(.timedOut))))
        #expect(!TelemetryAttestor.shouldRenewRegistration(AppAttestClient.AttestError.assertionFailed(NSError(domain: "other", code: 2))))
    }
}
