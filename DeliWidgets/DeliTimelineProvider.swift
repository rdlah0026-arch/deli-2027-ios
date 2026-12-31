import WidgetKit
import SwiftUI

public struct DeliWidgetEntry: TimelineEntry {
    public let date: Date
    public let snapshot: DeliWidgetSnapshot
}

public struct DeliTimelineProvider: TimelineProvider {
    public init() {}

    public func placeholder(in context: Context) -> DeliWidgetEntry {
        DeliWidgetEntry(date: Date(), snapshot: .sample)
    }

    public func getSnapshot(in context: Context, completion: @escaping (DeliWidgetEntry) -> Void) {
        let snap = context.isPreview ? .sample : AppGroupStore.loadSnapshot()
        completion(DeliWidgetEntry(date: Date(), snapshot: snap))
    }

    public func getTimeline(in context: Context, completion: @escaping (Timeline<DeliWidgetEntry>) -> Void) {
        let now = Date()
        let snapshot = AppGroupStore.loadSnapshot()
        let entry = DeliWidgetEntry(date: now, snapshot: snapshot)

        // Refresh right after local midnight (or in 30 minutes if sooner)
        let cal = Calendar.current
        let nextMidnight = cal.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 1),
            matchingPolicy: .nextTime
        ) ?? now.addingTimeInterval(3600)
        let refreshDate = min(nextMidnight, now.addingTimeInterval(1800))

        completion(Timeline(entries: [entry], policy: .after(refreshDate)))
    }
}
