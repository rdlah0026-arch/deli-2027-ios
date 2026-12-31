import SwiftUI
import WidgetKit

struct LargeWidgetView: View {
    let entry: DeliWidgetEntry

    private var settings: DeliSettings { entry.snapshot.settings }
    private var palette: DeliPalette {
        DeliPalette.resolved(accent: settings.accent)
    }

    private var todayKey: String { DeliDates.effectiveTodayKey(referenceDate: entry.date) }
    private var parsedToday: (year: Int, monthIndex: Int, day: Int) { DeliDates.parseDateKey(todayKey) }
    private var monthRows: [MonthWeekRow] {
        DeliDates.monthWeeks(monthIndex: parsedToday.monthIndex, weekStart: settings.weekStart)
    }
    private var initials: [String] { DeliDates.weekdayInitials(weekStart: settings.weekStart) }
    private var todayEvents: [CalendarEvent] { DeliDates.events(on: todayKey, from: entry.snapshot.events) }
    private var todayNote: DailyNote? { entry.snapshot.notes[todayKey] }
    private var monthHijriSpan: String? {
        guard settings.islamicCalendarEnabled else { return nil }
        return DeliHijri.monthSpanLabel(
            monthIndex: parsedToday.monthIndex,
            method: settings.islamicMethod,
            dayOffset: settings.islamicDayOffset
        )
    }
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
    private var totalCount: Int {
        max(todayNote?.checklist.filter { !$0.text.trimmingCharacters(in: .whitespaces).isEmpty }.count ?? 0, 3)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            // Header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 1) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(DeliDates.monthNames[parsedToday.monthIndex])
                            .font(DeliTypography.display(size: 18, weight: .medium, pairing: settings.fontPairing))
                            .foregroundStyle(palette.inkPrimary)
                        Text("2027")
                            .font(DeliTypography.display(size: 13, weight: .regular, pairing: settings.fontPairing))
                            .foregroundStyle(palette.inkTertiary)
                    }
                    if let span = monthHijriSpan {
                        Text(span)
                            .font(DeliTypography.body(size: 9.5, weight: .medium, pairing: settings.fontPairing))
                            .foregroundStyle(palette.inkTertiary)
                            .lineLimit(1)
                    }
                }

                Spacer()

                Text("deli")
                    .font(DeliTypography.display(size: 12, weight: .semibold, pairing: settings.fontPairing))
                    .foregroundStyle(Color(hex: 0x6B2138))
            }

            // Weekday Initials Row
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { idx in
                    Text(initials[idx])
                        .font(DeliTypography.body(size: 9, weight: .semibold, pairing: settings.fontPairing))
                        .foregroundStyle(palette.inkTertiary)
                        .frame(maxWidth: .infinity)
                }
            }

            // Full Month Mini Grid
            VStack(spacing: 3) {
                ForEach(monthRows) { row in
                    let weekReflected = entry.snapshot.reflections[row.week.weekId]?.isCompleted == true
                    HStack(spacing: 0) {
                        ForEach(row.days) { day in
                            let isToday = day.key == todayKey
                            let dayEvents = DeliDates.events(on: day.key, from: entry.snapshot.events)
                            let hasNote = entry.snapshot.notes[day.key]?.hasContent == true
                            let cellHijri = settings.islamicCalendarEnabled
                                ? DeliHijri.hijriDate(for: day.key, method: settings.islamicMethod, dayOffset: settings.islamicDayOffset)
                                : nil

                            VStack(spacing: 1) {
                                todayNumberBadge(day: day, isToday: isToday)

                                if let h = cellHijri {
                                    Text("\(h.day)")
                                        .font(DeliTypography.body(size: 6.5, weight: h.day == 1 ? .semibold : .regular, pairing: settings.fontPairing))
                                        .foregroundStyle(h.day == 1 ? palette.accentStrong : palette.inkTertiary)
                                        .opacity(day.inCurrentMonth ? 0.9 : 0.4)
                                        .lineLimit(1)
                                }

                                HStack(spacing: 2) {
                                    if let firstEv = dayEvents.first {
                                        Circle()
                                            .fill(palette.categoryColor(firstEv.category))
                                            .frame(width: 3, height: 3)
                                    }
                                    if hasNote {
                                        Circle()
                                            .fill(palette.accent)
                                            .frame(width: 3, height: 3)
                                    }
                                }
                                .frame(height: 3.5)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.vertical, 1.5)
                    .background(
                        weekReflected ? palette.accentSoft.opacity(0.65) : Color.clear,
                        in: RoundedRectangle(cornerRadius: 7, style: .continuous)
                    )
                }
            }

            Spacer(minLength: 2)

            Rectangle()
                .fill(palette.hairline)
                .frame(height: 1)

            // Bottom Today Summary Strip
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(DeliDates.formatShortDate(todayKey))
                        .font(DeliTypography.body(size: 10, weight: .semibold, pairing: settings.fontPairing))
                        .foregroundStyle(palette.accent)

                    if let h = todayHijri {
                        Text("· \(h.day) \(h.monthShort)")
                            .font(DeliTypography.body(size: 10, weight: .medium, pairing: settings.fontPairing))
                            .foregroundStyle(palette.inkSecondary)
                    }

                    if let mood = todayNote?.mood {
                        Text("· \(mood.label)")
                            .font(DeliTypography.body(size: 10, weight: .regular, pairing: settings.fontPairing))
                            .foregroundStyle(palette.inkSecondary)
                    }

                    Spacer()

                    Text("\(doneCount)/\(totalCount) Daily 3")
                        .font(DeliTypography.body(size: 10, weight: .medium, pairing: settings.fontPairing))
                        .foregroundStyle(palette.inkTertiary)
                }

                if todayEvents.isEmpty {
                    if let obs = todayObservance {
                        HStack(spacing: 4) {
                            if let sym = obs.icon.sfSymbol {
                                Image(systemName: sym)
                                    .font(.system(size: 9.5, weight: .medium))
                            }
                            Text(obs.title)
                                .font(DeliTypography.body(size: 10.5, weight: .medium, pairing: settings.fontPairing))
                                .lineLimit(1)
                        }
                        .foregroundStyle(palette.accentStrong)
                    } else {
                        Text("An open day — tap to add an event or daily note.")
                            .font(DeliTypography.body(size: 11, weight: .regular, pairing: settings.fontPairing))
                            .foregroundStyle(palette.inkTertiary)
                            .lineLimit(1)
                    }
                } else {
                    HStack(spacing: 6) {
                        ForEach(todayEvents.prefix(2)) { ev in
                            let catColor = palette.categoryColor(ev.category)
                            HStack(spacing: 4) {
                                if let symbol = ev.icon.sfSymbol {
                                    Image(systemName: symbol)
                                        .font(.system(size: 9, weight: .medium))
                                }
                                Text(ev.title)
                                    .font(DeliTypography.body(size: 10, weight: .medium, pairing: settings.fontPairing))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(catColor)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3.5)
                            .background(palette.categoryBackground(ev.category), in: Capsule())
                        }
                    }
                }
            }
        }
        .padding(16)
        .widgetURL(URL(string: "deli2027://date/\(todayKey)"))
        .containerBackground(for: .widget) {
            palette.surface
        }
    }

    @ViewBuilder
    private func todayNumberBadge(day: MonthDayCell, isToday: Bool) -> some View {
        let numText = Text("\(day.dayNumber)")
            .font(DeliTypography.body(size: 11, weight: isToday ? .semibold : .medium, pairing: settings.fontPairing))

        if isToday {
            switch settings.todayMarker {
            case .filled:
                numText
                    .foregroundStyle(palette.accentInk)
                    .frame(width: 22, height: 22)
                    .background(palette.accent, in: Circle())
            case .outline:
                numText
                    .foregroundStyle(palette.accent)
                    .frame(width: 22, height: 22)
                    .overlay(Circle().stroke(palette.accent, lineWidth: 1.4))
            case .underline:
                VStack(spacing: 1) {
                    numText.foregroundStyle(palette.inkPrimary)
                    Capsule()
                        .fill(palette.accent)
                        .frame(width: 12, height: 2)
                }
                .frame(height: 22)
            }
        } else {
            numText
                .foregroundStyle(day.inCurrentMonth ? palette.inkPrimary : palette.inkTertiary.opacity(0.45))
                .frame(width: 22, height: 22)
        }
    }
}
