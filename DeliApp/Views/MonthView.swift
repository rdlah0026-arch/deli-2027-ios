import SwiftUI

struct MonthView: View {
    @Bindable var store: PlannerStore
    let palette: DeliPalette
    @Binding var monthIndex: Int
    @Binding var selectedDate: String?
    let onAddEvent: (String) -> Void
    let onEditEvent: (CalendarEvent) -> Void
    let onOpenReflection: (String) -> Void

    private var weekRows: [MonthWeekRow] {
        DeliDates.monthWeeks(monthIndex: monthIndex, weekStart: store.settings.weekStart)
    }
    private var weekdays: [String] {
        DeliDates.weekdayLabels(weekStart: store.settings.weekStart)
    }
    private var todayKey: String { DeliDates.effectiveTodayKey() }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Month Header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(DeliDates.monthNames[monthIndex])
                            .font(DeliTypography.display(size: 30, weight: .regular, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.inkPrimary)
                        Text("2027")
                            .font(DeliTypography.display(size: 20, weight: .regular, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.inkTertiary)

                        HStack(spacing: 4) {
                            Button {
                                if monthIndex > 0 {
                                    monthIndex -= 1
                                    selectedDate = nil
                                }
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(monthIndex > 0 ? palette.inkSecondary : palette.inkTertiary.opacity(0.4))
                                    .frame(width: 28, height: 28)
                            }
                            .buttonStyle(.plain)
                            .disabled(monthIndex == 0)

                            Button {
                                if monthIndex < 11 {
                                    monthIndex += 1
                                    selectedDate = nil
                                }
                            } label: {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(monthIndex < 11 ? palette.inkSecondary : palette.inkTertiary.opacity(0.4))
                                    .frame(width: 28, height: 28)
                            }
                            .buttonStyle(.plain)
                            .disabled(monthIndex == 11)
                        }
                        .padding(.leading, 4)
                    }

                    if store.settings.islamicCalendarEnabled {
                        HStack(spacing: 6) {
                            Image(systemName: "moon.stars")
                                .font(.system(size: 10.5, weight: .medium))
                                .foregroundStyle(palette.accentStrong)
                            Text(DeliHijri.monthSpanLabel(
                                monthIndex: monthIndex,
                                method: store.settings.islamicMethod,
                                dayOffset: store.settings.islamicDayOffset
                            ))
                            .font(DeliTypography.body(size: 11.5, weight: .medium, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.inkSecondary)

                            if store.settings.islamicDayOffset != 0 {
                                let sign = store.settings.islamicDayOffset > 0 ? "+" : ""
                                Text("\(sign)\(store.settings.islamicDayOffset)d")
                                    .font(DeliTypography.body(size: 10, weight: .semibold, pairing: store.settings.fontPairing))
                                    .foregroundStyle(palette.accentStrong)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(palette.accentSoft, in: Capsule())
                            }
                        }
                    }
                }

                Spacer()

                HStack(spacing: 6) {
                    Button {
                        var next = store.settings
                        next.prayerTimesEnabled.toggle()
                        Task { await store.updateSettings(next) }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.system(size: 10, weight: .medium))
                            Text("Prayers")
                                .font(DeliTypography.body(size: 11.5, weight: .medium, pairing: store.settings.fontPairing))
                        }
                        .foregroundStyle(store.settings.prayerTimesEnabled ? palette.accentStrong : palette.inkSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(store.settings.prayerTimesEnabled ? palette.accentSoft : palette.surface, in: Capsule())
                        .overlay(
                            Capsule().stroke(
                                store.settings.prayerTimesEnabled ? palette.accentStrong : palette.softBorder,
                                lineWidth: 1
                            )
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        var next = store.settings
                        next.islamicCalendarEnabled.toggle()
                        Task { await store.updateSettings(next) }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "moon.stars")
                                .font(.system(size: 10, weight: .medium))
                            Text("Hijri")
                                .font(DeliTypography.body(size: 11.5, weight: .medium, pairing: store.settings.fontPairing))
                        }
                        .foregroundStyle(store.settings.islamicCalendarEnabled ? palette.accentStrong : palette.inkSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(store.settings.islamicCalendarEnabled ? palette.accentSoft : palette.surface, in: Capsule())
                        .overlay(
                            Capsule().stroke(
                                store.settings.islamicCalendarEnabled ? palette.accentStrong : palette.softBorder,
                                lineWidth: 1
                            )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            // Live Prayer Countdown & 5-Prayer Timetable Strip (Pure White #FFFFFF)
            if store.settings.prayerTimesEnabled {
                let countdown = DeliPrayerTimes.nextCountdown(from: Date(), settings: store.settings)
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        HStack(spacing: 6) {
                            Image(systemName: countdown.prayer.sfSymbol)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palette.accentStrong)
                            Text("Next: \(countdown.prayer.label) · \(countdown.prayer.formatted12h)")
                                .font(DeliTypography.body(size: 12.5, weight: .semibold, pairing: store.settings.fontPairing))
                                .foregroundStyle(palette.inkPrimary)
                        }

                        Spacer()

                        Text(countdown.targetDate, style: .timer)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(palette.accentStrong)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3.5)
                            .background(palette.accentSoft, in: Capsule())
                    }

                    HStack(spacing: 6) {
                        ForEach(countdown.scheduleToday.obligatorySlots) { slot in
                            let isNext = !countdown.isTomorrow && slot.id == countdown.prayer.id
                            VStack(spacing: 2) {
                                Text(slot.label)
                                    .font(DeliTypography.body(size: 9.5, weight: isNext ? .semibold : .medium, pairing: store.settings.fontPairing))
                                    .foregroundStyle(isNext ? palette.accentStrong : palette.inkTertiary)
                                Text(slot.formatted12h)
                                    .font(DeliTypography.body(size: 10.5, weight: isNext ? .semibold : .regular, pairing: store.settings.fontPairing))
                                    .monospacedDigit()
                                    .foregroundStyle(isNext ? palette.accentStrong : palette.inkPrimary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(
                                isNext ? palette.accentSoft : Color.white,
                                in: RoundedRectangle(cornerRadius: 9, style: .continuous)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .stroke(isNext ? palette.accentStrong : palette.hairline, lineWidth: 1)
                            )
                        }
                    }

                    let qibla = DeliPrayerTimes.qiblaBearing(
                        latitude: store.settings.prayerLatitude,
                        longitude: store.settings.prayerLongitude
                    )
                    HStack(spacing: 6) {
                        Image(systemName: "location")
                            .font(.system(size: 9.5, weight: .medium))
                            .foregroundStyle(palette.accentStrong)
                        Text(store.settings.prayerLocationName)
                            .font(DeliTypography.body(size: 10.5, weight: .medium, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.inkSecondary)
                        Text("· Qibla \(String(format: "%.1f", qibla.bearingDeg))° \(qibla.cardinal)")
                            .font(DeliTypography.body(size: 10.5, weight: .semibold, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.accentStrong)
                        Spacer()
                        if store.settings.prayerNotifyBefore15 || store.settings.prayerNotifyOnTime {
                            HStack(spacing: 3) {
                                Image(systemName: "bell")
                                    .font(.system(size: 9, weight: .medium))
                                Text(
                                    store.settings.prayerNotifyBefore15 && store.settings.prayerNotifyOnTime
                                        ? "15m + On-time"
                                        : (store.settings.prayerNotifyBefore15 ? "15m before" : "On-time")
                                )
                                .font(DeliTypography.body(size: 10, weight: .regular, pairing: store.settings.fontPairing))
                            }
                            .foregroundStyle(palette.inkTertiary)
                        }
                    }
                }
                .padding(12)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(palette.softBorder, lineWidth: 1)
                )
            }

            // Month Calendar Card (Hairline borders only)
            VStack(spacing: 0) {
                // Weekday Header Row + Reflection Gutter
                HStack(spacing: 0) {
                    ForEach(weekdays, id: \.self) { label in
                        Text(label.uppercased())
                            .font(DeliTypography.body(size: 10, weight: .medium, pairing: store.settings.fontPairing))
                            .tracking(0.8)
                            .foregroundStyle(palette.inkTertiary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, 8)
                            .padding(.vertical, 9)
                    }
                    Image(systemName: "book")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(palette.inkTertiary)
                        .frame(width: 32)
                }
                .overlay(alignment: .bottom) {
                    Rectangle().fill(palette.hairline).frame(height: 1)
                }

                // Stacked Week Rows — each expands its own DayDrawer inline right below!
                ForEach(Array(weekRows.enumerated()), id: \.element.id) { idx, row in
                    weekRowSection(row: row, isLast: idx == weekRows.count - 1)
                }
            }
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(palette.hairline, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    @ViewBuilder
    private func weekRowSection(row: MonthWeekRow, isLast: Bool) -> some View {
        let bands = DeliDates.layoutMultiDayBands(weekDays: row.week.days, events: store.events)
        let visibleBands = bands.filter { $0.lane < 2 }
        let bandCount = Set(visibleBands.map(\.lane)).count
        let isWeekExpanded = selectedDate.map { sel in row.days.contains { $0.key == sel } } ?? false
        let reflectionDone = store.reflections[row.week.weekId]?.isCompleted == true

        VStack(spacing: 0) {
            HStack(spacing: 0) {
                // 7-Day Grid + Multi-Day Spanning Bands Overlay
                ZStack(alignment: .topLeading) {
                    HStack(spacing: 0) {
                        ForEach(row.days) { day in
                            dayCellView(day: day, bandReserveLanes: bandCount)
                        }
                    }

                    if !visibleBands.isEmpty {
                        GeometryReader { geo in
                            let colWidth = geo.size.width / 7.0
                            ForEach(visibleBands) { band in
                                let catColor = palette.categoryColor(band.event.category)
                                let x = CGFloat(band.startCol) * colWidth + (band.continuesLeft ? 0 : 4)
                                let w = CGFloat(band.span) * colWidth
                                    - (band.continuesLeft ? 0 : 4)
                                    - (band.continuesRight ? 0 : 4)
                                let y = 32 + CGFloat(band.lane) * 20

                                Button {
                                    withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                                        selectedDate = row.week.days[band.startCol]
                                    }
                                } label: {
                                    HStack(spacing: 3) {
                                        if !band.continuesLeft, let symbol = band.event.icon.sfSymbol {
                                            Image(systemName: symbol)
                                                .font(.system(size: 8.5, weight: .medium))
                                        }
                                        Text(band.event.title)
                                            .font(DeliTypography.body(size: 10, weight: .medium, pairing: store.settings.fontPairing))
                                            .lineLimit(1)
                                    }
                                    .foregroundStyle(catColor)
                                    .padding(.horizontal, 6)
                                    .frame(width: max(w, 16), height: 18, alignment: .leading)
                                    .background(
                                        palette.categoryBackground(band.event.category),
                                        in: RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    )
                                }
                                .buttonStyle(.plain)
                                .offset(x: x, y: y)
                            }
                        }
                        .allowsHitTesting(true)
                    }
                }

                // End-of-Row Weekly Reflection Gutter
                Button {
                    onOpenReflection(row.week.weekId)
                } label: {
                    VStack(spacing: 3) {
                        if reflectionDone {
                            Image(systemName: "checkmark")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundStyle(palette.accentInk)
                                .frame(width: 17, height: 17)
                                .background(palette.accent, in: Circle())
                        } else {
                            Circle()
                                .stroke(palette.inkTertiary.opacity(0.45), lineWidth: 1.3)
                                .frame(width: 10, height: 10)
                        }
                        Text("W\(row.week.weekNumber)")
                            .font(DeliTypography.body(size: 8.5, weight: .medium, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.inkTertiary)
                    }
                    .frame(width: 32)
                    .frame(maxHeight: .infinity)
                }
                .buttonStyle(.plain)
                .overlay(alignment: .leading) {
                    Rectangle().fill(palette.hairline).frame(width: 1)
                }
            }

            // Inline Expanding Day Drawer Directly Beneath Active Week Row
            if isWeekExpanded, let activeDate = selectedDate {
                DayDrawerView(
                    store: store,
                    palette: palette,
                    dateKey: activeDate,
                    week: row.week,
                    onAddEvent: { onAddEvent(activeDate) },
                    onEditEvent: onEditEvent,
                    onOpenReflection: { onOpenReflection(row.week.weekId) },
                    onClose: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.88)) {
                            selectedDate = nil
                        }
                    }
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            if !isLast {
                Rectangle().fill(palette.hairline).frame(height: 1)
            }
        }
    }

    @ViewBuilder
    private func dayCellView(day: MonthDayCell, bandReserveLanes: Int) -> some View {
        let isSelected = selectedDate == day.key
        let isToday = day.key == todayKey
        let singleEvents = DeliDates.events(on: day.key, from: store.events).filter { !$0.isMultiDay }
        let note = store.notes[day.key]
        let hijri = store.settings.islamicCalendarEnabled
            ? DeliHijri.hijriDate(for: day.key, method: store.settings.islamicMethod, dayOffset: store.settings.islamicDayOffset)
            : nil
        let primaryObs = store.settings.islamicCalendarEnabled
            ? DeliHijri.observances(for: day.key, settings: store.settings).first
            : nil

        Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                selectedDate = (selectedDate == day.key) ? nil : day.key
            }
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 2) {
                    dayNumberBadge(day: day, isToday: isToday)
                    Spacer(minLength: 1)
                    if let hijri {
                        Text("\(hijri.day)")
                            .font(DeliTypography.body(size: 9, weight: hijri.day == 1 ? .semibold : .regular, pairing: store.settings.fontPairing))
                            .foregroundStyle(hijri.day == 1 ? palette.accentStrong : palette.inkTertiary)
                            .opacity(day.inCurrentMonth ? 0.92 : 0.45)
                            .lineLimit(1)
                    }
                    if let note, note.hasContent {
                        Circle()
                            .fill(note.mood.map { palette.moodColor($0) } ?? palette.accent)
                            .frame(width: 5.5, height: 5.5)
                    }
                }

                if bandReserveLanes > 0 {
                    Spacer().frame(height: CGFloat(bandReserveLanes) * 20 + 2)
                }

                VStack(alignment: .leading, spacing: 3) {
                    if let obs = primaryObs {
                        HStack(spacing: 3) {
                            if let sym = obs.icon.sfSymbol {
                                Image(systemName: sym)
                                    .font(.system(size: 8.5, weight: .medium))
                            }
                            Text(obs.shortTitle)
                                .font(DeliTypography.body(size: 9.5, weight: .medium, pairing: store.settings.fontPairing))
                                .lineLimit(1)
                        }
                        .foregroundStyle(obs.kind == .major ? palette.accentStrong : palette.inkSecondary)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            obs.kind == .major ? palette.accentSoft : palette.surface,
                            in: RoundedRectangle(cornerRadius: 4, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .stroke(palette.hairline, lineWidth: 0.8)
                        )
                    }

                    ForEach(singleEvents.prefix(primaryObs == nil ? 2 : 1)) { ev in
                        let catColor = palette.categoryColor(ev.category)
                        HStack(spacing: 3) {
                            Circle()
                                .fill(catColor)
                                .frame(width: 4.5, height: 4.5)
                            Text(ev.title)
                                .font(DeliTypography.body(size: 10, weight: .medium, pairing: store.settings.fontPairing))
                                .lineLimit(1)
                        }
                        .foregroundStyle(catColor)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(palette.categoryBackground(ev.category), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                    }
                }

                Spacer(minLength: 4)
            }
            .padding(.horizontal, 5)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 88, alignment: .topLeading)
            .background(isSelected ? palette.subtle : Color.clear)
            .overlay(alignment: .bottom) {
                if isSelected {
                    Capsule()
                        .fill(palette.accent)
                        .frame(height: 2)
                        .padding(.horizontal, 6)
                }
            }
            .overlay(alignment: .trailing) {
                Rectangle().fill(palette.hairline).frame(width: 1)
            }
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            TapGesture(count: 2).onEnded {
                onAddEvent(day.key)
            }
        )
    }

    @ViewBuilder
    private func dayNumberBadge(day: MonthDayCell, isToday: Bool) -> some View {
        let num = Text("\(day.dayNumber)")
            .font(DeliTypography.body(size: 12, weight: isToday ? .semibold : .medium, pairing: store.settings.fontPairing))

        if isToday {
            switch store.settings.todayMarker {
            case .filled:
                num
                    .foregroundStyle(palette.accentInk)
                    .frame(width: 24, height: 24)
                    .background(palette.accent, in: Circle())
            case .outline:
                num
                    .foregroundStyle(palette.accent)
                    .frame(width: 24, height: 24)
                    .overlay(Circle().stroke(palette.accent, lineWidth: 1.5))
            case .underline:
                VStack(spacing: 1.5) {
                    num.foregroundStyle(palette.inkPrimary)
                    Capsule()
                        .fill(palette.accent)
                        .frame(width: 14, height: 2)
                }
                .frame(height: 24)
            }
        } else {
            num
                .foregroundStyle(day.inCurrentMonth ? palette.inkPrimary : palette.inkTertiary.opacity(0.45))
                .frame(width: 24, height: 24, alignment: .center)
        }
    }
}
