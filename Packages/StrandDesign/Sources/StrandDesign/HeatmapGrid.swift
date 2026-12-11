#if !os(watchOS)
import SwiftUI

// MARK: - GitHub-style contribution heatmap (shared in-app + widgets)

public struct HeatmapGridCell: Equatable, Sendable {
    public var day: String?
    public var value: Double?
    public var level: Int

    public init(day: String?, value: Double?, level: Int) {
        self.day = day
        self.value = value
        self.level = level
    }
}

public struct HeatmapGridModel: Equatable, Sendable {
    public var columns: [[HeatmapGridCell]]
    public init(columns: [[HeatmapGridCell]]) { self.columns = columns }
    public var weekCount: Int { columns.count }
}

public struct HeatmapGrid: View {

    public var model: HeatmapGridModel
    public var scale: HeatmapColorScale
    public var cellSize: CGFloat
    public var spacing: CGFloat
    public var showsMonthLabels: Bool
    public var showsWeekdayGutter: Bool
    public var showsLegend: Bool
    public var showsHover: Bool
    public var todayDayKey: String?
  public var valueLabel: (Double) -> String

    @State private var hoverCell: (week: Int, row: Int)? = nil

    private let gutterWidth: CGFloat = 24
    private let monthLabelHeight: CGFloat = 10
    private let rowLabels = ["Mon", "", "Wed", "", "Fri", "", "Sun"]

    public init(
        model: HeatmapGridModel,
        scale: HeatmapColorScale,
        cellSize: CGFloat = 12,
        spacing: CGFloat = 3,
        showsMonthLabels: Bool = true,
        showsWeekdayGutter: Bool = true,
        showsLegend: Bool = true,
        showsHover: Bool = true,
        todayDayKey: String? = nil,
        valueLabel: @escaping (Double) -> String = { String(format: "%.0f", $0) }
    ) {
        self.model = model
        self.scale = scale
        self.cellSize = cellSize
        self.spacing = spacing
        self.showsMonthLabels = showsMonthLabels
        self.showsWeekdayGutter = showsWeekdayGutter
        self.showsLegend = showsLegend
        self.showsHover = showsHover
        self.todayDayKey = todayDayKey
        self.valueLabel = valueLabel
    }

    public var body: some View {
        let weeks = model.columns
        let gridOriginX: CGFloat = (showsWeekdayGutter ? gutterWidth + spacing : 0)
        let gridOriginY: CGFloat = showsMonthLabels ? monthLabelHeight + spacing : 0
        let gridWidth = gridOriginX + CGFloat(weeks.count) * (cellSize + spacing) - spacing
        let gridHeight = gridOriginY + 7 * (cellSize + spacing) - spacing

        VStack(alignment: .leading, spacing: spacing) {
            if showsMonthLabels {
                monthRow(weeks: weeks, gridOriginX: gridOriginX, gridWidth: gridWidth)
            }
            HStack(alignment: .top, spacing: spacing) {
                if showsWeekdayGutter {
                    VStack(alignment: .trailing, spacing: spacing) {
                        ForEach(0..<7, id: \.self) { r in
                            Text(rowLabels[r])
                                .font(.system(size: 8))
                                .foregroundStyle(StrandPalette.textTertiary)
                                .frame(width: gutterWidth, height: cellSize, alignment: .trailing)
                        }
                    }
                }
                HStack(alignment: .top, spacing: spacing) {
                    ForEach(Array(weeks.enumerated()), id: \.offset) { weekIndex, col in
                        VStack(spacing: spacing) {
                            ForEach(0..<7, id: \.self) { row in
                                let cell = col[row]
                                drawCell(cell, weekIndex: weekIndex, row: row)
                            }
                        }
                    }
                }
            }
            if showsLegend {
                legendRow
            }
        }
        .frame(width: gridWidth, height: gridHeight + (showsLegend ? 18 : 0), alignment: .topLeading)
        .overlay(hoverOverlay(weeks: weeks, gridSize: CGSize(width: gridWidth, height: gridHeight),
                              gridOriginX: gridOriginX, gridOriginY: gridOriginY))
        .contentShape(Rectangle())
        .onContinuousHover(coordinateSpace: .local) { phase in
            guard showsHover else { return }
            switch phase {
            case .active(let location):
                hoverCell = cellIndex(at: location, weekCount: weeks.count,
                                      gridOriginX: gridOriginX, gridOriginY: gridOriginY)
            case .ended:
                hoverCell = nil
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(axSummary))
    }

    private var legendRow: some View {
        HStack(spacing: 4) {
            Text("Less").font(StrandFont.caption).foregroundStyle(StrandPalette.textTertiary)
            ForEach(0..<scale.stops.count, id: \.self) { idx in
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(scale.stops[idx])
                    .frame(width: 10, height: 10)
            }
            Text("More").font(StrandFont.caption).foregroundStyle(StrandPalette.textTertiary)
        }
        .padding(.top, 4)
    }

    @ViewBuilder
    private func drawCell(_ cell: HeatmapGridCell, weekIndex: Int, row: Int) -> some View {
        let shape = RoundedRectangle(cornerRadius: cellSize * 0.22, style: .continuous)
        let hovered = isHovered(weekIndex, row)
        if cell.day == nil {
            shape.fill(Color.clear).frame(width: cellSize, height: cellSize)
        } else if let value = cell.value, cell.level > 0 {
            shape
                .fill(scale.color(level: cell.level, value: value))
                .frame(width: cellSize, height: cellSize)
                .opacity(hovered ? 1.0 : (hoverCell == nil ? 1.0 : 0.78))
                .overlay {
                    if cell.day == todayDayKey {
                        shape.stroke(StrandPalette.textPrimary, lineWidth: 1.2)
                    }
                }
        } else {
            shape
                .fill(StrandPalette.surfaceInset)
                .overlay(shape.stroke(StrandPalette.hairline.opacity(0.65), lineWidth: 0.5))
                .frame(width: cellSize, height: cellSize)
                .overlay {
                    if cell.day == todayDayKey {
                        shape.stroke(StrandPalette.textSecondary, lineWidth: 1)
                    }
                }
        }
    }

    @ViewBuilder
    private func monthRow(weeks: [[HeatmapGridCell]], gridOriginX: CGFloat, gridWidth: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            Color.clear.frame(width: gridWidth, height: monthLabelHeight)
            ForEach(Array(weeks.enumerated()), id: \.offset) { weekIndex, col in
                if let label = monthLabel(for: col), !label.isEmpty {
                    Text(label)
                        .font(.system(size: 8))
                        .foregroundStyle(StrandPalette.textTertiary)
                        .fixedSize()
                        .offset(x: gridOriginX + CGFloat(weekIndex) * (cellSize + spacing))
                }
            }
        }
    }

    private func monthLabel(for column: [HeatmapGridCell]) -> String? {
        guard let day = column.compactMap(\.day).first else { return nil }
        let p = day.split(separator: "-")
        guard p.count == 3, let m = Int(p[1]), m >= 1, m <= 12 else { return nil }
        let months = Calendar.current.shortMonthSymbols
        return months[m - 1]
    }

    private func isHovered(_ week: Int, _ row: Int) -> Bool {
        guard let h = hoverCell else { return false }
        return h.week == week && h.row == row
    }

    private func cellIndex(at point: CGPoint, weekCount: Int,
                           gridOriginX: CGFloat, gridOriginY: CGFloat) -> (week: Int, row: Int)? {
        let stride = cellSize + spacing
        let lx = point.x - gridOriginX
        let ly = point.y - gridOriginY
        guard lx >= 0, ly >= 0 else { return nil }
        let week = Int(lx / stride)
        let row = Int(ly / stride)
        guard week >= 0, week < weekCount, row >= 0, row < 7 else { return nil }
        let withinX = lx - CGFloat(week) * stride
        let withinY = ly - CGFloat(row) * stride
        guard withinX <= cellSize, withinY <= cellSize else { return nil }
        return (week, row)
    }

    private func cellCenter(week: Int, row: Int, gridOriginX: CGFloat, gridOriginY: CGFloat) -> CGPoint {
        let stride = cellSize + spacing
        return CGPoint(
            x: gridOriginX + CGFloat(week) * stride + cellSize / 2,
            y: gridOriginY + CGFloat(row) * stride + cellSize / 2
        )
    }

    @ViewBuilder
    private func hoverOverlay(weeks: [[HeatmapGridCell]], gridSize: CGSize,
                              gridOriginX: CGFloat, gridOriginY: CGFloat) -> some View {
        if showsHover, let h = hoverCell, h.week < weeks.count {
            let cell = weeks[h.week][h.row]
            if let day = cell.day, let value = cell.value, cell.level > 0 {
                let center = cellCenter(week: h.week, row: h.row,
                                        gridOriginX: gridOriginX, gridOriginY: gridOriginY)
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: cellSize * 0.22, style: .continuous)
                        .stroke(StrandPalette.hairlineStrong, lineWidth: 1.5)
                        .frame(width: cellSize + 3, height: cellSize + 3)
                        .position(center)
                    PositionedTooltip(
                        anchor: center,
                        container: gridSize,
                        tooltip: ChartTooltip(
                            value: valueLabel(value),
                            label: dayLabel(day),
                            accent: scale.color(level: cell.level, value: value)
                        )
                    )
                }
                .animation(StrandMotion.fade, value: h.week)
                .allowsHitTesting(false)
            }
        }
    }

    private func dayLabel(_ ymd: String) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        guard let d = f.date(from: ymd) else { return ymd }
        f.dateFormat = "EEE d MMM"
        return f.string(from: d)
    }

    private var axSummary: String {
        let scored = model.columns.flatMap { $0 }.compactMap { $0.value }
        guard !scored.isEmpty else {
            return String(localized: "Heatmap, no data", bundle: .module)
        }
        let avg = scored.reduce(0, +) / Double(scored.count)
        return String(localized: "Heatmap, \(scored.count) days, average \(Int(avg.rounded()))", bundle: .module)
    }
}

#if DEBUG
#Preview("HeatmapGrid") {
    let cols = (0..<13).map { _ in
        (0..<7).map { _ in
            HeatmapGridCell(day: "2026-01-01", value: Double.random(in: 20...90), level: Int.random(in: 1...4))
        }
    }
    return HeatmapGrid(model: HeatmapGridModel(columns: cols), scale: .recovery, cellSize: 11)
        .padding(24)
        .background(StrandPalette.surfaceBase)
}
#endif
#endif