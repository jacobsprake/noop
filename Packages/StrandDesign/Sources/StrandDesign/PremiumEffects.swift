import SwiftUI

// MARK: - Premium effects (Magic UI / Motion Primitives / CSS Gradient — native SwiftUI ports)
//
// Shimmer, border beam, mesh backgrounds, dot patterns, wave dividers. All respect Reduce Motion.

/// CSS Gradient–style multi-stop background (mesh on macOS 15+, linear fallback on 13–14).
public struct PremiumMeshBackground: View {
    public var colors: [Color]
    public var opacity: Double

    public init(colors: [Color], opacity: Double = 1) {
        self.colors = colors
        self.opacity = opacity
    }

    public var body: some View {
        Group {
            if #available(macOS 15.0, iOS 18.0, *) {
                MeshGradient(width: 3, height: 3, points: meshPoints, colors: meshColors)
            } else {
                LinearGradient(
                    colors: colors.count >= 2 ? colors : [colors.first ?? .clear, colors.last ?? .clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
        .opacity(opacity)
        .allowsHitTesting(false)
    }

    @available(macOS 15.0, iOS 18.0, *)
    private var meshPoints: [SIMD2<Float>] {
        [SIMD2(0, 0), SIMD2(0.5, 0), SIMD2(1, 0),
         SIMD2(0, 0.5), SIMD2(0.55, 0.45), SIMD2(1, 0.5),
         SIMD2(0, 1), SIMD2(0.5, 1), SIMD2(1, 1)]
    }

    @available(macOS 15.0, iOS 18.0, *)
    private var meshColors: [Color] {
        let base = colors.isEmpty ? [StrandPalette.accent, StrandPalette.restDeep] : colors
        if base.count >= 9 { return Array(base.prefix(9)) }
        return padColors(base, to: 9)
    }

    private func padColors(_ c: [Color], to n: Int) -> [Color] {
        guard !c.isEmpty else { return Array(repeating: .clear, count: n) }
        return (0..<n).map { c[$0 % c.count] }
    }
}

/// Pattern Monster–inspired subtle dot field (not tiled bitmap — lightweight Canvas).
public struct PremiumDotPattern: View {
    public var dotColor: Color
    public var spacing: CGFloat

    public init(dotColor: Color = StrandPalette.hairline.opacity(0.35), spacing: CGFloat = 14) {
        self.dotColor = dotColor
        self.spacing = spacing
    }

    public var body: some View {
        Canvas { context, size in
            let r: CGFloat = 1
            var y: CGFloat = spacing / 2
            while y < size.height {
                var x: CGFloat = spacing / 2
                while x < size.width {
                    let rect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
                    context.fill(Path(ellipseIn: rect), with: .color(dotColor))
                    x += spacing
                }
                y += spacing
            }
        }
        .allowsHitTesting(false)
    }
}

/// Shape Divider–style soft wave (section footer).
public struct PremiumWaveDivider: Shape {
    public var amplitude: CGFloat
    public var frequency: CGFloat

    public init(amplitude: CGFloat = 6, frequency: CGFloat = 2.2) {
        self.amplitude = amplitude
        self.frequency = frequency
    }

    public func path(in rect: CGRect) -> Path {
        var p = Path()
        let mid = rect.midY
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: mid))
        let steps = max(8, Int(rect.width / 12))
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let x = rect.minX + t * rect.width
            let y = mid + sin(t * .pi * frequency) * amplitude
            if i == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) }
        }
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

// MARK: - View modifiers

public extension View {
    /// Magic UI–style moving highlight along the card border (single pass on appear).
    func premiumBorderBeam(tint: Color = StrandPalette.accent, cornerRadius: CGFloat = 22) -> some View {
        modifier(PremiumBorderBeamModifier(tint: tint, cornerRadius: cornerRadius))
    }

    /// Shimmer wash across content (loading / hero reveal).
    func premiumShimmer(active: Bool = true) -> some View {
        modifier(PremiumShimmerModifier(active: active))
    }

    func premiumGlowCard(tint: Color, cornerRadius: CGFloat = 22) -> some View {
        background {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(StrandPalette.surfaceRaised)
                .shadow(color: tint.opacity(0.22), radius: 18, y: 8)
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(tint.opacity(0.25), lineWidth: 1)
                }
        }
    }
}

private struct PremiumBorderBeamModifier: ViewModifier {
    let tint: Color
    let cornerRadius: CGFloat
    @State private var phase: CGFloat = -0.4
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay {
                if !reduceMotion {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            AngularGradient(
                                gradient: Gradient(colors: [.clear, tint.opacity(0.8), .clear]),
                                center: .center,
                                angle: .degrees(Double(phase) * 360)
                            ),
                            lineWidth: 1.5
                        )
                        .opacity(0.9)
                }
            }
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: 2.4).repeatForever(autoreverses: false)) {
                    phase = 1.2
                }
            }
    }
}

private struct PremiumShimmerModifier: ViewModifier {
    let active: Bool
    @State private var offset: CGFloat = -1.2
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay {
                if active && !reduceMotion {
                    GeometryReader { geo in
                        LinearGradient(
                            colors: [.clear, StrandPalette.textPrimary.opacity(0.12), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: geo.size.width * 0.45)
                        .offset(x: offset * geo.size.width)
                        .blendMode(.plusLighter)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .allowsHitTesting(false)
                }
            }
            .onAppear {
                guard active, !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: false)) {
                    offset = 1.4
                }
            }
    }
}