let baseUnix: TimeInterval = .seconds(1_388_534_400) // 2014-01-01T00:00:00+0000

extension Date {
    static func fromMedtrumSeconds(_ seconds: UInt64) -> Date {
        Date(timeIntervalSince1970: baseUnix + Double(seconds))
    }

    func toMedtrumSeconds() -> Data {
        let clamped = max(0, min(Double(UInt32.max), timeIntervalSince1970 - baseUnix))
        let data = UInt64(clamped)
        return data.toData(length: 4)
    }
}
