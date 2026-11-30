#if canImport(SibionicsCore)
import SibionicsCore
#endif
import Foundation

/// Replays a sensor's own history into the vendor pipeline, one contiguous
/// index at a time.
///
/// The vendor core cannot resume at an arbitrary index: its stage cadence and
/// clip state are derived from the index sequence. After a gap, a transmitter
/// restart or an upgrade it must therefore be re-fed from the first minute.
/// This type owns that ingestion:
///
/// - It deduplicates and orders an incoming page, appends its source samples to
///   the journal, and never stores an index twice.
/// - It feeds the pipeline only along the journal's contiguous ascending
///   prefix. A page that would skip an index is journaled but not fed; the
///   pipeline sees the gap's later samples only once the gap is filled.
/// - It is deterministic: the same journal and the same pages fed to a fresh
///   replay produce the same readings and the same pipeline snapshot.
///
/// Publication is deliberately not part of this type. ``ingest(_:)`` returns
/// the readings it fed so the caller can decide what to do, but the caller owns
/// the publish gate (nothing may be published during a replay). The pipeline
/// result is consumed here and discarded: a replay exists to warm the
/// pipeline's state, not to emit history into the loop.
public struct SibionicsHistoryReplay {
    private let journal: SibionicsSampleJournal
    private let pipeline: SibionicsStockPipeline

    /// The highest journal index that has been fed to the pipeline. `nil` until
    /// the first sample is fed.
    private var lastFedIndex: Int?
    /// How many journal records have been fed. The manager uses this for
    /// progress and to tell "a page arrived" from "the replay advanced".
    private var fedCount = 0

    /// - Parameters:
    ///   - journal: the sensor's append-only journal. Samples already on disk
    ///     are replayed as well, which is what makes a relaunch or a restart
    ///     rebuild the pipeline from the beginning.
    ///   - pipeline: the pipeline to warm. The caller passes the same instance
    ///     it will use for live readings, so the replay's end state is the live
    ///     start state.
    public init(journal: SibionicsSampleJournal, pipeline: SibionicsStockPipeline) {
        self.journal = journal
        self.pipeline = pipeline
    }

    /// Whether the journal covers the whole series from its first minute and
    /// every one of its samples has been fed to the pipeline.
    ///
    /// An empty journal is not contiguous: a live reading before the replay has
    /// produced its first sample is exactly the "best effort" value that must
    /// not be published.
    public var isContiguous: Bool {
        let samples = journal.samples
        guard let last = samples.last?.index else { return false }
        return journal.hasContiguousBeginning() && lastFedIndex == last
    }

    /// The index the next fed reading must carry, or `nil` when nothing has
    /// been fed yet.
    public var nextExpectedIndex: Int? {
        lastFedIndex.map { $0 + 1 }
    }

    /// The highest index already fed, or `nil`.
    public var lastReplayedIndex: Int? {
        lastFedIndex
    }

    /// How many journal records have been fed to the pipeline.
    public var replayedCount: Int {
        fedCount
    }

    /// Journals every new sample and feeds the pipeline along the contiguous
    /// prefix.
    ///
    /// - Parameter samples: one page of decoded readings, in any order.
    /// - Returns: the readings that were fed to the pipeline during this call,
    ///   ascending. A page whose indices are all already present returns `[]`
    ///   (or, after a restart, the prefix the fresh pipeline had not seen yet).
    @discardableResult
    public mutating func ingest(_ samples: [SibionicsReading]) -> [SibionicsReading] {
        let ordered = SibionicsReadingOrder.orderedUnique(samples)
        if !ordered.isEmpty {
            journal.append(contentsOf: ordered.map { sourceSample(for: $0) })
        }

        var fed: [SibionicsReading] = []
        let journalSamples = journal.samples
        // Feeding cannot start mid-series: the vendor core derives its state
        // from the index sequence, so a page that starts at 5 is held until the
        // journal has its beginning (and is therefore not contiguous yet).
        guard let first = journalSamples.first?.index, first <= 1 else { return fed }

        for sample in journalSamples {
            if let lastFedIndex {
                if sample.index <= lastFedIndex { continue }
                guard sample.index == lastFedIndex + 1 else { break }
            }

            let reading = Self.reading(for: sample)
            _ = pipeline.process(reading)
            lastFedIndex = sample.index
            fedCount += 1
            fed.append(reading)
        }
        return fed
    }

    private func sourceSample(for reading: SibionicsReading) -> SibionicsSourceSample {
        SibionicsSourceSample(
            index: reading.index,
            timestamp: reading.eventTime,
            rawMmol: reading.rawMmol,
            temperatureC: reading.temperatureC,
            impedance: reading.impedance,
            variant: pipeline.family
        )
    }

    private static func reading(for sample: SibionicsSourceSample) -> SibionicsReading {
        SibionicsReading(
            index: sample.index,
            rawMmol: sample.rawMmol,
            temperatureC: sample.temperatureC,
            impedance: sample.impedance,
            eventTime: sample.timestamp,
            isCadence: sample.index % 5 == 0
        )
    }
}
