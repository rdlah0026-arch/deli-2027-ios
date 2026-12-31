import SwiftUI

struct YearPosterView: View {
    @Bindable var store: PlannerStore
    let palette: DeliPalette
    let onJumpToDate: (Int, String?) -> Void

    private var todayKey: String { DeliDates.effectiveTodayKey() }
    private var initials: [String] { DeliDates.weekdayInitials(weekStart: store.settings.weekStart) }

    private var longestStreak: Int {
        let weeks = DeliDates.all2027Weeks(weekStart: store.settings.weekStart)
        var best = 0
        var run = 0
        for w in weeks {
            if store.reflections[w.weekId]?.isCompleted == true {
                run += 1
                best = max(best, run)
            } else {
                run = 0
            }
        }
        return best
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Your Year in deli · 2027")
                    .font(DeliTypography.display(size: 28, weight: .regular, pairing: store.settings.fontPairing))
                    .foregroundStyle(palette.inkPrimary)
                Text("Busy days, daily notes, and weekly reflection streaks at a glance.")
                    .font(DeliTypography.body(size: 13, pairing: store.settings.fontPairing))
                    .foregroundStyle(palette.inkSecondary)
            }

            VStack(alignment: .leading, spacing: 22) {
                // Summary Strip
                HStack(spacing: 24) {
                    statBlock(label: "EVENTS", value: "\(store.events.count)")
                    statBlock(label: "NOTES", value: "\(store.notes.values.filter(\.hasContent).count)")
                    statBlock(label: "STREAK", value: "\(longestStreak) wks")
                    Spacer()
                }
                .padding(.bottom, 12)
                .overlay(alignment: .bottom) { Rectangle().fill(palette.hairline).frame(height: 1) }

                // 12-Month Poster Grid
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 205), spacing: 20)], spacing: 24) {
                    ForEach(0..<12, id: \.self) { mIdx in
                        miniMonthCard(monthIndex: mIdx)
                    }
                }
            }
            .padding(22)
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(palette.hairline, lineWidth: 1)
            )
        }
    }

    private func statBlock(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(DeliTypography.body(size: 10, weight: .semibold, pairing: store.settings.fontPairing))
                .tracking(0.8)
                .foregroundStyle(palette.inkTertiary)
            Text(value)
                .font(DeliTypography.display(size: 20, weight: .regular, pairing: store.settings.fontPairing))
                .foregroundStyle(palette.inkPrimary)
        }
    }

    private func miniMonthCard(monthIndex: Int) -> some View {
        let rows = DeliDates.monthWeeks(monthIndex: monthIndex, weekStart: store.settings.weekStart)
        return VStack(alignment: .leading, spacing: 6) {
            Button { onJumpToDate(monthIndex, nil) } label: {
                HStack {
                    Text(DeliDates.monthNames[monthIndex])
                        .font(DeliTypography.display(size: 13.5, weight: .medium, pairing: store.settings.fontPairing))
                        .foregroundStyle(palette.inkPrimary)
                    Spacer()
                    Text(String(format: "%02d", monthIndex + 1))
                        .font(DeliTypography.body(size: 10, pairing: store.settings.fontPairing))
                        .foregroundStyle(palette.inkTertiary)
                }
            }
            .buttonStyle(.plain)

            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in
                    Text(initials[i])
                        .font(DeliTypography.body(size: 8.5, weight: .medium, pairing: store.settings.fontPairing))
                        .foregroundStyle(palette.inkTertiary)
                        .frame(maxWidth: .infinity)
                }
            }

            VStack(spacing: 2) {
                ForEach(rows) { row in
                    let reflected = store.reflections[row.week.weekId]?.isCompleted == true
                    HStack(spacing: 0) {
                        ForEach(row.days) { day in
                            if !day.inCurrentMonth {
                                Color.clear.frame(maxWidth: .infinity, minHeight: 22)
                            } else {
                                let count = DeliDates.events(on: day.key, from: store.events).count
                                let hasNote = store.notes[day.key]?.hasContent == true
                                let isToday = day.key == todayKey

                                Button { onJumpToDate(monthIndex, day.key) } label: {
                                    ZStack(alignment: .bottom) {
                                        Text("\(day.dayNumber)")
                                            .font(DeliTypography.body(size: 9.5, weight: .medium, pairing: store.settings.fontPairing))
                                            .foregroundStyle(count >= 3 ? palette.accentInk : palette.inkSecondary)
                                            .frame(width: 21, height: 21)
                                            .background(
                                                count >= 3 ? palette.accent :
                                                    (count == 2 ? palette.accent.opacity(0.32) :
                                                        (count == 1 ? palette.accentSoft : Color.clear)),
                                                in: Circle()
                                            )
                                            .overlay(Circle().stroke(isToday ? palette.accent : Color.clear, lineWidth: 1.2))
                                        if hasNote {
                                            Circle()
                                                .fill(count >= 3 ? palette.accentInk : palette.accent)
                                                .frame(width: 3, height: 3)
                                                .offset(y: -1)
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.vertical, 1)
                    .background(reflected ? palette.accentSoft : Color.clear, in: RoundedRectangle(cornerRadius: 6))
                }
            }
        }
    }
}
