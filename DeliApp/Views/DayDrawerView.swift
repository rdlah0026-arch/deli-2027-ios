import SwiftUI

struct DayDrawerView: View {
    @Bindable var store: PlannerStore
    let palette: DeliPalette
    let dateKey: String
    let week: WeekDescriptor
    let onAddEvent: () -> Void
    let onEditEvent: (CalendarEvent) -> Void
    let onOpenReflection: () -> Void
    let onClose: () -> Void

    @State private var draftNote: DailyNote = DailyNote.empty(for: "2027-01-01")
    @State private var saveTask: Task<Void, Never>? = nil

    private var dayEvents: [CalendarEvent] {
        DeliDates.events(on: dateKey, from: store.events)
    }

    private var hijri: HijriDate? {
        guard store.settings.islamicCalendarEnabled else { return nil }
        return DeliHijri.hijriDate(
            for: dateKey,
            method: store.settings.islamicMethod,
            dayOffset: store.settings.islamicDayOffset
        )
    }

    private var observances: [IslamicObservance] {
        DeliHijri.observances(for: dateKey, settings: store.settings)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Drawer Header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(DeliDates.formatLongDate(dateKey))
                        .font(DeliTypography.display(size: 18, weight: .medium, pairing: store.settings.fontPairing))
                        .foregroundStyle(palette.inkPrimary)

                    HStack(spacing: 6) {
                        if let hijri {
                            HStack(spacing: 4) {
                                Image(systemName: "moon.stars")
                                    .font(.system(size: 9.5, weight: .medium))
                                Text(hijri.fullFormatted)
                            }
                            .font(DeliTypography.body(size: 11, weight: .medium, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.accentStrong)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(palette.accentSoft, in: Capsule())
                        }

                        Button(action: onOpenReflection) {
                            HStack(spacing: 4) {
                                Text("Week \(week.weekNumber) Reflection")
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 9, weight: .semibold))
                            }
                            .font(DeliTypography.body(size: 11, weight: .medium, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.accent)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(palette.accentSoft, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }

                Spacer()

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(palette.inkTertiary)
                        .frame(width: 28, height: 28)
                        .background(palette.muted.opacity(0.6), in: Circle())
                }
                .buttonStyle(.plain)
            }

            // Responsive Adaptive Columns (Side-by-side on iPad/Mac, stacked on iPhone)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 20) {
                    scheduleColumn.frame(maxWidth: .infinity)
                    dailyNoteColumn.frame(maxWidth: .infinity)
                }
                VStack(alignment: .leading, spacing: 18) {
                    scheduleColumn
                    dailyNoteColumn
                }
            }
        }
        .padding(18)
        .background(palette.subtle)
        .overlay(alignment: .top) { Rectangle().fill(palette.hairline).frame(height: 1) }
        .onAppear { loadDraft() }
        .onChange(of: dateKey) { _, _ in loadDraft() }
        .onChange(of: store.notes[dateKey]) { _, updated in
            if let updated, saveTask == nil {
                draftNote = updated
            }
        }
    }

    private func loadDraft() {
        saveTask?.cancel()
        saveTask = nil
        draftNote = store.notes[dateKey] ?? DailyNote.empty(for: dateKey)
    }

    private func scheduleAutosave() {
        saveTask?.cancel()
        let snapshot = draftNote
        saveTask = Task {
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled else { return }
            await store.saveNote(snapshot)
            await MainActor.run { saveTask = nil }
        }
    }

    private var scheduleColumn: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !observances.isEmpty {
                VStack(spacing: 8) {
                    ForEach(observances) { obs in
                        let catColor = palette.categoryColor(obs.category)
                        let alreadyAdded = dayEvents.contains {
                            $0.title.localizedCaseInsensitiveContains(obs.shortTitle)
                                || $0.title.localizedCaseInsensitiveContains(obs.title)
                        }
                        HStack(alignment: .top, spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(palette.categoryBackground(obs.category))
                                    .frame(width: 26, height: 26)
                                if let sym = obs.icon.sfSymbol {
                                    Image(systemName: sym)
                                        .font(.system(size: 11.5, weight: .medium))
                                        .foregroundStyle(catColor)
                                } else {
                                    Circle().fill(catColor).frame(width: 6, height: 6)
                                }
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(obs.title)
                                    .font(DeliTypography.body(size: 12.5, weight: .semibold, pairing: store.settings.fontPairing))
                                    .foregroundStyle(palette.inkPrimary)
                                Text(obs.description)
                                    .font(DeliTypography.body(size: 11, pairing: store.settings.fontPairing))
                                    .foregroundStyle(palette.inkSecondary)
                            }

                            Spacer()

                            Button {
                                let ev = CalendarEvent(
                                    id: "ev-\(UUID().uuidString.prefix(10).lowercased())",
                                    title: obs.title,
                                    startDate: dateKey,
                                    endDate: dateKey,
                                    allDay: true,
                                    category: obs.category,
                                    icon: obs.icon,
                                    note: obs.description
                                )
                                Task { await store.saveEvent(ev) }
                            } label: {
                                Text(alreadyAdded ? "Added" : "+ Save")
                                    .font(DeliTypography.body(size: 10.5, weight: .medium, pairing: store.settings.fontPairing))
                                    .foregroundStyle(alreadyAdded ? palette.inkTertiary : palette.accentStrong)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 4)
                                    .background(palette.surface, in: Capsule())
                                    .overlay(Capsule().stroke(palette.hairline, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                            .disabled(alreadyAdded)
                        }
                        .padding(10)
                        .background(palette.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(obs.kind == .major ? palette.accentStrong.opacity(0.25) : palette.softBorder, lineWidth: 1)
                        )
                    }
                }
            }

            HStack {
                Text("SCHEDULE")
                    .font(DeliTypography.body(size: 10.5, weight: .semibold, pairing: store.settings.fontPairing))
                    .tracking(0.9)
                    .foregroundStyle(palette.inkTertiary)
                Spacer()
                Button(action: onAddEvent) {
                    Label("Add Event", systemImage: "plus")
                        .font(DeliTypography.body(size: 11.5, weight: .medium, pairing: store.settings.fontPairing))
                        .foregroundStyle(palette.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(palette.accentSoft, in: Capsule())
                }
                .buttonStyle(.plain)
            }

            if dayEvents.isEmpty {
                VStack(spacing: 4) {
                    Text("An open, unhurried day.")
                        .font(DeliTypography.body(size: 13, weight: .regular, pairing: store.settings.fontPairing))
                        .foregroundStyle(palette.inkSecondary)
                    Text("Add an event above or tap a quick template below.")
                        .font(DeliTypography.body(size: 11, weight: .regular, pairing: store.settings.fontPairing))
                        .foregroundStyle(palette.inkTertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 22)
                .background(palette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(palette.softBorder, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                )
            } else {
                VStack(spacing: 8) {
                    ForEach(dayEvents) { ev in
                        let catColor = palette.categoryColor(ev.category)
                        HStack(spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(palette.categoryBackground(ev.category))
                                    .frame(width: 28, height: 28)
                                if let symbol = ev.icon.sfSymbol {
                                    Image(systemName: symbol)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(catColor)
                                } else {
                                    Circle().fill(catColor).frame(width: 7, height: 7)
                                }
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(ev.title)
                                    .font(DeliTypography.body(size: 13, weight: .medium, pairing: store.settings.fontPairing))
                                    .foregroundStyle(palette.inkPrimary)
                                HStack(spacing: 6) {
                                    Text(
                                        ev.isMultiDay
                                            ? "\(DeliDates.formatShortDate(ev.startDate)) – \(DeliDates.formatShortDate(ev.endDate))"
                                            : (ev.allDay ? "All day" : "\(DeliDates.formatTime(ev.startTime)) – \(DeliDates.formatTime(ev.endTime))")
                                    )
                                    .foregroundStyle(palette.inkSecondary)
                                    Text("·").foregroundStyle(palette.inkTertiary)
                                    Text(ev.category.label).foregroundStyle(catColor)
                                }
                                .font(DeliTypography.body(size: 11, pairing: store.settings.fontPairing))
                            }

                            Spacer()

                            Button { onEditEvent(ev) } label: {
                                Image(systemName: "pencil")
                                    .font(.system(size: 12))
                                    .foregroundStyle(palette.inkTertiary)
                            }
                            .buttonStyle(.plain)

                            Button {
                                Task { await store.deleteEvent(id: ev.id) }
                            } label: {
                                Image(systemName: "trash")
                                    .font(.system(size: 12))
                                    .foregroundStyle(palette.inkTertiary)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(10)
                        .background(palette.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(palette.hairline, lineWidth: 1)
                        )
                    }
                }
            }

            // Quick Reusable Templates
            if !store.templates.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("QUICK TEMPLATES")
                        .font(DeliTypography.body(size: 10, weight: .semibold, pairing: store.settings.fontPairing))
                        .tracking(0.9)
                        .foregroundStyle(palette.inkTertiary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(store.templates) { tpl in
                                Button {
                                    Task { await store.applyTemplate(tpl, on: dateKey) }
                                } label: {
                                    HStack(spacing: 5) {
                                        if let symbol = tpl.icon.sfSymbol {
                                            Image(systemName: symbol)
                                                .font(.system(size: 10, weight: .medium))
                                                .foregroundStyle(palette.categoryColor(tpl.category))
                                        }
                                        Text(tpl.name)
                                            .font(DeliTypography.body(size: 11.5, weight: .medium, pairing: store.settings.fontPairing))
                                            .foregroundStyle(palette.inkSecondary)
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(palette.surface, in: Capsule())
                                    .overlay(Capsule().stroke(palette.hairline, lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }

            // Curated Muslim Practices Quick-Add Chips (icon-only, parallel with Quick Templates)
            if store.settings.islamicCalendarEnabled {
                VStack(alignment: .leading, spacing: 8) {
                    Text("MUSLIM PRACTICES")
                        .font(DeliTypography.body(size: 10, weight: .semibold, pairing: store.settings.fontPairing))
                        .tracking(0.9)
                        .foregroundStyle(palette.inkTertiary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(EventTemplate.muslimPractices) { tpl in
                                Button {
                                    Task { await store.applyTemplate(tpl, on: dateKey) }
                                } label: {
                                    HStack(spacing: 5) {
                                        if let symbol = tpl.icon.sfSymbol {
                                            Image(systemName: symbol)
                                                .font(.system(size: 10, weight: .medium))
                                                .foregroundStyle(palette.categoryColor(tpl.category))
                                        }
                                        Text(tpl.name)
                                            .font(DeliTypography.body(size: 11.5, weight: .medium, pairing: store.settings.fontPairing))
                                            .foregroundStyle(palette.inkSecondary)
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(palette.surface, in: Capsule())
                                    .overlay(Capsule().stroke(palette.hairline, lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
    }

    private var dailyNoteColumn: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Mood Row
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("MOOD & ENERGY")
                        .font(DeliTypography.body(size: 10.5, weight: .semibold, pairing: store.settings.fontPairing))
                        .tracking(0.9)
                        .foregroundStyle(palette.inkTertiary)
                    Spacer()
                    Text(store.currentUser == nil ? "Sign in to save" : (store.isSaving ? "Saving…" : "Auto-saved"))
                        .font(DeliTypography.body(size: 10.5, pairing: store.settings.fontPairing))
                        .foregroundStyle(palette.inkTertiary)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(DeliMood.allCases) { mood in
                            let active = draftNote.mood == mood
                            Button {
                                draftNote.mood = active ? nil : mood
                                Task { await store.saveNote(draftNote) }
                            } label: {
                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(palette.moodColor(mood))
                                        .frame(width: 7, height: 7)
                                    Text(mood.label)
                                        .font(DeliTypography.body(size: 11.5, weight: .medium, pairing: store.settings.fontPairing))
                                        .foregroundStyle(active ? palette.inkPrimary : palette.inkSecondary)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(active ? palette.accentSoft : palette.subtle, in: Capsule())
                                .overlay(
                                    Capsule().stroke(active ? palette.accent.opacity(0.45) : Color.clear, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            // Daily 3 Checklist
            VStack(alignment: .leading, spacing: 8) {
                Text("DAILY 3")
                    .font(DeliTypography.body(size: 10.5, weight: .semibold, pairing: store.settings.fontPairing))
                    .tracking(0.9)
                    .foregroundStyle(palette.inkTertiary)

                ForEach(0..<3, id: \.self) { idx in
                    if idx < draftNote.checklist.count {
                        HStack(spacing: 10) {
                            Button {
                                draftNote.checklist[idx].done.toggle()
                                scheduleAutosave()
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(draftNote.checklist[idx].done ? palette.accent : Color.clear)
                                        .overlay(
                                            Circle().stroke(
                                                draftNote.checklist[idx].done ? palette.accent : palette.softBorder,
                                                lineWidth: 1.5
                                            )
                                        )
                                        .frame(width: 18, height: 18)
                                    if draftNote.checklist[idx].done {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(palette.accentInk)
                                    }
                                }
                            }
                            .buttonStyle(.plain)

                            TextField(
                                idx == 0 ? "First quiet priority…" : (idx == 1 ? "Second intention…" : "Third intention…"),
                                text: Binding(
                                    get: { draftNote.checklist[idx].text },
                                    set: {
                                        draftNote.checklist[idx].text = String($0.prefix(200))
                                        scheduleAutosave()
                                    }
                                )
                            )
                            .textFieldStyle(.plain)
                            .font(DeliTypography.body(size: 13, pairing: store.settings.fontPairing))
                            .foregroundStyle(draftNote.checklist[idx].done ? palette.inkTertiary : palette.inkPrimary)
                            .strikethrough(draftNote.checklist[idx].done)
                        }
                    }
                }
            }

            Rectangle().fill(palette.hairline).frame(height: 1)

            // Markdown Daily Note
            VStack(alignment: .leading, spacing: 6) {
                Text("DAILY NOTE")
                    .font(DeliTypography.body(size: 10.5, weight: .semibold, pairing: store.settings.fontPairing))
                    .tracking(0.9)
                    .foregroundStyle(palette.inkTertiary)

                TextEditor(text: Binding(
                    get: { draftNote.content },
                    set: {
                        draftNote.content = String($0.prefix(10000))
                        scheduleAutosave()
                    }
                ))
                .scrollContentBackground(.hidden)
                .font(DeliTypography.body(size: 13, pairing: store.settings.fontPairing))
                .foregroundStyle(palette.inkPrimary)
                .frame(minHeight: 105)
                .padding(10)
                .background(palette.subtle, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .padding(16)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(palette.hairline, lineWidth: 1)
        )
    }
}
