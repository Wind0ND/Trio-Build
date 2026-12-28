import CryptoKit
import Security
import XCTest
@testable import PrivacyAppKit

final class PrivacyCredentialTests: XCTestCase {
    func testPINAndPatternValidation() {
        XCTAssertTrue(PrivacyLockMethod.pin.accepts("0123"))
        XCTAssertFalse(PrivacyLockMethod.pin.accepts("１２３４"))
        XCTAssertFalse(PrivacyLockMethod.pin.accepts("123"))
        XCTAssertTrue(PrivacyLockMethod.pattern.accepts("01258"))
        XCTAssertFalse(PrivacyLockMethod.pattern.accepts("0121"))
        XCTAssertFalse(PrivacyLockMethod.pattern.accepts("0129"))
    }

    func testSaltedCredentialRoundTripRejectsWrongSecret() throws {
        let first = try PrivacyCredential(method: .pin, secret: "0123")
        let second = try PrivacyCredential(method: .pin, secret: "0123")
        XCTAssertNotEqual(first.digest, second.digest)
        XCTAssertTrue(first.accepts("0123"))
        XCTAssertFalse(first.accepts("0124"))
        let decoded = try JSONDecoder().decode(PrivacyCredential.self, from: JSONEncoder().encode(first))
        XCTAssertTrue(decoded.accepts("0123"))
    }

    func testCommonCryptoPBKDF2MatchesReferenceHMACDerivation() throws {
        let salt = Data("0123456789abcdef01234567".utf8)
        let secret = "0123"
        let key = SymmetricKey(data: Data(secret.utf8))
        var block = Data(HMAC<SHA256>.authenticationCode(for: salt + Data([0, 0, 0, 1]), using: key))
        var expected = Array(block)
        for _ in 1 ..< 20_000 {
            block = Data(HMAC<SHA256>.authenticationCode(for: block, using: key))
            for index in expected.indices { expected[index] ^= block[index] }
        }
        let derived = try XCTUnwrap(PrivacyCredential.derive(secret: secret, salt: salt))
        XCTAssertEqual(derived, Data(expected))
    }

    func testResolveConfiguredHealsRestoredUserDefaultsFromKeychainTruth() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        // Simulates iCloud restore where UserDefaults restored `configured = true`, but device-only Keychain is absent.
        defaults.set(true, forKey: PrivacyVault.configuredKey)
        defaults.set(PrivacyLockMethod.pattern.rawValue, forKey: PrivacyVault.methodKey)
        defaults.set(Data([1, 2, 3]), forKey: PrivacyVault.attemptsKey)

        XCTAssertFalse(PrivacyVault.resolveConfigured(keychainStatus: errSecItemNotFound, defaults: defaults))
        XCTAssertFalse(defaults.bool(forKey: PrivacyVault.configuredKey))
        XCTAssertNil(defaults.string(forKey: PrivacyVault.methodKey))
        XCTAssertNil(defaults.data(forKey: PrivacyVault.attemptsKey))

        // Transient Keychain errors (e.g., before first unlock) must preserve existing configured state.
        defaults.set(true, forKey: PrivacyVault.configuredKey)
        XCTAssertTrue(PrivacyVault.resolveConfigured(keychainStatus: errSecInteractionNotAllowed, defaults: defaults))

        // Keychain item present heals missing defaults flag.
        defaults.set(false, forKey: PrivacyVault.configuredKey)
        XCTAssertTrue(PrivacyVault.resolveConfigured(keychainStatus: errSecSuccess, defaults: defaults))
        XCTAssertTrue(defaults.bool(forKey: PrivacyVault.configuredKey))
    }

    func testCooldownSurvivesSerializationAndIsBounded() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        var attempts = PrivacyAttemptState()
        for _ in 0 ..< 5 { attempts.failed(at: now) }
        XCTAssertEqual(attempts.retryAfter.timeIntervalSince(now), 30)
        attempts = try JSONDecoder().decode(PrivacyAttemptState.self, from: JSONEncoder().encode(attempts))
        XCTAssertEqual(attempts.failures, 5)
        for _ in 0 ..< 200 { attempts.failed(at: now) }
        XCTAssertLessThanOrEqual(attempts.retryAfter.timeIntervalSince(now), 900)

        // Far-future stored retryAfter (from forward clock skew) is clamped to 900s, while monotonic lockout resists wall-clock rollback.
        let farFuture = now.addingTimeInterval(86_400 * 365)
        XCTAssertEqual(
            PrivacyVault.effectiveRetryAfter(storedRetryAfter: farFuture, monotonicRemaining: 0, now: now),
            now.addingTimeInterval(900)
        )
        XCTAssertEqual(
            PrivacyVault.effectiveRetryAfter(storedRetryAfter: .distantPast, monotonicRemaining: 45, now: now),
            now.addingTimeInterval(45)
        )
    }

    func testVersion1Legacy20kAndVersion2Upgraded100kCredentialsBothVerify() throws {
        let v2 = try PrivacyCredential(method: .pin, secret: "0123")
        XCTAssertEqual(v2.version, 2)
        XCTAssertEqual(v2.iterations, 100_000)
        XCTAssertTrue(v2.accepts("0123"))

        let legacyJSON: [String: Any] = [
            "version": 1,
            "method": "pin",
            "salt": Data(repeating: 7, count: 24).base64EncodedString(),
            "digest": try XCTUnwrap(PrivacyCredential.derive(secret: "9876", salt: Data(repeating: 7, count: 24), iterations: 20_000)).base64EncodedString()
        ]
        let legacyData = try JSONSerialization.data(withJSONObject: legacyJSON)
        let v1 = try JSONDecoder().decode(PrivacyCredential.self, from: legacyData)
        XCTAssertTrue(v1.accepts("9876"))
        XCTAssertFalse(v1.accepts("0123"))
    }
}
