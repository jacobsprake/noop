import Foundation
import StrandAnalytics

#if os(macOS)
import WidgetKit

/// Writes compact heatmap payloads for the macOS widget extension (App Group).
enum HeatmapWidgetPublisher {
    @MainActor
    static func publishAll(repo: Repository) async {
        for kind in MetricHeatmap.Kind.allCases {
            let values = await HeatmapSeriesLoader.values(kind: kind, repo: repo)
            await publish(metric: kind, values: values, repo: repo)
        }
    }

    @MainActor
    static func publish(metric: MetricHeatmap.Kind, values: [String: Double], repo: Repository) async {
        let today = HeatmapSeriesLoader.todayKey()
        for range in MetricHeatmap.DisplayRange.allCases {
            let grid = MetricHeatmap.build(kind: metric, values: values, today: today, range: range)
            let snap = HeatmapWidgetSnapshot(
                metric: metric.rawValue,
                range: range.rawValue,
                today: today,
                updated: Date(),
                columns: grid.columns.map { col in
                    col.map { HeatmapWidgetSnapshot.Cell(day: $0.day, value: $0.value, level: $0.level) }
                }
            )
            snap.save()
        }
        WidgetCenter.shared.reloadTimelines(ofKind: HeatmapWidgetKinds.metricHeatmap)
    }
}
#endif