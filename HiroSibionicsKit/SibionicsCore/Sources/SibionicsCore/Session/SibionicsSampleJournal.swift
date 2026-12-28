import Foundation

/// Append-only journal of ``SibionicsSourceSample`` values, one file per sensor.
///
/// The vendor pipeline requires contiguous ascending one-minute input. After a
/// gap it is re-fed from the sensor's own history through this journal before
/// live values may be published again, so the journal must survive restarts and
/// must never lose the records it already accepted.
///
/// ## File header and v1 record
///
/// The file opens with a 5-byte header: the magic `SBRJ` (`0x5342524A`) followed
/// by format version `1`. It is written once, when the file is created, and is
/// never rewritten. Records follow immediately, each 29 bytes and big-endian:
///
/// | offset | bytes | field |
/// | --- | --- | --- |
/// | 0 | 4 | `index` as `Int32` |
/// | 4 | 8 | `timestamp` as `Int64` milliseconds since 1970 |
/// | 12 | 4 | `rawMmol` as `Float32` (IEEE bit pattern) |
/// | 16 | 4 | `temperatureC` as `Float32` |
/// | 20 | 4 | `impedance` as `Float32` |
/// | 24 | 1 | `variant` as `UInt8` |
/// | 25 | 4 | CRC-32 (IEEE) over bytes 0..<25, big-endian |
///
/// Offsets are relative to the start of a record; the first record starts at
/// file offset 5. Variant IDs are fixed for the lifetime of the format and must
/// never be renumbered: `eu` = 0, `hematonix` = 1, `chinese` = 2,
/// `sibionics2` = 3, `gs3` = 4. Big-endian matches the wire protocol;
/// reinterpreting a file with the wrong width or endianness fails the CRC.
///
/// This is our own versioned format, not the Kotlin driver's. Kotlin writes
/// `MAGIC 0x534A5231`, `VERSION 1`, a 36-byte payload carrying an `Int32`
/// variant ID, and a trailing CRC - 40 bytes per record - into
/// `source-samples-v1.bin`; its files are neither readable here nor written by
/// this journal, and nothing should assume the two are interchangeable. A
/// zero-length file is ours - an interrupted first write or a just-created file
/// with no header yet - and is adopted: the first append writes the header and
/// then the record. Any other file whose header is missing, short or different
/// is treated as foreign: it exposes no samples, refuses appends, and its bytes
/// are left untouched - it is never truncated to zero. Only an explicit
/// ``clear()`` discards it.
///
/// ## Torn tails
///
/// A crash can leave a partially written final record. ``samples`` and every
/// other read first scan the file front to back and stop at the first record
/// that is short of 29 bytes, fails its CRC, or decodes to values the writer
/// would have rejected. Everything before it is kept, the file is truncated to
/// that prefix (best effort) so the next append cannot land behind garbage, and
/// nothing throws. The same rule discards a record whose payload was corrupted
/// in place, at the price of the records after it: the byte stream can no longer
/// be trusted to stay aligned.
///
/// ## Divergence from the Kotlin journal
///
/// Kotlin keeps a `TreeMap` and periodically rewrites the file to drop
/// superseded records. This journal deliberately never rewrites: each sample is
/// written once, and a sample whose index is already present is dropped instead
/// of replacing the earlier record. The inputs are immutable, so a re-delivered
/// index carries no new value, and a crash during compaction would be a
/// data-loss window that an append-only file simply does not have. The cost is
/// that contradictory duplicates - which a well-behaved sensor never sends -
/// keep the first value rather than the last.
///
/// The journal only touches the `url` it was given. It does not create
/// directories, choose locations, log, or throw: a missing parent directory or
/// a failed write makes the append return 0/false and leaves memory unchanged.
/// Reading is lazy, so constructing a journal performs no I/O. The file is
/// streamed in chunks and only the decoded samples are retained (one entry per
/// index), never the whole byte stream.
public final class SibionicsSampleJournal {
    private static let headerSize = 5
    private static let header: Data = Data([0x53, 0x42, 0x52, 0x4A, 0x01])  // "SBRJ", v1
    private static let recordSize = 29
    private static let payloadSize = 25
    private static let readChunkSize = 64 * 1024

    private static let variantIDs: [SibionicsVariant: UInt8] = [
        .eu: 0,
        .hematonix: 1,
        .chinese: 2,
        .sibionics2: 3,
        .gs3: 4,
    ]
    private static let variantsByID: [UInt8: SibionicsVariant] =
        Dictionary(uniqueKeysWithValues: variantIDs.map { ($0.value, $0.key) })

    private let url: URL
    private let lock = NSLock()
    private var loaded = false
    private var writable = true
    private var byIndex: [Int: SibionicsSourceSample] = [:]
    private var orderedCache: [SibionicsSourceSample]?
    private var appendOffset: UInt64 = 0

    /// - Parameter url: the journal file itself. The parent directory must
    ///   exist; it is never created here.
    public init(url: URL) {
        self.url = url
    }

    /// Appends one sample unless its index is already present.
    ///
    /// - Returns: `true` when a record was written, `false` for a duplicate, an
    ///   invalid sample, or a failed write.
    @discardableResult
    public func append(_ sample: SibionicsSourceSample) -> Bool {
        append(contentsOf: [sample]) == 1
    }

    /// Appends every sample that is valid, not already present, and not
    /// repeated inside the batch, in one durable write.
    ///
    /// - Returns: the number of records written. Zero means nothing changed or
    ///   the write failed; memory then stays as it was.
    @discardableResult
    public func append(contentsOf samples: [SibionicsSourceSample]) -> Int {
        lock.lock()
        defer { lock.unlock() }
        loadIfNeeded()
        guard writable else { return 0 }

        var records = Data()
        records.reserveCapacity(samples.count * Self.recordSize)
        var accepted: [SibionicsSourceSample] = []
        var seen = Set<Int>()

        for sample in samples {
            guard let bytes = Self.encodedRecord(sample) else { continue }
            guard byIndex[sample.index] == nil, !seen.contains(sample.index) else { continue }
            seen.insert(sample.index)
            records.append(contentsOf: bytes)
            accepted.append(sample)
        }

        guard !accepted.isEmpty, write(records) else { return 0 }
        for sample in accepted {
            byIndex[sample.index] = sample
        }
        orderedCache = nil
        return accepted.count
    }

    /// Every stored sample in ascending index order.
    public var samples: [SibionicsSourceSample] {
        lock.lock()
        defer { lock.unlock() }
        loadIfNeeded()
        if let orderedCache {
            return orderedCache
        }
        let ordered = byIndex.keys.sorted().compactMap { byIndex[$0] }
        orderedCache = ordered
        return ordered
    }

    /// Whether the journal begins at index 0 or 1 and has no gap anywhere after
    /// that. Kotlin's rule, including its empty-journal answer of `false`.
    public func hasContiguousBeginning() -> Bool {
        let ordered = samples
        guard let first = ordered.first?.index, first <= 1 else { return false }
        return zip(ordered, ordered.dropFirst()).allSatisfy { $1.index == $0.index + 1 }
    }

    /// First index in `[from, until)` the journal does not hold, or `nil` when
    /// the whole range is present. The lower bound is coerced to 1: index 0 is
    /// never requested from the sensor.
    public func firstMissingIndex(from: Int, until: Int) -> Int? {
        lock.lock()
        defer { lock.unlock() }
        loadIfNeeded()
        var index = max(from, 1)
        while index < until {
            if byIndex[index] == nil {
                return index
            }
            index += 1
        }
        return nil
    }

    /// Forgets every sample and removes the file. The journal stays usable: the
    /// next append creates a fresh file with a new header. Removal is best
    /// effort; if it fails the file is truncated instead. If neither works the
    /// journal becomes non-writable and keeps the samples that are still on
    /// disk, so a later reopen cannot see a different journal than the one this
    /// instance reports.
    public func clear() {
        lock.lock()
        defer { lock.unlock() }
        loadIfNeeded()

        let manager = FileManager.default
        if manager.fileExists(atPath: url.path) {
            do {
                try manager.removeItem(at: url)
            } catch {
                guard Self.truncateToEmpty(url) else {
                    // The old file, header and records are still there. Keep
                    // memory describing it and refuse appends rather than
                    // writing over the stale tail from offset 0.
                    writable = false
                    return
                }
            }
        }

        byIndex.removeAll()
        orderedCache = nil
        appendOffset = 0
        writable = true
    }

    private static func truncateToEmpty(_ url: URL) -> Bool {
        guard let handle = try? FileHandle(forWritingTo: url) else { return false }
        defer { try? handle.close() }
        do {
            try handle.truncate(atOffset: 0)
            try handle.synchronize()
            return true
        } catch {
            return false
        }
    }

    // MARK: - Loading

    private func loadIfNeeded() {
        guard !loaded else { return }
        loaded = true
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        guard let handle = try? FileHandle(forReadingFrom: url) else {
            writable = false
            return
        }
        defer { try? handle.close() }

        // A zero-length file is ours: it is what an interrupted first write or
        // `FileManager.createFile` leaves behind. Adopt it with no header yet;
        // the next append writes the header and then the record.
        let attributes = try? FileManager.default.attributesOfItem(atPath: url.path)
        guard let fileSize = (attributes?[.size] as? NSNumber)?.uint64Value else {
            writable = false
            return
        }
        guard fileSize > 0 else { return }

        let header: Data
        do {
            header = try handle.read(upToCount: Self.headerSize) ?? Data()
        } catch {
            writable = false
            return
        }
        guard header.count == Self.headerSize, header.elementsEqual(Self.header) else {
            // Foreign file: missing, short or different header. Expose nothing
            // and leave every byte where it is; only clear() may discard it.
            writable = false
            return
        }
        appendOffset = UInt64(Self.headerSize)

        var buffer = Data()
        loadLoop: while true {
            let chunk: Data
            do {
                chunk = try handle.read(upToCount: Self.readChunkSize) ?? Data()
            } catch {
                // A read error is not corrupt data: keep what was decoded but
                // never truncate, because the unread tail may still be good.
                writable = false
                break
            }
            if chunk.isEmpty {
                break
            }
            buffer.append(chunk)

            var cursor = 0
            while buffer.count - cursor >= Self.recordSize {
                guard let sample = Self.decodeRecord(buffer, at: cursor) else {
                    break loadLoop
                }
                if byIndex[sample.index] == nil {
                    byIndex[sample.index] = sample
                }
                appendOffset += UInt64(Self.recordSize)
                cursor += Self.recordSize
            }
            // One trim per chunk, not one per record.
            buffer.removeFirst(cursor)
        }

        repairTornTail()
    }

    /// Truncates anything after the last complete, valid record so the next
    /// append starts at the real end. Best effort: a read-only volume leaves the
    /// file as it is, and appends still write at `appendOffset`.
    private func repairTornTail() {
        guard writable else { return }
        let attributes = try? FileManager.default.attributesOfItem(atPath: url.path)
        let fileSize = (attributes?[.size] as? NSNumber)?.uint64Value ?? appendOffset
        guard fileSize > appendOffset else { return }
        guard let handle = try? FileHandle(forWritingTo: url) else { return }
        defer { try? handle.close() }
        try? handle.truncate(atOffset: appendOffset)
        try? handle.synchronize()
    }

    // MARK: - Writing

    private func write(_ records: Data) -> Bool {
        let manager = FileManager.default
        if !manager.fileExists(atPath: url.path) {
            guard manager.createFile(atPath: url.path, contents: nil) else { return false }
        } else {
            // A file shorter than the loaded prefix was truncated behind our
            // back. Seeking past its end would punch a zero hole that later
            // reads would reject, dropping every record written after it.
            let attributes = try? manager.attributesOfItem(atPath: url.path)
            let fileSize = (attributes?[.size] as? NSNumber)?.uint64Value ?? appendOffset
            guard fileSize >= appendOffset else { return false }
        }
        guard let handle = try? FileHandle(forWritingTo: url) else { return false }
        defer { try? handle.close() }

        var payload = Data()
        if appendOffset == 0 {
            payload.append(Self.header)
        }
        payload.append(records)

        do {
            try handle.seek(toOffset: appendOffset)
            try handle.write(contentsOf: payload)
            try handle.synchronize()
            appendOffset += UInt64(payload.count)
            return true
        } catch {
            try? handle.truncate(atOffset: appendOffset)
            return false
        }
    }

    // MARK: - Record codec

    private enum Validation {
        static func isWritable(_ sample: SibionicsSourceSample) -> Bool {
            guard sample.index >= 0, sample.index <= Int(Int32.max) else { return false }
            guard let milliseconds = milliseconds(sample.timestamp), milliseconds > 0 else { return false }
            return sample.rawMmol.isFinite
                && sample.temperatureC.isFinite
                && sample.impedance.isFinite
        }

        static func milliseconds(_ date: Date) -> Int64? {
            let seconds = date.timeIntervalSince1970
            guard seconds.isFinite else { return nil }
            let milliseconds = (seconds * 1000).rounded()
            // 2^63 is the first double above `Int64.max`; converting it traps.
            guard milliseconds >= -9_223_372_036_854_775_808.0,
                  milliseconds < 9_223_372_036_854_775_808.0
            else { return nil }
            return Int64(milliseconds)
        }
    }

    private static func encodedRecord(_ sample: SibionicsSourceSample) -> [UInt8]? {
        guard Validation.isWritable(sample),
              let milliseconds = Validation.milliseconds(sample.timestamp),
              let variantID = variantIDs[sample.variant]
        else { return nil }

        var bytes: [UInt8] = []
        bytes.reserveCapacity(recordSize)
        appendBigEndian(UInt32(bitPattern: Int32(sample.index)), to: &bytes)
        appendBigEndian(UInt64(bitPattern: milliseconds), to: &bytes)
        appendBigEndian(sample.rawMmol.bitPattern, to: &bytes)
        appendBigEndian(sample.temperatureC.bitPattern, to: &bytes)
        appendBigEndian(sample.impedance.bitPattern, to: &bytes)
        bytes.append(variantID)
        appendBigEndian(crc32(bytes[...]), to: &bytes)
        return bytes
    }

    private static func decodeRecord(_ data: Data, at offset: Int) -> SibionicsSourceSample? {
        let base = data.startIndex + offset
        guard data.endIndex - base >= recordSize else { return nil }

        let payloadEnd = base + payloadSize
        guard crc32(data[base..<payloadEnd]) == uint32(data, at: payloadEnd) else { return nil }

        let index = Int(Int32(bitPattern: uint32(data, at: base)))
        let timestampMs = Int64(bitPattern: uint64(data, at: base + 4))
        let raw = Float(bitPattern: uint32(data, at: base + 12))
        let temperature = Float(bitPattern: uint32(data, at: base + 16))
        let impedance = Float(bitPattern: uint32(data, at: base + 20))

        guard index >= 0, timestampMs > 0,
              raw.isFinite, temperature.isFinite, impedance.isFinite,
              let variant = variantsByID[data[base + 24]]
        else { return nil }

        return SibionicsSourceSample(
            index: index,
            timestamp: Date(timeIntervalSince1970: Double(timestampMs) / 1000),
            rawMmol: raw,
            temperatureC: temperature,
            impedance: impedance,
            variant: variant
        )
    }

    private static func appendBigEndian<T: FixedWidthInteger>(_ value: T, to bytes: inout [UInt8]) {
        var bigEndian = value.bigEndian
        withUnsafeBytes(of: &bigEndian) { bytes.append(contentsOf: $0) }
    }

    private static func uint32(_ data: Data, at index: Int) -> UInt32 {
        (UInt32(data[index]) << 24)
            | (UInt32(data[index + 1]) << 16)
            | (UInt32(data[index + 2]) << 8)
            | UInt32(data[index + 3])
    }

    private static func uint64(_ data: Data, at index: Int) -> UInt64 {
        var value: UInt64 = 0
        for offset in 0..<8 {
            value = (value << 8) | UInt64(data[index + offset])
        }
        return value
    }

    private static func crc32<Bytes: Sequence>(_ bytes: Bytes) -> UInt32 where Bytes.Element == UInt8 {
        var crc: UInt32 = 0xFFFF_FFFF
        for byte in bytes {
            crc = crcTable[Int((crc ^ UInt32(byte)) & 0xFF)] ^ (crc >> 8)
        }
        return crc ^ 0xFFFF_FFFF
    }

    /// IEEE 802.3, reflected, polynomial `0xEDB88320` - the same table as
    /// `java.util.zip.CRC32` in the Kotlin journal.
    private static let crcTable: [UInt32] = (0..<256).map { value in
        var crc = UInt32(value)
        for _ in 0..<8 {
            crc = (crc & 1) != 0 ? 0xEDB8_8320 ^ (crc >> 1) : crc >> 1
        }
        return crc
    }
}
