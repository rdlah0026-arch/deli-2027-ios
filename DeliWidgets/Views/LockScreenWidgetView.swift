import SwiftUI
import WidgetKit

#if os(iOS)
struct LockScreenCircularView: View {
    let entry: DeliWidgetEntry

    private var settings: DeliSettings { entry.snapshot.settings }
    private var todayKey: String { DeliDates.effectiveTodayKey(referenceDate: entry.date) }
    private var parsedToday: (year: Int, monthIndex: Int, day: Int) { DeliDates.parseDateKey(todayKey) }
    private var todayHijri: HijriDate? {
        guard settings.islamicCalendarEnabled else { return nil }
        return DeliHijri.hijriDate(for: todayKey, method: settings.islamicMethod, dayOffset: settings.islamicDayOffset)
    }

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                Text(DeliDates.formatWeekdayShort(todayKey).uppercased())
                    .font(.system(size: 8.5, weight: .semibold))
                    .opacity(0.8)
                Text("\(parsedToday.day)")
                    .font(.system(size: 19, weight: .semibold, design: .rounded))
                if let h = todayHijri {
                    Text("\(h.day) \(h.monthShort)")
                        .font(.system(size: 7.5, weight: .medium))
                        .opacity(0.85)
                }
            }
        }
        .widgetURL(URL(string: "deli2027://date/\(todayKey)"))
        .containerBackground(for: .widget) { Color.clear }
    }
}

struct LockScreenRectangularView: View {
    let entry: DeliWidgetEntry

    private var settings: DeliSettings { entry.snapshot.settings }
    private var todayKey: String { DeliDates.effectiveTodayKey(referenceDate: entry.date) }
    private var todayEvents: [CalendarEvent] { DeliDates.events(on: todayKey, from: entry.snapshot.events) }
    private var todayNote: DailyNote? { entry.snapshot.notes[todayKey] }
    private var todayHijri: HijriDate? {
        guard settings.islamicCalendarEnabled else { return nil }
        return DeliHijri.hijriDate(for: todayKey, method: settings.islamicMethod, dayOffset: settings.islamicDayOffset)
    }
    private var todayObservance: IslamicObservance? {
        DeliHijri.observances(for: todayKey, settings: settings).first
    }

    private var doneCount: Int {
        todayNote?.checklist.filter { $0.done && !$0.text.trimmingCharacters(in: .whitespaces).isEmpty }.count ?? 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Text("\(DeliDates.formatWeekdayShort(todayKey)), \(DeliDates.formatShortDate(todayKey))")
                    .font(.system(size: 11, weight: .semibold))
                if let h = todayHijri {
                    Text("· \(h.day) \(h.monthShort)")
                        .font(.system(size: 10, weight: .medium))
                        .opacity(0.85)
                }
            }
            .lineLimit(1)

            if let ev = todayEvents.first {
                HStack(spacing: 4) {
                    if let sym = ev.icon.sfSymbol {
                        Image(systemName: sym)
                            .font(.system(size: 9.5, weight: .medium))
                    }
                    Text(ev.title)
                        .font(.system(size: 11, weight: .medium))
                        .lineLimit(1)
                }
            } else if let obs = todayObservance {
                HStack(spacing: 4) {
                    if let sym = obs.icon.sfSymbol {
                        Image(systemName: sym)
                            .font(.system(size: 9.5, weight: .medium))
                    }
                    Text(obs.shortTitle)
                        .font(.system(size: 11, weight: .medium))
                        .lineLimit(1)
                }
            } else {
                Text("An open, unhurried day")
                    .font(.system(size: 11))
                    .opacity(0.8)
                    .lineLimit(1)
            }

            Text("Daily 3: \(doneCount)/3 completed")
                .font(.system(size: 9.5, weight: .regular))
                .opacity(0.75)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .widgetURL(URL(string: "deli2027://date/\(todayKey)"))
        .containerBackground(for: .widget) { Color.clear }
    }
}

struct LockScreenInlineView: View {
    let entry: DeliWidgetEntry

    private var settings: DeliSettings { entry.snapshot.settings }
    private var todayKey: String { DeliDates.effectiveTodayKey(referenceDate: entry.date) }
    private var todayEvents: [CalendarEvent] { DeliDates.events(on: todayKey, from: entry.snapshot.events) }
    private var todayHijri: HijriDate? {
        guard settings.islamicCalendarEnabled else { return nil }
        return DeliHijri.hijriDate(for: todayKey, method: settings.islamicMethod, dayOffset: settings.islamicDayOffset)
    }

    var body: some View {
        let hijriPart = todayHijri.map { " · \($0.day) \($0.monthShort)" } ?? ""
        let eventPart = todayEvents.first.map { " · \($0.title)" } ?? ""
        Text("\(DeliDates.formatShortDate(todayKey))\(hijriPart)\(eventPart)")
            .widgetURL(URL(string: "deli2027://date/\(todayKey)"))
    }
}
#endif
