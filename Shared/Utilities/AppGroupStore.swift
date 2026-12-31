import Foundation
import WidgetKit

/// Bridges offline local planner state and synced Firestore planner data between DeliApp and DeliWidgets via App Groups.
public enum AppGroupStore {
    public static let suiteName = "group.com.deli.planner2027"
    private static let snapshotKey = "deli_2027_widget_snapshot_v1"

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    public static func hasSavedSnapshot() -> Bool {
        defaults.data(forKey: snapshotKey) != nil
    }

    public static func saveSnapshot(_ snapshot: DeliWidgetSnapshot) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let encoded = try? encoder.encode(snapshot) {
            defaults.set(encoded, forKey: snapshotKey)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    public static func loadSnapshot() -> DeliWidgetSnapshot {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let data = defaults.data(forKey: snapshotKey),
              let snapshot = try? decoder.decode(DeliWidgetSnapshot.self, from: data) else {
            return .sample
        }
        return snapshot
    }

    public static func clearSnapshot() {
        defaults.removeObject(forKey: snapshotKey)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
