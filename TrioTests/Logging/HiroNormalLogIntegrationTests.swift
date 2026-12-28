import Foundation
import LoopKit
import Testing

@testable import Trio

@Suite("Hiro normal log integration", .serialized) struct HiroNormalLogIntegrationTests {
    @Test("App success repeats coalesce to the previous message and errors survive") func appLogs() {
        let sink = InMemoryLogSink(capacity: 1000)
        let token = UUID().uuidString
        TrioLogger.capturing(into: sink) {
            for _ in 0 ..< 100 {
                TrioLogger.log(.debug, .pump, "Pump status: \(token)", printToConsole: false,
                               file: "DeviceDataManager.swift", function: "test()", line: 1)
            }
            TrioLogger.log(.debug, .pump, "Pump status: changed \(token)", printToConsole: false,
                           file: "DeviceDataManager.swift", function: "test()", line: 1)
            for _ in 0 ..< 3 {
                TrioLogger.log(.warning, .pump, "Pump status: warning \(token)", printToConsole: false,
                               file: "DeviceDataManager.swift", function: "test()", line: 1)
            }
        }
        let records = sink.snapshot().filter { $0.message.contains(token) }
        #expect(records.count == 6)
        #expect(records.filter { $0.level == .warning }.count == 3)
        #expect(records[0].message == "Pump status: \(token)")
        #expect(records[1].message == "Pump status: \(token) [coalesced 99 repeated normal updates]")
        #expect(records[2].message == "Pump status: changed \(token)")
    }

    @Test("Device completions survive suppression and coalesced summary writes into DeviceLogStore") func deviceLogs() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = DeviceLogStore(storageURL: directory.appendingPathComponent("DeviceLog.sqlite"), isProtectedDataAvailable: { true })
        let prefix = "[INFO] PeripheralManager.swift - parseStateUpdate(_:duringReconnect:fullSync:)#256: State update: "
        let normal = prefix + #"{"state":32,"activeAlarms":[],"invalidPayload":false,"truncated":false}"#
        let evidence = prefix + #"{"state":32,"activeAlarms":[],"invalidPayload":false,"truncated":false,"basal":{"rate":1},"storage":{"patchId":123}}"#
        for message in Array(repeating: normal, count: 30) + [evidence, evidence, normal] {
            let error: Error? = await withCheckedContinuation { continuation in
                store.log(managerIdentifier: "Medtrum", deviceIdentifier: "test-pump", type: .delegate, message: message) {
                    continuation.resume(returning: $0)
                }
            }
            #expect(error == nil)
        }
        let records = await store.entries(in: DateInterval(start: Date().addingTimeInterval(-60), end: Date().addingTimeInterval(60)))
        #expect(records.filter { $0.message == evidence }.count == 2)
        #expect(records.filter { $0.message == normal }.count == 2)
        #expect(records.contains { $0.message == "Coalesced 29 repeated Medtrum normal-state packets" })
    }
}
