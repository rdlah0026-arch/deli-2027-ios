import WidgetKit
import SwiftUI

struct DeliCalendarWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: DeliWidgetEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        #if os(iOS)
        case .accessoryCircular:
            LockScreenCircularView(entry: entry)
        case .accessoryRectangular:
            LockScreenRectangularView(entry: entry)
        case .accessoryInline:
            LockScreenInlineView(entry: entry)
        #endif
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

public struct DeliCalendarWidget: Widget {
    public let kind: String = "DeliCalendarWidget"

    public init() {}

    private var supportedFamiliesList: [WidgetFamily] {
        #if os(iOS)
        return [
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline,
        ]
        #else
        return [.systemSmall, .systemMedium, .systemLarge]
        #endif
    }

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DeliTimelineProvider()) { entry in
            DeliCalendarWidgetView(entry: entry)
        }
        .configurationDisplayName("deli · 2027")
        .description("Keep your calm 2027 calendar, Hijri dates, events, mood, and Daily 3 intentions right on your iPhone Home Screen or Lock Screen.")
        .supportedFamilies(supportedFamiliesList)
        .contentMarginsDisabled()
    }
}

struct DeliPrayerWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: DeliPrayerEntry

    var body: some View {
        switch family {
        case .systemSmall:
            PrayerSmallWidgetView(entry: entry)
        case .systemMedium:
            PrayerMediumWidgetView(entry: entry)
        case .systemLarge:
            PrayerLargeWidgetView(entry: entry)
        #if os(iOS)
        case .accessoryCircular:
            PrayerLockCircularView(entry: entry)
        case .accessoryRectangular:
            PrayerLockRectangularView(entry: entry)
        case .accessoryInline:
            PrayerLockInlineView(entry: entry)
        #endif
        default:
            PrayerSmallWidgetView(entry: entry)
        }
    }
}

public struct DeliPrayerWidget: Widget {
    public let kind: String = "DeliPrayerWidget"

    public init() {}

    private var supportedFamiliesList: [WidgetFamily] {
        #if os(iOS)
        return [
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline,
        ]
        #else
        return [.systemSmall, .systemMedium, .systemLarge]
        #endif
    }

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DeliPrayerTimelineProvider()) { entry in
            DeliPrayerWidgetView(entry: entry)
        }
        .configurationDisplayName("deli · Prayer Countdown")
        .description("Live countdown timer to the next daily Muslim prayer with your local 5-prayer timetable on a pure white Home Screen or Lock Screen widget.")
        .supportedFamilies(supportedFamiliesList)
        .contentMarginsDisabled()
    }
}

@main
struct DeliWidgetBundle: WidgetBundle {
    var body: some Widget {
        DeliCalendarWidget()
        DeliPrayerWidget()
    }
}
