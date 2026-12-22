import Foundation

public struct AiDEXNativeReading: Equatable, Sendable {
    public let elapsedMinutes: Int
    public let glucoseMgdL: Double

    public init(elapsedMinutes: Int, glucoseMgdL: Double) {
        self.elapsedMinutes = elapsedMinutes
        self.glucoseMgdL = glucoseMgdL
    }
}

public enum AiDEXNativeProtocol {
    public static func decodeGlucose(
        _ plaintext: Data,
        maximumActiveMinutes: Int = AiDEXProtocol.maximumActiveMinutes
    ) -> AiDEXNativeReading? {
        let bytes = [UInt8](plaintext)
        guard bytes.count == 17,
              crc16(Data(bytes.prefix(15))) == UInt16(bytes[15]) | UInt16(bytes[16]) << 8 else { return nil }
        let scale: Double
        switch bytes[0] {
        case 0x01, 0xA1, 0xA4, 0x5B, 0xD7: scale = 1
        case 0xD2: scale = 0.5
        default: return nil
        }
        let minute = Int(bytes[4]) | Int(bytes[5]) << 8
        let packed = UInt16(bytes[6]) | UInt16(bytes[7]) << 8
        // Native instant type 1 has a zero subtype/status and a warmup bit.
        // Type 3 (sensor ended) and type 4 (heartbeat) are never readings.
        if bytes[0] == 0x01 {
            guard bytes[1] == 0, bytes[2] == 0, packed & 0x0400 == 0 else { return nil }
        }
        let raw = packed & 0x03FF
        let value = Double(raw) * scale
        guard minute > 0, minute < maximumActiveMinutes,
              packed != 0xFFFF, packed & 0x8000 != 0, raw != 0x03FF,
              (20...500).contains(value) else { return nil }
        return AiDEXNativeReading(elapsedMinutes: minute, glucoseMgdL: value)
    }

    public static func crc16(_ bytes: Data) -> UInt16 {
        var crc: UInt16 = 0xFFFF
        for byte in bytes {
            crc ^= UInt16(byte) << 8
            for _ in 0..<8 { crc = crc & 0x8000 == 0 ? crc &<< 1 : (crc &<< 1) ^ 0x1021 }
        }
        return crc
    }

    public static func crc8(_ bytes: Data) -> UInt8 {
        var crc: UInt8 = 0
        for byte in bytes {
            crc ^= byte
            for _ in 0..<8 { crc = crc & 1 == 0 ? crc >> 1 : (crc >> 1) ^ 0x8C }
        }
        return crc
    }

    /// Only read-only query commands used by this driver are exposed.
    public static func command(_ opcode: UInt8) -> Data? {
        guard [0x10, 0x11, 0x21].contains(opcode) else { return nil }
        let crc = crc16(Data([opcode]))
        return Data([opcode, UInt8(crc & 255), UInt8(crc >> 8)])
    }

    public static func validResponse(_ data: Data) -> Bool {
        let bytes = [UInt8](data)
        guard bytes.count >= 4 else { return false }
        return crc16(Data(bytes.dropLast(2))) == UInt16(bytes[bytes.count-2]) | UInt16(bytes[bytes.count-1]) << 8
    }

    public static func autoUpdateCommand() -> Data {
        let body = Data([0x34, 0x01])
        let crc = crc16(body)
        return body + Data([UInt8(crc & 255), UInt8(crc >> 8)])
    }

    /// SET_NEW_SENSOR from the public JetFoxy/AidexKit protocol implementation.
    /// UTC with an explicit zero timezone/DST avoids applying DST twice.
    /// This builder is separate from the read-only command allowlist; only an
    /// explicit activation session may send it after a verified empty clock.
    public static func activationCommand(startedAt date: Date) -> Data? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let year = calendar.component(.year, from: date)
        guard (2020...2100).contains(year) else { return nil }
        let body = Data([0x20, UInt8(year & 255), UInt8(year >> 8),
                         UInt8(calendar.component(.month, from: date)), UInt8(calendar.component(.day, from: date)),
                         UInt8(calendar.component(.hour, from: date)), UInt8(calendar.component(.minute, from: date)),
                         UInt8(calendar.component(.second, from: date)), 0, 0])
        let crc = crc16(body)
        return body + Data([UInt8(crc & 255), UInt8(crc >> 8)])
    }

    public static func activationAccepted(_ data: Data) -> Bool {
        let bytes = [UInt8](data)
        if bytes.count == 2 {
            return bytes[0] == 0x20 && bytes[1] == 1
        }
        return bytes.count == 4 && validResponse(data) && bytes[0] == 0x20 && bytes[1] == 1
    }

    /// Connected 0x11 replies carry the same measurement fields as advertisements.
    /// Call only after verifying the complete encrypted response's CRC16.
    public static func connectedBroadcast(
        _ response: Data,
        maximumActiveMinutes: Int = AiDEXProtocol.maximumActiveMinutes
    ) -> AiDEXNativeReading? {
        guard validResponse(response) else { return nil }
        let bytes = [UInt8](response)
        guard bytes[0] == 0x11, bytes[1] == 1 else { return nil }
        let payload = Data(bytes.dropFirst(2).dropLast(2))
        guard [10, 16, 20].contains(payload.count) else { return nil }
        if payload.count == 20 {
            guard case let .success(reading) = AiDEXFrameDecoder.decode(
                manufacturerData: Data([0x59, 0]) + payload,
                maximumActiveMinutes: maximumActiveMinutes
            ), reading.activeMinutes > 0, (20 ... 500).contains(reading.glucoseMgdL) else { return nil }
            return AiDEXNativeReading(elapsedMinutes: reading.activeMinutes, glucoseMgdL: Double(reading.glucoseMgdL))
        }
        let p = [UInt8](payload)
        let minute = Int(p[0]) | Int(p[1]) << 8
        let word = UInt16(p[5]) | UInt16(p[6]) << 8
        let glucose = Double(word & 0x03FF)
        guard p[2] == 0, minute > 0, minute < maximumActiveMinutes, word != 0xFFFF,
              word & 0x8000 != 0, (20...500).contains(glucose) else { return nil }
        return AiDEXNativeReading(elapsedMinutes: minute, glucoseMgdL: glucose)
    }

    /// Exact Bluetooth CGM Date Time, or a CRC-verified 0x21 success reply.
    /// Both carry a signed quarter-hour timezone and DST; never infer a clock
    /// by searching arbitrary response bytes or substituting the receive time.
    public static func sessionStart(_ data: Data) -> Date? {
        let bytes: [UInt8]
        if data.count == 13 {
            let reply = [UInt8](data)
            guard validResponse(data), reply[0] == 0x21, reply[1] == 1 else { return nil }
            bytes = Array(reply.dropFirst(2).dropLast(2))
        } else { bytes = [UInt8](data) }
        guard bytes.count == 9 else { return nil }
        let year = Int(bytes[0]) | Int(bytes[1]) << 8
        let zone = Int(Int8(bitPattern: bytes[7]))
        guard (2020...2100).contains(year), (-48...56).contains(zone), [0,2,4,8].contains(bytes[8]),
              (1...12).contains(bytes[2]), (1...31).contains(bytes[3]), bytes[4] < 24,
              bytes[5] < 60, bytes[6] < 60 else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        guard let tz = TimeZone(secondsFromGMT: (zone + Int(bytes[8])) * 900) else { return nil }
        calendar.timeZone = tz
        let components = DateComponents(year: year, month: Int(bytes[2]), day: Int(bytes[3]),
                                        hour: Int(bytes[4]), minute: Int(bytes[5]), second: Int(bytes[6]))
        guard let date = calendar.date(from: components) else { return nil }
        let fields: [Calendar.Component] = [.year, .month, .day, .hour, .minute, .second]
        guard fields.map({ calendar.component($0, from: date) }) ==
            [year, Int(bytes[2]), Int(bytes[3]), Int(bytes[4]), Int(bytes[5]), Int(bytes[6])] else { return nil }
        return date
    }
}

public struct AiDEXDirectTimeline: Equatable, Codable, Sendable {
    public static let clockDriftTolerance: TimeInterval = 120

    public let startedAt: Date
    public private(set) var lastAcceptedMinute: Int?
    public let maximumActiveMinutes: Int

    private enum CodingKeys: String, CodingKey {
        case startedAt, lastAcceptedMinute, maximumActiveMinutes
    }

    public init(
        startedAt: Date,
        lastAcceptedMinute: Int? = nil,
        maximumActiveMinutes: Int = AiDEXProtocol.maximumActiveMinutes
    ) {
        self.startedAt = startedAt
        self.lastAcceptedMinute = lastAcceptedMinute
        self.maximumActiveMinutes = maximumActiveMinutes
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        startedAt = try container.decode(Date.self, forKey: .startedAt)
        lastAcceptedMinute = try container.decodeIfPresent(Int.self, forKey: .lastAcceptedMinute)
        maximumActiveMinutes = try container.decodeIfPresent(Int.self, forKey: .maximumActiveMinutes)
            ?? AiDEXProtocol.maximumActiveMinutes
    }

    public mutating func accept(_ reading: AiDEXNativeReading, receivedAt: Date) -> Date? {
        guard reading.elapsedMinutes > 0, reading.elapsedMinutes < maximumActiveMinutes,
              (20...500).contains(reading.glucoseMgdL),
              receivedAt.timeIntervalSince(startedAt) < TimeInterval(maximumActiveMinutes) * 60,
              lastAcceptedMinute.map({ reading.elapsedMinutes > $0 }) ?? true else { return nil }
        let sampleDate = startedAt.addingTimeInterval(TimeInterval(reading.elapsedMinutes) * 60)
        let age = receivedAt.timeIntervalSince(sampleDate)
        guard age >= -Self.clockDriftTolerance, age < 360 else { return nil }
        lastAcceptedMinute = reading.elapsedMinutes
        return min(sampleDate, receivedAt)
    }
}
