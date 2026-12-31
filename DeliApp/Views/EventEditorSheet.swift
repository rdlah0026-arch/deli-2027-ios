import SwiftUI

struct EventEditorSheet: View {
    @Bindable var store: PlannerStore
    let palette: DeliPalette
    let initialDate: String
    let editingEvent: CalendarEvent?
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var startDate: Date = Date()
    @State private var endDate: Date = Date()
    @State private var allDay: Bool = false
    @State private var startTime: String = "09:00"
    @State private var endTime: String = "10:00"
    @State private var category: DeliCategory = .sage
    @State private var icon: DeliEventIcon = .none
    @State private var note: String = ""
    @State private var recurrence: DeliRecurrenceRule = .none
    @State private var recurrenceUntil: Date = DeliDates.utcDate(from: "2027-12-31")

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if editingEvent == nil {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("TEMPLATES")
                                .font(DeliTypography.body(size: 10.5, weight: .semibold, pairing: store.settings.fontPairing))
                                .foregroundStyle(palette.inkTertiary)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 6) {
                                    ForEach(store.templates) { tpl in
                                        Button {
                                            title = tpl.title
                                            allDay = tpl.allDay
                                            if let s = tpl.startTime { startTime = s }
                                            if let e = tpl.endTime { endTime = e }
                                            category = tpl.category
                                            icon = tpl.icon
                                        } label: {
                                            HStack(spacing: 5) {
                                                if let sym = tpl.icon.sfSymbol {
                                                    Image(systemName: sym)
                                                        .font(.system(size: 10, weight: .medium))
                                                        .foregroundStyle(palette.categoryColor(tpl.category))
                                                }
                                                Text(tpl.name)
                                                    .font(DeliTypography.body(size: 12, weight: .medium, pairing: store.settings.fontPairing))
                                                    .foregroundStyle(palette.inkSecondary)
                                            }
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(palette.subtle, in: Capsule())
                                            .overlay(Capsule().stroke(palette.hairline, lineWidth: 1))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("MUSLIM PRACTICES")
                                .font(DeliTypography.body(size: 10.5, weight: .semibold, pairing: store.settings.fontPairing))
                                .foregroundStyle(palette.inkTertiary)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 6) {
                                    ForEach(EventTemplate.muslimPractices) { tpl in
                                        Button {
                                            title = tpl.title
                                            allDay = tpl.allDay
                                            if let s = tpl.startTime { startTime = s }
                                            if let e = tpl.endTime { endTime = e }
                                            category = tpl.category
                                            icon = tpl.icon
                                            if tpl.id == "islamic-tpl-jumuah" { recurrence = .weekly }
                                            if tpl.id == "islamic-tpl-fast" { recurrence = .mon_thu }
                                        } label: {
                                            HStack(spacing: 5) {
                                                if let sym = tpl.icon.sfSymbol {
                                                    Image(systemName: sym)
                                                        .font(.system(size: 10, weight: .medium))
                                                        .foregroundStyle(palette.categoryColor(tpl.category))
                                                }
                                                Text(tpl.name)
                                                    .font(DeliTypography.body(size: 12, weight: .medium, pairing: store.settings.fontPairing))
                                                    .foregroundStyle(palette.inkSecondary)
                                            }
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(palette.subtle, in: Capsule())
                                            .overlay(Capsule().stroke(palette.hairline, lineWidth: 1))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }

                    TextField("Event title…", text: $title)
                        .textFieldStyle(.plain)
                        .font(DeliTypography.display(size: 17, weight: .medium, pairing: store.settings.fontPairing))
                        .padding(12)
                        .background(palette.subtle, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                    HStack(spacing: 12) {
                        DatePicker("Starts", selection: $startDate, displayedComponents: .date)
                        DatePicker("Ends", selection: $endDate, in: startDate..., displayedComponents: .date)
                    }
                    .font(DeliTypography.body(size: 12, pairing: store.settings.fontPairing))

                    Toggle("All-day event", isOn: $allDay)
                        .font(DeliTypography.body(size: 13, pairing: store.settings.fontPairing))
                        .tint(palette.accent)

                    if !allDay {
                        HStack(spacing: 12) {
                            TextField("09:00", text: $startTime)
                                .textFieldStyle(.plain)
                                .padding(10)
                                .background(palette.subtle, in: RoundedRectangle(cornerRadius: 10))
                            Text("to")
                                .foregroundStyle(palette.inkTertiary)
                            TextField("10:00", text: $endTime)
                                .textFieldStyle(.plain)
                                .padding(10)
                                .background(palette.subtle, in: RoundedRectangle(cornerRadius: 10))
                        }
                        .font(DeliTypography.body(size: 13, pairing: store.settings.fontPairing))
                    }

                    // Recurring Event Picker
                    HStack {
                        Label("Repeat", systemImage: "repeat")
                            .font(DeliTypography.body(size: 13, pairing: store.settings.fontPairing))
                        Spacer()
                        Picker("Repeat", selection: $recurrence) {
                            ForEach(DeliRecurrenceRule.allCases) { rule in
                                Text(rule.label).tag(rule)
                            }
                        }
                        .tint(palette.accentStrong)
                    }

                    if recurrence != .none {
                        DatePicker("Repeat Until", selection: $recurrenceUntil, in: startDate..., displayedComponents: .date)
                            .font(DeliTypography.body(size: 12, pairing: store.settings.fontPairing))
                    }

                    // Color Category
                    VStack(alignment: .leading, spacing: 8) {
                        Text("CATEGORY")
                            .font(DeliTypography.body(size: 10.5, weight: .semibold, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.inkTertiary)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 95), spacing: 8)], spacing: 8) {
                            ForEach(DeliCategory.allCases) { cat in
                                let active = category == cat
                                let c = palette.categoryColor(cat)
                                Button { category = cat } label: {
                                    HStack(spacing: 6) {
                                        Circle().fill(c).frame(width: 8, height: 8)
                                        Text(cat.label)
                                            .font(DeliTypography.body(size: 12, weight: .medium, pairing: store.settings.fontPairing))
                                    }
                                    .foregroundStyle(active ? c : palette.inkSecondary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(active ? palette.categoryBackground(cat) : palette.subtle, in: Capsule())
                                    .overlay(Capsule().stroke(active ? c : Color.clear, lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Icon Picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ICON (OPTIONAL)")
                            .font(DeliTypography.body(size: 10.5, weight: .semibold, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.inkTertiary)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 34), spacing: 6)], spacing: 6) {
                            ForEach(DeliEventIcon.allCases) { ic in
                                let active = icon == ic
                                Button { icon = ic } label: {
                                    Group {
                                        if let sym = ic.sfSymbol {
                                            Image(systemName: sym).font(.system(size: 13))
                                        } else {
                                            Text("—").font(.caption)
                                        }
                                    }
                                    .foregroundStyle(active ? palette.accent : palette.inkSecondary)
                                    .frame(width: 34, height: 34)
                                    .background(active ? palette.accentSoft : palette.subtle, in: RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    TextField("Location or short note (optional)…", text: $note)
                        .textFieldStyle(.plain)
                        .font(DeliTypography.body(size: 13, pairing: store.settings.fontPairing))
                        .padding(10)
                        .background(palette.subtle, in: RoundedRectangle(cornerRadius: 10))
                }
                .padding(20)
            }
            .background(palette.surface)
            .navigationTitle(editingEvent == nil ? "New Event" : "Edit Event")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(editingEvent == nil ? "Add" : "Save") {
                        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        let sKey = DeliDates.key(from: startDate)
                        let eKey = max(sKey, DeliDates.key(from: endDate))
                        let untilKey = recurrence == .none ? nil : max(sKey, DeliDates.key(from: recurrenceUntil))
                        let event = CalendarEvent(
                            id: editingEvent?.id ?? "ev-\(UUID().uuidString.prefix(10).lowercased())",
                            title: trimmed,
                            startDate: sKey,
                            endDate: eKey,
                            allDay: allDay,
                            startTime: allDay ? nil : startTime,
                            endTime: allDay ? nil : endTime,
                            category: category,
                            icon: icon,
                            note: note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : note,
                            recurrence: recurrence,
                            recurrenceUntil: untilKey,
                            externalUid: editingEvent?.externalUid,
                            sourcePlatform: editingEvent?.sourcePlatform,
                            createdAt: editingEvent?.createdAt ?? ISO8601DateFormatter().string(from: Date())
                        )
                        Task {
                            await store.saveEvent(event)
                            dismiss()
                        }
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onAppear {
            if let ev = editingEvent {
                title = ev.title
                startDate = DeliDates.utcDate(from: ev.startDate)
                endDate = DeliDates.utcDate(from: ev.endDate)
                allDay = ev.allDay
                startTime = ev.startTime ?? "09:00"
                endTime = ev.endTime ?? "10:00"
                category = ev.category
                icon = ev.icon
                note = ev.note ?? ""
                recurrence = ev.recurrence
                if let u = ev.recurrenceUntil {
                    recurrenceUntil = DeliDates.utcDate(from: u)
                }
            } else {
                startDate = DeliDates.utcDate(from: initialDate)
                endDate = DeliDates.utcDate(from: initialDate)
            }
        }
    }
}
