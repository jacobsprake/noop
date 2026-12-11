import AppIntents
import Foundation
import WidgetKit

/// User-configurable metric for the Arken heatmap widget.
enum HeatmapMetricEntity: String, AppEnum {
    case sleepHours
    case sleepPerformance
    case recovery
    case strain
    case hrv
    case restingHR
    case activity
    case journalHabits

    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Metric")
    static var caseDisplayRepresentations: [HeatmapMetricEntity: DisplayRepresentation] = [
        .sleepHours: "Sleep hours",
        .sleepPerformance: "Sleep performance",
        .recovery: "Recovery",
        .strain: "Strain",
        .hrv: "HRV",
        .restingHR: "Resting HR",
        .activity: "Steps & activity",
        .journalHabits: "Journal habits",
    ]

    var metricKind: String { rawValue }
}

struct MetricHeatmapConfigurationIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Metric heatmap"
    static var description = IntentDescription("Choose which daily metric to plot on the calendar heatmap.")

    @Parameter(title: "Metric", default: .recovery)
    var metric: HeatmapMetricEntity
}