import Foundation
#if canImport(CommonCrypto) && canImport(CryptoKit)
import CommonCrypto
import CryptoKit
#endif

public enum AiDEXNativeCrypto {
    public struct Material: Equatable, Sendable {
        public let challenge: Data
        public let iv: Data
    }
    public static func material(serial: String) -> Material? {
        guard let serial = AiDEXSerialMatcher.normalizedSerial(serial), serial.utf8.count == 10 else { return nil }
        let chars = Array(serial.utf8)
        guard chars.allSatisfy({ (48...57).contains($0) || (65...90).contains($0) }) else { return nil }
        #if canImport(CommonCrypto) && canImport(CryptoKit)
        let values = chars.map { Int($0 <= 57 ? $0 - 48 : $0 - 65 + 10) }
        let challenge = Data(values.map { UInt8(truncatingIfNeeded: $0 * 13 + 61) })
        let iv = Data(values.map { UInt8(truncatingIfNeeded: $0 * 17 + 19) })
        return Material(challenge: Data(Insecure.MD5.hash(data: challenge)), iv: Data(Insecure.MD5.hash(data: iv)))
        #else
        return nil
        #endif
    }

    public static func encrypt(_ data: Data, key: Data, iv: Data) -> Data? {
        cfb(data, key: key, iv: iv, decrypting: false)
    }

    public static func decrypt(_ data: Data, key: Data, iv: Data) -> Data? {
        cfb(data, key: key, iv: iv, decrypting: true)
    }

    public static func sessionKey(bond: Data, pairKey: Data, iv: Data) -> Data? {
        guard bond.count == 17, let body = decrypt(bond, key: pairKey, iv: iv) else { return nil }
        let key = Data(body.prefix(16))
        guard body.last == AiDEXNativeProtocol.crc8(key) else { return nil }
        return key
    }

    /// Standard CFB128. Each protocol message restarts with its sensor-specific IV.
    private static func cfb(_ data: Data, key: Data, iv: Data, decrypting: Bool) -> Data? {
        guard key.count == 16, iv.count == 16, !data.isEmpty else { return nil }
        #if canImport(CommonCrypto) && canImport(CryptoKit)
        let input = [UInt8](data)
        var output = [UInt8](repeating: 0, count: input.count)
        var feedback = [UInt8](iv)
        for offset in stride(from: 0, to: input.count, by: 16) {
            var block = [UInt8](repeating: 0, count: 16)
            var moved = 0
            let status = key.withUnsafeBytes { keyBytes in
                feedback.withUnsafeBytes { source in
                    block.withUnsafeMutableBytes { destination in
                        CCCrypt(CCOperation(kCCEncrypt), CCAlgorithm(kCCAlgorithmAES), CCOptions(kCCOptionECBMode),
                                keyBytes.baseAddress, key.count, nil, source.baseAddress, 16,
                                destination.baseAddress, 16, &moved)
                    }
                }
            }
            guard status == kCCSuccess, moved == 16 else { return nil }
            let count = min(16, input.count - offset)
            for index in 0..<count { output[offset + index] = input[offset + index] ^ block[index] }
            if count == 16 {
                feedback = Array((decrypting ? input : output)[offset..<offset+16])
            }
        }
        return Data(output)
        #else
        return nil
        #endif
    }
}
