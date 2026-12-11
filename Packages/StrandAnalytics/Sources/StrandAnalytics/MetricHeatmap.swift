import Foundation

/// GitHub-style calendar heatmaps for multiple health metrics. Builds on `ActivityHeatmap`'s week grid
/// with metric-specific intensity bucketing (percentile ramps, 0–100 scores, binary journal days).
public enum MetricHeatmap {

    public enum Kind: String, CaseIterable, Codable, Sendable, Identifiable {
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

    /// Widget / gallery preset ranges. Column counts are Monday-first weeks ending on `today`.
    public enum DisplayRange: String, CaseIterable, Codable, Sendable, Identifiable {
        case currentMonth
        case lastThreeMonths
        case pastYear

        public var id: String { rawValue }

        public var displayName: String {
            switch self {
            case .currentMonth: return "This month"
            case .lastThreeMonths: return "Last 3 months"
            case .pastYear: return "Past year"
            }
        }

        /// Suggested WidgetKit family for this range (macOS Notification Centre / desktop).
        public var preferredWidgetFamily: String {
            switch self {
            case .currentMonth: return "systemMedium"
            case .lastThreeMonths, .pastYear: return "systemLarge"
            }
        }
    }

    public static func weekColumns(range: DisplayRange, todayYMD: String, calendar: Calendar? = nil) -> Int {
        let calendar = calendar ?? mondayFirstCalendar()
        switch range {
        case .lastThreeMonths: return 13
        case .pastYear: return 53
        case .currentMonth:
            guard let today = ymdDate(todayYMD, calendar: calendar) else { return 6 }
            let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: today))!
            guard let eToday = ActivityHeatmap.epochDay(todayYMD) else { return 6 }
            let weekday = ActivityHeatmap.mondayFirstWeekday(eToday)
            let mondayThisWeek = eToday - weekday
            guard let startKey = ymdString(monthStart, calendar: calendar),
                  let eStart = ActivityHeatmap.epochDay(startKey) else { return 6 }
            let weekdayStart = ActivityHeatmap.mondayFirstWeekday(eStart)
            let firstMonday = eStart - weekdayStart
            return max(1, (mondayThisWeek - firstMonday) / 7 + 1)
        }
    }

    /// Build a leveled grid for the metric. Values are `yyyy-MM-dd` → raw metric (missing = no-data cell).
    public static func build(
        kind: Kind,
        values: [String: Double],
        today: String,
        range: DisplayRange,
        calendar: Calendar? = nil
    ) -> ActivityHeatmap.Grid {
        let calendar = calendar ?? mondayFirstCalendar()
        let weeks = weekColumns(range: range, todayYMD: today, calendar: calendar)
        let raw = ActivityHeatmap.buildUnleveled(values: values, today: today, weeks: weeks)
        let scale = rampScale(kind: kind, active: raw.activeForRamp)
        let leveled = raw.columns.map { col in
            col.map { cell in
                ActivityHeatmap.Cell(day: cell.day, value: cell.value,
                                     level: levelFor(kind: kind, value: cell.value, scale: scale))
            }
        }
        return ActivityHeatmap.Grid(weeks: weeks, columns: leveled, scale: scale,
                                    total: raw.activeForRamp.reduce(0, +), streak: raw.streak)
    }

    // MARK: - Bucketing

    private static func rampScale(kind: Kind, active: [Double]) -> Double {
        switch kind {
        case .recovery, .sleepPerformance:
            return 100
        case .strain:
            return max(21, percentile(active, p: 90) ?? 21)
        case .sleepHours:
            return max(7, percentile(active, p: 90) ?? 7)
        case .hrv:
            return max(40, percentile(active, p: 90) ?? 40)
        case .restingHR:
            // Lower is "better" but intensity still maps higher level → higher bpm visually.
            return max(55, percentile(active, p: 90) ?? 55)
        case .activity:
            return ActivityHeatmap.rampScale(active)
        case .journalHabits:
            return 1
        }
    }

    static func levelFor(kind: Kind, value: Double?, scale: Double) -> Int {
        guard let value else { return 0 }
        switch kind {
        case .journalHabits:
            return value > 0 ? 4 : 1
        case .restingHR:
            guard scale > 0 else { return 1 }
            return min(max(Int(ceil(value / scale * 4.0)), 1), 4)
        default:
            return ActivityHeatmap.levelFor(value, scale)
        }
    }

    private static func percentile(_ values: [Double], p: Double) -> Double? {
        guard !values.isEmpty else { return nil }
        let sorted = values.sorted()
        let rank = max(1, Int(ceil(p / 100.0 * Double(sorted.count))))
        return sorted[min(rank, sorted.count) - 1]
    }

    // MARK: - Calendar helpers

    private static func ymdDate(_ ymd: String, calendar: Calendar) -> Date? {
        let p = ymd.split(separator: "-")
        guard p.count == 3, let y = Int(p[0]), let m = Int(p[1]), let d = Int(p[2]) else { return nil }
        return calendar.date(from: DateComponents(year: y, month: m, day: d))
    }

    private static func ymdString(_ date: Date, calendar: Calendar) -> String? {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        guard let y = c.year, let m = c.month, let d = c.day else { return nil }
        return String(format: "%04d-%02d-%02d", y, m, d)
    }
}

// MARK: - ActivityHeatmap helpers (unleveled build + streak)

extension ActivityHeatmap {

    struct UnleveledGrid {
        var columns: [[Cell]]
        var activeForRamp: [Double]
        var streak: Int
    }

    static func buildUnleveled(values: [String: Double], today: String, weeks: Int) -> UnleveledGrid {
        guard let e = epochDay(today) else { return UnleveledGrid(columns: [], activeForRamp: [], streak: 0) }
        let cols = max(weeks, 1)
        let todayWeekday = mondayFirstWeekday(e)
        let currentMonday = e - todayWeekday
        let firstMonday = currentMonday - (cols - 1) * 7

        var active: [Double] = []
        var raw: [[Cell]] = []
        for c in 0..<cols {
            var col: [Cell] = []
            for r in 0..<7 {
                let d = firstMonday + c * 7 + r
                if d > e {
                    col.append(Cell(day: nil, value: nil, level: 0))
                } else {
                    let ds = civilDay(d)
                    let v = values[ds]
                    if let v, v > 0 { active.append(v) }
                    col.append(Cell(day: ds, value: v, level: 0))
                }
            }
            raw.append(col)
        }
        let keys = Array(values.keys)
        let streak = StreakCalculator.streaks(dayKeys: keys,
                                              qualified: keys.map { (values[$0] ?? 0) > 0 },
                                              today: today).current
        return UnleveledGrid(columns: raw, activeForRamp: active, streak: streak)
    }

    /// Expose ramp for MetricHeatmap without duplicating logic.
}

private func mondayFirstCalendar() -> Calendar {
    var c = Calendar(identifier: .gregorian)
    c.firstWeekday = 2
    return c
}