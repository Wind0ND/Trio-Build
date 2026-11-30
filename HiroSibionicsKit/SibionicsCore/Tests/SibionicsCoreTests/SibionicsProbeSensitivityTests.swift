import XCTest
@testable import SibionicsCore

/// Vectors are built from the Kotlin `SibionicsProbeSensitivity` bit permutations
/// and both inner checksums, then confirmed against the reference implementation.
/// Every code below is synthetic.
final class SibionicsProbeSensitivityTests: XCTestCase {
    func testValidCodeDecodes() {
        XCTAssertEqual(SibionicsProbeSensitivity.decode("U7EN2CNF41GN67"), 1.17)
        XCTAssertEqual(SibionicsProbeSensitivity.decode("U7ENQDMF41GN5V"), 2.05)
    }

    func testSupportedBoundsDecode() {
        XCTAssertEqual(SibionicsProbeSensitivity.decode("U7ENRU9F41GN51"), 0.8)
        XCTAssertEqual(SibionicsProbeSensitivity.decode("U7EN14TF41GN64"), 2.5)
    }

    func testOutOfRangeSensitivityIsRejected() {
        // Structurally valid codes whose hundredths fall outside 0.8...2.5.
        XCTAssertNil(SibionicsProbeSensitivity.decode("U7ENQL2F41GN6J"))
        XCTAssertNil(SibionicsProbeSensitivity.decode("U7ENQ34F41GN63"))
        XCTAssertNil(SibionicsProbeSensitivity.decode("U7EN4E8F41GN4X"))
        XCTAssertNil(SibionicsProbeSensitivity.decode("U7ENXTZF41GN6W"))
    }

    func testChecksumRejectsCorruption() {
        // One character flipped at each end of the 14-character code.
        XCTAssertNil(SibionicsProbeSensitivity.decode("V7EN2CNF41GN67"))
        XCTAssertNil(SibionicsProbeSensitivity.decode("U7EN2CNF41GN6V"))
    }

    func testWrongLengthIsNil() {
        XCTAssertNil(SibionicsProbeSensitivity.decode(nil))
        XCTAssertNil(SibionicsProbeSensitivity.decode(""))
        XCTAssertNil(SibionicsProbeSensitivity.decode("U7EN2CNF41GN6"))
        XCTAssertNil(SibionicsProbeSensitivity.decode("U7EN2CNF41GN67X"))
    }

    func testAlphabetIsCaseSensitive() {
        XCTAssertNil(SibionicsProbeSensitivity.decode("u7en2cnf41gn67"))
    }

    func testCharactersOutsideTheAlphabetAreRejected() {
        // The alphabet omits 0, B, I and O.
        XCTAssertNil(SibionicsProbeSensitivity.decode("U7EN2CNF41GN60"))
        XCTAssertNil(SibionicsProbeSensitivity.decode("U7EN2CNF41GN6B"))
        XCTAssertNil(SibionicsProbeSensitivity.decode("U7EN2CNF41GN6I"))
        XCTAssertNil(SibionicsProbeSensitivity.decode("U7EN2CNF41GN6O"))
    }
}
