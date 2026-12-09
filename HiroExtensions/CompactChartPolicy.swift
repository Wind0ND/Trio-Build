import Foundation

enum HiroCompactChartPolicy {
    /// A linear scale with one headroom allowance, in 2.5 mmol/L steps. No high-value cap.
    static func upperBound(maximumMgDL: Double) -> Double {
        guard maximumMgDL.isFinite else { return 270 }
        return max(270, ceil((maximumMgDL + 18) / 45) * 45)
    }
    /// Share the old chart allocation with a compact row; small screens retain a 32pt row.
    static func recentRowHeight(availableChart: Double, minimumChart: Double) -> Double {
        min(44, max(32, max(availableChart, minimumChart) - minimumChart))
    }
}
