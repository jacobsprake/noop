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

    private let swatchPresets: [ThemePreset] = [.mint, .ocean, .classic, .midnight, .frosted]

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
        case .classic: return StrandPalette.recoveryColor(0.7)
        case .midnight: return StrandPalette.restColor
        default: return StrandPalette.accent
        }
    }
}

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
                deviceTile(symbol: "iphone", label: "NOOP")
                connectionBridge
                deviceTile(symbol: "waveform.path.ecg", label: "Strap")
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
            if phase == .connected {
                Image(systemName: "checkmark")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(14)
                    .background(Circle().fill(bridgeColor))
                    .shadow(color: bridgeColor.opacity(0.6), radius: 12)
            } else if phase == .connecting {
                ProgressView()
                    .controlSize(.small)
                    .tint(bridgeColor)
            }
        }
        .frame(width: 80)
    }

    private func deviceTile(symbol: String, label: String) -> some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(StrandPalette.surfaceInset)
                .frame(width: 64, height: 88)
                .overlay {
                    Image(systemName: symbol)
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(StrandPalette.textSecondary)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(StrandPalette.hairline, lineWidth: 1)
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
        VStack(spacing: 12) {
            Spacer(minLength: 40)
            Text(message)
                .font(StrandFont.rounded(20, weight: .medium))
                .foregroundStyle(StrandPalette.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer(minLength: 40)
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