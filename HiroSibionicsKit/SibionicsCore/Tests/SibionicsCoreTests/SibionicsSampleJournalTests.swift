import Foundation
import XCTest
#if canImport(Darwin)
import Darwin
#endif
@testable import SibionicsCore

/// The journal is the vendor pipeline's input file: contiguous ascending
/// one-minute samples, appended once per reading, read back after a restart so
/// the model is never fed a gap. Every test gets its own temporary directory and
/// its own file; nothing here names a sensor.
final class SibionicsSampleJournalTests: XCTestCase {
    private static let header: [UInt8] = [0x53, 0x42, 0x52, 0x4A, 0x01]  // "SBRJ", v1
    private static let recordSize = 29

    private var directory: URL!
    private var journalURL: URL!

    override func setUpWithError() throws {
        try super.setUpWithError()
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(
                "SibionicsSampleJournalTests-\(UUID().uuidString)",
                isDirectory: true
            )
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        journalURL = directory.appendingPathComponent("source-samples-v1.bin")
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
        try super.tearDownWithError()
    }

    // MARK: - Helpers

    private func makeURL(_ name: String = "journal.bin") -> URL {
        directory.appendingPathComponent(name)
    }

    private func date(_ milliseconds: Int64) -> Date {
        Date(timeIntervalSince1970: Double(milliseconds) / 1000)
    }

    /// Synthetic one-minute samples. Values are distinct per index so a swapped
    /// field or a lost record cannot go unnoticed.
    private func sample(
        _ index: Int,
        timestampMs: Int64? = nil,
        raw: Float = 5.5,
        temperature: Float = 23.25,
        impedance: Float = 1200.5,
        variant: SibionicsVariant = .eu
    ) -> SibionicsSourceSample {
        SibionicsSourceSample(
            index: index,
            timestamp: date(timestampMs ?? 1_700_000_000_000 + Int64(index) * 60_000),
            rawMmol: raw,
            temperatureC: temperature,
            impedance: impedance,
            variant: variant
        )
    }

    private func fileSize(_ url: URL) throws -> Int {
        let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
        return (attributes[.size] as? NSNumber)?.intValue ?? -1
    }

    private func appendBytes(_ bytes: [UInt8], to url: URL) throws {
        let handle = try FileHandle(forWritingTo: url)
        defer { try? handle.close() }
        try handle.seekToEnd()
        try handle.write(contentsOf: Data(bytes))
    }

    // MARK: - Basic persistence

    func testAppendAndReload() throws {
        let samples = [
            sample(1, raw: 5.5, temperature: 23.25, impedance: 1200.5, variant: .eu),
            sample(2, raw: 6.75, temperature: 24.5, impedance: 1100.25, variant: .sibionics2),
            sample(3, raw: 7.125, temperature: 25.75, impedance: 999.5, variant: .chinese),
        ]
        let journal = SibionicsSampleJournal(url: journalURL)
        for item in samples {
            XCTAssertTrue(journal.append(item))
        }

        XCTAssertEqual(journal.samples, samples)
        XCTAssertEqual(try fileSize(journalURL), Self.header.count + samples.count * Self.recordSize)

        let reloaded = SibionicsSampleJournal(url: journalURL)
        XCTAssertEqual(reloaded.samples, samples)
        XCTAssertEqual(reloaded.samples.first?.timestamp, date(1_700_000_060_000))
        XCTAssertEqual(reloaded.samples.first?.variant, .eu)
    }

    func testDuplicateIndexIsIgnored() {
        let journal = SibionicsSampleJournal(url: journalURL)
        let first = sample(4, timestampMs: 1_700_000_240_000, raw: 5.0)
        XCTAssertTrue(journal.append(first))

        let sameIndex = sample(4, timestampMs: 1_700_000_300_000, raw: 9.0)
        XCTAssertFalse(journal.append(sameIndex))
        XCTAssertEqual(journal.samples, [first])
        XCTAssertEqual(try? fileSize(journalURL), Self.header.count + Self.recordSize)
    }

    func testDuplicateIndexDoesNotRewriteEarlierRecord() throws {
        let journal = SibionicsSampleJournal(url: journalURL)
        let first = sample(2, timestampMs: 1_700_000_120_000, raw: 4.25, temperature: 20.0)
        XCTAssertTrue(journal.append(first))
        let before = try Data(contentsOf: journalURL)

        XCTAssertFalse(
            journal.append(sample(2, timestampMs: 1_700_000_900_000, raw: 8.5, temperature: 30.0))
        )
        XCTAssertEqual(try Data(contentsOf: journalURL), before)

        let reloaded = SibionicsSampleJournal(url: journalURL)
        XCTAssertEqual(reloaded.samples.count, 1)
        XCTAssertEqual(reloaded.samples[0].timestamp, first.timestamp)
        XCTAssertEqual(reloaded.samples[0].rawMmol, 4.25)
        XCTAssertEqual(reloaded.samples[0].temperatureC, 20.0)

        // A rejected duplicate must not wedge later appends.
        XCTAssertTrue(journal.append(sample(3)))
        XCTAssertEqual(SibionicsSampleJournal(url: journalURL).samples.map(\.index), [2, 3])
    }

    func testAppendKeepsAscendingOrder() {
        let journal = SibionicsSampleJournal(url: journalURL)
        let batch = [sample(4), sample(2), sample(9), sample(1)]
        XCTAssertEqual(journal.append(contentsOf: batch), 4)
        XCTAssertEqual(journal.samples.map(\.index), [1, 2, 4, 9])

        XCTAssertTrue(journal.append(sample(3)))
        XCTAssertEqual(journal.samples.map(\.index), [1, 2, 3, 4, 9])

        let reloaded = SibionicsSampleJournal(url: journalURL)
        XCTAssertEqual(reloaded.samples.map(\.index), [1, 2, 3, 4, 9])
        XCTAssertEqual(reloaded.samples, journal.samples)
    }

    func testInvalidSamplesAreRejected() {
        let journal = SibionicsSampleJournal(url: journalURL)

        XCTAssertFalse(journal.append(sample(-1)))
        XCTAssertFalse(journal.append(sample(1, raw: .nan)))
        XCTAssertFalse(journal.append(sample(2, temperature: .infinity)))
        XCTAssertFalse(journal.append(sample(3, impedance: -.infinity)))
        XCTAssertFalse(journal.append(sample(4, timestampMs: 0)))
        XCTAssertFalse(journal.append(sample(5, timestampMs: -60_000)))
        XCTAssertTrue(journal.samples.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: journalURL.path))

        XCTAssertEqual(journal.append(contentsOf: [sample(6), sample(6)]), 1)
        XCTAssertEqual(journal.samples.map(\.index), [6])
    }

    // MARK: - Header and foreign files

    func testForeignFileIsNotTruncated() throws {
        let foreign = Data((0..<40).map { UInt8($0) })
        try foreign.write(to: journalURL)

        let journal = SibionicsSampleJournal(url: journalURL)
        XCTAssertTrue(journal.samples.isEmpty)
        XCTAssertFalse(journal.append(sample(1)))
        XCTAssertFalse(journal.hasContiguousBeginning())
        XCTAssertEqual(try Data(contentsOf: journalURL), foreign)

        // Our magic with a different version is equally foreign.
        let wrongVersion = Data([0x53, 0x42, 0x52, 0x4A, 0x02, 0x00, 0x01])
        try wrongVersion.write(to: makeURL("wrong-version.bin"))
        let versioned = SibionicsSampleJournal(url: makeURL("wrong-version.bin"))
        XCTAssertTrue(versioned.samples.isEmpty)
        XCTAssertFalse(versioned.append(sample(1)))
        XCTAssertEqual(try Data(contentsOf: makeURL("wrong-version.bin")), wrongVersion)

        // A file shorter than the header is foreign too.
        let shortHeader = Data([0x53, 0x42, 0x52])
        try shortHeader.write(to: makeURL("short-header.bin"))
        let short = SibionicsSampleJournal(url: makeURL("short-header.bin"))
        XCTAssertTrue(short.samples.isEmpty)
        XCTAssertFalse(short.append(sample(1)))
        XCTAssertEqual(try Data(contentsOf: makeURL("short-header.bin")), shortHeader)
    }

    func testZeroByteFileIsAdoptedAndHeaderWrittenOnFirstAppend() throws {
        // An interrupted first write, or FileManager.createFile before the
        // header lands, leaves an empty file. It must not be foreign, or the
        // sensor would stop recording until the user re-pairs.
        try Data().write(to: journalURL)
        XCTAssertEqual(try fileSize(journalURL), 0)

        let journal = SibionicsSampleJournal(url: journalURL)
        XCTAssertTrue(journal.samples.isEmpty)
        XCTAssertFalse(journal.hasContiguousBeginning())
        XCTAssertTrue(journal.append(sample(1)))

        let bytes = [UInt8](try Data(contentsOf: journalURL))
        XCTAssertEqual(Array(bytes.prefix(Self.header.count)), Self.header)
        XCTAssertEqual(bytes.count, Self.header.count + Self.recordSize)

        let reopened = SibionicsSampleJournal(url: journalURL)
        XCTAssertEqual(reopened.samples.map(\.index), [1])
        XCTAssertTrue(reopened.append(sample(2)))
        XCTAssertEqual(SibionicsSampleJournal(url: journalURL).samples.map(\.index), [1, 2])
    }

    func testHeaderIsWrittenOnceAndSurvivesReopen() throws {
        let journal = SibionicsSampleJournal(url: journalURL)
        XCTAssertTrue(journal.append(sample(1)))
        XCTAssertTrue(journal.append(sample(2)))

        let firstBytes = [UInt8](try Data(contentsOf: journalURL))
        XCTAssertEqual(Array(firstBytes.prefix(Self.header.count)), Self.header)
        XCTAssertEqual(firstBytes.count, Self.header.count + 2 * Self.recordSize)

        let reopened = SibionicsSampleJournal(url: journalURL)
        XCTAssertEqual(reopened.samples.map(\.index), [1, 2])
        XCTAssertTrue(reopened.append(sample(3)))

        let bytes = [UInt8](try Data(contentsOf: journalURL))
        XCTAssertEqual(Array(bytes.prefix(Self.header.count)), Self.header)
        // Header + exactly three records: no second header was inserted.
        XCTAssertEqual(bytes.count, Self.header.count + 3 * Self.recordSize)
        XCTAssertEqual(SibionicsSampleJournal(url: journalURL).samples.map(\.index), [1, 2, 3])
    }

    // MARK: - Torn and corrupt tails

    func testTruncatedFileIsRecovered() throws {
        let journal = SibionicsSampleJournal(url: journalURL)
        let samples = [sample(1), sample(2), sample(3)]
        XCTAssertEqual(journal.append(contentsOf: samples), 3)

        // Half a record: an index and a timestamp, no floats, no CRC.
        try appendBytes([0x00, 0x00, 0x00, 0x04, 0x00, 0x00, 0x01, 0x8B, 0xCF, 0xE5, 0x68, 0x7B, 0x40, 0xB0], to: journalURL)
        XCTAssertEqual(try fileSize(journalURL), Self.header.count + 3 * Self.recordSize + 14)

        let reopened = SibionicsSampleJournal(url: journalURL)
        XCTAssertEqual(reopened.samples, samples)
        XCTAssertEqual(try fileSize(journalURL), Self.header.count + 3 * Self.recordSize)

        // The repaired file must accept new appends at its real end.
        XCTAssertTrue(reopened.append(sample(4)))
        let twice = SibionicsSampleJournal(url: journalURL)
        XCTAssertEqual(twice.samples.map(\.index), [1, 2, 3, 4])
    }

    func testTornRecordAtEndIsDroppedButPrefixSurvives() throws {
        let journal = SibionicsSampleJournal(url: journalURL)
        let samples = [sample(1, raw: 4.0), sample(2, raw: 5.0), sample(3, raw: 6.0), sample(4, raw: 7.0)]
        XCTAssertEqual(journal.append(contentsOf: samples), 4)

        let complete = try Data(contentsOf: journalURL)
        try complete.prefix(complete.count - 9).write(to: journalURL)

        let reopened = SibionicsSampleJournal(url: journalURL)
        XCTAssertEqual(reopened.samples, Array(samples.prefix(3)))
        XCTAssertEqual(try fileSize(journalURL), Self.header.count + 3 * Self.recordSize)

        XCTAssertEqual(SibionicsSampleJournal(url: journalURL).samples, Array(samples.prefix(3)))
    }

    func testCorruptRecordDoesNotPoisonLaterAppends() throws {
        let journal = SibionicsSampleJournal(url: journalURL)
        let samples = [sample(1), sample(2), sample(3)]
        XCTAssertEqual(journal.append(contentsOf: samples), 3)

        // Flip one payload byte of record 2 without touching its CRC.
        var bytes = [UInt8](try Data(contentsOf: journalURL))
        bytes[Self.header.count + Self.recordSize + 12] ^= 0xFF
        try Data(bytes).write(to: journalURL)

        let reopened = SibionicsSampleJournal(url: journalURL)
        XCTAssertEqual(reopened.samples, [samples[0]])
        XCTAssertEqual(try fileSize(journalURL), Self.header.count + Self.recordSize)

        XCTAssertTrue(reopened.append(sample(2)))
        XCTAssertEqual(SibionicsSampleJournal(url: journalURL).samples.map(\.index), [1, 2])
    }

    // MARK: - Contiguity

    func testHasContiguousBeginning() {
        XCTAssertFalse(SibionicsSampleJournal(url: makeURL("empty.bin")).hasContiguousBeginning())

        let lateStart = SibionicsSampleJournal(url: makeURL("late.bin"))
        lateStart.append(contentsOf: [sample(2), sample(3)])
        XCTAssertFalse(lateStart.hasContiguousBeginning())

        let fromZero = SibionicsSampleJournal(url: makeURL("zero.bin"))
        fromZero.append(contentsOf: [sample(0), sample(1), sample(2)])
        XCTAssertTrue(fromZero.hasContiguousBeginning())

        let fromOne = SibionicsSampleJournal(url: makeURL("one.bin"))
        fromOne.append(contentsOf: [sample(1), sample(2), sample(3)])
        XCTAssertTrue(fromOne.hasContiguousBeginning())

        fromOne.append(sample(5))
        XCTAssertFalse(fromOne.hasContiguousBeginning())

        fromOne.append(sample(4))
        XCTAssertTrue(fromOne.hasContiguousBeginning())
    }

    func testFirstMissingIndex() {
        let empty = SibionicsSampleJournal(url: makeURL("empty.bin"))
        XCTAssertEqual(empty.firstMissingIndex(from: 1, until: 3), 1)
        // Kotlin coerces the lower bound to 1; index 0 is never requested.
        XCTAssertEqual(empty.firstMissingIndex(from: 0, until: 2), 1)
        XCTAssertNil(empty.firstMissingIndex(from: 0, until: 1))

        let journal = SibionicsSampleJournal(url: makeURL("gap.bin"))
        journal.append(contentsOf: [sample(1), sample(2), sample(4), sample(5)])
        XCTAssertNil(journal.firstMissingIndex(from: 1, until: 3))
        XCTAssertEqual(journal.firstMissingIndex(from: 0, until: 6), 3)
        XCTAssertEqual(journal.firstMissingIndex(from: 3, until: 6), 3)
        XCTAssertEqual(journal.firstMissingIndex(from: 1, until: 4), 3)
        XCTAssertNil(journal.firstMissingIndex(from: 4, until: 6))
        XCTAssertEqual(journal.firstMissingIndex(from: 5, until: 7), 6)
    }

    // MARK: - Clearing

    func testClear() {
        let journal = SibionicsSampleJournal(url: journalURL)
        journal.append(contentsOf: [sample(1), sample(2), sample(3)])
        journal.clear()

        XCTAssertTrue(journal.samples.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: journalURL.path))
        XCTAssertTrue(SibionicsSampleJournal(url: journalURL).samples.isEmpty)

        XCTAssertTrue(journal.append(sample(7)))
        XCTAssertEqual(SibionicsSampleJournal(url: journalURL).samples.map(\.index), [7])

        // Clearing an untouched journal is a no-op, not a crash.
        SibionicsSampleJournal(url: makeURL("missing.bin")).clear()
    }

    func testClearFailureMarksJournalNonWritable() throws {
        #if canImport(Darwin)
        try XCTSkipIf(geteuid() == 0, "permission bits do not stop root")
        #endif

        let journal = SibionicsSampleJournal(url: journalURL)
        XCTAssertEqual(journal.append(contentsOf: [sample(1), sample(2), sample(3)]), 3)
        let before = try Data(contentsOf: journalURL)

        let manager = FileManager.default
        let directoryAttributes = try manager.attributesOfItem(atPath: directory.path)
        let fileAttributes = try manager.attributesOfItem(atPath: journalURL.path)
        let directoryPermissions = directoryAttributes[.posixPermissions] as? NSNumber ?? 0o755
        let filePermissions = fileAttributes[.posixPermissions] as? NSNumber ?? 0o644

        let restorePermissions = {
            try? manager.setAttributes(
                [.posixPermissions: filePermissions], ofItemAtPath: self.journalURL.path
            )
            try? manager.setAttributes(
                [.posixPermissions: directoryPermissions], ofItemAtPath: self.directory.path
            )
        }
        defer { restorePermissions() }

        // Neither removing (parent not writable) nor truncating (file not
        // writable) can succeed.
        try manager.setAttributes([.posixPermissions: 0o500], ofItemAtPath: directory.path)
        try manager.setAttributes([.posixPermissions: 0o400], ofItemAtPath: journalURL.path)

        journal.clear()

        // The old file is still there, so memory must still describe it and
        // appends must not start over at offset 0.
        XCTAssertEqual(journal.samples.map(\.index), [1, 2, 3])
        XCTAssertFalse(journal.append(sample(4)))
        XCTAssertEqual(try Data(contentsOf: journalURL), before)

        restorePermissions()

        // Index 4 was never written and nothing was resurrected or lost.
        let reopened = SibionicsSampleJournal(url: journalURL)
        XCTAssertEqual(reopened.samples.map(\.index), [1, 2, 3])
        XCTAssertEqual(try Data(contentsOf: journalURL), before)
    }

    // MARK: - Format

    /// Pins the file header, byte order, field order and the CRC input. The
    /// journal is our own format: `SBRJ` plus version 1, then big-endian
    /// records. Variant IDs are `eu`=0, `hematonix`=1, `chinese`=2,
    /// `sibionics2`=3, `gs3`=4 and must never be renumbered.
    func testRecordLayoutMatchesV1Spec() throws {
        let journal = SibionicsSampleJournal(url: journalURL)
        XCTAssertTrue(
            journal.append(
                SibionicsSourceSample(
                    index: 7,
                    timestamp: date(1_700_000_000_123),
                    rawMmol: 5.5,
                    temperatureC: 23.25,
                    impedance: 1200.5,
                    variant: .chinese
                )
            )
        )

        let expectedRecord: [UInt8] = [
            0x00, 0x00, 0x00, 0x07,  // index Int32
            0x00, 0x00, 0x01, 0x8B, 0xCF, 0xE5, 0x68, 0x7B,  // timestamp Int64 ms
            0x40, 0xB0, 0x00, 0x00,  // raw Float32
            0x41, 0xBA, 0x00, 0x00,  // temperature Float32
            0x44, 0x96, 0x10, 0x00,  // impedance Float32
            0x02,                    // variant UInt8 (.chinese)
            0x9E, 0xC9, 0x93, 0xD1,  // CRC32 over the preceding 25 bytes
        ]
        XCTAssertEqual(
            [UInt8](try Data(contentsOf: journalURL)),
            Self.header + expectedRecord
        )
    }

    func testVariantIDsAreFixed() throws {
        let variants: [SibionicsVariant] = [.eu, .hematonix, .chinese, .sibionics2, .gs3]
        let journal = SibionicsSampleJournal(url: journalURL)
        for (offset, variant) in variants.enumerated() {
            XCTAssertTrue(journal.append(sample(offset, variant: variant)))
        }

        let bytes = [UInt8](try Data(contentsOf: journalURL))
        XCTAssertEqual(bytes.count, Self.header.count + variants.count * Self.recordSize)
        for (offset, variant) in variants.enumerated() {
            XCTAssertEqual(bytes[Self.header.count + offset * Self.recordSize + 24], UInt8(offset), "variant \(variant)")
        }
        XCTAssertEqual(SibionicsSampleJournal(url: journalURL).samples.map(\.variant), variants)
    }
}
