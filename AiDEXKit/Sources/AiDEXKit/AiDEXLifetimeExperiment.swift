import Foundation

/// Experimental wire support only. No firmware lifetime extension is claimed by
/// this format check, and the normal reading acceptance limit is unchanged.
public struct AiDEXLifetimeDeviceInfo: Equatable, Sendable {
    public let model: String
    public let firmware: String
    public let reportedDays: Int

    public init?(response: Data) {
        let b = [UInt8](response)
        guard AiDEXNativeProtocol.validResponse(response), b.count >= 20,
              b[0] == 0x10, b[1] == 1 else { return nil }
        let p = Array(b.dropFirst(2).dropLast(2))
        let code = Int(p[0]) | Int(p[1]) << 8
        guard [0, 0x8000].contains(code), p[2] > 0, p[6] > 0 else { return nil }
        let text = p.dropFirst(8).prefix { $0 != 0 }
        guard !text.isEmpty, text.count <= 32, text.allSatisfy({ (32...126).contains($0) }),
              let name = String(bytes: text, encoding: .ascii) else { return nil }
        model = name.trimmingCharacters(in: .whitespaces)
        firmware = "\(p[2]).\(p[3])" // Exactly what 0x10 reports; no invented patch version.
        reportedDays = Int(p[6])
    }

    public var isGX01S: Bool {
        let name = model.uppercased().filter { $0.isLetter || $0.isNumber }
        return ["GX01S", "1034GX01S"].contains(name)
    }
}

public struct AiDEXLifetimeParameterReader: Sendable {
    public private(set) var nextStartIndex = 1
    private var buffer = Data()
    private var lead: UInt8?
    public var completeData: Data? { buffer.count == 168 && nextStartIndex == 85 ? buffer : nil }
    public init() {}

    /// 0x31 + attribute lead + totalWords + one-based word index + data + CRC.
    /// Reject gaps/duplicates/overruns rather than zero-filling a partial table.
    public mutating func append(_ response: Data) -> Bool {
        let b = [UInt8](response)
        guard completeData == nil, AiDEXNativeProtocol.validResponse(response), b.count >= 8,
              b[0] == 0x31, (lead.map({ $0 == b[1] }) ?? true), b[2] == 84,
              Int(b[3]) == nextStartIndex else { return false }
        let chunk = Data(b.dropFirst(4).dropLast(2))
        guard !chunk.isEmpty, chunk.count % 2 == 0, buffer.count + chunk.count <= 168 else { return false }
        lead = b[1] // Separate from raw DP; this is not an invented ACK status.
        buffer.append(chunk)
        nextStartIndex += chunk.count / 2
        return true
    }

    public static func command(startIndex: Int) -> Data? {
        guard (1...84).contains(startIndex) else { return nil }
        return AiDEXLifetimeWritePlan.withCRC(Data([0x31, UInt8(startIndex)]))
    }
}

public struct AiDEXLifetimeWritePlan: Sendable {
    public let original: Data
    public let candidate: Data
    public let targetDays: Int
    public let chunks: [Data]

    public static func days(in data: Data) -> Int? {
        guard data.count == 168 else { return nil }
        let b = [UInt8](data)
        let seconds = UInt32(b[4]) | UInt32(b[5]) << 8 | UInt32(b[6]) << 16 | UInt32(b[7]) << 24
        guard seconds > 0, seconds % 86_400 == 0 else { return nil }
        return Int(seconds / 86_400)
    }

    /// Known GX01S DP version headers from the research snapshot. The original
    /// table is NEVER replaced by a catalog table. Matching this layout is not a
    /// claim that any firmware accepts the experimental target.
    public static func supports(_ data: Data, deviceInfo: AiDEXLifetimeDeviceInfo) -> Bool {
        let headers: [[UInt8]] = [
            [1,0,5,0], [1,0,11,0], [1,1,2,0], [1,2,2,0], [1,3,0,0], [1,3,1,0],
            [1,3,2,0], [1,3,3,0], [1,4,0,5], [1,5,0,0], [1,5,1,0], [1,6,1,0], [1,6,2,0]
        ]
        return deviceInfo.isGX01S && data.count == 168 && headers.contains(Array(data.prefix(4))) &&
            days(in: data).map { (1...30).contains($0) } == true
    }

    public init?(original: Data, deviceInfo: AiDEXLifetimeDeviceInfo, targetDays: Int, maximumWriteLength: Int) {
        guard Self.supports(original, deviceInfo: deviceInfo), let originalDays = Self.days(in: original),
              targetDays > originalDays, targetDays <= 30, maximumWriteLength >= 7 else { return nil }
        self.original = original
        self.targetDays = targetDays
        var modified = original
        let seconds = UInt32(targetDays * 86_400)
        for i in 0..<4 { modified[4 + i] = UInt8(truncatingIfNeeded: seconds >> (8 * i)) }
        candidate = modified
        // CoreBluetooth maximum length already excludes ATT overhead. Subtract
        // opcode,total,index,CRC16 = 5; source-backed raw chunk cap is 160 bytes.
        let size = min(160, maximumWriteLength - 5) & ~1
        guard size >= 2 else { return nil }
        var commands: [Data] = []
        for offset in stride(from: 0, to: modified.count, by: size) {
            let payload = modified.subdata(in: offset..<min(offset + size, modified.count))
            commands.append(Self.withCRC(Data([0x30, 84, UInt8(offset / 2 + 1)]) + payload))
        }
        chunks = commands
    }

    static func withCRC(_ body: Data) -> Data {
        let crc = AiDEXNativeProtocol.crc16(body)
        return body + Data([UInt8(crc & 255), UInt8(crc >> 8)])
    }

    public func verifies(readback: Data, originalStart: Date, confirmedStart: Date?) -> Bool {
        guard readback == candidate, let confirmedStart else { return false }
        return abs(confirmedStart.timeIntervalSince(originalStart)) <= 1
    }

    public static func historyRange(_ response: Data) -> Data? {
        let b = [UInt8](response)
        guard b.count == 10, b[0] == 0x22, b[1] == 1, AiDEXNativeProtocol.validResponse(response) else { return nil }
        return Data(b[2..<8])
    }

    public static func historyPreserved(before: Data, after: Data) -> Bool {
        guard let baseline = historyRange(before), let current = historyRange(after),
              baseline.prefix(4) == current.prefix(4) else { return false }
        return (Int(current[4]) | Int(current[5]) << 8) >= (Int(baseline[4]) | Int(baseline[5]) << 8)
    }
}

/// Wire ACK has no indexed echo. Correlation is one pending write, in one live
/// authenticated connection. Full table readback is the authoritative check.
public struct AiDEXLifetimeWriteTransfer: Sendable {
    private let plan: AiDEXLifetimeWritePlan
    private var next = 0
    private var awaiting = false
    public var allAcknowledged: Bool { next == plan.chunks.count && !awaiting }
    public init(plan: AiDEXLifetimeWritePlan) { self.plan = plan }

    public mutating func takeNextCommand() -> Data? {
        guard !awaiting, next < plan.chunks.count else { return nil }
        awaiting = true
        return plan.chunks[next]
    }

    public mutating func acknowledge(_ response: Data) -> Bool {
        let b = [UInt8](response)
        guard awaiting, b.count == 4, b[0] == 0x30, b[1] == 1,
              AiDEXNativeProtocol.validResponse(response) else { return false }
        awaiting = false
        next += 1
        return true
    }
}

public struct AiDEXLifetimeExperimentStatus: Equatable, Sendable {
    public enum Stage: String, Sendable { case idle, reading, ready, writing, verifying, verified, savedOnly, failed, interrupted, unsupported }
    public var stage: Stage = .idle
    public var deviceInfo: AiDEXLifetimeDeviceInfo?
    public var originalDays: Int?
    public var targetDays: Int?
    public var reportedDays: Int?
    public var originalHash: String?
    public var candidateHash: String?
    public init() {}
}
