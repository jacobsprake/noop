import SwiftUI

/// Arken-themed colour ramp for a heatmap metric (5 stops: no-data + 4 intensity levels).
public struct HeatmapColorScale: Sendable, Equatable {
    public var title: String
    public var stops: [Color]

    public init(title: String, stops: [Color]) {
        self.title = title
        self.stops = stops
    }

    public func color(level: Int, value: Double? = nil) -> Color {
        if let value, stops.count >= 5, level > 0 {
            // Continuous 0–100 metrics tint by raw value when available.
            if title == "Recovery" || title == "Sleep performance" {
                return StrandPalette.recoveryColor(value)
            }
        }
        let idx = min(max(level, 0), stops.count - 1)
        return stops[idx]
    }

    public static func scale(for metricKey: String) -> HeatmapColorScale {
        switch metricKey {
        case MetricHeatmapKind.sleepHours.rawValue:
            return .sleepHours
        case MetricHeatmapKind.sleepPerformance.rawValue:
            return .sleepPerformance
        case MetricHeatmapKind.recovery.rawValue:
            return .recovery
        case MetricHeatmapKind.strain.rawValue:
            return .strain
        case MetricHeatmapKind.hrv.rawValue:
            return .hrv
        case MetricHeatmapKind.restingHR.rawValue:
            return .restingHR
        case MetricHeatmapKind.activity.rawValue:
            return .activity
        case MetricHeatmapKind.journalHabits.rawValue:
            return .journal
        default:
            return .activity
        }
    }

    public static let sleepHours = HeatmapColorScale(title: "Sleep hours", stops: [
        StrandPalette.surfaceInset,
        StrandPalette.restColor.opacity(0.22),
        StrandPalette.restColor.opacity(0.42),
        StrandPalette.restColor.opacity(0.68),
        StrandPalette.restColor.opacity(0.92),
    ])

    public static let sleepPerformance = HeatmapColorScale(title: "Sleep performance", stops: [
        StrandPalette.surfaceInset,
        StrandPalette.recoveryColor(35),
        StrandPalette.recoveryColor(55),
        StrandPalette.recoveryColor(75),
        StrandPalette.recoveryColor(92),
    ])

    public static let recovery = sleepPerformance

    public static let strain = HeatmapColorScale(title: "Strain", stops: [
        StrandPalette.surfaceInset,
        StrandPalette.metricAmber.opacity(0.28),
        StrandPalette.metricAmber.opacity(0.52),
        StrandPalette.metricAmber.opacity(0.78),
        StrandPalette.metricAmber,
    ])

    public static let hrv = HeatmapColorScale(title: "HRV", stops: [
        StrandPalette.surfaceInset,
        StrandPalette.metricCyan.opacity(0.25),
        StrandPalette.metricCyan.opacity(0.48),
        StrandPalette.metricCyan.opacity(0.72),
        StrandPalette.metricCyan,
    ])

    public static let restingHR = HeatmapColorScale(title: "Resting HR", stops: [
        StrandPalette.surfaceInset,
        StrandPalette.metricRose.opacity(0.25),
        StrandPalette.metricRose.opacity(0.48),
        StrandPalette.metricRose.opacity(0.72),
        StrandPalette.metricRose,
    ])

    public static let activity = strain

    public static let journal = HeatmapColorScale(title: "Journal", stops: [
        StrandPalette.surfaceInset,
        StrandPalette.textTertiary.opacity(0.35),
        StrandPalette.chargeColor.opacity(0.45),
        StrandPalette.chargeColor.opacity(0.72),
        StrandPalette.chargeColor,
    ])
}

/// Stable string keys shared with widgets / AppIntents (mirrors `MetricHeatmap.Kind`).
public enum MetricHeatmapKind: String, CaseIterable, Codable, Sendable, Identifiable {
    case sleepHours
    case sleepPerformance
    case recovery
    case strain
    case hrv
    case restingHR
    case activity
    case journalHabits

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .sleepHours: return "Sleep hours"
        case .sleepPerformance: return "Sleep performance"
        case .recovery: return "Recovery"
        case .strain: return "Strain"
        case .hrv: return "HRV"
        case .restingHR: return "Resting HR"
        case .activity: return "Steps & activity"
        case .journalHabits: return "Journal habits"
        }
    }
}