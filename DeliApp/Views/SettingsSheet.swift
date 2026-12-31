import SwiftUI

struct SettingsSheet: View {
    @Bindable var store: PlannerStore
    let palette: DeliPalette
    @Environment(\.dismiss) private var dismiss
    @State private var confirmDeleteAccount = false

    var body: some View {
        NavigationStack {
            List {
                // Account & Cloud Sync Section (App Store Guidelines 4.8 & 5.1.1(v))
                Section {
                    if let user = store.currentUser {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(user.displayName ?? "Signed in")
                                    .font(DeliTypography.body(size: 14, weight: .medium, pairing: store.settings.fontPairing))
                                if let email = user.email {
                                    Text(email)
                                        .font(DeliTypography.body(size: 12, pairing: store.settings.fontPairing))
                                        .foregroundStyle(palette.inkSecondary)
                                }
                            }
                            Spacer()
                            Button("Sign Out") {
                                store.signOut()
                            }
                            .foregroundStyle(palette.inkSecondary)
                        }

                        Button(role: .destructive) {
                            confirmDeleteAccount = true
                        } label: {
                            Label(
                                store.isDeletingAccount ? "Deleting Account…" : "Delete Account & Cloud Data",
                                systemImage: "trash"
                            )
                        }
                        .disabled(store.isDeletingAccount)
                        .confirmationDialog(
                            "Delete your deli account and all synced 2027 cloud data?",
                            isPresented: $confirmDeleteAccount,
                            titleVisibility: .visible
                        ) {
                            Button("Permanently Delete Account & Data", role: .destructive) {
                                Task { _ = await store.deleteAccountAndCloudData() }
                            }
                            Button("Cancel", role: .cancel) {}
                        } message: {
                            Text("This permanently deletes your cloud events, templates, daily notes, weekly reflections, settings, and account login. This cannot be undone.")
                        }
                    } else {
                        Button {
                            Task { _ = await store.signInWithApple() }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "apple.logo")
                                    .font(.system(size: 15, weight: .semibold))
                                Text("Sign in with Apple")
                                    .font(DeliTypography.body(size: 14, weight: .semibold, pairing: store.settings.fontPairing))
                            }
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(palette.inkPrimary, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)

                        Button {
                            Task { _ = await store.signInWithGoogle() }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "person.crop.circle.badge.checkmark")
                                    .font(.system(size: 14, weight: .medium))
                                Text("Sign in with Google")
                                    .font(DeliTypography.body(size: 14, weight: .medium, pairing: store.settings.fontPairing))
                            }
                            .foregroundStyle(palette.inkPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(palette.softBorder, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text("Account & Cloud Sync")
                } footer: {
                    Text("deli works completely offline on your device without signing in. Sign in to sync your 2027 planner across iPhone, iPad, Mac, and web.")
                }

                // Palette & Preferences (White-only background + 4 brand colors)
                Section("Palette & Calendar") {
                    HStack(spacing: 14) {
                        Text("Accent Palette")
                        Spacer()
                        ForEach(DeliAccent.brandCases) { accent in
                            let previewPalette = DeliPalette.resolved(accent: accent)
                            let active = store.settings.accent == accent
                            Button {
                                var next = store.settings
                                next.theme = .light
                                next.accent = accent
                                Task { await store.updateSettings(next) }
                            } label: {
                                Circle()
                                    .fill(previewPalette.accent)
                                    .frame(width: 26, height: 26)
                                    .overlay(
                                        Circle()
                                            .stroke(palette.softBorder, lineWidth: 1)
                                    )
                                    .overlay(
                                        Circle()
                                            .stroke(palette.inkPrimary, lineWidth: active ? 2 : 0)
                                            .padding(-3)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Picker("Typography", selection: Binding(
                        get: { store.settings.fontPairing },
                        set: { val in
                            var next = store.settings
                            next.fontPairing = val
                            Task { await store.updateSettings(next) }
                        }
                    )) {
                        ForEach(DeliFontPairing.allCases) { pairing in
                            Text(pairing.label).tag(pairing)
                        }
                    }

                    Picker("\"Today\" Marker", selection: Binding(
                        get: { store.settings.todayMarker },
                        set: { val in
                            var next = store.settings
                            next.todayMarker = val
                            Task { await store.updateSettings(next) }
                        }
                    )) {
                        ForEach(DeliTodayMarker.allCases) { marker in
                            Text(marker.label).tag(marker)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("Week Starts", selection: Binding(
                        get: { store.settings.weekStart },
                        set: { val in
                            var next = store.settings
                            next.weekStart = val
                            Task { await store.updateSettings(next) }
                        }
                    )) {
                        Text("Sunday").tag(0)
                        Text("Monday").tag(1)
                    }
                    .pickerStyle(.segmented)
                }

                // Optional Islamic Calendar (Hijri) & Global Moon-Sighting Adjustment
                Section {
                    Toggle("Islamic Calendar (Hijri)", isOn: Binding(
                        get: { store.settings.islamicCalendarEnabled },
                        set: { val in
                            var next = store.settings
                            next.islamicCalendarEnabled = val
                            Task { await store.updateSettings(next) }
                        }
                    ))
                    .tint(palette.accent)

                    if store.settings.islamicCalendarEnabled {
                        Picker("Calculation Standard", selection: Binding(
                            get: { store.settings.islamicMethod },
                            set: { val in
                                var next = store.settings
                                next.islamicMethod = val
                                Task { await store.updateSettings(next) }
                            }
                        )) {
                            ForEach(DeliIslamicMethod.allCases) { method in
                                Text(method.label).tag(method)
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Moon-Sighting Offset")
                                Spacer()
                                let preview = DeliHijri.hijriDate(
                                    for: DeliDates.effectiveTodayKey(),
                                    method: store.settings.islamicMethod,
                                    dayOffset: store.settings.islamicDayOffset
                                )
                                Text(preview.fullFormatted)
                                    .font(DeliTypography.body(size: 11, weight: .medium, pairing: store.settings.fontPairing))
                                    .foregroundStyle(palette.accentStrong)
                            }

                            Picker("Moon-Sighting Offset", selection: Binding(
                                get: { store.settings.islamicDayOffset },
                                set: { val in
                                    var next = store.settings
                                    next.islamicDayOffset = val
                                    Task { await store.updateSettings(next) }
                                }
                            )) {
                                Text("-2d").tag(-2)
                                Text("-1d").tag(-1)
                                Text("0").tag(0)
                                Text("+1d").tag(1)
                                Text("+2d").tag(2)
                            }
                            .pickerStyle(.segmented)
                        }

                        Toggle(isOn: Binding(
                            get: { store.settings.showIslamicEvents },
                            set: { val in
                                var next = store.settings
                                next.showIslamicEvents = val
                                Task { await store.updateSettings(next) }
                            }
                        )) {
                            Label("Holidays & Sacred Nights", systemImage: "moon.stars")
                        }
                        .tint(palette.accent)

                        Toggle(isOn: Binding(
                            get: { store.settings.showWhiteDays },
                            set: { val in
                                var next = store.settings
                                next.showWhiteDays = val
                                Task { await store.updateSettings(next) }
                            }
                        )) {
                            Label("White Days Fast (13–15th)", systemImage: "moon")
                        }
                        .tint(palette.accent)
                    }
                } header: {
                    Text("Islamic Calendar")
                } footer: {
                    Text("Adjust the calculation standard and ±2 day offset to match your local regional moon sighting.")
                }

                // Local Prayer Times, 15m / On-Time Alerts & Countdown Widget
                Section {
                    Toggle("Local Prayer Times", isOn: Binding(
                        get: { store.settings.prayerTimesEnabled },
                        set: { val in
                            var next = store.settings
                            next.prayerTimesEnabled = val
                            Task { await store.updateSettings(next) }
                        }
                    ))
                    .tint(palette.accent)

                    if store.settings.prayerTimesEnabled {
                        let countdown = DeliPrayerTimes.nextCountdown(from: Date(), settings: store.settings)
                        let qibla = DeliPrayerTimes.qiblaBearing(
                            latitude: store.settings.prayerLatitude,
                            longitude: store.settings.prayerLongitude
                        )

                        HStack {
                            Label(
                                "\(countdown.prayer.label) · \(countdown.prayer.formatted12h)",
                                systemImage: countdown.prayer.sfSymbol
                            )
                            .font(DeliTypography.body(size: 13.5, weight: .semibold, pairing: store.settings.fontPairing))
                            .foregroundStyle(palette.inkPrimary)

                            Spacer()

                            Text(countdown.targetDate, style: .timer)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(palette.accentStrong)
                        }

                        HStack {
                            Label("Qibla Direction", systemImage: "safari")
                                .foregroundStyle(palette.inkPrimary)
                            Spacer()
                            Text("\(String(format: "%.1f", qibla.bearingDeg))° \(qibla.cardinal) · \(qibla.distanceKm) km")
                                .font(DeliTypography.body(size: 12.5, weight: .medium, pairing: store.settings.fontPairing))
                                .foregroundStyle(palette.accentStrong)
                        }

                        Toggle(isOn: Binding(
                            get: { store.settings.ramadanModeEnabled },
                            set: { val in
                                var next = store.settings
                                next.ramadanModeEnabled = val
                                Task { await store.updateSettings(next) }
                            }
                        )) {
                            let fastCount = store.settings.ramadanFastMask.filter { $0 == "1" }.count
                            let juzCount = store.settings.ramadanJuzMask.filter { $0 == "1" }.count
                            Label("Ramadan 2027 (\(fastCount)/30 Fasts · \(juzCount)/30 Juz)", systemImage: "lamp.ceiling")
                        }
                        .tint(palette.accent)

                        Menu {
                            ForEach(DeliPrayerCityPreset.presets) { city in
                                Button {
                                    var next = store.settings
                                    next.prayerLocationName = city.name
                                    next.prayerLatitude = city.latitude
                                    next.prayerLongitude = city.longitude
                                    next.prayerTimezone = city.timezone
                                    next.prayerMethod = city.method
                                    Task { await store.updateSettings(next) }
                                } label: {
                                    HStack {
                                        Text(city.name)
                                        if store.settings.prayerLocationName == city.name {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack {
                                Label("City / Location", systemImage: "location")
                                    .foregroundStyle(palette.inkPrimary)
                                Spacer()
                                Text(store.settings.prayerLocationName)
                                    .font(DeliTypography.body(size: 13, pairing: store.settings.fontPairing))
                                    .foregroundStyle(palette.accentStrong)
                            }
                        }

                        Picker("Prayer Method", selection: Binding(
                            get: { store.settings.prayerMethod },
                            set: { val in
                                var next = store.settings
                                next.prayerMethod = val
                                Task { await store.updateSettings(next) }
                            }
                        )) {
                            ForEach(DeliPrayerMethod.allCases) { method in
                                Text(method.label).tag(method)
                            }
                        }

                        Picker("Asr Calculation", selection: Binding(
                            get: { store.settings.prayerAsrMethod },
                            set: { val in
                                var next = store.settings
                                next.prayerAsrMethod = val
                                Task { await store.updateSettings(next) }
                            }
                        )) {
                            ForEach(DeliAsrMethod.allCases) { asr in
                                Text(asr.label).tag(asr)
                            }
                        }

                        Toggle(isOn: Binding(
                            get: { store.settings.prayerNotifyBefore15 },
                            set: { val in
                                var next = store.settings
                                next.prayerNotifyBefore15 = val
                                Task { await store.updateSettings(next) }
                            }
                        )) {
                            Label("Notify 15 minutes before", systemImage: "bell")
                        }
                        .tint(palette.accent)

                        Toggle(isOn: Binding(
                            get: { store.settings.prayerNotifyOnTime },
                            set: { val in
                                var next = store.settings
                                next.prayerNotifyOnTime = val
                                Task { await store.updateSettings(next) }
                            }
                        )) {
                            Label("Notify at prayer time", systemImage: "bell.badge")
                        }
                        .tint(palette.accent)

                        Toggle(isOn: Binding(
                            get: { store.settings.prayerSoundEnabled },
                            set: { val in
                                var next = store.settings
                                next.prayerSoundEnabled = val
                                Task { await store.updateSettings(next) }
                            }
                        )) {
                            Label("Gentle notification sound", systemImage: "speaker.wave.2")
                        }
                        .tint(palette.accent)

                        HStack(spacing: 12) {
                            Button {
                                PrayerNotificationManager.shared.sendTestAlert(
                                    isBefore15: true,
                                    settings: store.settings
                                )
                            } label: {
                                Label("Test 15m Alert", systemImage: "bell")
                                    .font(DeliTypography.body(size: 12, weight: .medium, pairing: store.settings.fontPairing))
                            }
                            .buttonStyle(.bordered)
                            .tint(palette.accentStrong)

                            Button {
                                PrayerNotificationManager.shared.sendTestAlert(
                                    isBefore15: false,
                                    settings: store.settings
                                )
                            } label: {
                                Label("Test On-Time", systemImage: "bell.badge")
                                    .font(DeliTypography.body(size: 12, weight: .medium, pairing: store.settings.fontPairing))
                            }
                            .buttonStyle(.bordered)
                            .tint(palette.accentStrong)
                        }
                    }
                } header: {
                    Text("Local Prayer Times & Alerts")
                } footer: {
                    Text("Add the 'deli · Prayer Countdown' Home Screen or Lock Screen widget on iPhone for a live second-by-second countdown to the next prayer.")
                }

                // App Store Privacy Policy & Support Links
                Section {
                    if let privacyURL = URL(string: "https://deli-planner.cloud.run/privacy") {
                        Link(destination: privacyURL) {
                            HStack {
                                Label("Privacy Policy", systemImage: "hand.raised")
                                    .foregroundStyle(palette.inkPrimary)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(palette.inkTertiary)
                            }
                        }
                    }

                    if let supportURL = URL(string: "https://deli-planner.cloud.run/support") {
                        Link(destination: supportURL) {
                            HStack {
                                Label("Support & Help", systemImage: "questionmark.circle")
                                    .foregroundStyle(palette.inkPrimary)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(palette.inkTertiary)
                            }
                        }
                    }
                } header: {
                    Text("Privacy & Support")
                } footer: {
                    Text("deli · 2027 Version 1.0.0 — Calm, ad-free personal planner.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.white)
            .navigationTitle("Palette & Account")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
