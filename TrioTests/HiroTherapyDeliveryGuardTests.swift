import Foundation
import Testing
@testable import Trio

@Suite("Hiro therapy delivery guard") struct HiroTherapyDeliveryGuardTests {
    private actor Probe {
        var entered = false
        func enter() { entered = true }
    }

    @Test("A profile write waits for the loop and blocks new delivery calculations")
    func profileWriteExcludesLoop() async throws {
        let gate = LoopGuard()
        let now = Date()
        #expect(await gate.requestStart(minInterval: 180, lastLoopDate: .distantPast,
                                        lastLoopStartDate: .distantPast, now: now, retry: { _ in }))
        let entered = Probe()
        let release = AsyncGate()
        let mutation = Task {
            await gate.beginTherapyProfileMutation()
            await entered.enter()
            await release.wait()
            await gate.endTherapyProfileMutation()
        }
        try await Task.sleep(for: .milliseconds(30))
        #expect(await entered.entered == false)
        await gate.finish()
        for _ in 0 ..< 200 {
            if await entered.entered { break }
            try await Task.sleep(for: .milliseconds(5))
        }
        #expect(await entered.entered)
        #expect(await gate.requestStart(minInterval: 180, lastLoopDate: .distantPast,
                                        lastLoopStartDate: .distantPast, now: now, retry: { _ in }) == false)
        #expect(await gate.tryStartStandaloneDetermination() == false)
        await release.open()
        await mutation.value
        #expect(await gate.requestStart(minInterval: 180, lastLoopDate: .distantPast,
                                        lastLoopStartDate: .distantPast, now: now, retry: { _ in }))
        await gate.finish()
    }

    @Test("A changed therapy revision invalidates old determinations and deferred retries")
    func profileRevisionInvalidatesContext() {
        let pump = NSObject()
        let now = Date()
        var captured = AutomaticDeliveryContext(mode: .closed, modeRevision: UUID(), sourceRevision: UUID(),
            pumpID: ObjectIdentifier(pump), simulatorSource: false, mockPump: false)
        captured.therapyRevision = UUID()
        var current = captured
        current.therapyRevision = UUID()
        #expect(captured.permitsDelivery(current: captured, deliverAt: now, now: now))
        #expect(!captured.permitsDelivery(current: current, deliverAt: now, now: now))
        #expect(!captured.canResumeDeferredRequest(current: current, refreshedAt: now, now: now, deliveryIsUncertain: false))
    }
}
