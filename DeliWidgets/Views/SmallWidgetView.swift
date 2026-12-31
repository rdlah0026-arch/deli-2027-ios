import SwiftUI
import WidgetKit

struct SmallWidgetView: View {
    let entry: DeliWidgetEntry

    private var settings: DeliSettings { entry.snapshot.settings }
    private var palette: DeliPalette {
        DeliPalette.resolved(accent: settings.accent)
    }

    private var todayKey: String { DeliDates.effectiveTodayKey(referenceDate: entry.date) }
    private var parsedToday: (year: Int, monthIndex: Int, day: Int) { DeliDates.parseDateKey(todayKey) }
    private var todayEvents: [CalendarEvent] { DeliDates.events(on: todayKey, from: entry.snapshot.events) }
    private var todayNote: DailyNote? { entry.snapshot.notes[todayKey] }
    private var todayHijri: HijriDate? {
        guard settings.islamicCalendarEnabled else { return nil }
        return DeliHijri.hijriDate(for: todayKey, method: settings.islamicMethod, dayOffset: settings.islamicDayOffset)
    }
    private var todayObservance: IslamicObservance? {
        DeliHijri.observances(for: todayKey, settings: settings).first
    }

    private var checklistStats: (done: Int, total: Int) {
        let items = todayNote?.checklist.filter { !$0.text.trimmingCharacters(in: .whitespaces).isEmpty } ?? []
        let done = items.filter(\.done).count
        return (done, max(items.count, 3))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top Row: Weekday + Date Numeral + Mood Dot
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(DeliDates.formatWeekdayShort(todayKey).uppercased())
                        .font(DeliTypography.body(size: 10, weight: .semibold, pairing: settings.fontPairing))
                        .tracking(1.0)
                        .foregroundStyle(palette.accentStrong)

                    Text("\(parsedToday.day)")
                        .font(DeliTypography.display(size: 32, weight: .medium, pairing: settings.fontPairing))
                        .foregroundStyle(palette.inkPrimary)
                        .lineLimit(1)

                    if let h = todayHijri {
                        Text("\(h.day) \(h.monthShort) \(h.year)")
                            .font(DeliTypography.body(size: 9, weight: .medium, pairing: settings.fontPairing))
                            .foregroundStyle(palette.inkTertiary)
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 4)

                if let mood = todayNote?.mood {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(palette.moodColor(mood))
                            .frame(width: 6, height: 6)
                        Text(mood.label)
                            .font(DeliTypography.body(size: 9, weight: .medium, pairing: settings.fontPairing))
                            .foregroundStyle(palette.inkSecondary)
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(palette.subtle, in: Capsule())
                }
            }

            Spacer(minLength: 6)

            // Primary Event Pill (or Islamic Observance Pill)
            if let nextEvent = todayEvents.first {
                let catColor = palette.categoryColor(nextEvent.category)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        if let symbol = nextEvent.icon.sfSymbol {
                            Image(systemName: symbol)
                                .font(.system(size: 9, weight: .medium))
                        }
                        Text(nextEvent.title)
                            .font(DeliTypography.body(size: 11, weight: .medium, pairing: settings.fontPairing))
                            .lineLimit(1)
                    }
                    Text(nextEvent.allDay ? "All day" : DeliDates.formatTime(nextEvent.startTime))
                        .font(DeliTypography.body(size: 9, weight: .regular, pairing: settings.fontPairing))
                        .opacity(0.82)
                }
                .foregroundStyle(catColor)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(palette.categoryBackground(nextEvent.category), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            } else if let obs = todayObservance {
                HStack(spacing: 4) {
                    if let sym = obs.icon.sfSymbol {
                        Image(systemName: sym)
                            .font(.system(size: 9, weight: .medium))
                    }
                    Text(obs.shortTitle)
                        .font(DeliTypography.body(size: 10.5, weight: .medium, pairing: settings.fontPairing))
                        .lineLimit(1)
                }
                .foregroundStyle(palette.accentStrong)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(palette.accentSoft, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            } else {
                Text("An open day.")
                    .font(DeliTypography.body(size: 11, weight: .regular, pairing: settings.fontPairing))
                    .foregroundStyle(palette.inkTertiary)
            }

            Spacer(minLength: 6)

            // Daily 3 Progress Dots
            HStack {
                Text("Daily 3")
                    .font(DeliTypography.body(size: 9, weight: .medium, pairing: settings.fontPairing))
                    .foregroundStyle(palette.inkTertiary)

                Spacer()

                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { idx in
                        let isDone = idx < checklistStats.done
                        Circle()
                            .fill(isDone ? palette.accent : Color.clear)
                            .overlay(
                                Circle()
                                    .stroke(isDone ? palette.accent : palette.softBorder, lineWidth: 1.2)
                            )
                            .frame(width: 6, height: 6)
                    }
                }
            }
        }
        .padding(14)
        .widgetURL(URL(string: "deli2027://date/\(todayKey)"))
        .containerBackground(for: .widget) {
            palette.surface
        }
    }
}
