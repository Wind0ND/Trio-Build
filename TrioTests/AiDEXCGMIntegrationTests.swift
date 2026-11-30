import Foundation
import LoopKitUI
import Testing
@testable import Trio

@Suite("AiDEX formal CGM integration")
struct AiDEXCGMIntegrationTests {
    @Test("MicroTech AiDEX is a selectable real CGM plugin")
    func catalog() throws {
        let entry = try #require(DeviceCatalog.cgms.first { $0.id == "AiDEXCGMManager" })
        #expect(entry.isSelectableInPicker)
        #expect(entry.cgmType == .plugin)
        #expect(entry.managerType != nil)
        #expect(entry.manufacturer.displayName == "MicroTech")
    }

    @Test("The driver restores separately configured sensors without a hardcoded identifier")
    func separateSensors() throws {
        let entry = try #require(DeviceCatalog.cgms.first { $0.id == "AiDEXCGMManager" })
        let managerType = try #require(entry.managerType)
        let first = try #require(managerType.init(rawState: ["version": 1, "serial": "TEST000001"]))
        let second = try #require(managerType.init(rawState: ["version": 1, "serial": "TEST000002"]))
        #expect(first.pluginIdentifier == "AiDEXCGMManager")
        #expect(first.rawState["serial"] as? String == "TEST000001")
        #expect(second.rawState["serial"] as? String == "TEST000002")
        #expect(managerType.init(rawState: ["version": 1, "serial": ""]) == nil)
        #expect(!first.cgmManagerStatus.hasValidSensorSession)
        #expect(!second.cgmManagerStatus.hasValidSensorSession)
    }
}
