import SwiftUI
import WidgetKit

public struct DeliPrayerEntry: TimelineEntry {
    public let date: Date
    public let snapshot: DeliWidgetSnapshot
    public let countdown: NextPrayerCountdown
}

public struct DeliPrayerTimelineProvider: TimelineProvider {
    public init() {}

    public func placeholder(in context: Context) -> DeliPrayerEntry {
        let snap = DeliWidgetSnapshot.sample
        let now = Date()
        return DeliPrayerEntry(
            date: now,
            snapshot: snap,
            countdown: DeliPrayerTimes.nextCountdown(from: now, settings: snap.settings)
        )
    }

    public func getSnapshot(in context: Context, completion: @escaping (DeliPrayerEntry) -> Void) {
        let snap = context.isPreview ? .sample : AppGroupStore.loadSnapshot()
        let now = Date()
        completion(
            DeliPrayerEntry(
                date: now,
                snapshot: snap,
                countdown: DeliPrayerTimes.nextCountdown(from: now, settings: snap.settings)
            )
        )
    }

    public func getTimeline(in context: Context, completion: @escaping (Timeline<DeliPrayerEntry>) -> Void) {
        let now = Date()
        let snapshot = AppGroupStore.loadSnapshot()
        let settings = snapshot.settings

        // Build exact transition entries at now, 15-minutes-before each prayer, and right after each prayer time
        // so Apple's live Text(targetDate, style: .timer) automatically switches to the next prayer and highlights 15m alerts.
        var checkpoints: [Date] = [now]
        var cursor = now
        for _ in 0..<6 {
            let next = DeliPrayerTimes.nextCountdown(from: cursor, settings: settings)
            let minus15 = next.targetDate.addingTimeInterval(-15 * 60)
            if minus15 > cursor.addingTimeInterval(2) {
                checkpoints.append(minus15)
            }
            let afterPrayer = next.targetDate.addingTimeInterval(2)
            checkpoints.append(afterPrayer)
            cursor = afterPrayer
        }

        let entries: [DeliPrayerEntry] = checkpoints.map { pt in
            DeliPrayerEntry(
                date: pt,
                snapshot: snapshot,
                countdown: DeliPrayerTimes.nextCountdown(from: pt, settings: settings)
            )
        }

        let refreshDate = checkpoints.last ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: entries, policy: .after(refreshDate)))
    }
}

struct PrayerSmallWidgetView: View {
    let entry: DeliPrayerEntry

    private var settings: DeliSettings { entry.snapshot.settings }
    private var palette: DeliPalette { DeliPalette.resolved(accent: settings.accent) }
    private var countdown: NextPrayerCountdown { entry.countdown }

    private var cityShort: String {
        settings.prayerLocationName.split(separator: ",").first.map(String.init) ?? settings.prayerLocationName
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 4) {
                Image(systemName: countdown.prayer.sfSymbol)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(palette.accentStrong)
                Text(countdown.isWithin15Min ? "IN 15 MIN" : "NEXT PRAYER")
                    .font(DeliTypography.body(size: 9, weight: .semibold, pairing: settings.fontPairing))
                    .tracking(0.8)
                    .foregroundStyle(palette.accentStrong)
                Spacer(minLength: 2)
            }

            Spacer(minLength: 4)

            Text(countdown.prayer.label)
                .font(DeliTypography.display(size: 20, weight: .semibold, pairing: settings.fontPairing))
                .foregroundStyle(palette.inkPrimary)
                .lineLimit(1)

            // Apple native live-ticking SpringBoard countdown timer
            Text(countdown.targetDate, style: .timer)
                .font(.system(size: 24, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(palette.accentStrong)
                .lineLimit(1)

            Spacer(minLength: 6)

            HStack {
                Text(countdown.prayer.formatted12h)
                    .font(DeliTypography.body(size: 10.5, weight: .semibold, pairing: settings.fontPairing))
                    .foregroundStyle(palette.inkPrimary)
                Spacer(minLength: 4)
                Text(cityShort)
                    .font(DeliTypography.body(size: 9.5, weight: .regular, pairing: settings.fontPairing))
                    .foregroundStyle(palette.inkTertiary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(palette.accentSoft, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .padding(14)
        .widgetURL(URL(string: "deli2027://prayers"))
        .containerBackground(for: .widget) {
            palette.surface
        }
    }
}

struct PrayerMediumWidgetView: View {
    let entry: DeliPrayerEntry

    private var settings: DeliSettings { entry.snapshot.settings }
    private var palette: DeliPalette { DeliPalette.resolved(accent: settings.accent) }
    private var countdown: NextPrayerCountdown { entry.countdown }

    private var cityShort: String {
        settings.prayerLocationName.split(separator: ",").first.map(String.init) ?? settings.prayerLocationName
    }

    var body: some View {
        HStack(spacing: 12) {
            // Left Column: Live Countdown
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 4) {
                    Image(systemName: countdown.prayer.sfSymbol)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(palette.accentStrong)
                    Text(countdown.isWithin15Min ? "SOON · ≤15M" : "NEXT PRAYER")
                        .font(DeliTypography.body(size: 9, weight: .semibold, pairing: settings.fontPairing))
                        .tracking(0.8)
                        .foregroundStyle(palette.accentStrong)
                }

                Text(countdown.prayer.label)
                    .font(DeliTypography.display(size: 21, weight: .semibold, pairing: settings.fontPairing))
                    .foregroundStyle(palette.inkPrimary)
                    .lineLimit(1)

                Text(countdown.targetDate, style: .timer)
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(palette.accentStrong)
                    .lineLimit(1)

                Spacer(minLength: 2)

                Text("\(countdown.prayer.formatted12h) · \(cityShort)")
                    .font(DeliTypography.body(size: 10, weight: .medium, pairing: settings.fontPairing))
                    .foregroundStyle(palette.inkSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Rectangle()
                .fill(palette.hairline)
                .frame(width: 1)

            // Right Column: 5 Daily Obligatory Prayers
            VStack(spacing: 4) {
                ForEach(countdown.scheduleToday.obligatorySlots) { slot in
                    let isNext = !countdown.isTomorrow && slot.id == countdown.prayer.id
                    HStack(spacing: 5) {
                        Image(systemName: slot.sfSymbol)
                            .font(.system(size: 9.5, weight: isNext ? .semibold : .regular))
                            .foregroundStyle(isNext ? palette.accentStrong : palette.inkTertiary)
                            .frame(width: 12)
                        Text(slot.label)
                            .font(DeliTypography.body(size: 10.5, weight: isNext ? .semibold : .regular, pairing: settings.fontPairing))
                            .foregroundStyle(isNext ? palette.accentStrong : palette.inkPrimary)
                        Spacer(minLength: 4)
                        Text(slot.formatted12h)
                            .font(DeliTypography.body(size: 10, weight: isNext ? .semibold : .regular, pairing: settings.fontPairing))
                            .monospacedDigit()
                            .foregroundStyle(isNext ? palette.accentStrong : palette.inkSecondary)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2.5)
                    .background(
                        isNext ? palette.accentSoft : Color.clear,
                        in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                    )
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(14)
        .widgetURL(URL(string: "deli2027://prayers"))
        .containerBackground(for: .widget) {
            palette.surface
        }
    }
}

struct PrayerLargeWidgetView: View {
    let entry: DeliPrayerEntry

    private var settings: DeliSettings { entry.snapshot.settings }
    private var palette: DeliPalette { DeliPalette.resolved(accent: settings.accent) }
    private var countdown: NextPrayerCountdown { entry.countdown }
    private var todayKey: String { DeliDates.effectiveTodayKey(referenceDate: entry.date) }

    private var todayHijri: HijriDate {
        DeliHijri.hijriDate(
            for: todayKey,
            method: settings.islamicMethod,
            dayOffset: settings.islamicDayOffset
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header: Location + Hijri Date + Alert Badge
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 5) {
                        Image(systemName: "location")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(palette.accentStrong)
                        Text(settings.prayerLocationName)
                            .font(DeliTypography.body(size: 11.5, weight: .semibold, pairing: settings.fontPairing))
                            .foregroundStyle(palette.inkPrimary)
                            .lineLimit(1)
                    }
                    Text("\(DeliDates.formatShortDate(todayKey)) · \(todayHijri.fullFormatted)")
                        .font(DeliTypography.body(size: 10, weight: .regular, pairing: settings.fontPairing))
                        .foregroundStyle(palette.inkTertiary)
                        .lineLimit(1)
                }

                Spacer()

                HStack(spacing: 3) {
                    Image(systemName: "bell")
                        .font(.system(size: 9, weight: .semibold))
                    Text("15m + On time")
                        .font(DeliTypography.body(size: 9, weight: .medium, pairing: settings.fontPairing))
                }
                .foregroundStyle(palette.accentStrong)
                .padding(.horizontal, 7)
                .padding(.vertical, 3.5)
                .background(palette.accentSoft, in: Capsule())
            }

            // Hero Countdown Card (Pure White with Hairline Accent Border)
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(countdown.isWithin15Min ? "PRAYER IN ≤15 MINUTES" : (countdown.isTomorrow ? "TOMORROW'S FAJR" : "UPCOMING PRAYER"))
                        .font(DeliTypography.body(size: 9, weight: .semibold, pairing: settings.fontPairing))
                        .tracking(0.9)
                        .foregroundStyle(palette.accentStrong)

                    HStack(spacing: 6) {
                        Image(systemName: countdown.prayer.sfSymbol)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(palette.accentStrong)
                        Text(countdown.prayer.label)
                            .font(DeliTypography.display(size: 22, weight: .semibold, pairing: settings.fontPairing))
                            .foregroundStyle(palette.inkPrimary)
                    }

                    Text("Scheduled at \(countdown.prayer.formatted12h)")
                        .font(DeliTypography.body(size: 10.5, weight: .regular, pairing: settings.fontPairing))
                        .foregroundStyle(palette.inkSecondary)
                }

                Spacer()

                Text(countdown.targetDate, style: .timer)
                    .font(.system(size: 28, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(palette.accentStrong)
            }
            .padding(12)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(countdown.isWithin15Min ? palette.accentStrong : palette.softBorder, lineWidth: 1)
            )

            // Full 6-Slot Timetable (Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha)
            VStack(spacing: 5) {
                ForEach(countdown.scheduleToday.slots) { slot in
                    let isNext = !countdown.isTomorrow && slot.id == countdown.prayer.id
                    let isPassed = slot.targetDate <= entry.date && !isNext
                    HStack(spacing: 8) {
                        Image(systemName: slot.sfSymbol)
                            .font(.system(size: 11, weight: isNext ? .semibold : .regular))
                            .foregroundStyle(isNext ? palette.accentStrong : (isPassed ? palette.inkTertiary : palette.inkSecondary))
                            .frame(width: 16)

                        Text(slot.label)
                            .font(DeliTypography.body(size: 12, weight: isNext ? .semibold : .medium, pairing: settings.fontPairing))
                            .foregroundStyle(isNext ? palette.accentStrong : (isPassed ? palette.inkTertiary : palette.inkPrimary))

                        if !slot.isObligatory {
                            Text("Shuruq")
                                .font(DeliTypography.body(size: 9, weight: .regular, pairing: settings.fontPairing))
                                .foregroundStyle(palette.inkTertiary)
                        }

                        Spacer()

                        Text(slot.formatted12h)
                            .font(DeliTypography.body(size: 11.5, weight: isNext ? .semibold : .regular, pairing: settings.fontPairing))
                            .monospacedDigit()
                            .foregroundStyle(isNext ? palette.accentStrong : (isPassed ? palette.inkTertiary : palette.inkSecondary))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4.5)
                    .background(
                        isNext ? palette.accentSoft : Color.clear,
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                    )
                }
            }
        }
        .padding(15)
        .widgetURL(URL(string: "deli2027://prayers"))
        .containerBackground(for: .widget) {
            palette.surface
        }
    }
}

#if os(iOS)
struct PrayerLockCircularView: View {
    let entry: DeliPrayerEntry

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 1) {
                Image(systemName: entry.countdown.prayer.sfSymbol)
                    .font(.system(size: 10, weight: .semibold))
                Text(entry.countdown.prayer.label.uppercased())
                    .font(.system(size: 7.5, weight: .bold))
                    .lineLimit(1)
                Text(entry.countdown.targetDate, style: .timer)
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .multilineTextAlignment(.center)
            }
            .padding(2)
        }
        .widgetURL(URL(string: "deli2027://prayers"))
        .containerBackground(for: .widget) { Color.clear }
    }
}

struct PrayerLockRectangularView: View {
    let entry: DeliPrayerEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: entry.countdown.prayer.sfSymbol)
                    .font(.system(size: 10, weight: .semibold))
                Text("\(entry.countdown.prayer.label) · \(entry.countdown.prayer.formatted12h)")
                    .font(.system(size: 11.5, weight: .semibold))
                    .lineLimit(1)
            }

            HStack(spacing: 4) {
                Text("In")
                    .font(.system(size: 11, weight: .regular))
                    .opacity(0.8)
                Text(entry.countdown.targetDate, style: .timer)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }

            Text(entry.snapshot.settings.prayerLocationName)
                .font(.system(size: 9.5, weight: .regular))
                .opacity(0.75)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .widgetURL(URL(string: "deli2027://prayers"))
        .containerBackground(for: .widget) { Color.clear }
    }
}

struct PrayerLockInlineView: View {
    let entry: DeliPrayerEntry

    var body: some View {
        Text("\(entry.countdown.prayer.label) \(entry.countdown.prayer.formatted12h) · \(entry.countdown.targetDate, style: .relative)")
            .widgetURL(URL(string: "deli2027://prayers"))
    }
}
#endif
