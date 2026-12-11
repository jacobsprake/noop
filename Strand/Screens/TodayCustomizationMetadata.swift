import SwiftUI
import StrandDesign

extension TodaySection {
    var customizationIcon: String {
        switch self {
        case .hero: return "gauge.with.dots.needle.67percent"
        case .liveSession: return "figure.run.circle"
        case .synthesis: return "sparkles"
        case .keyMetrics: return "square.grid.2x2"
        case .workouts: return "figure.run"
        case .heartRate: return "waveform.path.ecg"
        case .recoveryVitals: return "heart.text.square"
        case .yourCards: return "rectangle.stack"
        case .menstrualCycle: return "drop.degreesign"
        case .journal: return "book.closed"
        case .addedCards: return "rectangle.stack.badge.plus"
        }
    }

    var customizationTint: Color {
        switch self {
        case .hero: return StrandPalette.chargeColor
        case .liveSession: return StrandPalette.metricCyan
        case .synthesis: return StrandPalette.accent
        case .keyMetrics: return StrandPalette.metricPurple
        case .workouts: return StrandPalette.effortColor
        case .heartRate: return StrandPalette.metricRose
        case .recoveryVitals: return StrandPalette.metricCyan
        case .yourCards: return StrandPalette.accent
        case .menstrualCycle: return StrandPalette.restColor
        case .journal: return StrandPalette.metricAmber
        case .addedCards: return StrandPalette.accent
        }
    }
}

extension KeyMetric {
    var customizationIcon: String {
        switch self {
        case .charge: return "bolt.heart"
        case .effort: return "figure.run"
        case .rest: return "moon.stars"
        case .hrv: return "waveform.path.ecg"
        case .restingHr: return "heart.fill"
        case .bloodOxygen: return "drop.fill"
        case .respiratory: return "lungs.fill"
        case .steps: return "figure.walk"
        case .weight: return "scalemass"
        case .calories: return "flame.fill"
        // Same glyph the sibling "Your Cards" tile (`DashboardCard.skinTemp`) already uses.
        case .skinTemp: return "thermometer.medium"
        }
    }

    var customizationTint: Color {
        switch self {
        case .charge: return StrandPalette.chargeColor
        case .effort: return StrandPalette.effortColor
        case .rest, .hrv: return StrandPalette.metricPurple
        case .restingHr: return StrandPalette.metricRose
        case .bloodOxygen, .steps: return StrandPalette.metricCyan
        case .respiratory, .weight: return StrandPalette.accent
        case .calories, .skinTemp: return StrandPalette.metricAmber
        }
    }
}

#if os(macOS)
/// Live mini-preview for the Your Cards customise editor (sample values only).
struct DashboardCardCustomizationPreview: View {
    let card: DashboardCard

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: card.icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(card.customizationTint)
            VStack(alignment: .leading, spacing: 2) {
                Text(card.title.uppercased())
                    .font(StrandFont.overline)
                    .foregroundStyle(StrandPalette.textTertiary)
                    .lineLimit(1)
                Text(card.customizationSampleValue)
                    .font(StrandFont.captionNumber)
                    .foregroundStyle(StrandPalette.textPrimary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(StrandPalette.surfaceRaised)
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(StrandPalette.hairline, lineWidth: 0.8)
                }
        )
    }
}

extension DashboardCard {
    /// Illustrative value for customise previews — not live data.
    fileprivate var customizationSampleValue: String {
        switch self {
        case .hrv: return "58 ms"
        case .restingHr: return "52 bpm"
        case .respiratory: return "14.8 rpm"
        case .steps: return "8,420"
        case .stepsAverage30: return "7,910"
        case .stress: return "1.2"
        case .fitnessAge: return "32 yrs"
        case .vo2max: return "48"
        case .vitality: return "84"
        case .bloodOxygen: return "97%"
        case .skinTemp: return "+0.2°"
        case .sleep: return "7h 12m"
        case .calories: return "2,180 kcal"
        case .hydration: return "1.4 / 2.0 L"
        case .coupled: return "Open"
        case .coach: return "Ask"
        }
    }
}
#endif

extension DashboardCard {
    var customizationTint: Color {
        switch self {
        case .stress, .respiratory: return StrandPalette.accent
        case .fitnessAge: return StrandPalette.chargeColor
        case .vo2max: return StrandPalette.chargeColor
        case .vitality, .hrv: return StrandPalette.metricPurple
        case .restingHr: return StrandPalette.metricRose
        case .steps, .stepsAverage30, .bloodOxygen, .hydration: return StrandPalette.metricCyan
        case .skinTemp, .calories: return StrandPalette.metricAmber
        case .sleep: return StrandPalette.restColor
        case .coupled: return StrandPalette.chargeColor
        case .coach: return StrandPalette.accent
        }
    }
}
