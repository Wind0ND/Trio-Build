import CryptoKit
import Foundation

struct WatchNightscoutCredentials: Codable, Hashable, Sendable {
    static let urlKey = "url"
    static let secretHashKey = "secretHash"

    let url: URL
    let secretHash: String

    init(url: URL, secretHash: String) {
        self.url = url
        self.secretHash = secretHash
    }

    init?(dictionary: [String: String]) {
        guard let string = dictionary[Self.urlKey], let url = URL(string: string), url.host != nil,
              let secretHash = dictionary[Self.secretHashKey], !secretHash.isEmpty
        else { return nil }
        self.init(url: url, secretHash: secretHash)
    }

    /// The pre-v2 queue has no verifiable owner. Never adopt it for a newly selected account.
    /// Keep both the destination and the API secret hash out of preference names.
    var pendingKey: String {
        let identity = Data((url.absoluteString + "\n" + secretHash).utf8)
        let fingerprint = SHA256.hash(data: identity).map { String(format: "%02x", $0) }.joined()
        return "WatchNightscoutUploader.pending.v2." + fingerprint
    }

    var dictionary: [String: String] {
        [Self.urlKey: url.absoluteString, Self.secretHashKey: secretHash]
    }
}

/// The generation changes even when the same account is turned off and on again.
/// A completion from an old batch can neither submit nor finish its successor.
struct WatchNightscoutTransfers {
    private(set) var generation: UUID?
    private(set) var active: UUID?

    mutating func revoke() {
        generation = UUID()
        active = nil
    }

    mutating func begin(for expected: UUID?) -> UUID? {
        guard generation == expected, active == nil else { return nil }
        let token = UUID()
        active = token
        return token
    }

    mutating func finish(_ token: UUID) {
        if active == token { active = nil }
    }
}
