import SwiftUI

enum DeliTab: String, CaseIterable, Identifiable {
    case month = "Month"
    case year = "Year"
    case reflect = "Reflect"
    var id: String { rawValue }
}

struct ContentView: View {
    @Bindable var store: PlannerStore
    @Binding var deepLinkDate: String?
    @Environment(\.colorScheme) private var colorScheme

    @State private var activeTab: DeliTab = .month
    @State private var monthIndex: Int = 0 // January 2027
    @State private var selectedDate: String? = nil
    @State private var activeWeekId: String = "2027-W01"
    @State private var showSettings: Bool = false
    @State private var editorTargetDate: String? = nil
    @State private var editingEvent: CalendarEvent? = nil

    private var palette: DeliPalette {
        DeliPalette.resolved(for: colorScheme, accent: store.settings.accent)
    }

    var body: some View {
        ZStack {
            palette.canvas.ignoresSafeArea()

            VStack(spacing: 0) {
                topNavigationBar

                Divider().overlay(palette.hairline)

                if let banner = store.errorBanner {
                    HStack(spacing: 8) {
                        Text(banner)
                            .font(DeliTypography.body(size: 12, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.inkPrimary)
                        Spacer()
                        Button("Dismiss") { store.errorBanner = nil }
                            .font(DeliTypography.body(size: 11, weight: .medium, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.accent)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(palette.subtle)
                }

                ScrollView {
                    Group {
                        switch activeTab {
                        case .month:
                            MonthView(
                                store: store,
                                palette: palette,
                                monthIndex: $monthIndex,
                                selectedDate: $selectedDate,
                                onAddEvent: { dateKey in
                                    editingEvent = nil
                                    editorTargetDate = dateKey
                                },
                                onEditEvent: { ev in
                                    editingEvent = ev
                                    editorTargetDate = ev.startDate
                                },
                                onOpenReflection: { weekId in
                                    activeWeekId = weekId
                                    activeTab = .reflect
                                }
                            )
                        case .year:
                            YearPosterView(
                                store: store,
                                palette: palette,
                                onJumpToDate: { mIdx, dateKey in
                                    monthIndex = mIdx
                                    selectedDate = dateKey
                                    activeTab = .month
                                }
                            )
                        case .reflect:
                            WeeklyReflectionView(
                                store: store,
                                palette: palette,
                                weekId: $activeWeekId,
                                onJumpToDate: { dateKey in
                                    let p = DeliDates.parseDateKey(dateKey)
                                    monthIndex = p.year == 2027 ? p.monthIndex : 0
                                    selectedDate = dateKey
                                    activeTab = .month
                                }
                            )
                        }
                    }
                    .frame(maxWidth: 960)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 20)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .onChange(of: deepLinkDate) { _, newValue in
            guard let key = newValue else { return }
            let p = DeliDates.parseDateKey(key)
            if p.year == 2027 {
                monthIndex = p.monthIndex
                selectedDate = key
                activeTab = .month
            }
            deepLinkDate = nil
        }
        .sheet(isPresented: $showSettings) {
            SettingsSheet(store: store, palette: palette)
        }
        .sheet(isPresented: Binding(
            get: { editorTargetDate != nil },
            set: { if !$0 { editorTargetDate = nil; editingEvent = nil } }
        )) {
            EventEditorSheet(
                store: store,
                palette: palette,
                initialDate: editorTargetDate ?? DeliDates.effectiveTodayKey(),
                editingEvent: editingEvent
            )
        }
    }

    private var topNavigationBar: some View {
        HStack(spacing: 10) {
            Button {
                activeTab = .month
                monthIndex = 0
                selectedDate = nil
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text("deli")
                        .font(DeliTypography.display(size: 20, weight: .semibold, pairing: store.settings.fontPairing))
                        .foregroundStyle(Color(hex: 0x6B2138))
                    Text("2027")
                        .font(DeliTypography.body(size: 11, weight: .medium, pairing: store.settings.fontPairing))
                        .tracking(1.4)
                        .foregroundStyle(palette.inkTertiary)
                }
            }
            .buttonStyle(.plain)

            Spacer()

            // Segmented View Switcher (Pure white track + brand active pill)
            HStack(spacing: 2) {
                ForEach(DeliTab.allCases) { tab in
                    let active = activeTab == tab
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            activeTab = tab
                        }
                    } label: {
                        Text(tab.rawValue)
                            .font(DeliTypography.body(size: 12, weight: .medium, pairing: store.settings.fontPairing))
                            .foregroundStyle(active ? palette.accentInk : palette.inkSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(active ? palette.accent : Color.clear, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(3)
            .background(Color.white, in: Capsule())
            .overlay(Capsule().stroke(palette.softBorder, lineWidth: 1))

            Spacer()

            HStack(spacing: 8) {
                Button {
                    editingEvent = nil
                    editorTargetDate = selectedDate ?? DeliDates.toDateKey(year: 2027, monthIndex: monthIndex, day: 1)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(palette.accentInk)
                        .frame(width: 28, height: 28)
                        .background(palette.accent, in: Circle())
                }
                .buttonStyle(.plain)
                .help("Add Event")

                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(palette.inkSecondary)
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
                .help("Settings")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.white)
    }
}
