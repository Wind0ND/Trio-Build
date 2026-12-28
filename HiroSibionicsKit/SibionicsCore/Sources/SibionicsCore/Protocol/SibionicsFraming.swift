import Foundation

/// Plaintext `AA 55` framing used by the Chinese SiBionics family, ported from
/// `buildChineseDataRequest` / `parseChinese` in `SibionicsProtocol.kt` and the
/// Chinese builder/parser in `SiBionicsProtocol.swift`.
///
/// Frame layout: `AA 55 <command> <payload...> <checksum>`. The checksum is the
/// two's complement of the sum of every preceding byte, so the sum of the whole
/// frame is `0` modulo 256 (`AA + 55 + <command>` alone gives the four-byte
/// reset frame `AA 55 10 F1`).
public enum SibionicsFraming {
    private static let header: (first: UInt8, second: UInt8) = (0xAA, 0x55)

    /// Two's complement of the byte sum, truncated to one byte.
    public static func checksum(_ payload: [UInt8]) -> UInt8 {
        var sum: UInt8 = 0
        for byte in payload { sum = sum &+ byte }
        return (~sum) &+ 1
    }

    /// Build a frame from a command and its payload.
    public static func aa55(command: UInt8, payload: [UInt8]) -> [UInt8] {
        var frame: [UInt8] = [header.first, header.second, command]
        frame.append(contentsOf: payload)
        frame.append(checksum(frame))
        return frame
    }

    /// Verify a frame and return its command and payload, or `nil` when the
    /// header, the minimum length or the checksum does not hold.
    public static func parse(_ bytes: [UInt8]) -> (command: UInt8, payload: [UInt8])? {
        // Header(2) + command(1) + checksum(1) is the shortest frame.
        guard bytes.count >= 4,
              bytes[0] == header.first,
              bytes[1] == header.second
        else { return nil }

        let body = Array(bytes[0 ..< (bytes.count - 1)])
        guard checksum(body) == bytes[bytes.count - 1] else { return nil }

        return (bytes[2], Array(bytes[3 ..< (bytes.count - 1)]))
    }
}
