import CommonCrypto
import Foundation
import Security

public enum PrivacyLockMethod: String, CaseIterable, Codable, Sendable {
    case pin, pattern

    public func accepts(_ secret: String) -> Bool {
        switch self {
        case .pin:
            return secret.utf8.count == 4 && secret.utf8.allSatisfy { (48 ... 57).contains($0) }
        case .pattern:
            return (4 ... 9).contains(secret.count)
                && secret.utf8.allSatisfy { (48 ... 56).contains($0) }
                && Set(secret).count == secret.count
        }
    }
}

struct PrivacyCredential: Codable {
    let version: Int
    let method: PrivacyLockMethod
    let salt: Data
    let digest: Data

    init(method: PrivacyLockMethod, secret: String) throws {
        guard method.accepts(secret) else { throw PrivacyVaultError.invalidCredential }
        var salt = Data(count: 24)
        let result = salt.withUnsafeMutableBytes { bytes in
            SecRandomCopyBytes(kSecRandomDefault, bytes.count, bytes.baseAddress!)
        }
        guard result == errSecSuccess else { throw PrivacyVaultError.storage }
        guard let derived = Self.derive(secret: secret, salt: salt) else {
            throw PrivacyVaultError.storage
        }
        version = 1
        self.method = method
        self.salt = salt
        digest = derived
    }

    func accepts(_ secret: String) -> Bool {
        guard version == 1, salt.count == 24, digest.count == 32, method.accepts(secret),
              let candidate = Self.derive(secret: secret, salt: salt)
        else { return false }
        return zip(candidate, digest).reduce(UInt8(0)) { $0 | ($1.0 ^ $1.1) } == 0
    }

    /// PBKDF2-HMAC-SHA256, one 32-byte block. The salt/digest live only in Keychain.
    static func derive(secret: String, salt: Data) -> Data? {
        let password = Array(secret.utf8)
        var output = Data(count: 32)
        let status = output.withUnsafeMutableBytes { outputBytes in
            salt.withUnsafeBytes { saltBytes in
                password.withUnsafeBytes { passwordBytes in
                    CCKeyDerivationPBKDF(
                        CCPBKDFAlgorithm(kCCPBKDF2),
                        passwordBytes.baseAddress?.assumingMemoryBound(to: CChar.self),
                        password.count,
                        saltBytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
                        salt.count,
                        CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
                        20_000,
                        outputBytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
                        32
                    )
                }
            }
        }
        return status == kCCSuccess ? output : nil
    }
}

enum PrivacyVaultError: Error {
    case invalidCredential, storage
}

enum PrivacyVerifyResult: Equatable {
    case matched
    case mismatched(retryAfter: Date?)
    case lockedOut(retryAfter: Date)
}

struct PrivacyAttemptState: Codable {
    var failures = 0
    var retryAfter = Date.distantPast

    mutating func failed(at now: Date) {
        failures = min(100, failures + 1)
        if failures >= 5 {
            retryAfter = now.addingTimeInterval(min(900, 30 * pow(2, Double(min(5, failures - 5)))))
        }
    }
}

enum PrivacyVault {
    static let configuredKey = "privacy.lock.configured"
    static let methodKey = "privacy.lock.method"
    static let attemptsKey = "privacy.lock.attempts"

    static var configured: Bool {
        var checkQuery = query
        checkQuery[kSecReturnAttributes as String] = true
        checkQuery[kSecMatchLimit as String] = kSecMatchLimitOne
        var ignored: CFTypeRef?
        let status = SecItemCopyMatching(checkQuery as CFDictionary, &ignored)
        return resolveConfigured(keychainStatus: status)
    }

    static func resolveConfigured(keychainStatus: OSStatus, defaults: UserDefaults = .standard) -> Bool {
        switch keychainStatus {
        case errSecSuccess:
            if !defaults.bool(forKey: configuredKey) {
                defaults.set(true, forKey: configuredKey)
            }
            return true
        case errSecItemNotFound:
            if defaults.bool(forKey: configuredKey) {
                defaults.set(false, forKey: configuredKey)
                defaults.removeObject(forKey: methodKey)
                defaults.removeObject(forKey: attemptsKey)
            }
            return false
        default:
            return defaults.bool(forKey: configuredKey)
        }
    }

    static var method: PrivacyLockMethod {
        PrivacyLockMethod(rawValue: UserDefaults.standard.string(forKey: methodKey) ?? "") ?? .pin
    }

    static var attempts: PrivacyAttemptState {
        get {
            guard let data = UserDefaults.standard.data(forKey: attemptsKey),
                  let value = try? JSONDecoder().decode(PrivacyAttemptState.self, from: data)
            else { return PrivacyAttemptState() }
            return value
        }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: attemptsKey) }
    }

    private static var query: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: (Bundle.main.bundleIdentifier ?? "Trio") + ".privacy-lock",
            kSecAttrAccount as String: "viewing-lock"
        ]
    }

    static func configure(method: PrivacyLockMethod, secret: String) throws {
        let record = try PrivacyCredential(method: method, secret: secret)
        let data = try JSONEncoder().encode(record)
        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            guard SecItemAdd(query.merging(attributes) { _, new in new } as CFDictionary, nil) == errSecSuccess else {
                throw PrivacyVaultError.storage
            }
        } else if status != errSecSuccess {
            throw PrivacyVaultError.storage
        }
        UserDefaults.standard.set(method.rawValue, forKey: methodKey)
        UserDefaults.standard.set(true, forKey: configuredKey)
        attempts = PrivacyAttemptState()
    }

    static func verify(_ secret: String, now: Date = Date()) throws -> PrivacyVerifyResult {
        let currentAttempts = attempts
        guard now >= currentAttempts.retryAfter else {
            return .lockedOut(retryAfter: currentAttempts.retryAfter)
        }
        var readQuery = query
        readQuery[kSecReturnData as String] = true
        readQuery[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(readQuery as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let record = try? JSONDecoder().decode(PrivacyCredential.self, from: data)
        else { throw PrivacyVaultError.storage }
        if record.accepts(secret) {
            attempts = PrivacyAttemptState()
            return .matched
        }
        var nextAttempts = currentAttempts
        nextAttempts.failed(at: now)
        attempts = nextAttempts
        return .mismatched(retryAfter: nextAttempts.retryAfter > now ? nextAttempts.retryAfter : nil)
    }

    static func clear() throws {
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw PrivacyVaultError.storage }
        UserDefaults.standard.set(false, forKey: configuredKey)
        UserDefaults.standard.removeObject(forKey: methodKey)
        attempts = PrivacyAttemptState()
    }
}
