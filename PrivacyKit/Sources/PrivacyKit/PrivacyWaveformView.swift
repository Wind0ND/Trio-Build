#if canImport(UIKit)
import SwiftUI
import UIKit

public extension PrivacyColor {
    var swiftUIColor: Color { Color(red: red, green: green, blue: blue) }
}

private func hexColor(_ hex: UInt32, opacity: Double = 1) -> Color {
    Color(
        red: Double((hex >> 16) & 255) / 255,
        green: Double((hex >> 8) & 255) / 255,
        blue: Double(hex & 255) / 255
    ).opacity(opacity)
}

// MARK: - Declarative Native SwiftUI Cover Artwork (Zero Canvas)

private struct CoverAuroraRibbonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24.0
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
        var ribbon = Path()
        ribbon.move(to: pt(-2, 15))
        ribbon.addQuadCurve(to: pt(12, 11), control: pt(5, 5))
        ribbon.addQuadCurve(to: pt(26, 7), control: pt(19, 14))
        ribbon.addLine(to: pt(26, 16))
        ribbon.addQuadCurve(to: pt(8, 15), control: pt(15, 19))
        ribbon.addQuadCurve(to: pt(-2, 19), control: pt(3, 13))
        ribbon.closeSubpath()
        return ribbon
    }
}

private struct CoverAuroraHillsShape: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24.0
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
        var hills = Path()
        hills.move(to: pt(0, 18))
        hills.addLine(to: pt(8, 15.5))
        hills.addLine(to: pt(15, 19))
        hills.addLine(to: pt(24, 14.5))
        hills.addLine(to: pt(24, 24))
        hills.addLine(to: pt(0, 24))
        hills.closeSubpath()
        return hills
    }
}

private struct CoverOceanWaveShape: Shape {
    let yBase: CGFloat

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24.0
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
        var wave = Path()
        wave.move(to: pt(0, yBase))
        wave.addQuadCurve(to: pt(12, yBase + 0.3), control: pt(6, yBase - 2.6))
        wave.addQuadCurve(to: pt(24, yBase - 0.5), control: pt(18, yBase + 2.4))
        wave.addLine(to: pt(24, 24))
        wave.addLine(to: pt(0, 24))
        wave.closeSubpath()
        return wave
    }
}

private struct CoverQuarterArcShape: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24.0
        var quarter = Path()
        quarter.move(to: CGPoint(x: rect.minX, y: rect.minY))
        quarter.addLine(to: CGPoint(x: rect.minX + 12 * s, y: rect.minY))
        quarter.addArc(
            center: CGPoint(x: rect.minX, y: rect.minY),
            radius: 12 * s,
            startAngle: .degrees(0),
            endAngle: .degrees(90),
            clockwise: false
        )
        quarter.closeSubpath()
        return quarter
    }
}

public struct PrivacyCoverView: View {
    private let data: Data?
    private let preset: PrivacyCoverPreset
    private let size: CGFloat
    private let brightness: Double

    public init(data: Data?, preset: PrivacyCoverPreset? = nil, size: CGFloat = 24, brightness: Double = 1.0) {
        self.data = data
        self.preset = preset ?? .vinylDark
        self.size = size
        self.brightness = PrivacyPreference.clampedCoverBrightness(brightness)
    }

    public var body: some View {
        let dimOpacity = max(0, min(0.65, 1.0 - brightness))
        Group {
            if let data, data.count <= 1200, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                vectorCover(preset)
            }
        }
        .overlay {
            if dimOpacity > 0.001 {
                Color.black.opacity(dimOpacity)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func vectorCover(_ preset: PrivacyCoverPreset) -> some View {
        let s = max(0.5, size / 24.0)

        switch preset {
        case .vinylDark, .vinylVivid:
            let vivid = preset == .vinylVivid
            ZStack {
                RadialGradient(
                    colors: [hexColor(vivid ? 0x2C2E35 : 0x1F2127), hexColor(0x0B0C0F)],
                    center: .center,
                    startRadius: 0,
                    endRadius: 16 * s
                )
                Circle()
                    .fill(hexColor(vivid ? 0x14151A : 0x111216))
                    .frame(width: 18 * s, height: 18 * s)
                Circle()
                    .stroke(.white.opacity(vivid ? 0.14 : 0.09), lineWidth: max(0.5, 0.6 * s))
                    .frame(width: 18 * s, height: 18 * s)
                Circle()
                    .stroke(.white.opacity(vivid ? 0.08 : 0.055), lineWidth: max(0.4, 0.5 * s))
                    .frame(width: 13.6 * s, height: 13.6 * s)
                Circle()
                    .stroke(.white.opacity(vivid ? 0.09 : 0.06), lineWidth: max(0.4, 0.5 * s))
                    .frame(width: 9.6 * s, height: 9.6 * s)
                Circle()
                    .fill(hexColor(vivid ? 0xC97A4B : 0x5C4638))
                    .frame(width: (vivid ? 6.2 : 6.0) * s, height: (vivid ? 6.2 : 6.0) * s)
                Circle()
                    .fill(hexColor(vivid ? 0x0D0E12 : 0x0B0C0F))
                    .frame(width: 2.2 * s, height: 2.2 * s)
            }

        case .duskDark, .sunsetVivid:
            let vivid = preset == .sunsetVivid
            ZStack {
                LinearGradient(
                    colors: vivid
                        ? [hexColor(0x312E81), hexColor(0xC2416B), hexColor(0xF59E0B)]
                        : [hexColor(0x121521), hexColor(0x2A2433), hexColor(0x101116)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                Circle()
                    .fill(vivid ? hexColor(0xFDE68A, opacity: 0.9) : hexColor(0x6B5B6E, opacity: 0.55))
                    .frame(width: (vivid ? 9.0 : 8.4) * s, height: (vivid ? 9.0 : 8.4) * s)
                    .position(x: 12 * s, y: 14 * s)
                Rectangle()
                    .fill(vivid ? hexColor(0x1E1B2E, opacity: 0.88) : hexColor(0x101116, opacity: 0.92))
                    .frame(width: 24 * s, height: 8.5 * s)
                    .position(x: 12 * s, y: 19.75 * s)
                Capsule()
                    .fill(vivid ? hexColor(0xFBBF24, opacity: 0.45) : hexColor(0xA794AC, opacity: 0.25))
                    .frame(width: 12 * s, height: max(0.6, (vivid ? 0.9 : 0.8) * s))
                    .position(x: 12 * s, y: (vivid ? 18.0 : 18.2) * s)
                Capsule()
                    .fill(vivid ? hexColor(0xFBBF24, opacity: 0.28) : hexColor(0xA794AC, opacity: 0.16))
                    .frame(width: 6 * s, height: max(0.5, (vivid ? 0.8 : 0.7) * s))
                    .position(x: 12 * s, y: (vivid ? 20.3 : 20.5) * s)
            }

        case .mistDark, .auroraVivid:
            let dark = preset == .mistDark
            ZStack {
                LinearGradient(
                    colors: dark ? [hexColor(0x091119), hexColor(0x101B24)] : [hexColor(0x071324), hexColor(0x0F293A)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                CoverAuroraRibbonShape()
                    .fill(LinearGradient(
                        colors: dark
                            ? [hexColor(0x254B52, opacity: 0.82), hexColor(0x2C3D59, opacity: 0.68), hexColor(0x352F4A, opacity: 0.62)]
                            : [hexColor(0x34D399, opacity: 0.85), hexColor(0x22D3EE, opacity: 0.65), hexColor(0xA855F7, opacity: 0.7)],
                        startPoint: UnitPoint(x: 0, y: 0.25),
                        endPoint: UnitPoint(x: 1, y: 0.75)
                    ))
                Circle()
                    .fill(.white.opacity(dark ? 0.36 : 0.75))
                    .frame(width: 1.4 * s, height: 1.4 * s)
                    .position(x: 6.2 * s, y: 5.2 * s)
                Circle()
                    .fill(.white.opacity(dark ? 0.26 : 0.55))
                    .frame(width: 1.1 * s, height: 1.1 * s)
                    .position(x: 17.8 * s, y: 4.8 * s)
                CoverAuroraHillsShape()
                    .fill(hexColor(dark ? 0x080D12 : 0x071019))
            }

        case .oceanDark, .oceanVivid:
            let dark = preset == .oceanDark
            ZStack {
                LinearGradient(
                    colors: dark ? [hexColor(0x0A1524), hexColor(0x102033)] : [hexColor(0x0C2340), hexColor(0x155E75)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                Circle()
                    .fill(hexColor(dark ? 0x7C8FA6 : 0xE0F2FE, opacity: dark ? 0.62 : 0.9))
                    .frame(width: (dark ? 4.8 : 5.4) * s, height: (dark ? 4.8 : 5.4) * s)
                    .position(x: 17 * s, y: 6.6 * s)
                CoverOceanWaveShape(yBase: 14.0)
                    .fill(dark ? hexColor(0x183047, opacity: 0.78) : hexColor(0x0EA5E9, opacity: 0.35))
                CoverOceanWaveShape(yBase: 17.0)
                    .fill(dark ? hexColor(0x102033) : hexColor(0x0B3B5A))
                CoverOceanWaveShape(yBase: 20.0)
                    .fill(dark ? hexColor(0x091320) : hexColor(0x082032))
            }

        case .monolithDark, .bauhausVivid:
            let dark = preset == .monolithDark
            ZStack {
                hexColor(dark ? 0x1C1E24 : 0xF3EDE2)
                CoverQuarterArcShape()
                    .fill(hexColor(dark ? 0x101216 : 0x1F2937))
                Circle()
                    .fill(hexColor(dark ? 0x4A4640 : 0xD97742))
                    .frame(width: (dark ? 9.0 : 9.6) * s, height: (dark ? 9.0 : 9.6) * s)
                    .position(x: 15.6 * s, y: 8.6 * s)
                Rectangle()
                    .fill(hexColor(dark ? 0x2C3A47 : 0x2D6A6A))
                    .frame(width: 13 * s, height: 10.5 * s)
                    .position(x: 6.5 * s, y: 18.75 * s)
                Circle()
                    .fill(hexColor(dark ? 0x3A3D45 : 0xEAB308))
                    .frame(width: (dark ? 5.0 : 5.6) * s, height: (dark ? 5.0 : 5.6) * s)
                    .position(x: 18.4 * s, y: 18.4 * s)
            }

        case .cassetteDark, .cassetteVivid:
            let dark = preset == .cassetteDark
            ZStack {
                LinearGradient(
                    colors: dark ? [hexColor(0x1D1A1A), hexColor(0x161414)] : [hexColor(0x3F2B22), hexColor(0x1E1714)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RoundedRectangle(cornerRadius: 2 * s, style: .continuous)
                    .fill(hexColor(dark ? 0x33353B : 0xE7DCC9))
                    .frame(width: 18 * s, height: 13 * s)
                    .position(x: 12 * s, y: 12 * s)
                RoundedRectangle(cornerRadius: 1.4 * s, style: .continuous)
                    .fill(hexColor(dark ? 0x5C493D : 0xD96B43))
                    .frame(width: 18 * s, height: 4.0 * s)
                    .position(x: 12 * s, y: 7.5 * s)
                RoundedRectangle(cornerRadius: 1 * s, style: .continuous)
                    .fill(hexColor(dark ? 0x171619 : 0x2B211C))
                    .frame(width: 13 * s, height: 4.5 * s)
                    .position(x: 12 * s, y: 13.25 * s)
                Circle()
                    .fill(hexColor(dark ? 0x565963 : 0xE7DCC9))
                    .frame(width: 2.8 * s, height: 2.8 * s)
                    .position(x: 9 * s, y: 13.2 * s)
                Circle()
                    .fill(hexColor(dark ? 0x565963 : 0xE7DCC9))
                    .frame(width: 2.8 * s, height: 2.8 * s)
                    .position(x: 15 * s, y: 13.2 * s)
            }

        case .moonDark, .moonVivid:
            let dark = preset == .moonDark
            ZStack {
                LinearGradient(
                    colors: dark ? [hexColor(0x0C0F17), hexColor(0x1B1629)] : [hexColor(0x111827), hexColor(0x2E1A47)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Circle()
                    .fill(hexColor(dark ? 0x8C96A8 : 0xFEF3C7, opacity: dark ? 0.72 : 0.92))
                    .frame(width: (dark ? 11.2 : 12.0) * s, height: (dark ? 11.2 : 12.0) * s)
                    .position(x: 12 * s, y: 11.5 * s)
                Circle()
                    .fill(hexColor(dark ? 0x141321 : 0x1E1A36))
                    .frame(width: (dark ? 9.8 : 10.4) * s, height: (dark ? 9.8 : 10.4) * s)
                    .position(x: 14.5 * s, y: 10.2 * s)
                Circle()
                    .fill(.white.opacity(dark ? 0.34 : 0.75))
                    .frame(width: 1.4 * s, height: 1.4 * s)
                    .position(x: 6.2 * s, y: 6.2 * s)
                Circle()
                    .fill(.white.opacity(dark ? 0.24 : 0.55))
                    .frame(width: 1.2 * s, height: 1.2 * s)
                    .position(x: 18.2 * s, y: 17.8 * s)
                Circle()
                    .fill(.white.opacity(dark ? 0.20 : 0.45))
                    .frame(width: 1.0 * s, height: 1.0 * s)
                    .position(x: 7 * s, y: 18.5 * s)
            }

        case .frostDark, .frostVivid:
            let dark = preset == .frostDark
            ZStack {
                LinearGradient(
                    colors: dark
                        ? [hexColor(0x171A21), hexColor(0x303540), hexColor(0x0E1015)]
                        : [hexColor(0x1F2430), hexColor(0x4B5563), hexColor(0x111318)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Capsule()
                    .fill(.white.opacity(dark ? 0.11 : 0.18))
                    .frame(width: 32 * s, height: 3.8 * s)
                    .rotationEffect(.degrees(-35))
                    .position(x: 12 * s, y: 12 * s)
                Circle()
                    .fill(.white.opacity(dark ? 0.08 : 0.14))
                    .frame(width: 4.0 * s, height: 4.0 * s)
                    .position(x: 17.2 * s, y: 6.8 * s)
            }
        }
    }
}

// MARK: - Declarative Native SwiftUI Meter Views (Zero Canvas)

private struct PrivacyHorizontalGuidesShape: Shape {
    let ys: [CGFloat]
    let padX: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard rect.width > padX * 2 else { return path }
        for y in ys {
            path.move(to: CGPoint(x: rect.minX + padX, y: rect.minY + y))
            path.addLine(to: CGPoint(x: rect.maxX - padX, y: rect.minY + y))
        }
        return path
    }
}

private struct PrivacySmoothCurveShape: Shape {
    let points: [CGPoint]
    let closeAreaToBottom: CGFloat?

    func path(in _: CGRect) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        if points.count > 1 {
            for i in 0 ..< points.count - 1 {
                let p0 = points[max(0, i - 1)]
                let p1 = points[i]
                let p2 = points[i + 1]
                let p3 = points[min(points.count - 1, i + 2)]
                let cp1 = CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6)
                let cp2 = CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6)
                path.addCurve(to: p2, control1: cp1, control2: cp2)
            }
        }
        if let bottom = closeAreaToBottom, let last = points.last {
            path.addLine(to: CGPoint(x: last.x, y: bottom))
            path.addLine(to: CGPoint(x: first.x, y: bottom))
            path.closeSubpath()
        }
        return path
    }
}

private struct PrivacyPolylineShape: Shape {
    let points: [CGPoint]

    func path(in _: CGRect) -> Path {
        var path = Path()
        guard points.count >= 2 else { return path }
        path.addLines(points)
        return path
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
        let effectiveHeight = max(4, height.isFinite ? height : 16)
        let isStale = stale || state.measuredAt == nil
        let isWide = presentation == .wide
        let style = state.resolvedMeterStyle

        Group {
            if isWide && (style == .bars || style == .bandBars) {
                VStack(spacing: 5) {
                    if style == .bandBars {
                        bandBarsLayer(isStale: isStale, wide: true)
                            .frame(maxWidth: .infinity)
                            .frame(height: max(12, effectiveHeight - 12))
                            .clipped()
                    } else {
                        barsLayer(isStale: isStale, wide: true)
                            .frame(maxWidth: .infinity)
                            .frame(height: max(12, effectiveHeight - 12))
                            .clipped()
                    }

                    progressTrackLayer(isStale: isStale)
                        .frame(maxWidth: .infinity)
                        .frame(height: 8)
                        .clipped()
                }
            } else {
                meterLayer(style: style, isStale: isStale, wide: isWide)
                    .frame(
                        idealWidth: isWide ? nil : presentation.preferredWidth,
                        maxWidth: isWide ? .infinity : presentation.preferredWidth,
                        idealHeight: effectiveHeight,
                        maxHeight: effectiveHeight
                    )
                    .clipped()
            }
        }
        .frame(
            idealWidth: isWide ? nil : presentation.preferredWidth,
            maxWidth: isWide ? .infinity : presentation.preferredWidth,
            idealHeight: effectiveHeight,
            maxHeight: effectiveHeight
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(isStale ? "Reading overdue" : "Private activity", bundle: .module))
    }

    @ViewBuilder
    private func meterLayer(style: PrivacyMeterStyle, isStale: Bool, wide: Bool) -> some View {
        switch style {
        case .bars:
            barsLayer(isStale: isStale, wide: wide)
        case .bandBars:
            bandBarsLayer(isStale: isStale, wide: wide)
        case .wave:
            waveLayer(isStale: isStale, wide: wide)
        case .dots:
            dotsLayer(isStale: isStale, wide: wide)
        }
    }

    private func slotValues(count: Int, wide: Bool) -> [(value: Double?, color: Color)] {
        let source = wide ? state.wideWaveformHeights : state.waveformHeights
        let start = max(0, source.count - count)
        let slice = Array(source[start...])
        let padCount = max(0, count - slice.count)
        var result: [(Double?, Color)] = Array(repeating: (nil, state.color.swiftUIColor), count: padCount)
        for (offset, val) in slice.enumerated() {
            let color = state.slotColor(at: start + offset, wide: wide).swiftUIColor
            result.append((val, color))
        }
        return result
    }

    private func barsLayer(isStale: Bool, wide: Bool) -> some View {
        let count = wide ? 14 : (presentation == .minimal ? 5 : 6)
        let slots = slotValues(count: count, wide: wide)
        let padX: CGFloat = wide ? 2.0 : 0.7
        let gap: CGFloat = wide ? 3.2 : (presentation == .minimal ? 1.1 : 1.4)
        let isMono = state.resolvedColorMode == .monochrome
        let mutedGray = Color.secondary.opacity(0.42)

        return GeometryReader { proxy in
            let size = proxy.size
            if size.width > 0, size.height > 0 {
                let availW = max(1, size.width - padX * 2)
                let bw = max(1.0, (availW - gap * CGFloat(count - 1)) / CGFloat(count))
                let midY = size.height / 2
                let maxH = max(2, size.height - 2)

                ZStack(alignment: .topLeading) {
                    if state.resolvedShowBaseline && !isStale {
                        if wide {
                            let rHalf = max(1.5, (maxH / 2) * PrivacyActivityState.referenceBaselineFraction)
                            PrivacyHorizontalGuidesShape(ys: [midY - rHalf, midY + rHalf], padX: padX)
                                .stroke(.white.opacity(0.14), style: StrokeStyle(lineWidth: 0.7, dash: [2, 2.5]))
                        } else {
                            PrivacyHorizontalGuidesShape(ys: [midY], padX: padX)
                                .stroke(.white.opacity(0.16), lineWidth: 0.6)
                        }
                    }

                    ForEach(0 ..< slots.count, id: \.self) { i in
                        let slot = slots[i]
                        let t = count > 1 ? Double(i) / Double(count - 1) : 1.0
                        let x = padX + CGFloat(i) * (bw + gap)
                        let isLast = i == count - 1
                        let barW = (!wide && isLast) ? max(1.0, min(size.width - x, bw * 1.12)) : bw
                        let metrics: (height: CGFloat, fill: Color) = {
                            if isStale {
                                return (max(2, size.height * 0.18), mutedGray)
                            }
                            guard let raw = slot.value, raw.isFinite else {
                                return (max(2, size.height * 0.14), Color.secondary.opacity(0.22))
                            }
                            let frac = min(1, max(0.12, raw))
                            let bh = max(2.2, maxH * frac)
                            let opacity = isMono ? (0.34 + 0.66 * t) : (0.58 + 0.42 * t)
                            return (bh, slot.color.opacity(opacity))
                        }()

                        Capsule()
                            .fill(metrics.fill)
                            .frame(width: barW, height: metrics.height)
                            .position(x: x + barW / 2, y: midY)
                    }
                }
            }
        }
    }

    /// Bottom-aligned vertical bars whose height represents the percentage within
    /// the reading's own color band (linearly mapped 0.18...1.00, no dim background tracks).
    private func bandBarsLayer(isStale: Bool, wide: Bool) -> some View {
        let count = wide ? 14 : (presentation == .minimal ? 5 : 6)
        let slots = slotValues(count: count, wide: wide)
        let padX: CGFloat = wide ? 2.0 : 0.7
        let padY: CGFloat = 1.0
        let gap: CGFloat = wide ? 3.2 : (presentation == .minimal ? 1.1 : 1.4)
        let isMono = state.resolvedColorMode == .monochrome
        let mutedGray = Color.secondary.opacity(0.42)

        return GeometryReader { proxy in
            let size = proxy.size
            if size.width > 0, size.height > 0 {
                let availW = max(1, size.width - padX * 2)
                let bw = max(1.0, (availW - gap * CGFloat(count - 1)) / CGFloat(count))
                let maxH = max(2, size.height - padY * 2)
                let bottomY = size.height - padY

                ZStack(alignment: .topLeading) {
                    if state.resolvedShowBaseline && !isStale {
                        // Subtle 50% mid-band reference line (0.18 + 0.82 * 0.5 = 0.59).
                        let midBandY = bottomY - maxH * 0.59
                        PrivacyHorizontalGuidesShape(ys: [midBandY], padX: padX)
                            .stroke(.white.opacity(0.16), style: StrokeStyle(lineWidth: wide ? 0.7 : 0.55, dash: [2, 2.5]))
                    }

                    ForEach(0 ..< slots.count, id: \.self) { i in
                        let slot = slots[i]
                        let t = count > 1 ? Double(i) / Double(count - 1) : 1.0
                        let x = padX + CGFloat(i) * (bw + gap)
                        let isLast = i == count - 1
                        let barW = (!wide && isLast) ? max(1.0, min(size.width - x, bw * 1.14)) : bw
                        let metrics: (height: CGFloat, fill: Color) = {
                            if isStale {
                                return (max(2.2, maxH * 0.18), mutedGray)
                            }
                            guard let raw = slot.value, raw.isFinite else {
                                return (max(2.0, maxH * 0.14), Color.secondary.opacity(0.22))
                            }
                            let frac = min(1.0, max(0.18, raw))
                            let bh = max(2.4, maxH * frac)
                            let opacity = isMono ? (0.38 + 0.62 * t) : (0.54 + 0.46 * t)
                            return (bh, slot.color.opacity(opacity))
                        }()

                        Capsule()
                            .fill(metrics.fill)
                            .frame(width: barW, height: metrics.height)
                            .position(x: x + barW / 2, y: bottomY - metrics.height / 2)
                    }
                }
            }
        }
    }

    private func progressTrackLayer(isStale: Bool) -> some View {
        let pct = CGFloat(min(0.96, max(0.04, state.progressFraction ?? 0.5)))
        let gradientColors = state.resolvedPaletteColors.map(\.swiftUIColor)
        let usePerPointGradient = !isStale && state.resolvedColorMode == .perPoint

        return GeometryReader { proxy in
            let size = proxy.size
            if size.width > 0, size.height > 0 {
                let midY = size.height / 2
                let trackH: CGFloat = 2.0
                let px = size.width * pct
                let fillW = max(2, px)
                let dotD: CGFloat = 5.2

                ZStack(alignment: .topLeading) {
                    Capsule()
                        .fill(.white.opacity(0.14))
                        .frame(width: size.width, height: trackH)
                        .position(x: size.width / 2, y: midY)

                    if usePerPointGradient {
                        Capsule()
                            .fill(LinearGradient(colors: gradientColors, startPoint: .leading, endPoint: .trailing))
                            .frame(width: size.width, height: trackH)
                            .mask(alignment: .leading) {
                                Capsule().frame(width: fillW, height: trackH)
                            }
                            .position(x: size.width / 2, y: midY)
                    } else {
                        let fill = isStale ? Color.secondary.opacity(0.42) : state.color.swiftUIColor.opacity(0.9)
                        Capsule()
                            .fill(fill)
                            .frame(width: fillW, height: trackH)
                            .position(x: fillW / 2, y: midY)
                    }

                    Circle()
                        .fill(isStale ? Color.secondary.opacity(0.75) : .white.opacity(0.95))
                        .frame(width: dotD, height: dotD)
                        .position(x: px, y: midY)
                }
            }
        }
    }

    private func waveLayer(isStale: Bool, wide: Bool) -> some View {
        let count = wide ? 14 : (presentation == .minimal ? 5 : 6)
        let slots = slotValues(count: count, wide: wide)
        let padX: CGFloat = wide ? 3.0 : 2.0
        let padY: CGFloat = wide ? 3.5 : 2.2
        let latestColor = isStale ? Color.secondary.opacity(0.55) : state.color.swiftUIColor
        let dotR: CGFloat = wide ? 2.8 : (presentation == .minimal ? 1.5 : 1.9)
        let isMono = state.resolvedColorMode == .monochrome

        return GeometryReader { proxy in
            let size = proxy.size
            if size.width > 0, size.height > 0 {
                let innerW = max(1, size.width - padX * 2)
                let innerH = max(2, size.height - padY * 2)

                ZStack(alignment: .topLeading) {
                    if state.resolvedShowBaseline && !isStale {
                        let y5 = padY + (1 - PrivacyActivityState.referenceBaselineFraction) * innerH
                        PrivacyHorizontalGuidesShape(ys: [y5], padX: padX)
                            .stroke(.white.opacity(0.22), style: StrokeStyle(lineWidth: wide ? 0.8 : 0.6, dash: [2, 2.5]))
                    }

                    if isStale {
                        let pts: [CGPoint] = (0 ..< count).map { i in
                            let x = padX + (count > 1 ? CGFloat(i) / CGFloat(count - 1) * innerW : innerW / 2)
                            let y = size.height * 0.56 + sin(Double(i) * 0.9) * 0.6
                            return CGPoint(x: x, y: y)
                        }
                        PrivacySmoothCurveShape(points: pts, closeAreaToBottom: nil)
                            .stroke(latestColor, style: StrokeStyle(lineWidth: wide ? 1.8 : 1.4, lineCap: .round))
                        if let last = pts.last {
                            Circle()
                                .fill(Color.black)
                                .overlay(Circle().stroke(Color.secondary.opacity(0.8), lineWidth: 1.2))
                                .frame(width: dotR * 2, height: dotR * 2)
                                .position(last)
                        }
                    } else {
                        let built: (points: [CGPoint], stops: [Gradient.Stop]) = {
                            var pts: [CGPoint] = []
                            var st: [Gradient.Stop] = []
                            for (i, slot) in slots.enumerated() {
                                guard let raw = slot.value, raw.isFinite else { continue }
                                let frac = min(1, max(0.12, raw))
                                let t = count > 1 ? CGFloat(i) / CGFloat(count - 1) : 1.0
                                let x = padX + t * innerW
                                let y = padY + (1 - frac) * innerH
                                pts.append(CGPoint(x: x, y: y))
                                let color = isMono ? state.color.swiftUIColor.opacity(0.36 + 0.64 * Double(t)) : slot.color
                                st.append(.init(color: color, location: min(1, max(0, Double(t)))))
                            }
                            return (pts, st)
                        }()

                        if let last = built.points.last {
                            if built.points.count >= 2 {
                                let strokeGradient = Gradient(
                                    stops: built.stops.count >= 2
                                        ? built.stops
                                        : [.init(color: latestColor, location: 0), .init(color: latestColor, location: 1)]
                                )
                                PrivacySmoothCurveShape(points: built.points, closeAreaToBottom: size.height)
                                    .fill(LinearGradient(
                                        colors: [latestColor.opacity(0.30), latestColor.opacity(0.02)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ))

                                if wide {
                                    let echoPts = built.points.enumerated().map { idx, p in
                                        CGPoint(x: p.x, y: min(size.height - 1, p.y + 3.0 + sin(Double(idx) * 0.85) * 1.6))
                                    }
                                    PrivacySmoothCurveShape(points: echoPts, closeAreaToBottom: nil)
                                        .stroke(
                                            LinearGradient(gradient: strokeGradient, startPoint: .leading, endPoint: .trailing),
                                            style: StrokeStyle(lineWidth: 1.0, lineCap: .round)
                                        )
                                        .opacity(0.30)
                                }

                                PrivacySmoothCurveShape(points: built.points, closeAreaToBottom: nil)
                                    .stroke(
                                        LinearGradient(gradient: strokeGradient, startPoint: .leading, endPoint: .trailing),
                                        style: StrokeStyle(lineWidth: wide ? 2.1 : 1.6, lineCap: .round, lineJoin: .round)
                                    )
                            }

                            let haloR = dotR + (wide ? 2.2 : 1.6)
                            Circle()
                                .fill(latestColor.opacity(0.30))
                                .frame(width: haloR * 2, height: haloR * 2)
                                .position(last)
                            Circle()
                                .fill(latestColor)
                                .frame(width: dotR * 2, height: dotR * 2)
                                .position(last)
                        }
                    }
                }
            }
        }
    }

    private func dotsLayer(isStale: Bool, wide: Bool) -> some View {
        let count = wide ? 12 : (presentation == .minimal ? 3 : 5)
        let slots = slotValues(count: count, wide: wide)
        let padX: CGFloat = wide ? 5.0 : 2.5
        let padY: CGFloat = wide ? 4.5 : 2.6
        let isMono = state.resolvedColorMode == .monochrome

        return GeometryReader { proxy in
            let size = proxy.size
            if size.width > 0, size.height > 0 {
                let innerW = max(1, size.width - padX * 2)
                let innerH = max(2, size.height - padY * 2)
                let items: [(point: CGPoint, color: Color, t: Double)] = slots.enumerated().compactMap { i, slot in
                    let t = count > 1 ? Double(i) / Double(count - 1) : 1.0
                    let x = padX + CGFloat(t) * innerW
                    if isStale {
                        return (CGPoint(x: x, y: size.height / 2), Color.secondary.opacity(0.55), t)
                    }
                    guard let raw = slot.value, raw.isFinite else { return nil }
                    let frac = min(1, max(0.12, raw))
                    let y = padY + (1 - frac) * innerH
                    return (CGPoint(x: x, y: y), isMono ? state.color.swiftUIColor : slot.color, t)
                }

                ZStack(alignment: .topLeading) {
                    if state.resolvedShowBaseline && !isStale {
                        let y5 = padY + (1 - PrivacyActivityState.referenceBaselineFraction) * innerH
                        PrivacyHorizontalGuidesShape(ys: [y5], padX: padX)
                            .stroke(.white.opacity(0.20), style: StrokeStyle(lineWidth: wide ? 0.8 : 0.6, dash: [1.8, 2.4]))
                    }

                    if items.count >= 2 {
                        PrivacyPolylineShape(points: items.map(\.point))
                            .stroke(
                                .white.opacity(isStale ? 0.18 : 0.22),
                                style: StrokeStyle(lineWidth: wide ? 1.1 : 0.8, lineCap: .round, lineJoin: .round)
                            )
                    }

                    ForEach(0 ..< items.count, id: \.self) { idx in
                        let item = items[idx]
                        if isStale {
                            let r: CGFloat = wide ? 2.2 : 1.35
                            Circle()
                                .stroke(item.color, lineWidth: 1.0)
                                .frame(width: r * 2, height: r * 2)
                                .position(item.point)
                        } else {
                            let r: CGFloat = wide
                                ? (1.7 + CGFloat(item.t) * 2.1)
                                : (presentation == .minimal ? (1.2 + CGFloat(item.t) * 0.9) : (1.1 + CGFloat(item.t) * 1.15))
                            let op = isMono ? (0.34 + 0.66 * item.t) : (0.55 + 0.45 * item.t)
                            if idx == items.count - 1 {
                                let haloR = r + (wide ? 3.2 : 2.0)
                                Circle()
                                    .fill(item.color.opacity(0.30))
                                    .frame(width: haloR * 2, height: haloR * 2)
                                    .position(item.point)
                            }
                            Circle()
                                .fill(item.color.opacity(op))
                                .frame(width: r * 2, height: r * 2)
                                .position(item.point)
                        }
                    }
                }
            }
        }
    }
}
#endif
