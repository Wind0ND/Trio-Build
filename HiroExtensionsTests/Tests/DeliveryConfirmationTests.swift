import Foundation
import Testing
@testable import HiroExtensionPolicy

@Suite("delivery confirmation window") struct DeliveryConfirmationTests {
    private let now = Date(timeIntervalSince1970: 100_000)
    private func fixture(_ body: (UserDefaults) throws -> Void) rethrows {
        let name = "delivery-tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defer { defaults.removePersistentDomain(forName: name) }
        try body(defaults)
    }
    @Test("first uncertainty sets one fixed ten-second deadline") func deadline() throws {
        try fixture { defaults in
            let policy = HiroDeliveryConfirmationWindow(defaults: defaults)
            let first = try policy.begin(pump: "pump-a", now: now)
            #expect(first.deadline == now.addingTimeInterval(10))
            #expect(try policy.begin(pump: "pump-a", now: now.addingTimeInterval(5)) == first)
            #expect(try policy.begin(pump: "pump-a", now: now.addingTimeInterval(20)) == first)
            // Stale unresolved episodes or clock rollback start a fresh ten-second confirmation window.
            let stale = try policy.begin(pump: "pump-a", now: now.addingTimeInterval(3600))
            #expect(stale.startedAt == now.addingTimeInterval(3600))
            let rolledBack = try policy.begin(pump: "pump-a", now: now.addingTimeInterval(1800))
            #expect(rolledBack.startedAt == now.addingTimeInterval(1800))
            // Corrupt bytes heal cleanly instead of wedging future boluses.
            defaults.set("corrupt", forKey: "hiro.deliveryConfirmation.episode.v1")
            #expect(try policy.current() == nil)
        }
    }
    @Test("restart preserves the original deadline") func restart() throws {
        try fixture { defaults in
            let first = try HiroDeliveryConfirmationWindow(defaults: defaults).begin(pump: "pump-a", now: now)
            let restored = HiroDeliveryConfirmationWindow(defaults: defaults)
            #expect(try restored.current() == first)
        }
    }
    @Test("only a fresh resolved current pump cancels the episode") func resolution() throws {
        try fixture { defaults in
            let policy = HiroDeliveryConfirmationWindow(defaults: defaults)
            _ = try policy.begin(pump: "pump-a", now: now)
            #expect(try !policy.resolve(pump: "other", confirmedAt: now.addingTimeInterval(4), deliveryIsUncertain: false))
            #expect(try !policy.resolve(pump: "pump-a", confirmedAt: now.addingTimeInterval(-1), deliveryIsUncertain: false))
            #expect(try !policy.resolve(pump: "pump-a", confirmedAt: now.addingTimeInterval(4), deliveryIsUncertain: true))
            #expect(try policy.resolve(pump: "pump-a", confirmedAt: now.addingTimeInterval(4), deliveryIsUncertain: false))
            #expect(try policy.current() == nil)
        }
    }
}

@Suite("one-shot attestation recovery") struct AttestationRecoveryTests {
    enum Failure: Error { case invalid, temporary, forbidden }
    @Test("invalid credentials renew once and retry the assertion") func renew() async throws {
        var attempts = 0, renewals = 0
        let result = try await HiroAttestationRecovery.assertion(attempt: {
            attempts += 1
            if attempts == 1 { throw Failure.invalid }
            return "signed"
        }, invalidCredential: { $0 is Failure }, renew: { renewals += 1 })
        #expect(result == "signed" && attempts == 2 && renewals == 1)
    }
    @Test("a second invalid assertion propagates without another renewal") func bounded() async {
        var attempts = 0, renewals = 0
        await #expect(throws: Failure.invalid) {
            let _: String = try await HiroAttestationRecovery.assertion(attempt: {
                attempts += 1; throw Failure.invalid
            }, invalidCredential: { _ in true }, renew: { renewals += 1 })
        }
        #expect(attempts == 2 && renewals == 1)
    }
    @Test("transient and forbidden errors do not discard credentials", arguments: [Failure.temporary, .forbidden])
    func preserve(_ failure: Failure) async {
        var renewals = 0
        await #expect(throws: failure) {
            let _: String = try await HiroAttestationRecovery.assertion(attempt: { throw failure },
                invalidCredential: { _ in false }, renew: { renewals += 1 })
        }
        #expect(renewals == 0)
    }
}
