import Foundation

/// Version-1 probe calibration, ported from `SibionicsProbeSensitivity.kt`
/// (the official `connect_decode` / `sens_decode` routines).
public enum SibionicsProbeSensitivity {
    private static let alphabet = Array("123456789ACDEFGHJKLMNPQRSTUVWXYZ")
    private static let identityBits = [1, 2, 3, 4, 18, 6, 7, 8, 9, 19, 11, 12, 13, 14, 16, 17, 0, 5, 10, 15]
    private static let sensitivityBits = [7, 8, 9, 0, 1, 2, 4, 5, 6, 3]

    public static func decode(_ code: String?) -> Float? {
        guard let code, code.utf16.count == 14 else { return nil }

        var values: [Int] = []
        values.reserveCapacity(14)
        for unit in code.utf16 {
            guard unit < 128,
                  let scalar = Unicode.Scalar(unit),
                  let index = alphabet.firstIndex(of: Character(scalar))
            else { return nil }
            values.append(index)
        }

        guard (values[7] + values[11]) % 32 == 1 else { return nil }

        var batch = [Int]()
        for index in 0..<4 {
            batch.append((values[index] + values[index + 8]) % 32)
        }
        var sensitivity = [Int]()
        for index in 0..<3 {
            sensitivity.append((values[index] + values[index + 4] + values[index + 8]) % 32)
        }
        var checksum = 0
        for value in batch {
            checksum += value
        }
        for index in 8..<12 {
            checksum += values[index]
        }
        for value in sensitivity {
            checksum += value
        }
        let expectedChecksum = values[12] * 32 + values[13]
        guard checksum % 1024 == expectedChecksum else { return nil }

        // connect_decode ignores its batch/serial routines' error returns. Require
        // both inner checksums as well, rather than accepting a partial decode.
        let batchBits = permute(batch, identityBits)
        let year = batchBits >> 15
        let month = (batchBits >> 11) & 15
        let lot = (batchBits >> 4) & 127
        guard (1...12).contains(month),
              (year + month + lot) % 16 == (batchBits & 15)
        else { return nil }

        let serialBits = permute(Array(values[8..<12]), identityBits)
        let serial = serialBits >> 4
        let serialChecksum = serial / 2400 + (serial % 2400) / 100 + (serial % 100) / 10 + serial % 10
        guard serialChecksum % 16 == (serialBits & 15) else { return nil }

        let packed = sensitivity[0] * 32 + sensitivity[1]
        let hundredths = permute(Array(sensitivity[0..<2]), sensitivityBits)
        guard hundredths < 1000 else { return nil }
        let digitSum = packed / 100 + (packed / 10) % 10 + packed % 10
        guard sensitivity[2] == (hundredths % 4) * 8 + digitSum % 8 else { return nil }

        let value = Float(hundredths) / 100
        return SibionicsSensitivity.isSupported(value) ? value : nil
    }

    private static func permute(_ values: [Int], _ order: [Int]) -> Int {
        var packed = 0
        for value in values {
            packed = (packed << 5) | value
        }
        var result = 0
        for bit in order {
            result = (result << 1) | ((packed >> (order.count - 1 - bit)) & 1)
        }
        return result
    }
}
