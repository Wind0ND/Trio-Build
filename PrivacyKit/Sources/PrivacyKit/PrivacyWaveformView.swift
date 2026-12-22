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

public struct PrivacyCoverView: View {
    private let data: Data?
    private let preset: PrivacyCoverPreset
    private let size: CGFloat

    public init(data: Data?, preset: PrivacyCoverPreset? = nil, size: CGFloat = 24) {
        self.data = data
        self.preset = preset ?? .vinylDark
        self.size = size
    }

    public var body: some View {
        Group {
            if let data, data.count <= 1200, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Canvas { context, canvasSize in
                    drawCover(preset, in: &context, size: canvasSize)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
        .accessibilityHidden(true)
    }

    private func drawCover(_ preset: PrivacyCoverPreset, in context: inout GraphicsContext, size: CGSize) {
        let s = min(size.width, size.height) / 24.0
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * s, y: y * s) }
        func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
            CGRect(x: x * s, y: y * s, width: w * s, height: h * s)
        }
        func circle(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat) -> Path {
            Path(ellipseIn: rect(cx - r, cy - r, r * 2, r * 2))
        }
        let full = CGRect(origin: .zero, size: size)

        switch preset {
        case .vinylDark:
            context.fill(Path(full), with: .radialGradient(
                Gradient(colors: [hexColor(0x1F2127), hexColor(0x0B0C0F)]),
                center: pt(12, 12), startRadius: 0, endRadius: 16 * s
            ))
            context.fill(circle(12, 12, 9), with: .color(hexColor(0x111216)))
            context.stroke(circle(12, 12, 9), with: .color(.white.opacity(0.09)), lineWidth: max(0.5, 0.6 * s))
            context.stroke(circle(12, 12, 6.8), with: .color(.white.opacity(0.055)), lineWidth: max(0.4, 0.5 * s))
            context.stroke(circle(12, 12, 4.8), with: .color(.white.opacity(0.06)), lineWidth: max(0.4, 0.5 * s))
            context.fill(circle(12, 12, 3.0), with: .color(hexColor(0x5C4638)))
            context.fill(circle(12, 12, 1.1), with: .color(hexColor(0x0B0C0F)))

        case .vinylVivid:
            context.fill(Path(full), with: .radialGradient(
                Gradient(colors: [hexColor(0x2C2E35), hexColor(0x0B0C0F)]),
                center: pt(12, 12), startRadius: 0, endRadius: 16 * s
            ))
            context.fill(circle(12, 12, 9), with: .color(hexColor(0x14151A)))
            context.stroke(circle(12, 12, 9), with: .color(.white.opacity(0.14)), lineWidth: max(0.5, 0.6 * s))
            context.stroke(circle(12, 12, 6.8), with: .color(.white.opacity(0.08)), lineWidth: max(0.4, 0.5 * s))
            context.stroke(circle(12, 12, 4.8), with: .color(.white.opacity(0.09)), lineWidth: max(0.4, 0.5 * s))
            context.fill(circle(12, 12, 3.1), with: .color(hexColor(0xC97A4B)))
            context.fill(circle(12, 12, 1.1), with: .color(hexColor(0x0D0E12)))

        case .duskDark:
            context.fill(Path(full), with: .linearGradient(
                Gradient(colors: [hexColor(0x121521), hexColor(0x2A2433), hexColor(0x101116)]),
                startPoint: pt(0, 0), endPoint: pt(0, 24)
            ))
            context.fill(circle(12, 14, 4.2), with: .color(hexColor(0x6B5B6E, opacity: 0.55)))
            context.fill(Path(rect(0, 15.5, 24, 8.5)), with: .color(hexColor(0x101116, opacity: 0.92)))
            var l1 = Path()
            l1.move(to: pt(6, 18.2)); l1.addLine(to: pt(18, 18.2))
            context.stroke(l1, with: .color(hexColor(0xA794AC, opacity: 0.25)), style: StrokeStyle(lineWidth: max(0.6, 0.8 * s), lineCap: .round))
            var l2 = Path()
            l2.move(to: pt(9, 20.5)); l2.addLine(to: pt(15, 20.5))
            context.stroke(l2, with: .color(hexColor(0xA794AC, opacity: 0.16)), style: StrokeStyle(lineWidth: max(0.5, 0.7 * s), lineCap: .round))

        case .sunsetVivid:
            context.fill(Path(full), with: .linearGradient(
                Gradient(colors: [hexColor(0x312E81), hexColor(0xC2416B), hexColor(0xF59E0B)]),
                startPoint: pt(0, 0), endPoint: pt(0, 24)
            ))
            context.fill(circle(12, 14, 4.5), with: .color(hexColor(0xFDE68A, opacity: 0.9)))
            context.fill(Path(rect(0, 15.5, 24, 8.5)), with: .color(hexColor(0x1E1B2E, opacity: 0.88)))
            var l1 = Path()
            l1.move(to: pt(6, 18)); l1.addLine(to: pt(18, 18))
            context.stroke(l1, with: .color(hexColor(0xFBBF24, opacity: 0.45)), style: StrokeStyle(lineWidth: max(0.6, 0.9 * s), lineCap: .round))
            var l2 = Path()
            l2.move(to: pt(9, 20.3)); l2.addLine(to: pt(15, 20.3))
            context.stroke(l2, with: .color(hexColor(0xFBBF24, opacity: 0.28)), style: StrokeStyle(lineWidth: max(0.5, 0.8 * s), lineCap: .round))

        case .mistDark, .auroraVivid:
            let dark = preset == .mistDark
            context.fill(Path(full), with: .linearGradient(
                Gradient(colors: dark ? [hexColor(0x091119), hexColor(0x101B24)] : [hexColor(0x071324), hexColor(0x0F293A)]),
                startPoint: pt(0, 0), endPoint: pt(0, 24)
            ))
            var ribbon = Path()
            ribbon.move(to: pt(-2, 15))
            ribbon.addQuadCurve(to: pt(12, 11), control: pt(5, 5))
            ribbon.addQuadCurve(to: pt(26, 7), control: pt(19, 14))
            ribbon.addLine(to: pt(26, 16))
            ribbon.addQuadCurve(to: pt(8, 15), control: pt(15, 19))
            ribbon.addQuadCurve(to: pt(-2, 19), control: pt(3, 13))
            ribbon.closeSubpath()
            context.fill(ribbon, with: .linearGradient(
                Gradient(colors: dark
                    ? [hexColor(0x254B52, opacity: 0.82), hexColor(0x2C3D59, opacity: 0.68), hexColor(0x352F4A, opacity: 0.62)]
                    : [hexColor(0x34D399, opacity: 0.85), hexColor(0x22D3EE, opacity: 0.65), hexColor(0xA855F7, opacity: 0.7)]),
                startPoint: pt(0, 6), endPoint: pt(24, 18)
            ))
            context.fill(circle(6.2, 5.2, 0.7), with: .color(.white.opacity(dark ? 0.36 : 0.75)))
            context.fill(circle(17.8, 4.8, 0.55), with: .color(.white.opacity(dark ? 0.26 : 0.55)))
            var hills = Path()
            hills.move(to: pt(0, 18)); hills.addLine(to: pt(8, 15.5)); hills.addLine(to: pt(15, 19))
            hills.addLine(to: pt(24, 14.5)); hills.addLine(to: pt(24, 24)); hills.addLine(to: pt(0, 24)); hills.closeSubpath()
            context.fill(hills, with: .color(hexColor(dark ? 0x080D12 : 0x071019)))

        case .oceanDark, .oceanVivid:
            let dark = preset == .oceanDark
            context.fill(Path(full), with: .linearGradient(
                Gradient(colors: dark ? [hexColor(0x0A1524), hexColor(0x102033)] : [hexColor(0x0C2340), hexColor(0x155E75)]),
                startPoint: pt(0, 0), endPoint: pt(0, 24)
            ))
            context.fill(circle(17, 6.6, dark ? 2.4 : 2.7), with: .color(hexColor(dark ? 0x7C8FA6 : 0xE0F2FE, opacity: dark ? 0.62 : 0.9)))
            for (yBase, color) in [(14.0, dark ? hexColor(0x183047, opacity: 0.78) : hexColor(0x0EA5E9, opacity: 0.35)),
                                    (17.0, dark ? hexColor(0x102033) : hexColor(0x0B3B5A)),
                                    (20.0, dark ? hexColor(0x091320) : hexColor(0x082032))] {
                var wave = Path()
                wave.move(to: pt(0, yBase))
                wave.addQuadCurve(to: pt(12, yBase + 0.3), control: pt(6, yBase - 2.6))
                wave.addQuadCurve(to: pt(24, yBase - 0.5), control: pt(18, yBase + 2.4))
                wave.addLine(to: pt(24, 24)); wave.addLine(to: pt(0, 24)); wave.closeSubpath()
                context.fill(wave, with: .color(color))
            }

        case .monolithDark, .bauhausVivid:
            let dark = preset == .monolithDark
            context.fill(Path(full), with: .color(hexColor(dark ? 0x1C1E24 : 0xF3EDE2)))
            var quarter = Path()
            quarter.move(to: pt(0, 0))
            quarter.addLine(to: pt(12, 0))
            quarter.addArc(center: pt(0, 0), radius: 12 * s, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
            quarter.closeSubpath()
            context.fill(quarter, with: .color(hexColor(dark ? 0x101216 : 0x1F2937)))
            context.fill(circle(15.6, 8.6, dark ? 4.5 : 4.8), with: .color(hexColor(dark ? 0x4A4640 : 0xD97742)))
            context.fill(Path(rect(0, 13.5, 13, 10.5)), with: .color(hexColor(dark ? 0x2C3A47 : 0x2D6A6A)))
            context.fill(circle(18.4, 18.4, dark ? 2.5 : 2.8), with: .color(hexColor(dark ? 0x3A3D45 : 0xEAB308)))

        case .cassetteDark, .cassetteVivid:
            let dark = preset == .cassetteDark
            context.fill(Path(full), with: .linearGradient(
                Gradient(colors: dark ? [hexColor(0x1D1A1A), hexColor(0x161414)] : [hexColor(0x3F2B22), hexColor(0x1E1714)]),
                startPoint: pt(0, 0), endPoint: pt(24, 24)
            ))
            context.fill(Path(roundedRect: rect(3, 5.5, 18, 13), cornerRadius: 2 * s), with: .color(hexColor(dark ? 0x33353B : 0xE7DCC9)))
            context.fill(Path(roundedRect: rect(3, 5.5, 18, 4.0), cornerRadius: 1.4 * s), with: .color(hexColor(dark ? 0x5C493D : 0xD96B43)))
            context.fill(Path(roundedRect: rect(5.5, 11, 13, 4.5), cornerRadius: 1 * s), with: .color(hexColor(dark ? 0x171619 : 0x2B211C)))
            context.fill(circle(9, 13.2, 1.4), with: .color(hexColor(dark ? 0x565963 : 0xE7DCC9)))
            context.fill(circle(15, 13.2, 1.4), with: .color(hexColor(dark ? 0x565963 : 0xE7DCC9)))

        case .moonDark, .moonVivid:
            let dark = preset == .moonDark
            context.fill(Path(full), with: .linearGradient(
                Gradient(colors: dark ? [hexColor(0x0C0F17), hexColor(0x1B1629)] : [hexColor(0x111827), hexColor(0x2E1A47)]),
                startPoint: pt(0, 0), endPoint: pt(24, 24)
            ))
            context.fill(circle(12, 11.5, dark ? 5.6 : 6.0), with: .color(hexColor(dark ? 0x8C96A8 : 0xFEF3C7, opacity: dark ? 0.72 : 0.92)))
            context.fill(circle(14.5, 10.2, dark ? 4.9 : 5.2), with: .color(hexColor(dark ? 0x141321 : 0x1E1A36)))
            context.fill(circle(6.2, 6.2, 0.7), with: .color(.white.opacity(dark ? 0.34 : 0.75)))
            context.fill(circle(18.2, 17.8, 0.6), with: .color(.white.opacity(dark ? 0.24 : 0.55)))
            context.fill(circle(7, 18.5, 0.5), with: .color(.white.opacity(dark ? 0.20 : 0.45)))

        case .frostDark, .frostVivid:
            let dark = preset == .frostDark
            context.fill(Path(full), with: .linearGradient(
                Gradient(colors: dark ? [hexColor(0x171A21), hexColor(0x303540), hexColor(0x0E1015)] : [hexColor(0x1F2430), hexColor(0x4B5563), hexColor(0x111318)]),
                startPoint: pt(0, 0), endPoint: pt(24, 24)
            ))
            var sheen = context
            sheen.translateBy(x: 12 * s, y: 12 * s)
            sheen.rotate(by: .degrees(-35))
            sheen.fill(Path(roundedRect: rect(-16, -1.9, 32, 3.8), cornerRadius: 1.9 * s), with: .color(.white.opacity(dark ? 0.11 : 0.18)))
            context.fill(circle(17.2, 6.8, 2.0), with: .color(.white.opacity(dark ? 0.08 : 0.14)))
        }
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
            if isWide && style == .bars {
                VStack(spacing: 5) {
                    Canvas { context, size in
                        drawBars(in: &context, size: size, isStale: isStale, wide: true)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: max(12, effectiveHeight - 12))
                    .clipped()

                    Canvas { context, size in
                        drawProgressTrack(in: &context, size: size, isStale: isStale)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 8)
                    .clipped()
                }
            } else {
                Canvas { context, size in
                    switch style {
                    case .bars:
                        drawBars(in: &context, size: size, isStale: isStale, wide: isWide)
                    case .wave:
                        drawWave(in: &context, size: size, isStale: isStale, wide: isWide)
                    case .dots:
                        drawDots(in: &context, size: size, isStale: isStale, wide: isWide)
                    }
                }
                .frame(maxWidth: presentation.preferredWidth, maxHeight: effectiveHeight)
                .clipped()
            }
        }
        .frame(maxWidth: isWide ? .infinity : presentation.preferredWidth, maxHeight: effectiveHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(isStale ? "Reading overdue" : "Private activity", bundle: .module))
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

    private func drawBars(in context: inout GraphicsContext, size: CGSize, isStale: Bool, wide: Bool) {
        let count = wide ? 14 : (presentation == .minimal ? 5 : 6)
        let slots = slotValues(count: count, wide: wide)
        let padX: CGFloat = wide ? 2.0 : 0.7
        let gap: CGFloat = wide ? 3.2 : (presentation == .minimal ? 1.1 : 1.4)
        let availW = max(1, size.width - padX * 2)
        let bw = max(1.0, (availW - gap * CGFloat(count - 1)) / CGFloat(count))
        let midY = size.height / 2
        let maxH = max(2, size.height - 2)

        if state.resolvedShowBaseline && !isStale {
            if wide {
                let rHalf = max(1.5, (maxH / 2) * PrivacyActivityState.referenceBaselineFraction)
                for y in [midY - rHalf, midY + rHalf] {
                    var guide = Path()
                    guide.move(to: CGPoint(x: padX, y: y))
                    guide.addLine(to: CGPoint(x: size.width - padX, y: y))
                    context.stroke(guide, with: .color(.white.opacity(0.14)), style: StrokeStyle(lineWidth: 0.7, dash: [2, 2.5]))
                }
            } else {
                var guide = Path()
                guide.move(to: CGPoint(x: padX, y: midY))
                guide.addLine(to: CGPoint(x: size.width - padX, y: midY))
                context.stroke(guide, with: .color(.white.opacity(0.16)), lineWidth: 0.6)
            }
        }

        let isMono = state.resolvedColorMode == .monochrome
        let mutedGray = Color.secondary.opacity(0.42)
        for (i, slot) in slots.enumerated() {
            let t = count > 1 ? Double(i) / Double(count - 1) : 1.0
            let x = padX + CGFloat(i) * (bw + gap)
            let isLast = i == count - 1
            let barW = (!wide && isLast) ? min(size.width - x, bw * 1.12) : bw
            if isStale {
                let bh = max(2, size.height * 0.18)
                let rect = CGRect(x: x, y: midY - bh / 2, width: barW, height: bh)
                context.fill(Path(roundedRect: rect, cornerRadius: barW / 2), with: .color(mutedGray))
                continue
            }
            guard let raw = slot.value, raw.isFinite else {
                let bh = max(2, size.height * 0.14)
                let rect = CGRect(x: x, y: midY - bh / 2, width: barW, height: bh)
                context.fill(Path(roundedRect: rect, cornerRadius: barW / 2), with: .color(Color.secondary.opacity(0.22)))
                continue
            }
            let frac = min(1, max(0.12, raw))
            let bh = max(2.2, maxH * frac)
            let opacity = isMono ? (0.34 + 0.66 * t) : (0.58 + 0.42 * t)
            let rect = CGRect(x: x, y: midY - bh / 2, width: barW, height: bh)
            context.fill(Path(roundedRect: rect, cornerRadius: barW / 2), with: .color(slot.color.opacity(opacity)))
        }
    }

    private func drawProgressTrack(in context: inout GraphicsContext, size: CGSize, isStale: Bool) {
        let midY = size.height / 2
        let trackH: CGFloat = 2.0
        let trackRect = CGRect(x: 0, y: midY - trackH / 2, width: size.width, height: trackH)
        context.fill(Path(roundedRect: trackRect, cornerRadius: 1), with: .color(.white.opacity(0.14)))

        let pct = CGFloat(min(0.96, max(0.04, state.progressFraction ?? 0.5)))
        let px = size.width * pct
        let fillRect = CGRect(x: 0, y: midY - trackH / 2, width: max(2, px), height: trackH)

        if !isStale && state.resolvedColorMode == .perPoint {
            let gradientColors = state.resolvedPalettePreset.colors.map(\.swiftUIColor)
            context.fill(Path(roundedRect: fillRect, cornerRadius: 1), with: .linearGradient(
                Gradient(colors: gradientColors),
                startPoint: CGPoint(x: 0, y: midY),
                endPoint: CGPoint(x: size.width, y: midY)
            ))
        } else {
            let fill = isStale ? Color.secondary.opacity(0.42) : state.color.swiftUIColor.opacity(0.9)
            context.fill(Path(roundedRect: fillRect, cornerRadius: 1), with: .color(fill))
        }

        let dotR: CGFloat = 2.6
        let dotRect = CGRect(x: px - dotR, y: midY - dotR, width: dotR * 2, height: dotR * 2)
        context.fill(Path(ellipseIn: dotRect), with: .color(isStale ? Color.secondary.opacity(0.75) : .white.opacity(0.95)))
    }

    private func smoothPath(for points: [CGPoint]) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        guard points.count > 1 else { return path }
        for i in 0 ..< points.count - 1 {
            let p0 = points[max(0, i - 1)]
            let p1 = points[i]
            let p2 = points[i + 1]
            let p3 = points[min(points.count - 1, i + 2)]
            let cp1 = CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6)
            let cp2 = CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6)
            path.addCurve(to: p2, control1: cp1, control2: cp2)
        }
        return path
    }

    private func drawWave(in context: inout GraphicsContext, size: CGSize, isStale: Bool, wide: Bool) {
        let count = wide ? 14 : (presentation == .minimal ? 5 : 6)
        let slots = slotValues(count: count, wide: wide)
        let padX: CGFloat = wide ? 3.0 : 2.0
        let padY: CGFloat = wide ? 3.5 : 2.2
        let innerW = max(1, size.width - padX * 2)
        let innerH = max(2, size.height - padY * 2)

        if state.resolvedShowBaseline && !isStale {
            let y5 = padY + (1 - PrivacyActivityState.referenceBaselineFraction) * innerH
            var guide = Path()
            guide.move(to: CGPoint(x: padX, y: y5))
            guide.addLine(to: CGPoint(x: size.width - padX, y: y5))
            context.stroke(guide, with: .color(.white.opacity(0.22)), style: StrokeStyle(lineWidth: wide ? 0.8 : 0.6, dash: [2, 2.5]))
        }

        let latestColor = isStale ? Color.secondary.opacity(0.55) : state.color.swiftUIColor
        let dotR: CGFloat = wide ? 2.8 : (presentation == .minimal ? 1.5 : 1.9)

        if isStale {
            let pts: [CGPoint] = (0 ..< count).map { i in
                let x = padX + (count > 1 ? CGFloat(i) / CGFloat(count - 1) * innerW : innerW / 2)
                let y = size.height * 0.56 + sin(Double(i) * 0.9) * 0.6
                return CGPoint(x: x, y: y)
            }
            context.stroke(smoothPath(for: pts), with: .color(latestColor), style: StrokeStyle(lineWidth: wide ? 1.8 : 1.4, lineCap: .round))
            if let last = pts.last {
                let hole = CGRect(x: last.x - dotR, y: last.y - dotR, width: dotR * 2, height: dotR * 2)
                context.fill(Path(ellipseIn: hole), with: .color(.black))
                context.stroke(Path(ellipseIn: hole), with: .color(Color.secondary.opacity(0.8)), lineWidth: 1.2)
            }
            return
        }

        var points: [CGPoint] = []
        var stops: [Gradient.Stop] = []
        let isMono = state.resolvedColorMode == .monochrome
        for (i, slot) in slots.enumerated() {
            guard let raw = slot.value, raw.isFinite else { continue }
            let frac = min(1, max(0.12, raw))
            let t = count > 1 ? CGFloat(i) / CGFloat(count - 1) : 1.0
            let x = padX + t * innerW
            let y = padY + (1 - frac) * innerH
            points.append(CGPoint(x: x, y: y))
            let color = isMono ? state.color.swiftUIColor.opacity(0.36 + 0.64 * Double(t)) : slot.color
            stops.append(.init(color: color, location: min(1, max(0, Double(t)))))
        }

        guard let first = points.first, let last = points.last else { return }
        if points.count >= 2 {
            let linePath = smoothPath(for: points)
            var areaPath = linePath
            areaPath.addLine(to: CGPoint(x: last.x, y: size.height))
            areaPath.addLine(to: CGPoint(x: first.x, y: size.height))
            areaPath.closeSubpath()

            context.fill(areaPath, with: .linearGradient(
                Gradient(colors: [latestColor.opacity(0.30), latestColor.opacity(0.02)]),
                startPoint: CGPoint(x: 0, y: 0),
                endPoint: CGPoint(x: 0, y: size.height)
            ))

            let strokeGradient = Gradient(stops: stops.count >= 2 ? stops : [.init(color: latestColor, location: 0), .init(color: latestColor, location: 1)])
            if wide {
                let echoPts = points.enumerated().map { idx, p in
                    CGPoint(x: p.x, y: min(size.height - 1, p.y + 3.0 + sin(Double(idx) * 0.85) * 1.6))
                }
                var echoContext = context
                echoContext.opacity = 0.30
                echoContext.stroke(smoothPath(for: echoPts), with: .linearGradient(
                    strokeGradient, startPoint: CGPoint(x: padX, y: 0), endPoint: CGPoint(x: size.width - padX, y: 0)
                ), style: StrokeStyle(lineWidth: 1.0, lineCap: .round))
            }

            context.stroke(linePath, with: .linearGradient(
                strokeGradient, startPoint: CGPoint(x: padX, y: 0), endPoint: CGPoint(x: size.width - padX, y: 0)
            ), style: StrokeStyle(lineWidth: wide ? 2.1 : 1.6, lineCap: .round, lineJoin: .round))
        }

        let haloR = dotR + (wide ? 2.2 : 1.6)
        context.fill(Path(ellipseIn: CGRect(x: last.x - haloR, y: last.y - haloR, width: haloR * 2, height: haloR * 2)), with: .color(latestColor.opacity(0.30)))
        context.fill(Path(ellipseIn: CGRect(x: last.x - dotR, y: last.y - dotR, width: dotR * 2, height: dotR * 2)), with: .color(latestColor))
    }

    private func drawDots(in context: inout GraphicsContext, size: CGSize, isStale: Bool, wide: Bool) {
        let count = wide ? 12 : (presentation == .minimal ? 3 : 5)
        let slots = slotValues(count: count, wide: wide)
        let padX: CGFloat = wide ? 5.0 : 2.5
        let padY: CGFloat = wide ? 4.5 : 2.6
        let innerW = max(1, size.width - padX * 2)
        let innerH = max(2, size.height - padY * 2)

        if state.resolvedShowBaseline && !isStale {
            let y5 = padY + (1 - PrivacyActivityState.referenceBaselineFraction) * innerH
            var guide = Path()
            guide.move(to: CGPoint(x: padX, y: y5))
            guide.addLine(to: CGPoint(x: size.width - padX, y: y5))
            context.stroke(guide, with: .color(.white.opacity(0.20)), style: StrokeStyle(lineWidth: wide ? 0.8 : 0.6, dash: [1.8, 2.4]))
        }

        var items: [(point: CGPoint, color: Color, t: Double)] = []
        let isMono = state.resolvedColorMode == .monochrome
        for (i, slot) in slots.enumerated() {
            let t = count > 1 ? Double(i) / Double(count - 1) : 1.0
            let x = padX + CGFloat(t) * innerW
            if isStale {
                items.append((CGPoint(x: x, y: size.height / 2), Color.secondary.opacity(0.55), t))
                continue
            }
            guard let raw = slot.value, raw.isFinite else { continue }
            let frac = min(1, max(0.12, raw))
            let y = padY + (1 - frac) * innerH
            items.append((CGPoint(x: x, y: y), isMono ? state.color.swiftUIColor : slot.color, t))
        }

        if items.count >= 2 {
            var line = Path()
            line.addLines(items.map(\.point))
            context.stroke(line, with: .color(.white.opacity(isStale ? 0.18 : 0.22)), style: StrokeStyle(lineWidth: wide ? 1.1 : 0.8, lineCap: .round, lineJoin: .round))
        }

        for (idx, item) in items.enumerated() {
            if isStale {
                let r: CGFloat = wide ? 2.2 : 1.35
                context.stroke(Path(ellipseIn: CGRect(x: item.point.x - r, y: item.point.y - r, width: r * 2, height: r * 2)), with: .color(item.color), lineWidth: 1.0)
                continue
            }
            let r: CGFloat = wide ? (1.7 + CGFloat(item.t) * 2.1) : (presentation == .minimal ? (1.2 + CGFloat(item.t) * 0.9) : (1.1 + CGFloat(item.t) * 1.15))
            let op = isMono ? (0.34 + 0.66 * item.t) : (0.55 + 0.45 * item.t)
            if idx == items.count - 1 {
                let haloR = r + (wide ? 3.2 : 2.0)
                context.fill(Path(ellipseIn: CGRect(x: item.point.x - haloR, y: item.point.y - haloR, width: haloR * 2, height: haloR * 2)), with: .color(item.color.opacity(0.30)))
            }
            context.fill(Path(ellipseIn: CGRect(x: item.point.x - r, y: item.point.y - r, width: r * 2, height: r * 2)), with: .color(item.color.opacity(op)))
        }
    }
}
#endif
