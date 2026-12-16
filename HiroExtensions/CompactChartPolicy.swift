import Foundation

enum HiroCompactChartPolicy {
    // Centre of the overlaid button, plus room for the top half of the glass bar.
    static let buttonBottomOffset: CGFloat = 52
    static func missingBarInset(viewBottom: CGFloat, screenBottom: CGFloat?) -> CGFloat {
        guard let screenBottom else { return 0 }
        return max(0, buttonBottomOffset + 32 - max(0, screenBottom - viewBottom))
    }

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
