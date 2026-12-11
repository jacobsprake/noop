import Foundation

/// Pre-rendered heatmap grid for the widget extension (App Group JSON).
public struct HeatmapWidgetSnapshot: Codable, Equatable, Sendable {
    public struct Cell: Codable, Equatable, Sendable {
        public var day: String?
        public var value: Double?
        public var level: Int
        public init(day: String?, value: Double?, level: Int) {
            self.day = day
            self.value = value
            self.level = level
        }
    }

    public var metric: String
    public var range: String
    public var today: String
    public var updated: Date
    public var columns: [[Cell]]

    public static let storageKeyPrefix = "noop.widget.heatmap."

    public init(metric: String, range: String, today: String, updated: Date, columns: [[Cell]]) {
        self.metric = metric
        self.range = range
        self.today = today
        self.updated = updated
        self.columns = columns
    }

    public func storageKey(configurationID: String) -> String {
        Self.storageKeyPrefix + configurationID
    }

    public func save(configurationID: String? = nil) {
        let id = configurationID ?? "\(metric).\(range)"
        guard let defaults = UserDefaults(suiteName: AppGroupSuite.suiteName) else { return }
        guard let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(data, forKey: storageKey(configurationID: id))
    }

    public static func load(metric: String, range: String) -> HeatmapWidgetSnapshot? {
        let id = "\(metric).\(range)"
        guard let defaults = UserDefaults(suiteName: AppGroupSuite.suiteName),
              let data = defaults.data(forKey: storageKeyPrefix + id),
              let snap = try? JSONDecoder().decode(HeatmapWidgetSnapshot.self, from: data) else { return nil }
        return snap
    }
}