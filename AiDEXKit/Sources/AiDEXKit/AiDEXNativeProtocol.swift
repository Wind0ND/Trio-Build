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
    public static func decodeGlucose(_ plaintext: Data) -> AiDEXNativeReading? {
        let bytes = [UInt8](plaintext)
        guard bytes.count == 17,
              crc16(Data(bytes.prefix(15))) == UInt16(bytes[15]) | UInt16(bytes[16]) << 8 else { return nil }
        let scale: Double
        switch bytes[0] {
        case 0xA1, 0xA4, 0x5B, 0xD7: scale = 1
        case 0xD2: scale = 0.5
        default: return nil
        }
        let minute = Int(bytes[4]) | Int(bytes[5]) << 8
        let packed = UInt16(bytes[6]) | UInt16(bytes[7]) << 8
        let raw = packed & 0x03FF
        let value = Double(raw) * scale
        guard minute > 0, minute < AiDEXProtocol.maximumActiveMinutes,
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

    /// Bluetooth CGM Date Time + signed quarter-hour timezone + DST.
    public static func sessionStart(_ data: Data) -> Date? {
        let bytes = [UInt8](data)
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
    public let startedAt: Date
    public private(set) var lastAcceptedMinute: Int?

    public init(startedAt: Date, lastAcceptedMinute: Int? = nil) {
        self.startedAt = startedAt
        self.lastAcceptedMinute = lastAcceptedMinute
    }

    public mutating func accept(_ reading: AiDEXNativeReading, receivedAt: Date) -> Date? {
        guard reading.elapsedMinutes > 0, reading.elapsedMinutes < AiDEXProtocol.maximumActiveMinutes,
              (20...500).contains(reading.glucoseMgdL),
              lastAcceptedMinute.map({ reading.elapsedMinutes > $0 }) ?? true else { return nil }
        let sampleDate = startedAt.addingTimeInterval(TimeInterval(reading.elapsedMinutes) * 60)
        let age = receivedAt.timeIntervalSince(sampleDate)
        guard age >= 0, age < 360 else { return nil }
        lastAcceptedMinute = reading.elapsedMinutes
        return sampleDate
    }
}
