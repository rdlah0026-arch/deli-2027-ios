import SwiftUI
import WidgetKit

struct MediumWidgetView: View {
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

    private var populatedChecklist: [ChecklistItem] {
        todayNote?.checklist.filter { !$0.text.trimmingCharacters(in: .whitespaces).isEmpty } ?? []
    }

    var body: some View {
        HStack(spacing: 14) {
            // Left Column: Date, Hijri & Mood
            VStack(alignment: .leading, spacing: 2) {
                Text("\(DeliDates.monthShort[parsedToday.monthIndex].uppercased()) 2027")
                    .font(DeliTypography.body(size: 10, weight: .semibold, pairing: settings.fontPairing))
                    .tracking(1.0)
                    .foregroundStyle(palette.accentStrong)

                Text("\(parsedToday.day)")
                    .font(DeliTypography.display(size: 36, weight: .medium, pairing: settings.fontPairing))
                    .foregroundStyle(palette.inkPrimary)
                    .lineLimit(1)

                Text(DeliDates.formatWeekdayFull(todayKey))
                    .font(DeliTypography.body(size: 11, weight: .regular, pairing: settings.fontPairing))
                    .foregroundStyle(palette.inkSecondary)

                if let h = todayHijri {
                    Text("\(h.day) \(h.monthShort) \(h.year)")
                        .font(DeliTypography.body(size: 9.5, weight: .medium, pairing: settings.fontPairing))
                        .foregroundStyle(palette.accentStrong)
                        .lineLimit(1)
                }

                Spacer()

                if let mood = todayNote?.mood {
                    HStack(spacing: 5) {
                        Circle()
                            .fill(palette.moodColor(mood))
                            .frame(width: 7, height: 7)
                        Text(mood.label)
                            .font(DeliTypography.body(size: 10, weight: .medium, pairing: settings.fontPairing))
                            .foregroundStyle(palette.inkSecondary)
                    }
                } else {
                    Text("deli")
                        .font(DeliTypography.display(size: 11, weight: .medium, pairing: settings.fontPairing))
                        .foregroundStyle(palette.inkTertiary)
                }
            }
            .frame(width: 96, alignment: .leading)

            Rectangle()
                .fill(palette.hairline)
                .frame(width: 1)

            // Right Column: Today's Observance/Events + Daily 3 Intentions
            VStack(alignment: .leading, spacing: 6) {
                if todayEvents.isEmpty && todayObservance == nil {
                    Text("An open, unhurried day.")
                        .font(DeliTypography.body(size: 11, weight: .regular, pairing: settings.fontPairing))
                        .foregroundStyle(palette.inkTertiary)
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        if let obs = todayObservance {
                            HStack(spacing: 5) {
                                if let sym = obs.icon.sfSymbol {
                                    Image(systemName: sym)
                                        .font(.system(size: 9, weight: .medium))
                                }
                                Text(obs.shortTitle)
                                    .font(DeliTypography.body(size: 10.5, weight: .medium, pairing: settings.fontPairing))
                                    .lineLimit(1)
                                Spacer(minLength: 4)
                            }
                            .foregroundStyle(palette.accentStrong)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(palette.accentSoft, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                        }

                        ForEach(todayEvents.prefix(todayObservance == nil ? 2 : 1)) { ev in
                            let catColor = palette.categoryColor(ev.category)
                            HStack(spacing: 5) {
                                if let symbol = ev.icon.sfSymbol {
                                    Image(systemName: symbol)
                                        .font(.system(size: 9, weight: .medium))
                                } else {
                                    Circle()
                                        .fill(catColor)
                                        .frame(width: 5, height: 5)
                                }
                                Text(ev.title)
                                    .font(DeliTypography.body(size: 11, weight: .medium, pairing: settings.fontPairing))
                                    .lineLimit(1)
                                Spacer(minLength: 4)
                                Text(ev.allDay ? "All day" : DeliDates.formatTime(ev.startTime))
                                    .font(DeliTypography.body(size: 9, weight: .regular, pairing: settings.fontPairing))
                                    .opacity(0.8)
                            }
                            .foregroundStyle(catColor)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(palette.categoryBackground(ev.category), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                        }
                    }
                }

                Spacer(minLength: 2)

                // Daily 3
                VStack(alignment: .leading, spacing: 4) {
                    if populatedChecklist.isEmpty {
                        Text("Set your Daily 3 in deli")
                            .font(DeliTypography.body(size: 10, weight: .regular, pairing: settings.fontPairing))
                            .foregroundStyle(palette.inkTertiary)
                    } else {
                        ForEach(populatedChecklist.prefix(3)) { item in
                            HStack(spacing: 6) {
                                ZStack {
                                    Circle()
                                        .fill(item.done ? palette.accent : Color.clear)
                                        .overlay(
                                            Circle()
                                                .stroke(item.done ? palette.accent : palette.softBorder, lineWidth: 1.2)
                                        )
                                        .frame(width: 11, height: 11)
                                    if item.done {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 6, weight: .bold))
                                            .foregroundStyle(palette.accentInk)
                                    }
                                }
                                Text(item.text)
                                    .font(DeliTypography.body(size: 10, weight: .regular, pairing: settings.fontPairing))
                                    .foregroundStyle(item.done ? palette.inkTertiary : palette.inkSecondary)
                                    .strikethrough(item.done)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .widgetURL(URL(string: "deli2027://date/\(todayKey)"))
        .containerBackground(for: .widget) {
            palette.surface
        }
    }
}
