import Foundation

public struct HijriDate: Equatable, Sendable {
    public let year: Int
    public let month: Int // 1..12
    public let day: Int   // 1..30
    public let monthName: String
    public let monthShort: String

    public var fullFormatted: String {
        "\(day) \(monthName) \(year) AH"
    }

    public var cellLabel: String {
        day == 1 ? "1 \(monthShort)" : "\(day)"
    }
}

public struct IslamicObservance: Identifiable, Equatable, Sendable {
    public enum Kind: String, Sendable {
        case major
        case sunnah
    }

    public let id: String
    public let title: String
    public let shortTitle: String
    public let icon: DeliEventIcon
    public let category: DeliCategory
    public let description: String
    public let kind: Kind
}

public enum DeliHijri {
    public static let monthNames = [
        "Muharram",
        "Safar",
        "Rabi‘ al-Awwal",
        "Rabi‘ al-Thani",
        "Jumada al-Ula",
        "Jumada al-Akhirah",
        "Rajab",
        "Sha‘ban",
        "Ramadan",
        "Shawwal",
        "Dhul Qa‘dah",
        "Dhul Hijjah",
    ]

    public static let monthShort = [
        "Muh",
        "Saf",
        "Rab I",
        "Rab II",
        "Jum I",
        "Jum II",
        "Raj",
        "Sha",
        "Ram",
        "Shaw",
        "Dhul Q",
        "Dhul H",
    ]

    private static func calendar(for method: DeliIslamicMethod) -> Calendar {
        let id: Calendar.Identifier
        switch method {
        case .umalqura:
            id = .islamicUmmAlQura
        case .civil:
            id = .islamicCivil
        case .tbla:
            id = .islamicTabular
        }
        var cal = Calendar(identifier: id)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }

    /// Converts a Gregorian YYYY-MM-DD key into a HijriDate, applying the local moon-sighting day offset (-2...+2) prior to conversion so 29/30-day lunar boundaries remain valid.
    public static func hijriDate(
        for dateKey: String,
        method: DeliIslamicMethod = .umalqura,
        dayOffset: Int = 0
    ) -> HijriDate {
        let clampedOffset = max(-2, min(2, dayOffset))
        let shiftedKey = clampedOffset == 0 ? dateKey : DeliDates.addDays(dateKey, delta: clampedOffset)
        let utcDate = DeliDates.utcDate(from: shiftedKey)
        let cal = calendar(for: method)
        let comps = cal.dateComponents([.year, .month, .day], from: utcDate)

        let y = comps.year ?? 1448
        let m = max(1, min(12, comps.month ?? 7))
        let d = max(1, min(30, comps.day ?? 1))

        return HijriDate(
            year: y,
            month: m,
            day: d,
            monthName: monthNames[m - 1],
            monthShort: monthShort[m - 1]
        )
    }

    public static func monthSpanLabel(
        monthIndex: Int,
        method: DeliIslamicMethod,
        dayOffset: Int
    ) -> String {
        let firstKey = DeliDates.toDateKey(year: DeliDates.plannerYear, monthIndex: monthIndex, day: 1)
        let lastKey = DeliDates.toDateKey(
            year: DeliDates.plannerYear,
            monthIndex: monthIndex,
            day: DeliDates.daysInMonth(monthIndex: monthIndex)
        )
        let startH = hijriDate(for: firstKey, method: method, dayOffset: dayOffset)
        let endH = hijriDate(for: lastKey, method: method, dayOffset: dayOffset)

        if startH.year == endH.year && startH.month == endH.month {
            return "\(startH.monthName) \(startH.year) AH"
        }
        if startH.year == endH.year {
            return "\(startH.monthName) – \(endH.monthName) \(startH.year) AH"
        }
        return "\(startH.monthName) \(startH.year) – \(endH.monthName) \(endH.year) AH"
    }

    public static func observances(for dateKey: String, settings: DeliSettings) -> [IslamicObservance] {
        guard settings.islamicCalendarEnabled else { return [] }
        let h = hijriDate(for: dateKey, method: settings.islamicMethod, dayOffset: settings.islamicDayOffset)
        var list: [IslamicObservance] = []

        if settings.showIslamicEvents {
            if h.month == 1 && h.day == 1 {
                list.append(IslamicObservance(
                    id: "islamic-new-year",
                    title: "Islamic New Year (\(h.year) AH)",
                    shortTitle: "1 Muharram",
                    icon: .crescent,
                    category: .sage,
                    description: "Beginning of the sacred month of Muharram and the new Hijri year.",
                    kind: .major
                ))
            }
            if h.month == 1 && h.day == 9 {
                list.append(IslamicObservance(
                    id: "tasua",
                    title: "Day of Tasu‘a",
                    shortTitle: "Tasu‘a",
                    icon: .crescent,
                    category: .moss,
                    description: "Recommended Sunnah fast alongside the Day of ‘Ashura.",
                    kind: .sunnah
                ))
            }
            if h.month == 1 && h.day == 10 {
                list.append(IslamicObservance(
                    id: "ashura",
                    title: "Day of ‘Ashura",
                    shortTitle: "‘Ashura",
                    icon: .crescent,
                    category: .sage,
                    description: "10th of Muharram — highly recommended Sunnah day of fasting and gratitude.",
                    kind: .major
                ))
            }
            if h.month == 3 && h.day == 12 {
                list.append(IslamicObservance(
                    id: "mawlid",
                    title: "Mawlid al-Nabi",
                    shortTitle: "Mawlid",
                    icon: .mosque,
                    category: .mist,
                    description: "12th of Rabi‘ al-Awwal — remembering the life and character of the Prophet ﷺ.",
                    kind: .major
                ))
            }
            if h.month == 7 && h.day == 27 {
                list.append(IslamicObservance(
                    id: "isra-miraj",
                    title: "Isra’ & Mi‘raj",
                    shortTitle: "Isra’ & Mi‘raj",
                    icon: .sparkles,
                    category: .mist,
                    description: "Commemorating the Night Journey and Ascension, and the gift of the five daily prayers.",
                    kind: .major
                ))
            }
            if h.month == 8 && h.day == 15 {
                list.append(IslamicObservance(
                    id: "mid-shaban",
                    title: "Mid-Sha‘ban (15 Sha‘ban)",
                    shortTitle: "Mid-Sha‘ban",
                    icon: .crescent,
                    category: .sand,
                    description: "Halfway to Ramadan — a gentle night for du‘a, forgiveness, and preparing the heart.",
                    kind: .sunnah
                ))
            }
            if h.month == 9 && h.day == 1 {
                list.append(IslamicObservance(
                    id: "ramadan-start",
                    title: "Ramadan Begins",
                    shortTitle: "1 Ramadan",
                    icon: .lantern,
                    category: .sage,
                    description: "First day of the blessed month of fasting, Qur’an, and night prayer.",
                    kind: .major
                ))
            }
            if h.month == 9 && h.day == 27 {
                list.append(IslamicObservance(
                    id: "laylat-al-qadr",
                    title: "27 Ramadan · Laylat al-Qadr",
                    shortTitle: "Laylat al-Qadr",
                    icon: .sparkles,
                    category: .sage,
                    description: "Night of Decree in the last ten nights of Ramadan — better than a thousand months.",
                    kind: .major
                ))
            } else if h.month == 9 && [21, 23, 25, 29].contains(h.day) {
                list.append(IslamicObservance(
                    id: "ramadan-odd-\(h.day)",
                    title: "Odd Night (\(h.day) Ramadan)",
                    shortTitle: "\(h.day) Ram",
                    icon: .prayer,
                    category: .mist,
                    description: "One of the odd nights of the last ten days — seek Laylat al-Qadr in prayer and du‘a.",
                    kind: .sunnah
                ))
            }
            if h.month == 10 && h.day == 1 {
                list.append(IslamicObservance(
                    id: "eid-al-fitr",
                    title: "Eid al-Fitr",
                    shortTitle: "Eid al-Fitr",
                    icon: .crescent,
                    category: .sage,
                    description: "Eid Mubarak — festival of breaking the fast, Zakat al-Fitr, Eid prayer, and family joy.",
                    kind: .major
                ))
            }
            if h.month == 12 && h.day == 1 {
                list.append(IslamicObservance(
                    id: "dhul-hijjah-start",
                    title: "First 10 Days of Dhul Hijjah",
                    shortTitle: "1 Dhul Hijjah",
                    icon: .kaaba,
                    category: .sand,
                    description: "Beginning of the ten most blessed days of the year for good deeds, dhikr, and fasting.",
                    kind: .major
                ))
            }
            if h.month == 12 && h.day == 9 {
                list.append(IslamicObservance(
                    id: "arafah",
                    title: "Day of ‘Arafah",
                    shortTitle: "‘Arafah",
                    icon: .prayer,
                    category: .sage,
                    description: "9th of Dhul Hijjah — day of du‘a and recommended fasting for non-pilgrims.",
                    kind: .major
                ))
            }
            if h.month == 12 && h.day == 10 {
                list.append(IslamicObservance(
                    id: "eid-al-adha",
                    title: "Eid al-Adha",
                    shortTitle: "Eid al-Adha",
                    icon: .kaaba,
                    category: .sage,
                    description: "Eid Mubarak — Festival of Sacrifice, Eid prayer, gratitude, and sharing with others.",
                    kind: .major
                ))
            }
            if h.month == 12 && (11...13).contains(h.day) {
                list.append(IslamicObservance(
                    id: "tashreeq-\(h.day)",
                    title: "Days of Tashreeq",
                    shortTitle: "Tashreeq",
                    icon: .kaaba,
                    category: .sand,
                    description: "Days of eating, drinking, and remembering Allah following Eid al-Adha (no fasting).",
                    kind: .sunnah
                ))
            }
        }

        if settings.showWhiteDays
            && (13...15).contains(h.day)
            && h.month != 9
            && !(h.month == 12 && h.day == 13) {
            list.append(IslamicObservance(
                id: "white-day-\(h.day)",
                title: "Ayyam al-Beed (\(h.day) \(h.monthShort))",
                shortTitle: "White Day",
                icon: .crescent,
                category: .clay,
                description: "Sunnah fasting of the White Days (13th, 14th, and 15th of the lunar month).",
                kind: .sunnah
            ))
        }

        return list
    }
}
