#if canImport(SibionicsCore)
import SibionicsCore
#endif

/// One ordering rule for decoded pages, shared by the CGM manager and the
/// history replay so the vendor pipeline's ascending-index invariant has a
/// single definition.
enum SibionicsReadingOrder {
    /// Sort by index and drop repeated indices, keeping the earliest event time.
    /// The pipeline requires ascending contiguous input and a page may arrive
    /// in wire order.
    static func orderedUnique(_ readings: [SibionicsReading]) -> [SibionicsReading] {
        let sorted = readings.sorted {
            $0.index != $1.index ? $0.index < $1.index : $0.eventTime < $1.eventTime
        }
        var seen = Set<Int>()
        return sorted.filter { seen.insert($0.index).inserted }
    }
}
