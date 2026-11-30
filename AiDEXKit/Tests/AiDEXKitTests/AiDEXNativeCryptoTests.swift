import Foundation
import XCTest
@testable import AiDEXKit

final class AiDEXNativeCryptoTests: XCTestCase {
    private func hex(_ s: String) -> Data {
        let chars = Array(s)
        return Data(stride(from: 0, to: chars.count, by: 2).map { UInt8(String(chars[$0...$0+1]), radix: 16)! })
    }
    // NIST SP 800-38A F.3 CFB128-AES128 vectors, including partial final blocks.
    func testNISTCipherAndRoundTrip() throws {
        let key = hex("2b7e151628aed2a6abf7158809cf4f3c")
        let iv = hex("000102030405060708090a0b0c0d0e0f")
        let plain = hex("6bc1bee22e409f96e93d7e117393172aae2d8a571e03ac9c9eb76fac45af8e51")
        let cipher = hex("3b3fd92eb72dad20333449f8e83cfb4ac8a64537a0b3a93fcde3cdad9f1ce58b")
        XCTAssertEqual(AiDEXNativeCrypto.encrypt(plain, key: key, iv: iv), cipher)
        XCTAssertEqual(AiDEXNativeCrypto.decrypt(cipher, key: key, iv: iv), plain)
        XCTAssertEqual(AiDEXNativeCrypto.encrypt(Data(plain.prefix(17)), key: key, iv: iv), Data(cipher.prefix(17)))
        XCTAssertNil(AiDEXNativeCrypto.encrypt(plain, key: Data(), iv: iv))
    }
    func testMaterialIsPerConfiguredSerialAndNeverHardcoded() throws {
        let a = try XCTUnwrap(AiDEXNativeCrypto.material(serial: "AiDEX X-TEST000001"))
        let b = try XCTUnwrap(AiDEXNativeCrypto.material(serial: "X-TEST000002"))
        XCTAssertEqual(a.challenge.count, 16)
        XCTAssertEqual(a.iv.count, 16)
        XCTAssertNotEqual(a, b)
        XCTAssertEqual(AiDEXNativeCrypto.material(serial: "test000001"), a)
        XCTAssertNil(AiDEXNativeCrypto.material(serial: ""))
        XCTAssertNil(AiDEXNativeCrypto.material(serial: "bad-serial"))
    }
    func testBondRequiresFullCiphertextAndChecksum() throws {
        let key = Data(0..<16), iv = Data(16..<32), session = Data(32..<48)
        var body = session
        body.append(AiDEXNativeProtocol.crc8(session))
        let cipher = try XCTUnwrap(AiDEXNativeCrypto.encrypt(body, key: key, iv: iv))
        XCTAssertEqual(AiDEXNativeCrypto.sessionKey(bond: cipher, pairKey: key, iv: iv), session)
        var corrupt = cipher; corrupt[16] ^= 1
        XCTAssertNil(AiDEXNativeCrypto.sessionKey(bond: corrupt, pairKey: key, iv: iv))
        XCTAssertNil(AiDEXNativeCrypto.sessionKey(bond: Data(cipher.prefix(16)), pairKey: key, iv: iv))
    }
    func testDeviceSessionClockIsParsedWithoutPhoneTimeSubstitution() throws {
        let start = try XCTUnwrap(AiDEXNativeProtocol.sessionStart(Data([0xEA,7,11,30,22,0,0,32,0])))
        XCTAssertEqual(start.timeIntervalSince1970, 1_796_047_200)
        XCTAssertNil(AiDEXNativeProtocol.sessionStart(Data([0xEA,7,2,30,22,0,0,32,0])))
        XCTAssertNil(AiDEXNativeProtocol.sessionStart(Data(repeating: 0, count: 9)))
    }
}
