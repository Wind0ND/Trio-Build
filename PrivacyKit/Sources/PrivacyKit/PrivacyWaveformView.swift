#if canImport(UIKit)
import SwiftUI
import UIKit

public extension PrivacyColor {
    var swiftUIColor: Color { Color(red: red, green: green, blue: blue) }
}

public struct PrivacyCoverView: View {
    private let data: Data?
    private let size: CGFloat

    public init(data: Data?, size: CGFloat = 24) {
        self.data = data
        self.size = size
    }

    public var body: some View {
        Group {
            if let data, data.count <= 1200, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    LinearGradient(colors: [Color(white: 0.12), Color(white: 0.28), .black], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Capsule().fill(.white.opacity(0.13))
                        .frame(width: size * 1.3, height: size * 0.16).rotationEffect(.degrees(-35))
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.18))
        .accessibilityHidden(true)
    }
}

public struct PrivacyWaveformView: View {
    private let state: PrivacyActivityState
    private let stale: Bool
    private let height: CGFloat
    private let presentation: PrivacyMeterPresentation

    public init(state: PrivacyActivityState, stale: Bool, height: CGFloat = 16, presentation: PrivacyMeterPresentation = .standard) {
        self.state = state
        self.stale = stale
        self.height = height
        self.presentation = presentation
    }

    public var body: some View {
        let effectiveHeight = max(2, height.isFinite ? height : 16)
        let heights = state.waveformHeights
        let spacing: CGFloat = presentation == .minimal ? 0.9 : 1.0
        let maxBarWidth: CGFloat = presentation == .minimal ? 1.4 : 2.0
        Group {
            if stale || state.measuredAt == nil {
                let diameter = min(11, effectiveHeight)
                Circle()
                    .strokeBorder(lineWidth: 1.5)
                    .frame(width: diameter, height: diameter)
            } else {
                HStack(alignment: .center, spacing: spacing) {
                    ForEach(0 ..< 6, id: \.self) { index in
                        let value = heights.indices.contains(index) ? heights[index] : nil
                        let fraction = value.flatMap { $0.isFinite ? min(1, max(0.12, $0)) : nil } ?? 0.12
                        let barHeight = min(effectiveHeight, max(min(2, effectiveHeight), effectiveHeight * fraction))
                        Capsule()
                            .fill(value == nil ? Color.secondary.opacity(0.25) : state.color.swiftUIColor)
                            .frame(
                                minWidth: 0.8,
                                maxWidth: index == 5 ? maxBarWidth : maxBarWidth * 0.85,
                                minHeight: barHeight,
                                maxHeight: barHeight
                            )
                    }
                }
                .padding(.horizontal, 0.5)
            }
        }
        .frame(maxWidth: presentation.preferredWidth, maxHeight: effectiveHeight)
        .foregroundStyle(state.color.swiftUIColor)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(stale ? "Reading overdue" : "Private activity", bundle: .module))
    }
}
#endif
