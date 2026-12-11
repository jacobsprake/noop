import SwiftUI

// MARK: - Mac premium UI (Jacob redesign layer)
//
// Mobbin-informed primitives: hero insight cards, appearance tiles, pairing moments,
// calm empties. Evolves Liquid Metal — no third-party branding.

/// One plain-language coaching line beside a hero score (Bevel / WHOOP insight cards).
public struct PremiumInsightCard: View {
    public let headline: String
    public let bodyText: String
    public var footnote: String?
    public var domain: DomainTheme

    public init(headline: String, bodyText: String, footnote: String? = nil, domain: DomainTheme = .charge) {
        self.headline = headline
        self.bodyText = bodyText
        self.footnote = footnote
        self.domain = domain
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Circle()
                    .fill(domain.color.opacity(0.35))
                    .frame(width: 8, height: 8)
                Text(headline.uppercased())
                    .font(StrandFont.overline)
                    .tracking(1.4)
                    .foregroundStyle(domain.color)
            }
            Text(bodyText)
                .font(StrandFont.body)
                .foregroundStyle(StrandPalette.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            if let footnote, !footnote.isEmpty {
                Text(footnote)
                    .font(StrandFont.footnote)
                    .foregroundStyle(StrandPalette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(StrandPalette.surfaceInset)
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [domain.glow.opacity(0.12), .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(StrandPalette.hairline, lineWidth: 1)
                }
        }
    }
}

/// Klarna-style System / Light / Dark tiles.
public struct PremiumAppearanceModePicker: View {
    @Binding public var selection: AppearanceMode

    public init(selection: Binding<AppearanceMode>) {
        _selection = selection
    }

    public var body: some View {
        HStack(spacing: 10) {
            ForEach(AppearanceMode.allCases) { mode in
                let active = selection == mode
                Button {
                    selection = mode
                } label: {
                    VStack(spacing: 10) {
                        Image(systemName: mode.symbolName)
                            .font(.system(size: 22, weight: .medium))
                        Text(mode.label)
                            .font(StrandFont.caption.weight(.semibold))
                    }
                    .foregroundStyle(active ? StrandPalette.textPrimary : StrandPalette.textTertiary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(active ? StrandPalette.surfaceRaised : StrandPalette.surfaceInset)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(active ? StrandPalette.accent : StrandPalette.hairline,
                                          lineWidth: active ? 2 : 1)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private extension AppearanceMode {
    var symbolName: String {
        switch self {
        case .system: return "gearshape"
        case .light:  return "sun.max.fill"
        case .dark:   return "moon.fill"
        }
    }
}

/// Theme preset as a luminous swatch orb (Mobbin ref 18).
public struct PremiumThemeSwatchRow: View {
    @Binding public var selection: ThemePreset
    public var onApply: (ThemePreset) -> Void

    public init(selection: Binding<ThemePreset>, onApply: @escaping (ThemePreset) -> Void) {
        _selection = selection
        self.onApply = onApply
    }

    private let swatchPresets: [ThemePreset] = [.mint, .warm, .ocean, .classic, .midnight, .frosted]

    public var body: some View {
        HStack(spacing: 14) {
            ForEach(swatchPresets) { preset in
                let active = selection == preset
                Button {
                    onApply(preset)
                } label: {
                    VStack(spacing: 6) {
                        Circle()
                            .fill(swatchGradient(for: preset))
                            .frame(width: 44, height: 44)
                            .overlay {
                                Circle()
                                    .strokeBorder(active ? StrandPalette.textPrimary : .clear, lineWidth: 2)
                                    .padding(-3)
                            }
                            .shadow(color: swatchGlow(for: preset).opacity(0.45), radius: active ? 10 : 4)
                        Text(preset.label)
                            .font(StrandFont.footnote)
                            .foregroundStyle(active ? StrandPalette.textPrimary : StrandPalette.textTertiary)
                            .lineLimit(1)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func swatchGradient(for preset: ThemePreset) -> LinearGradient {
        switch preset {
        case .mint:     return LinearGradient(colors: [NoopVisualStyle.mint, StrandPalette.chargeDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .warm:     return LinearGradient(colors: [Color(light: "#F0E2C8", dark: "#3D3528"), Color(light: "#E8A87C", dark: "#C46B3C")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .ocean:    return LinearGradient(colors: [Color(light: "#3A6FC0", dark: "#60A0E0"), Color(light: "#234F9E", dark: "#1A3A6E")], startPoint: .top, endPoint: .bottom)
        case .classic:  return LinearGradient(colors: [StrandPalette.recoveryColor(0.3), StrandPalette.recoveryColor(0.85)], startPoint: .bottomLeading, endPoint: .topTrailing)
        case .midnight: return LinearGradient(colors: [StrandPalette.surfaceBase, .black], startPoint: .top, endPoint: .bottom)
        case .frosted:  return LinearGradient(colors: [StrandPalette.surfaceRaised.opacity(0.9), StrandPalette.restDeep.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .custom:   return LinearGradient(colors: [StrandPalette.accent, StrandPalette.surfaceInset], startPoint: .top, endPoint: .bottom)
        }
    }

    private func swatchGlow(for preset: ThemePreset) -> Color {
        switch preset {
        case .ocean: return Color(light: "#60A0E0", dark: "#60A0E0")
        case .warm: return Color(light: "#E8A87C", dark: "#E8A87C")
        case .classic: return StrandPalette.recoveryColor(0.7)
        case .midnight: return StrandPalette.restColor
        default: return StrandPalette.accent
        }
    }
}

#if os(macOS)
// MARK: - Metric detail heroes (Recovery / Effort — Mobbin refs 02, 06, 13)

/// Recovery or Effort explorer hero: signature ring gauge + plain-language insight.
public struct PremiumMetricDetailHero: View {
    public enum Kind {
        case recovery(score: Double, asOf: String)
        case strain(displayValue: Double, scaleMax: Double, asOf: String)
    }

    public var kind: Kind

    public init(kind: Kind) {
        self.kind = kind
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 28) {
            gauge
                .frame(width: 200)
            VStack(alignment: .leading, spacing: 16) {
                PremiumInsightCard(
                    headline: insightHeadline,
                    bodyText: insightBody,
                    footnote: insightFootnote,
                    domain: domain
                )
                Text(asOfLine)
                    .font(StrandFont.footnote)
                    .foregroundStyle(StrandPalette.textTertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(22)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(StrandPalette.surfaceInset)
                .overlay {
                    PremiumMeshBackground(
                        colors: [domain.color.opacity(0.35), StrandPalette.restDeep.opacity(0.25), .clear],
                        opacity: 0.22
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(StrandPalette.hairline, lineWidth: 1)
                }
        }
        .padding(.vertical, 8)
    }

    private var domain: DomainTheme {
        switch kind {
        case .recovery: return .charge
        case .strain:   return .effort
        }
    }

    private var asOfLine: String {
        switch kind {
        case .recovery(_, let asOf), .strain(_, _, let asOf): return asOf
        }
    }

    @ViewBuilder
    private var gauge: some View {
        switch kind {
        case .recovery(let score, _):
            RecoveryRing(score: score, supporting: nil, diameter: 188, lineWidth: 13, showsLabel: true,
                         showsWordmark: false)
        case .strain(let display, let scaleMax, _):
            let frac = min(max(display / scaleMax, 0), 1)
            let word = StrainGauge.stateLabel(forFraction: frac)
            StrainGauge(
                strain: display,
                outOf: scaleMax,
                supporting: String(localized: "\(word) cardiovascular load", bundle: .module),
                diameter: 188,
                lineWidth: 13,
                showsLabel: true,
                valueFormat: { v in String(format: String(localized: "Effort %.1f", bundle: .module), v) }
            )
        }
    }

    private var insightHeadline: String {
        switch kind {
        case .recovery(let score, _):
            return StrandPalette.recoveryState(score)
        case .strain(let display, let scaleMax, _):
            return StrainGauge.stateLabel(forFraction: min(max(display / scaleMax, 0), 1))
        }
    }

    private var insightBody: String {
        switch kind {
        case .recovery(let score, _):
            return PremiumMetricDetailHero.recoveryExplanation(score: score)
        case .strain(let display, let scaleMax, _):
            return PremiumMetricDetailHero.strainExplanation(fraction: min(max(display / scaleMax, 0), 1))
        }
    }

    private var insightFootnote: String? {
        switch kind {
        case .recovery:
            return String(localized: "Charge blends heart-rate variability, resting heart rate, sleep, and a few other signals into one readiness score.", bundle: .module)
        case .strain:
            return String(localized: "Effort sums how hard your heart worked today — workouts, stress, and all-day load — on the scale you chose in Settings.", bundle: .module)
        }
    }

    public static func recoveryExplanation(score: Double) -> String {
        switch score {
        case ..<25:
            return String(localized: "Your body is running on empty. Prioritise sleep, hydration, and easy movement rather than pushing intensity.", bundle: .module)
        case ..<50:
            return String(localized: "Recovery is below your usual range. Keep training lighter and give yourself more time between hard sessions.", bundle: .module)
        case ..<70:
            return String(localized: "You are in a solid middle band — fine for moderate work, but save your biggest efforts for when Charge climbs.", bundle: .module)
        case ..<88:
            return String(localized: "You are well recovered. This is a good window for purposeful strain if the rest of your day allows it.", bundle: .module)
        default:
            return String(localized: "Charge is high. Your cardiovascular system looks primed — just match the effort to what you actually need today.", bundle: .module)
        }
    }

    public static func strainExplanation(fraction: Double) -> String {
        switch min(max(fraction, 0), 1) {
        case ..<(6.0 / 21):
            return String(localized: "So far today has been light on cardiovascular load. There is plenty of room to add movement if you want it.", bundle: .module)
        case ..<(10.0 / 21):
            return String(localized: "Effort sits in a moderate band — a normal training day without tipping into excess load.", bundle: .module)
        case ..<(14.0 / 21):
            return String(localized: "Today has been fairly demanding. Watch how tonight's sleep and tomorrow's Charge respond.", bundle: .module)
        case ..<(18.0 / 21):
            return String(localized: "Load is high. Recovery behaviours tonight matter more than squeezing in extra intensity.", bundle: .module)
        default:
            return String(localized: "This is an all-out day for your heart. Plan recovery deliberately — easy movement, food, and sleep.", bundle: .module)
        }
    }
}

/// Short coach line above sleep stage rows (Mobbin refs 09–10).
public struct PremiumSleepStagesInsight: View {
    public var restorativeMinutes: Double
    public var asleepMinutes: Double

    public init(restorativeMinutes: Double, asleepMinutes: Double) {
        self.restorativeMinutes = restorativeMinutes
        self.asleepMinutes = asleepMinutes
    }

    private var restorativeShare: Double {
        guard asleepMinutes > 0 else { return 0 }
        return min(1, max(0, restorativeMinutes / asleepMinutes))
    }

    public var body: some View {
        PremiumInsightCard(
            headline: String(localized: "Stages", bundle: .module),
            bodyText: bodyCopy,
            domain: .rest
        )
    }

    private var bodyCopy: String {
        let pct = Int((restorativeShare * 100).rounded())
        if pct >= 45 {
            return String(localized: "Deep and REM made up about \(pct)% of time asleep — a healthy share of restorative sleep.", bundle: .module)
        }
        if pct >= 30 {
            return String(localized: "Deep and REM were around \(pct)% of the night. Reasonable, though more consistent bedtimes can help.", bundle: .module)
        }
        return String(localized: "Deep and REM were only about \(pct)% of time asleep. A calmer evening and a bit more time in bed may help.", bundle: .module)
    }
}
#endif

/// WHOOP-style pairing moment: strap ↔ device with status (refs 14–15).
public struct PairingConnectionHero: View {
    public enum Phase: Sendable { case scanning, connecting, connected }

    public var phase: Phase
    public var detail: String

    public init(phase: Phase, detail: String) {
        self.phase = phase
        self.detail = detail
    }

    public var body: some View {
        VStack(spacing: 22) {
            HStack(spacing: 28) {
                deviceTile(icon: nil, systemSymbol: "iphone", label: "NOOP")
                connectionBridge
                deviceTile(icon: .bluetooth, systemSymbol: "waveform.path.ecg", label: "Strap")
            }
            VStack(spacing: 6) {
                Text(statusTitle)
                    .font(StrandFont.rounded(15, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(StrandPalette.textPrimary)
                Text(detail)
                    .font(StrandFont.subhead)
                    .foregroundStyle(StrandPalette.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.vertical, 8)
    }

    private var statusTitle: String {
        switch phase {
        case .scanning: return String(localized: "SEARCHING", bundle: .module)
        case .connecting: return String(localized: "CONNECTING", bundle: .module)
        case .connected: return String(localized: "CONNECTED", bundle: .module)
        }
    }

    private var bridgeColor: Color {
        switch phase {
        case .connected: return StrandPalette.statusPositive
        case .connecting: return StrandPalette.statusWarning
        case .scanning: return StrandPalette.accent
        }
    }

    @ViewBuilder
    private var connectionBridge: some View {
        ZStack {
            if phase == .connected {
                Circle()
                    .fill(bridgeColor.opacity(0.35))
                    .frame(width: 56, height: 56)
                    .blur(radius: 18)
            }
            Capsule()
                .fill(bridgeColor.opacity(phase == .connected ? 1 : 0.5))
                .frame(width: phase == .connected ? 72 : 52, height: 3)
            bridgeMoment
        }
        .frame(width: 96, height: 88)
    }

    @ViewBuilder
    private var bridgeMoment: some View {
        #if os(macOS) || os(iOS)
        switch phase {
        case .connected:
            ZStack {
                NoopLottieView(.success, loopMode: .playOnce, size: CGSize(width: 72, height: 72))
                LucideIconView(.check, size: 22, color: .white)
                    .padding(14)
                    .background(Circle().fill(bridgeColor))
                    .shadow(color: bridgeColor.opacity(0.6), radius: 12)
            }
        case .connecting:
            NoopLottieView(.connecting, size: CGSize(width: 80, height: 80))
        case .scanning:
            ProgressView()
                .controlSize(.regular)
                .tint(bridgeColor)
        }
        #else
        if phase == .connected {
            Image(systemName: "checkmark")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .padding(14)
                .background(Circle().fill(bridgeColor))
        } else if phase == .connecting {
            ProgressView().controlSize(.small).tint(bridgeColor)
        }
        #endif
    }

    private func deviceTile(icon: LucideIcon?, systemSymbol: String, label: String) -> some View {
        VStack(spacing: 8) {
            Group {
                let tile = RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(StrandPalette.surfaceInset)
                    .frame(width: 64, height: 88)
                    .overlay {
                        if let icon {
                            LucideIconView(icon, size: 28, color: StrandPalette.textSecondary)
                        } else {
                            Image(systemName: systemSymbol)
                                .font(.system(size: 28, weight: .medium))
                                .foregroundStyle(StrandPalette.textSecondary)
                        }
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(StrandPalette.hairline, lineWidth: 1)
                    }
                if phase == .connecting {
                    tile.premiumBorderBeam(tint: bridgeColor, cornerRadius: 16)
                } else {
                    tile
                }
            }
            Text(label)
                .font(StrandFont.footnote)
                .foregroundStyle(StrandPalette.textTertiary)
        }
    }
}

/// Apple Fitness–style calm empty (ref 19).
public struct PremiumCalmEmptyState: View {
    public let message: String

    public init(_ message: String) {
        self.message = message
    }

    public var body: some View {
        ZStack {
            PremiumDotPattern(dotColor: StrandPalette.hairline.opacity(0.15))
            VStack(spacing: 16) {
                Spacer(minLength: 40)
                #if os(macOS) || os(iOS)
                NoopLottieView(.empty, size: CGSize(width: 140, height: 140))
                #endif
                Text(message)
                    .font(StrandFont.rounded(20, weight: .medium))
                    .foregroundStyle(StrandPalette.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Spacer(minLength: 40)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Soft radial wash behind live BPM hero (refs 07–08).
public struct PremiumLiveBackdrop: View {
    public var tint: Color

    public init(tint: Color) {
        self.tint = tint
    }

    public var body: some View {
        RadialGradient(
            colors: [tint.opacity(0.22), tint.opacity(0.06), .clear],
            center: .center,
            startRadius: 20,
            endRadius: 220
        )
        .allowsHitTesting(false)
    }
}