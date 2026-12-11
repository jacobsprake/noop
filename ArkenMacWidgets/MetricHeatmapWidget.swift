import SwiftUI
import WidgetKit
import StrandDesign

struct MetricHeatmapEntry: TimelineEntry {
    let date: Date
    let snapshot: HeatmapWidgetSnapshot?
    let metric: HeatmapMetricEntity
    let range: String
}

struct MetricHeatmapProvider: AppIntentTimelineProvider {
    typealias Intent = MetricHeatmapConfigurationIntent

    func placeholder(in context: Context) -> MetricHeatmapEntry {
        MetricHeatmapEntry(date: Date(), snapshot: demoSnapshot, metric: .recovery, range: widgetRange(for: context).rawValue)
    }

    func snapshot(for configuration: MetricHeatmapConfigurationIntent, in context: Context) async -> MetricHeatmapEntry {
        let range = widgetRange(for: context)
        let snap = HeatmapWidgetSnapshot.load(metric: configuration.metric.metricKind, range: range.rawValue)
        return MetricHeatmapEntry(date: Date(), snapshot: snap ?? demoSnapshot, metric: configuration.metric, range: range.rawValue)
    }

    func timeline(for configuration: MetricHeatmapConfigurationIntent, in context: Context) async -> Timeline<MetricHeatmapEntry> {
        let range = widgetRange(for: context)
        let snap = HeatmapWidgetSnapshot.load(metric: configuration.metric.metricKind, range: range.rawValue)
        let entry = MetricHeatmapEntry(date: Date(), snapshot: snap, metric: configuration.metric, range: range.rawValue)
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        return Timeline(entries: [entry], policy: .after(next))
    }

    private func widgetRange(for context: Context) -> HeatmapWidgetRange {
        switch context.family {
        case .systemMedium: return .currentMonth
        case .systemLarge: return .pastYear
        default: return .lastThreeMonths
        }
    }

    private var demoSnapshot: HeatmapWidgetSnapshot {
        var cols: [[HeatmapWidgetSnapshot.Cell]] = []
        for w in 0..<13 {
            cols.append((0..<7).map { d in
                let level = (w + d) % 5
                return HeatmapWidgetSnapshot.Cell(day: "2026-06-01", value: level == 0 ? nil : 70, level: level)
            })
        }
        return HeatmapWidgetSnapshot(metric: "recovery", range: "pastYear", today: "2026-06-01", updated: Date(), columns: cols)
    }
}

private func metricTitle(_ m: HeatmapMetricEntity) -> String {
    switch m {
    case .sleepHours: return "Sleep hours"
    case .sleepPerformance: return "Sleep performance"
    case .recovery: return "Recovery"
    case .strain: return "Strain"
    case .hrv: return "HRV"
    case .restingHR: return "Resting HR"
    case .activity: return "Activity"
    case .journalHabits: return "Journal"
    }
}

private enum HeatmapWidgetRange: String {
    case currentMonth
    case lastThreeMonths
    case pastYear
}

struct MetricHeatmapWidgetView: View {
    var entry: MetricHeatmapEntry

    var body: some View {
        let snap = entry.snapshot
        let model = HeatmapGridModel(columns: (snap?.columns ?? []).map { col in
            col.map { HeatmapGridCell(day: $0.day, value: $0.value, level: $0.level) }
        })
        let scale = HeatmapColorScale.scale(for: entry.metric.rawValue)
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(metricTitle(entry.metric))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(StrandPalette.textPrimary)
                Spacer()
                Text(rangeTitle)
                    .font(.system(size: 10))
                    .foregroundStyle(StrandPalette.textTertiary)
            }
            if model.columns.isEmpty {
                Text("Open Arken to sync data")
                    .font(.system(size: 11))
                    .foregroundStyle(StrandPalette.textSecondary)
            } else {
                HeatmapGrid(
                    model: model,
                    scale: scale,
                    cellSize: entryCellSize,
                    showsMonthLabels: true,
                    showsWeekdayGutter: false,
                    showsLegend: false,
                    showsHover: false,
                    todayDayKey: snap?.today
                )
            }
        }
        .padding(10)
    }

    private var entryCellSize: CGFloat {
        switch entry.range {
        case HeatmapWidgetRange.currentMonth.rawValue: return 9
        case HeatmapWidgetRange.lastThreeMonths.rawValue: return 7
        default: return 6
        }
    }

    private var rangeTitle: String {
        switch entry.range {
        case HeatmapWidgetRange.currentMonth.rawValue: return "This month"
        case HeatmapWidgetRange.lastThreeMonths.rawValue: return "3 months"
        default: return "Year"
        }
    }
}

struct MetricHeatmapWidget: Widget {
    static let kind = HeatmapWidgetKinds.metricHeatmap

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: Self.kind, intent: MetricHeatmapConfigurationIntent.self, provider: MetricHeatmapProvider()) { entry in
            MetricHeatmapWidgetView(entry: entry)
                .containerBackground(StrandPalette.surfaceBase, for: .widget)
        }
        .configurationDisplayName("Metric heatmap")
        .description("Daily calendar for recovery, sleep, strain, HRV, and more.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}