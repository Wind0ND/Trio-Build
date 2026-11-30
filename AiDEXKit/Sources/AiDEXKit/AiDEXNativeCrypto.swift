import Foundation

public enum AiDEXNativeCrypto {
    public struct Material: Equatable, Sendable {
        public let challenge: Data
        public let iv: Data
    }
    public static func material(serial: String) -> Material? { nil }
    public static func encrypt(_ data: Data, key: Data, iv: Data) -> Data? { nil }
    public static func decrypt(_ data: Data, key: Data, iv: Data) -> Data? { nil }
    public static func sessionKey(bond: Data, pairKey: Data, iv: Data) -> Data? { nil }
}
