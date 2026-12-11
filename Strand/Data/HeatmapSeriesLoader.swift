import Foundation
import StrandAnalytics

/// Loads per-day values for metric heatmaps from the dashboard store.
enum HeatmapSeriesLoader {

    static func todayKey(calendar: Calendar = Calendar(identifier: .gregorian)) -> String {
        let now = Date()
        let c = calendar.dateComponents([.year, .month, .day], from: now)
        return String(format: "%04d-%02d-%02d", c.year ?? 1970, c.month ?? 1, c.day ?? 1)
    }

    @MainActor
    static func values(
        kind: MetricHeatmap.Kind,
        repo: Repository
    ) async -> [String: Double] {
        switch kind {
        case .recovery:
            return dict(repo.days.compactMap { d -> (String, Double)? in
                guard let s = d.recovery else { return nil }
                return (d.day, Double(s))
            })
        case .strain:
            return dict(repo.days.compactMap { d -> (String, Double)? in
                guard let s = d.strain else { return nil }
                return (d.day, s)
            })
        case .restingHR:
            return dict(repo.days.compactMap { d -> (String, Double)? in
                guard let v = d.restingHr else { return nil }
                return (d.day, Double(v))
            })
        case .sleepHours:
            return dict(repo.days.compactMap { d -> (String, Double)? in
                guard let m = d.totalSleepMin, m > 0 else { return nil }
                return (d.day, m / 60.0)
            })
        case .sleepPerformance, .hrv:
            let key = kind == .sleepPerformance ? "sleep_performance" : "hrv"
            let series = await repo.exploreSeries(key: key, source: "my-whoop")
            return dict(series.map { ($0.day, $0.value) })
        case .activity:
            let series = await repo.exploreSeries(key: "steps", source: "my-whoop")
            return dict(series.map { ($0.day, $0.value) })
        case .journalHabits:
            let entries = await repo.journalEntries(days: 400)
            var byDay: [String: Double] = [:]
            for e in entries where e.answeredYes {
                byDay[e.day] = 1
            }
            return byDay
        }
    }

    private static func dict(_ pairs: [(String, Double)]) -> [String: Double] {
        Dictionary(pairs, uniquingKeysWith: { _, last in last })
    }
}