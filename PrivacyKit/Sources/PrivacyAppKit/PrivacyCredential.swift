import CommonCrypto
#if canImport(Darwin)
import Darwin
#endif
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
    static let currentIterations: UInt32 = 100_000
    static let legacyIterations: UInt32 = 20_000

    let version: Int
    let method: PrivacyLockMethod
    let salt: Data
    let digest: Data
    let iterations: Int?

    init(method: PrivacyLockMethod, secret: String, iterations: UInt32 = Self.currentIterations) throws {
        guard method.accepts(secret) else { throw PrivacyVaultError.invalidCredential }
        var salt = Data(count: 24)
        let result = salt.withUnsafeMutableBytes { bytes in
            SecRandomCopyBytes(kSecRandomDefault, bytes.count, bytes.baseAddress!)
        }
        guard result == errSecSuccess else { throw PrivacyVaultError.storage }
        guard let derived = Self.derive(secret: secret, salt: salt, iterations: iterations) else {
            throw PrivacyVaultError.storage
        }
        version = 2
        self.method = method
        self.salt = salt
        digest = derived
        self.iterations = Int(iterations)
    }

    func accepts(_ secret: String) -> Bool {
        let resolvedIterations: UInt32
        switch version {
        case 1:
            resolvedIterations = Self.legacyIterations
        case 2:
            guard let count = iterations, count >= Int(Self.legacyIterations), count <= 1_000_000 else { return false }
            resolvedIterations = UInt32(count)
        default:
            return false
        }
        guard salt.count == 24, digest.count == 32, method.accepts(secret),
              let candidate = Self.derive(secret: secret, salt: salt, iterations: resolvedIterations)
        else { return false }
        return zip(candidate, digest).reduce(UInt8(0)) { $0 | ($1.0 ^ $1.1) } == 0
    }

    /// PBKDF2-HMAC-SHA256, one 32-byte block. The salt/digest live only in Keychain.
    static func derive(secret: String, salt: Data, iterations: UInt32 = Self.legacyIterations) -> Data? {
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
                        iterations,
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
    static let maxLockoutSeconds: TimeInterval = 900
    private static let attemptsLock = NSLock()
    private static var monotonicLockoutDeadline: TimeInterval = 0

    private static func monotonicNow() -> TimeInterval {
        #if canImport(Darwin)
        return TimeInterval(clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)) / 1_000_000_000
        #else
        return ProcessInfo.processInfo.systemUptime
        #endif
    }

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
            if defaults === UserDefaults.standard {
                SecItemDelete(attemptsQuery as CFDictionary)
                attemptsLock.withLock { monotonicLockoutDeadline = 0 }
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
            var readQuery = attemptsQuery
            readQuery[kSecReturnData as String] = true
            readQuery[kSecMatchLimit as String] = kSecMatchLimitOne
            var result: CFTypeRef?
            if SecItemCopyMatching(readQuery as CFDictionary, &result) == errSecSuccess,
               let data = result as? Data,
               let value = try? JSONDecoder().decode(PrivacyAttemptState.self, from: data)
            {
                return value
            }
            guard let data = UserDefaults.standard.data(forKey: attemptsKey),
                  let value = try? JSONDecoder().decode(PrivacyAttemptState.self, from: data)
            else { return PrivacyAttemptState() }
            return value
        }
        set {
            if newValue.failures == 0 && newValue.retryAfter == .distantPast {
                SecItemDelete(attemptsQuery as CFDictionary)
                UserDefaults.standard.removeObject(forKey: attemptsKey)
                attemptsLock.withLock { monotonicLockoutDeadline = 0 }
                return
            }
            guard let data = try? JSONEncoder().encode(newValue) else { return }
            let attributes: [String: Any] = [
                kSecValueData as String: data,
                kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            ]
            let status = SecItemUpdate(attemptsQuery as CFDictionary, attributes as CFDictionary)
            if status == errSecItemNotFound {
                let added = SecItemAdd(attemptsQuery.merging(attributes) { _, new in new } as CFDictionary, nil)
                if added == errSecSuccess {
                    UserDefaults.standard.removeObject(forKey: attemptsKey)
                } else {
                    UserDefaults.standard.set(data, forKey: attemptsKey)
                }
            } else if status == errSecSuccess {
                UserDefaults.standard.removeObject(forKey: attemptsKey)
            } else {
                UserDefaults.standard.set(data, forKey: attemptsKey)
            }
        }
    }

    private static var query: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: (Bundle.main.bundleIdentifier ?? "Trio") + ".privacy-lock",
            kSecAttrAccount as String: "viewing-lock"
        ]
    }

    private static var attemptsQuery: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: (Bundle.main.bundleIdentifier ?? "Trio") + ".privacy-lock",
            kSecAttrAccount as String: "viewing-lock-attempts"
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

    static func effectiveRetryAfter(
        storedRetryAfter: Date,
        monotonicRemaining: TimeInterval,
        now: Date
    ) -> Date {
        let clampedWall = storedRetryAfter == .distantPast
            ? Date.distantPast
            : min(storedRetryAfter, now.addingTimeInterval(maxLockoutSeconds))
        let monotonicWall = monotonicRemaining > 0
            ? now.addingTimeInterval(min(maxLockoutSeconds, monotonicRemaining))
            : Date.distantPast
        return max(clampedWall, monotonicWall)
    }

    static func verify(_ secret: String, now: Date = Date()) throws -> PrivacyVerifyResult {
        var currentAttempts = attempts
        let monoNow = monotonicNow()
        let monoRemaining: TimeInterval = attemptsLock.withLock {
            max(0, monotonicLockoutDeadline - monoNow)
        }
        let activeRetryAfter = effectiveRetryAfter(
            storedRetryAfter: currentAttempts.retryAfter,
            monotonicRemaining: abs(now.timeIntervalSinceNow) < 5 ? monoRemaining : 0,
            now: now
        )
        if currentAttempts.retryAfter > now.addingTimeInterval(maxLockoutSeconds) {
            currentAttempts.retryAfter = activeRetryAfter
            attempts = currentAttempts
        }
        guard now >= activeRetryAfter else {
            return .lockedOut(retryAfter: activeRetryAfter)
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
        let lockoutDuration = max(0, min(maxLockoutSeconds, nextAttempts.retryAfter.timeIntervalSince(now)))
        if lockoutDuration > 0 {
            attemptsLock.withLock {
                monotonicLockoutDeadline = max(monotonicLockoutDeadline, monoNow + lockoutDuration)
            }
        }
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
