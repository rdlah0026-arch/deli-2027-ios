import SwiftUI

struct WeeklyReflectionView: View {
    @Bindable var store: PlannerStore
    let palette: DeliPalette
    @Binding var weekId: String
    let onJumpToDate: (String) -> Void

    @State private var showContext: Bool = true
    @State private var draft: WeeklyReflection = WeeklyReflection.empty(for: "2027-W01")
    @State private var saveTask: Task<Void, Never>? = nil

    private var weeks: [WeekDescriptor] {
        DeliDates.all2027Weeks(weekStart: store.settings.weekStart)
    }
    private var currentIndex: Int {
        weeks.firstIndex { $0.weekId == weekId } ?? 0
    }
    private var currentWeek: WeekDescriptor { weeks[currentIndex] }

    private let ratingLabels = [1: "Heavy", 2: "Uneven", 3: "Steady", 4: "Good", 5: "Radiant"]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Week \(currentWeek.weekNumber)")
                        .font(DeliTypography.display(size: 30, weight: .regular, pairing: store.settings.fontPairing))
                        .foregroundStyle(palette.inkPrimary)
                    Text(currentWeek.label)
                        .font(DeliTypography.body(size: 13, pairing: store.settings.fontPairing))
                        .foregroundStyle(palette.inkSecondary)
                }

                Spacer()

                HStack(spacing: 8) {
                    Button {
                        if currentIndex > 0 { weekId = weeks[currentIndex - 1].weekId }
                    } label: {
                        Image(systemName: "chevron.left")
                            .frame(width: 28, height: 28)
                            .background(palette.subtle, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(currentIndex == 0)

                    Button {
                        if currentIndex < weeks.count - 1 { weekId = weeks[currentIndex + 1].weekId }
                    } label: {
                        Image(systemName: "chevron.right")
                            .frame(width: 28, height: 28)
                            .background(palette.subtle, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(currentIndex == weeks.count - 1)

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { showContext.toggle() }
                    } label: {
                        Label(showContext ? "Hide Context" : "Week Context", systemImage: "sidebar.right")
                            .font(DeliTypography.body(size: 11.5, weight: .medium, pairing: store.settings.fontPairing))
                            .foregroundStyle(showContext ? palette.accent : palette.inkSecondary)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(showContext ? palette.accentSoft : palette.subtle, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 20) {
                    writingCanvas.frame(maxWidth: .infinity)
                    if showContext {
                        weekContextSidebar.frame(width: 300)
                    }
                }
                VStack(alignment: .leading, spacing: 18) {
                    writingCanvas
                    if showContext {
                        weekContextSidebar
                    }
                }
            }
        }
        .onAppear { loadDraft() }
        .onChange(of: weekId) { _, _ in loadDraft() }
    }

    private func loadDraft() {
        saveTask?.cancel()
        saveTask = nil
        draft = store.reflections[weekId] ?? WeeklyReflection.empty(for: weekId)
    }

    private func scheduleAutosave() {
        saveTask?.cancel()
        let snap = draft
        saveTask = Task {
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled else { return }
            await store.saveReflection(snap)
            await MainActor.run { saveTask = nil }
        }
    }

    private var writingCanvas: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Weekly Rating 1-5
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("WEEKLY RHYTHM")
                        .font(DeliTypography.body(size: 10.5, weight: .semibold, pairing: store.settings.fontPairing))
                        .foregroundStyle(palette.inkTertiary)
                    Text(draft.rating.map { "\($0) / 5 — \(ratingLabels[$0] ?? "")" } ?? "How did this week feel overall?")
                        .font(DeliTypography.body(size: 12, pairing: store.settings.fontPairing))
                        .foregroundStyle(palette.inkSecondary)
                }
                Spacer()
                HStack(spacing: 6) {
                    ForEach(1...5, id: \.self) { n in
                        let active = draft.rating == n
                        Button {
                            draft.rating = active ? nil : n
                            Task { await store.saveReflection(draft) }
                        } label: {
                            Text("\(n)")
                                .font(DeliTypography.body(size: 12, weight: .semibold, pairing: store.settings.fontPairing))
                                .foregroundStyle(active ? palette.accentInk : palette.inkSecondary)
                                .frame(width: 32, height: 32)
                                .background(active ? palette.accent : palette.subtle, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Divider().overlay(palette.hairline)

            promptEditor(
                title: "Wins & Highlights",
                text: Binding(
                    get: { draft.wins },
                    set: { draft.wins = String($0.prefix(10000)); scheduleAutosave() }
                )
            )
            promptEditor(
                title: "What Drained Me / Lessons Learned",
                text: Binding(
                    get: { draft.drained },
                    set: { draft.drained = String($0.prefix(10000)); scheduleAutosave() }
                )
            )
            promptEditor(
                title: "Focus for Next Week",
                text: Binding(
                    get: { draft.nextFocus },
                    set: { draft.nextFocus = String($0.prefix(10000)); scheduleAutosave() }
                )
            )
        }
        .padding(20)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(palette.hairline, lineWidth: 1)
        )
    }

    private func promptEditor(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(DeliTypography.display(size: 15, weight: .medium, pairing: store.settings.fontPairing))
                .foregroundStyle(palette.inkPrimary)
            TextEditor(text: text)
                .scrollContentBackground(.hidden)
                .font(DeliTypography.body(size: 13, pairing: store.settings.fontPairing))
                .foregroundStyle(palette.inkPrimary)
                .frame(minHeight: 86)
                .padding(10)
                .background(palette.subtle, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var weekContextSidebar: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This Week in Context")
                .font(DeliTypography.display(size: 14, weight: .medium, pairing: store.settings.fontPairing))
                .foregroundStyle(palette.inkPrimary)

            ForEach(currentWeek.days, id: \.self) { dayKey in
                let evs = DeliDates.events(on: dayKey, from: store.events)
                let note = store.notes[dayKey]
                if !evs.isEmpty || (note?.hasContent == true) {
                    VStack(alignment: .leading, spacing: 6) {
                        Button { onJumpToDate(dayKey) } label: {
                            HStack {
                                Text("\(DeliDates.formatWeekdayShort(dayKey)), \(DeliDates.formatShortDate(dayKey))")
                                    .font(DeliTypography.body(size: 12, weight: .semibold, pairing: store.settings.fontPairing))
                                    .foregroundStyle(palette.inkPrimary)
                                Spacer()
                                if let mood = note?.mood {
                                    Text(mood.label)
                                        .font(DeliTypography.body(size: 10, pairing: store.settings.fontPairing))
                                        .foregroundStyle(palette.inkSecondary)
                                }
                            }
                        }
                        .buttonStyle(.plain)

                        ForEach(evs) { ev in
                            HStack(spacing: 6) {
                                Circle().fill(palette.categoryColor(ev.category)).frame(width: 5, height: 5)
                                Text(ev.title)
                                    .font(DeliTypography.body(size: 11.5, pairing: store.settings.fontPairing))
                                    .foregroundStyle(palette.inkSecondary)
                                    .lineLimit(1)
                            }
                        }

                        if let content = note?.content.trimmingCharacters(in: .whitespacesAndNewlines), !content.isEmpty {
                            Text(content)
                                .font(DeliTypography.body(size: 11.5, pairing: store.settings.fontPairing))
                                .foregroundStyle(palette.inkSecondary)
                                .lineLimit(3)
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(palette.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
        .padding(16)
        .background(palette.subtle, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(palette.hairline, lineWidth: 1)
        )
    }
}
