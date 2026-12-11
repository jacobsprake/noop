import SwiftUI
import StrandAnalytics
import StrandDesign

/// In-app GitHub-style metric heatmaps (Arken design system, pointer tooltips on macOS).
struct HeatmapGalleryView: View {
    @EnvironmentObject private var repo: Repository

    @State private var metric: MetricHeatmap.Kind = .recovery
    @State private var range: MetricHeatmap.DisplayRange = .pastYear
    @State private var values: [String: Double] = [:]
    @State private var loading = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NoopMetrics.sectionGap) {
                PremiumMeshBackground(colors: [StrandPalette.chargeColor.opacity(0.35), StrandPalette.surfaceBase])
                    .frame(height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: NoopMetrics.cardRadius, style: .continuous))
                    .overlay(alignment: .bottomLeading) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Calendar heatmaps")
                                .font(StrandFont.headline)
                                .foregroundStyle(StrandPalette.textPrimary)
                            Text("One square per day — intensity follows the metric.")
                                .font(StrandFont.footnote)
                                .foregroundStyle(StrandPalette.textSecondary)
                        }
                        .padding(NoopMetrics.cardPadding)
                    }

                HStack(spacing: NoopMetrics.gap) {
                    Picker("Metric", selection: $metric) {
                        ForEach(MetricHeatmap.Kind.allCases) { k in
                            Text(k.displayName).tag(k)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)

                    Picker("Range", selection: $range) {
                        ForEach(MetricHeatmap.DisplayRange.allCases) { r in
                            Text(r.displayName).tag(r)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented)
                }

                NoopCard(tint: accent) {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(LocalizedStringKey(metric.displayName),
                                        overline: LocalizedStringKey(range.displayName))
                        if loading {
                            ProgressView()
                                .frame(maxWidth: .infinity, minHeight: 140)
                        } else if grid.isEmpty {
                            PremiumCalmEmptyState("Sync or import history to fill this calendar.")
                            .frame(minHeight: 120)
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HeatmapGrid(
                                    model: model,
                                    scale: colorScale,
                                    cellSize: cellSize,
                                    showsLegend: true,
                                    todayDayKey: HeatmapSeriesLoader.todayKey(),
                                    valueLabel: valueLabel
                                )
                                .padding(.vertical, 4)
                            }
                        }
                    }
                }

                #if os(macOS)
                if !grid.isEmpty {
                    widgetPreviews
                }
                #endif
            }
            .padding(NoopMetrics.screenPadding)
        }
        .background(StrandPalette.surfaceBase)
        .navigationTitle("Heatmaps")
        .task(id: metric) { await reload() }
        .onChangeCompat(of: range) { _ in Task { await reload() } }
    }

    private var grid: ActivityHeatmap.Grid {
        MetricHeatmap.build(kind: metric, values: values, today: HeatmapSeriesLoader.todayKey(), range: range)
    }

    private var model: HeatmapGridModel {
        HeatmapGridModel(columns: grid.columns.map { col in
            col.map { HeatmapGridCell(day: $0.day, value: $0.value, level: $0.level) }
        })
    }

    private var colorScale: HeatmapColorScale {
        HeatmapColorScale.scale(for: metricKey)
    }

    private var metricKey: String {
        switch metric {
        case .sleepHours: return MetricHeatmapKind.sleepHours.rawValue
        case .sleepPerformance: return MetricHeatmapKind.sleepPerformance.rawValue
        case .recovery: return MetricHeatmapKind.recovery.rawValue
        case .strain: return MetricHeatmapKind.strain.rawValue
        case .hrv: return MetricHeatmapKind.hrv.rawValue
        case .restingHR: return MetricHeatmapKind.restingHR.rawValue
        case .activity: return MetricHeatmapKind.activity.rawValue
        case .journalHabits: return MetricHeatmapKind.journalHabits.rawValue
        }
    }

    private var accent: Color {
        switch metric {
        case .recovery, .sleepPerformance: return StrandPalette.chargeColor
        case .strain, .activity: return StrandPalette.effortColor
        case .sleepHours: return StrandPalette.restColor
        case .hrv: return StrandPalette.metricCyan
        case .restingHR: return StrandPalette.metricRose
        case .journalHabits: return StrandPalette.chargeColor
        }
    }

    private var cellSize: CGFloat {
        range == .currentMonth ? 14 : (range == .lastThreeMonths ? 12 : 10)
    }

    private func valueLabel(_ v: Double) -> String {
        switch metric {
        case .sleepHours: return String(format: "%.1f h sleep", v)
        case .strain: return String(format: "%.1f strain", v)
        case .hrv: return String(format: "%.0f ms HRV", v)
        case .restingHR: return String(format: "%.0f bpm RHR", v)
        case .activity: return String(format: "%.0f steps", v)
        case .journalHabits: return v > 0 ? "Habit logged" : "No entry"
        case .recovery: return "Recovery \(Int(v.rounded()))"
        case .sleepPerformance: return "Rest \(Int(v.rounded()))"
        }
    }

    #if os(macOS)
    private var widgetPreviews: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.gap) {
            SectionHeader("Desktop widgets", overline: "Notification Centre")
            widgetPreviewCard(title: "Medium · this month", range: .currentMonth, cell: 11)
            widgetPreviewCard(title: "Large · past year", range: .pastYear, cell: 9)
        }
    }

  private func widgetPreviewCard(title: String, range: MetricHeatmap.DisplayRange, cell: CGFloat) -> some View {
        let g = MetricHeatmap.build(kind: metric, values: values, today: HeatmapSeriesLoader.todayKey(), range: range)
        let m = HeatmapGridModel(columns: g.columns.map { col in
            col.map { HeatmapGridCell(day: $0.day, value: $0.value, level: $0.level) }
        })
        return NoopCard(tint: accent.opacity(0.6)) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(StrandFont.footnote.weight(.semibold))
                    .foregroundStyle(StrandPalette.textSecondary)
                HeatmapGrid(
                    model: m,
                    scale: colorScale,
                    cellSize: cell,
                    showsLegend: true,
                    showsHover: false,
                    todayDayKey: HeatmapSeriesLoader.todayKey(),
                    valueLabel: valueLabel
                )
            }
        }
    }
    #endif

    private func reload() async {
        loading = true
        let loaded = await HeatmapSeriesLoader.values(kind: metric, repo: repo)
        values = loaded
        loading = false
        #if os(macOS)
        await HeatmapWidgetPublisher.publish(metric: metric, values: loaded, repo: repo)
        #endif
    }
}
