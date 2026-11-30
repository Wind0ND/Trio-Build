import Foundation
import XCTest

@testable import AiDEXKit

final class AiDEXSerialMatcherTests: XCTestCase {
    // Deliberately synthetic; never a real sensor serial.
    private let serial = "SYNTHETIC-0001"

    func testAcceptsOnlyTheTwoAllowedLocalNamePrefixes() throws {
        let matcher = try XCTUnwrap(AiDEXSerialMatcher(serial: serial))
        XCTAssertTrue(matcher.matches(localName: "AiDEX X-\(serial)"))
        XCTAssertTrue(matcher.matches(localName: "X-\(serial)"))
    }

    func testNormalizesCaseAndSurroundingWhitespace() throws {
        let matcher = try XCTUnwrap(AiDEXSerialMatcher(serial: "  synthetic-0001 \n"))
        XCTAssertTrue(matcher.matches(localName: "aidex x-synthetic-0001 "))
        XCTAssertTrue(matcher.matches(localName: " x-SYNTHETIC-0001\t"))
    }

    func testDoesNotAcceptLookalikesSubstringsOrMissingPrefixes() throws {
        let matcher = try XCTUnwrap(AiDEXSerialMatcher(serial: serial))
        XCTAssertFalse(matcher.matches(localName: "AiDEX X-\(serial)0"))
        XCTAssertFalse(matcher.matches(localName: "X-\(serial.prefix(serial.count - 1))"))
        XCTAssertFalse(matcher.matches(localName: "prefix X-\(serial)"))
        XCTAssertFalse(matcher.matches(localName: serial))
        XCTAssertFalse(matcher.matches(localName: nil))
        XCTAssertFalse(matcher.matches(localName: "X-"))
    }

    func testNormalizesSerialThatWasPastedWithAPrefix() throws {
        let matcher = try XCTUnwrap(AiDEXSerialMatcher(serial: "AiDEX X-\(serial)"))
        XCTAssertTrue(matcher.matches(localName: "X-\(serial)"))
    }

    func testRejectsBlankSerial() {
        XCTAssertNil(AiDEXSerialMatcher(serial: "   "))
        XCTAssertNil(AiDEXSerialMatcher(serial: "AiDEX X-   "))
    }

    func testFindsConfiguredSensorAmongSystemConnectedDevicesWithoutAnAdvertisement() throws {
        let matcher = try XCTUnwrap(AiDEXSerialMatcher(serial: "TEST000001"))
        XCTAssertEqual(matcher.uniqueMatchingIndex(in: [nil, "MT", "AiDEX X-TEST000002", "AiDEX X-TEST000001"]), 3)
        XCTAssertEqual(matcher.uniqueMatchingIndex(in: [" x-test000001 ", "AiDEX X-TEST000002"]), 0)
    }

    func testDoesNotChooseFirstConnectedCGMOrAmbiguousSensorNames() throws {
        let matcher = try XCTUnwrap(AiDEXSerialMatcher(serial: "TEST000001"))
        XCTAssertNil(matcher.uniqueMatchingIndex(in: [nil, "MT", "AiDEX X-TEST000002"]))
        XCTAssertNil(matcher.uniqueMatchingIndex(in: ["AiDEX X-TEST000001", "X-TEST000001"]))
        XCTAssertNil(matcher.uniqueMatchingIndex(in: ["AiDEX X-TEST0000010", "TEST000001"]))
        XCTAssertNil(matcher.uniqueMatchingIndex(in: []))
    }
}
