import Foundation

public enum DeliThemeMode: String, Codable, CaseIterable, Sendable {
    case light
    case dark
}

public enum DeliAccent: String, Codable, CaseIterable, Identifiable, Sendable {
    case sage
    case slate
    case ochre
    case terracotta
    case stone

    public static let brandCases: [DeliAccent] = [.sage, .slate, .ochre, .terracotta]

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .sage: return "Burgundy"
        case .slate, .stone: return "Midnight"
        case .ochre: return "Almond"
        case .terracotta: return "Sky Blue"
        }
    }
}

public enum DeliFontPairing: String, Codable, CaseIterable, Identifiable, Sendable {
    case sans
    case editorial
    case rounded

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .sans: return "Poppins"
        case .editorial: return "Editorial"
        case .rounded: return "Soft Rounded"
        }
    }
}

public enum DeliTodayMarker: String, Codable, CaseIterable, Identifiable, Sendable {
    case underline
    case outline
    case filled

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .underline: return "Underline"
        case .outline: return "Outline"
        case .filled: return "Filled"
        }
    }
}

public enum DeliCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case sage
    case clay
    case mist
    case sand
    case rose
    case moss

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .sage: return "Focus"
        case .clay: return "Movement"
        case .mist: return "Personal"
        case .sand: return "Social"
        case .rose: return "Care"
        case .moss: return "Travel"
        }
    }
}

public enum DeliIslamicMethod: String, Codable, CaseIterable, Identifiable, Sendable {
    case umalqura
    case civil
    case tbla

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .umalqura: return "Umm al-Qura"
        case .civil: return "Tabular (Civil)"
        case .tbla: return "Astronomical"
        }
    }

    public var regionHint: String {
        switch self {
        case .umalqura: return "Makkah · Gulf · Global default"
        case .civil: return "Standard tabular calculation"
        case .tbla: return "Thursday-epoch regional estimate"
        }
    }
}

public enum DeliPrayerMethod: String, Codable, CaseIterable, Identifiable, Sendable {
    case mabims
    case mwl
    case umalqura
    case isna
    case egypt
    case karachi

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .mabims: return "Southeast Asia (TH · MY · SG · ID)"
        case .mwl: return "Muslim World League"
        case .umalqura: return "Umm al-Qura (Makkah)"
        case .isna: return "ISNA (North America)"
        case .egypt: return "Egyptian General Authority"
        case .karachi: return "Univ. of Islamic Sciences, Karachi"
        }
    }

    public var fajrAngle: Double {
        switch self {
        case .mabims: return 20.0
        case .mwl: return 18.0
        case .umalqura: return 18.5
        case .isna: return 15.0
        case .egypt: return 19.5
        case .karachi: return 18.0
        }
    }

    public var ishaAngle: Double? {
        switch self {
        case .mabims: return 18.0
        case .mwl: return 17.0
        case .umalqura: return nil
        case .isna: return 15.0
        case .egypt: return 17.5
        case .karachi: return 18.0
        }
    }

    public var ishaFixedMinutes: Int? {
        switch self {
        case .umalqura: return 90
        default: return nil
        }
    }
}

public enum DeliAsrMethod: String, Codable, CaseIterable, Identifiable, Sendable {
    case standard
    case hanafi

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .standard: return "Standard (Shafi‘i · Maliki · Hanbali)"
        case .hanafi: return "Hanafi"
        }
    }

    public var shadowFactor: Double {
        switch self {
        case .standard: return 1.0
        case .hanafi: return 2.0
        }
    }
}

public struct DeliPrayerCityPreset: Identifiable, Equatable, Sendable {
    public let name: String
    public let latitude: Double
    public let longitude: Double
    public let timezone: String
    public let method: DeliPrayerMethod

    public var id: String { name }

    public static let presets: [DeliPrayerCityPreset] = [
        DeliPrayerCityPreset(name: "Bangkok, Thailand", latitude: 13.7563, longitude: 100.5018, timezone: "Asia/Bangkok", method: .mabims),
        DeliPrayerCityPreset(name: "Chiang Mai, Thailand", latitude: 18.7883, longitude: 98.9853, timezone: "Asia/Bangkok", method: .mabims),
        DeliPrayerCityPreset(name: "Phuket, Thailand", latitude: 7.8804, longitude: 98.3923, timezone: "Asia/Bangkok", method: .mabims),
        DeliPrayerCityPreset(name: "Hat Yai, Thailand", latitude: 7.0086, longitude: 100.4747, timezone: "Asia/Bangkok", method: .mabims),
        DeliPrayerCityPreset(name: "Kuala Lumpur, Malaysia", latitude: 3.1390, longitude: 101.6869, timezone: "Asia/Kuala_Lumpur", method: .mabims),
        DeliPrayerCityPreset(name: "Singapore", latitude: 1.3521, longitude: 103.8198, timezone: "Asia/Singapore", method: .mabims),
        DeliPrayerCityPreset(name: "Jakarta, Indonesia", latitude: -6.2088, longitude: 106.8456, timezone: "Asia/Jakarta", method: .mabims),
        DeliPrayerCityPreset(name: "Makkah, Saudi Arabia", latitude: 21.4225, longitude: 39.8262, timezone: "Asia/Riyadh", method: .umalqura),
        DeliPrayerCityPreset(name: "Madinah, Saudi Arabia", latitude: 24.4672, longitude: 39.6111, timezone: "Asia/Riyadh", method: .umalqura),
        DeliPrayerCityPreset(name: "Dubai, UAE", latitude: 25.2048, longitude: 55.2708, timezone: "Asia/Dubai", method: .umalqura),
        DeliPrayerCityPreset(name: "Istanbul, Türkiye", latitude: 41.0082, longitude: 28.9784, timezone: "Europe/Istanbul", method: .mwl),
        DeliPrayerCityPreset(name: "Cairo, Egypt", latitude: 30.0444, longitude: 31.2357, timezone: "Africa/Cairo", method: .egypt),
        DeliPrayerCityPreset(name: "London, UK", latitude: 51.5072, longitude: -0.1276, timezone: "Europe/London", method: .mwl),
        DeliPrayerCityPreset(name: "New York, USA", latitude: 40.7128, longitude: -74.0060, timezone: "America/New_York", method: .isna),
        DeliPrayerCityPreset(name: "Sydney, Australia", latitude: -33.8688, longitude: 151.2093, timezone: "Australia/Sydney", method: .mwl),
    ]
}

public enum DeliEventIcon: String, Codable, CaseIterable, Identifiable, Sendable {
    case none, sparkles, laptop, dumbbell, coffee, book, leaf, sun, moon, music
    case heart, plane, utensils, users, pen, compass, palette, home, bike, camera
    case crescent, mosque, prayer, quran, lantern, kaaba, tasbih

    public var id: String { rawValue }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = (try? container.decode(String.self)) ?? "none"
        self = DeliEventIcon(rawValue: raw) ?? .none
    }

    public var sfSymbol: String? {
        switch self {
        case .none: return nil
        case .sparkles: return "sparkles"
        case .laptop: return "laptopcomputer"
        case .dumbbell: return "dumbbell"
        case .coffee: return "cup.and.saucer"
        case .book: return "book"
        case .leaf: return "leaf"
        case .sun: return "sun.max"
        case .moon: return "moon"
        case .music: return "music.note"
        case .heart: return "heart"
        case .plane: return "airplane"
        case .utensils: return "fork.knife"
        case .users: return "person.2"
        case .pen: return "pencil.line"
        case .compass: return "safari"
        case .palette: return "paintpalette"
        case .home: return "house"
        case .bike: return "bicycle"
        case .camera: return "camera"
        case .crescent: return "moon.stars"
        case .mosque: return "building.columns"
        case .prayer: return "hands.sparkles"
        case .quran: return "text.book.closed"
        case .lantern: return "lamp.ceiling"
        case .kaaba: return "square.3.layers.3d"
        case .tasbih: return "circle.dotted"
        }
    }
}

public enum DeliMood: String, Codable, CaseIterable, Identifiable, Sendable {
    case rested
    case focused
    case steady
    case tender
    case low

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .rested: return "Rested"
        case .focused: return "Focused"
        case .steady: return "Steady"
        case .tender: return "Tender"
        case .low: return "Low"
        }
    }
}

public enum DeliRecurrenceRule: String, Codable, CaseIterable, Identifiable, Sendable {
    case none
    case daily
    case weekdays
    case weekly
    case biweekly
    case monthly
    case mon_thu

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .none: return "Does not repeat"
        case .daily: return "Every day"
        case .weekdays: return "Weekdays (Mon–Fri)"
        case .weekly: return "Every week"
        case .biweekly: return "Every 2 weeks"
        case .monthly: return "Every month"
        case .mon_thu: return "Mondays & Thursdays"
        }
    }
}

public enum DeliCalendarSourcePlatform: String, Codable, CaseIterable, Identifiable, Sendable {
    case deli
    case icloud
    case google
    case outlook
    case ics

    public var id: String { rawValue }
}

public struct CalendarEvent: Codable, Identifiable, Equatable, Sendable {
    public var id: String
    public var title: String
    public var startDate: String // YYYY-MM-DD
    public var endDate: String   // YYYY-MM-DD
    public var allDay: Bool
    public var startTime: String? // HH:mm
    public var endTime: String?   // HH:mm
    public var category: DeliCategory
    public var icon: DeliEventIcon
    public var note: String?
    public var recurrence: DeliRecurrenceRule
    public var recurrenceUntil: String?
    public var externalUid: String?
    public var sourcePlatform: DeliCalendarSourcePlatform?
    public var createdAt: String

    public var isMultiDay: Bool { endDate > startDate }

    public init(
        id: String,
        title: String,
        startDate: String,
        endDate: String,
        allDay: Bool,
        startTime: String? = nil,
        endTime: String? = nil,
        category: DeliCategory = .sage,
        icon: DeliEventIcon = .none,
        note: String? = nil,
        recurrence: DeliRecurrenceRule = .none,
        recurrenceUntil: String? = nil,
        externalUid: String? = nil,
        sourcePlatform: DeliCalendarSourcePlatform? = nil,
        createdAt: String = ISO8601DateFormatter().string(from: Date())
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate < startDate ? startDate : endDate
        self.allDay = allDay
        self.startTime = startTime
        self.endTime = endTime
        self.category = category
        self.icon = icon
        self.note = note
        self.recurrence = recurrence
        self.recurrenceUntil = recurrenceUntil
        self.externalUid = externalUid
        self.sourcePlatform = sourcePlatform
        self.createdAt = createdAt
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        self.title = (try? c.decode(String.self, forKey: .title)) ?? ""
        let s = (try? c.decode(String.self, forKey: .startDate)) ?? "2027-01-01"
        let e = (try? c.decodeIfPresent(String.self, forKey: .endDate)) ?? s
        self.startDate = s
        self.endDate = e < s ? s : e
        self.allDay = (try? c.decodeIfPresent(Bool.self, forKey: .allDay)) ?? false
        self.startTime = try? c.decodeIfPresent(String.self, forKey: .startTime)
        self.endTime = try? c.decodeIfPresent(String.self, forKey: .endTime)
        self.category = (try? c.decodeIfPresent(DeliCategory.self, forKey: .category)) ?? .sage
        self.icon = (try? c.decodeIfPresent(DeliEventIcon.self, forKey: .icon)) ?? .none
        self.note = try? c.decodeIfPresent(String.self, forKey: .note)
        self.recurrence = (try? c.decodeIfPresent(DeliRecurrenceRule.self, forKey: .recurrence)) ?? .none
        self.recurrenceUntil = try? c.decodeIfPresent(String.self, forKey: .recurrenceUntil)
        self.externalUid = try? c.decodeIfPresent(String.self, forKey: .externalUid)
        self.sourcePlatform = try? c.decodeIfPresent(DeliCalendarSourcePlatform.self, forKey: .sourcePlatform)
        self.createdAt = (try? c.decodeIfPresent(String.self, forKey: .createdAt)) ?? ""
    }
}

public struct EventTemplate: Codable, Identifiable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var title: String
    public var allDay: Bool
    public var startTime: String?
    public var endTime: String?
    public var category: DeliCategory
    public var icon: DeliEventIcon

    public static let defaults: [EventTemplate] = [
        EventTemplate(id: "tpl-deep-work", name: "Deep Work", title: "Deep Work", allDay: false, startTime: "09:00", endTime: "11:30", category: .sage, icon: .laptop),
        EventTemplate(id: "tpl-workout", name: "Workout", title: "Workout", allDay: false, startTime: "07:30", endTime: "08:30", category: .clay, icon: .dumbbell),
        EventTemplate(id: "tpl-walk", name: "Evening Walk", title: "Evening Walk", allDay: false, startTime: "17:30", endTime: "18:15", category: .moss, icon: .leaf),
        EventTemplate(id: "tpl-reading", name: "Reading Hour", title: "Reading Hour", allDay: false, startTime: "20:30", endTime: "21:30", category: .mist, icon: .book),
        EventTemplate(id: "tpl-coffee", name: "Coffee Catch-up", title: "Coffee Catch-up", allDay: false, startTime: "15:00", endTime: "16:00", category: .sand, icon: .coffee),
    ]

    public static let muslimPractices: [EventTemplate] = [
        EventTemplate(id: "islamic-tpl-jumuah", name: "Jumu‘ah Prayer", title: "Jumu‘ah Prayer & Surah Al-Kahf", allDay: false, startTime: "12:30", endTime: "13:45", category: .sage, icon: .mosque),
        EventTemplate(id: "islamic-tpl-quran", name: "Qur’an & Tadabbur", title: "Qur’an Recitation & Tadabbur", allDay: false, startTime: "06:00", endTime: "06:40", category: .mist, icon: .quran),
        EventTemplate(id: "islamic-tpl-fast", name: "Sunnah Fast", title: "Sunnah Fast (Siyam)", allDay: true, category: .clay, icon: .crescent),
        EventTemplate(id: "islamic-tpl-tahajjud", name: "Tahajjud & Du‘a", title: "Tahajjud & Quiet Du‘a", allDay: false, startTime: "04:30", endTime: "05:10", category: .sage, icon: .prayer),
        EventTemplate(id: "islamic-tpl-adhkar", name: "Morning Adhkar", title: "Morning & Evening Adhkar", allDay: false, startTime: "06:45", endTime: "07:05", category: .sand, icon: .tasbih),
        EventTemplate(id: "islamic-tpl-iftar", name: "Suhoor / Iftar", title: "Iftar Gathering", allDay: false, startTime: "18:15", endTime: "19:00", category: .sand, icon: .lantern),
        EventTemplate(id: "islamic-tpl-taraweeh", name: "Taraweeh / Qiyam", title: "Taraweeh Prayer", allDay: false, startTime: "20:00", endTime: "21:15", category: .mist, icon: .mosque),
        EventTemplate(id: "islamic-tpl-sadaqah", name: "Sadaqah", title: "Weekly Sadaqah & Charity", allDay: true, category: .rose, icon: .heart),
    ]
}

public struct ChecklistItem: Codable, Identifiable, Equatable, Sendable {
    public var id: String
    public var text: String
    public var done: Bool

    public init(id: String, text: String = "", done: Bool = false) {
        self.id = id
        self.text = text
        self.done = done
    }
}

public struct DailyNote: Codable, Equatable, Sendable {
    public var date: String // YYYY-MM-DD
    public var content: String
    public var mood: DeliMood?
    public var checklist: [ChecklistItem] // Always 3 items (c1, c2, c3)
    public var updatedAt: String

    public static func empty(for date: String) -> DailyNote {
        DailyNote(
            date: date,
            content: "",
            mood: nil,
            checklist: [
                ChecklistItem(id: "c1"),
                ChecklistItem(id: "c2"),
                ChecklistItem(id: "c3"),
            ],
            updatedAt: ISO8601DateFormatter().string(from: Date())
        )
    }

    public var hasContent: Bool {
        !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || mood != nil
            || checklist.contains { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
}

public struct WeeklyReflection: Codable, Equatable, Sendable {
    public var weekId: String // 2027-W01 .. 2027-W53
    public var wins: String
    public var drained: String
    public var nextFocus: String
    public var rating: Int? // 1..5
    public var updatedAt: String

    public static func empty(for weekId: String) -> WeeklyReflection {
        WeeklyReflection(weekId: weekId, wins: "", drained: "", nextFocus: "", rating: nil, updatedAt: "")
    }

    public var isCompleted: Bool {
        !wins.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !drained.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !nextFocus.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || rating != nil
    }
}

public struct DeliSettings: Codable, Equatable, Sendable {
    public var theme: DeliThemeMode
    public var accent: DeliAccent
    public var fontPairing: DeliFontPairing
    public var todayMarker: DeliTodayMarker
    public var weekStart: Int // 0 = Sun, 1 = Mon
    public var islamicCalendarEnabled: Bool
    public var islamicMethod: DeliIslamicMethod
    public var islamicDayOffset: Int // -2 ... +2
    public var showIslamicEvents: Bool
    public var showWhiteDays: Bool
    public var prayerTimesEnabled: Bool
    public var prayerMethod: DeliPrayerMethod
    public var prayerAsrMethod: DeliAsrMethod
    public var prayerLocationName: String
    public var prayerLatitude: Double
    public var prayerLongitude: Double
    public var prayerTimezone: String
    public var prayerNotifyBefore15: Bool
    public var prayerNotifyOnTime: Bool
    public var prayerSoundEnabled: Bool
    public var ramadanModeEnabled: Bool
    public var ramadanFastMask: String
    public var ramadanJuzMask: String

    private static func sanitizeMask(_ raw: String?) -> String {
        guard let raw, raw.count == 30, raw.allSatisfy({ $0 == "0" || $0 == "1" }) else {
            return String(repeating: "0", count: 30)
        }
        return raw
    }

    public init(
        theme: DeliThemeMode = .light,
        accent: DeliAccent = .sage,
        fontPairing: DeliFontPairing = .sans,
        todayMarker: DeliTodayMarker = .filled,
        weekStart: Int = 0,
        islamicCalendarEnabled: Bool = false,
        islamicMethod: DeliIslamicMethod = .umalqura,
        islamicDayOffset: Int = 0,
        showIslamicEvents: Bool = true,
        showWhiteDays: Bool = true,
        prayerTimesEnabled: Bool = true,
        prayerMethod: DeliPrayerMethod = .mabims,
        prayerAsrMethod: DeliAsrMethod = .standard,
        prayerLocationName: String = "Bangkok, Thailand",
        prayerLatitude: Double = 13.7563,
        prayerLongitude: Double = 100.5018,
        prayerTimezone: String = "Asia/Bangkok",
        prayerNotifyBefore15: Bool = true,
        prayerNotifyOnTime: Bool = true,
        prayerSoundEnabled: Bool = true,
        ramadanModeEnabled: Bool = false,
        ramadanFastMask: String = String(repeating: "0", count: 30),
        ramadanJuzMask: String = String(repeating: "0", count: 30)
    ) {
        self.theme = theme
        self.accent = accent
        self.fontPairing = fontPairing
        self.todayMarker = todayMarker
        self.weekStart = weekStart
        self.islamicCalendarEnabled = islamicCalendarEnabled
        self.islamicMethod = islamicMethod
        self.islamicDayOffset = max(-2, min(2, islamicDayOffset))
        self.showIslamicEvents = showIslamicEvents
        self.showWhiteDays = showWhiteDays
        self.prayerTimesEnabled = prayerTimesEnabled
        self.prayerMethod = prayerMethod
        self.prayerAsrMethod = prayerAsrMethod
        let trimmedLoc = prayerLocationName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.prayerLocationName = trimmedLoc.isEmpty ? "Bangkok, Thailand" : String(trimmedLoc.prefix(80))
        self.prayerLatitude = max(-90.0, min(90.0, prayerLatitude))
        self.prayerLongitude = max(-180.0, min(180.0, prayerLongitude))
        let trimmedTz = prayerTimezone.trimmingCharacters(in: .whitespacesAndNewlines)
        self.prayerTimezone = trimmedTz.isEmpty ? "Asia/Bangkok" : String(trimmedTz.prefix(64))
        self.prayerNotifyBefore15 = prayerNotifyBefore15
        self.prayerNotifyOnTime = prayerNotifyOnTime
        self.prayerSoundEnabled = prayerSoundEnabled
        self.ramadanModeEnabled = ramadanModeEnabled
        self.ramadanFastMask = Self.sanitizeMask(ramadanFastMask)
        self.ramadanJuzMask = Self.sanitizeMask(ramadanJuzMask)
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.theme = (try? c.decodeIfPresent(DeliThemeMode.self, forKey: .theme)) ?? .light
        self.accent = (try? c.decodeIfPresent(DeliAccent.self, forKey: .accent)) ?? .sage
        self.fontPairing = (try? c.decodeIfPresent(DeliFontPairing.self, forKey: .fontPairing)) ?? .sans
        self.todayMarker = (try? c.decodeIfPresent(DeliTodayMarker.self, forKey: .todayMarker)) ?? .filled
        self.weekStart = (try? c.decodeIfPresent(Int.self, forKey: .weekStart)) ?? 0
        self.islamicCalendarEnabled = (try? c.decodeIfPresent(Bool.self, forKey: .islamicCalendarEnabled)) ?? false
        self.islamicMethod = (try? c.decodeIfPresent(DeliIslamicMethod.self, forKey: .islamicMethod)) ?? .umalqura
        let rawOffset = (try? c.decodeIfPresent(Int.self, forKey: .islamicDayOffset)) ?? 0
        self.islamicDayOffset = max(-2, min(2, rawOffset))
        self.showIslamicEvents = (try? c.decodeIfPresent(Bool.self, forKey: .showIslamicEvents)) ?? true
        self.showWhiteDays = (try? c.decodeIfPresent(Bool.self, forKey: .showWhiteDays)) ?? true
        self.prayerTimesEnabled = (try? c.decodeIfPresent(Bool.self, forKey: .prayerTimesEnabled)) ?? true
        self.prayerMethod = (try? c.decodeIfPresent(DeliPrayerMethod.self, forKey: .prayerMethod)) ?? .mabims
        self.prayerAsrMethod = (try? c.decodeIfPresent(DeliAsrMethod.self, forKey: .prayerAsrMethod)) ?? .standard
        let rawLoc = ((try? c.decodeIfPresent(String.self, forKey: .prayerLocationName)) ?? "Bangkok, Thailand")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        self.prayerLocationName = rawLoc.isEmpty ? "Bangkok, Thailand" : String(rawLoc.prefix(80))
        let rawLat = (try? c.decodeIfPresent(Double.self, forKey: .prayerLatitude)) ?? 13.7563
        self.prayerLatitude = max(-90.0, min(90.0, rawLat))
        let rawLng = (try? c.decodeIfPresent(Double.self, forKey: .prayerLongitude)) ?? 100.5018
        self.prayerLongitude = max(-180.0, min(180.0, rawLng))
        let rawTz = ((try? c.decodeIfPresent(String.self, forKey: .prayerTimezone)) ?? "Asia/Bangkok")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        self.prayerTimezone = rawTz.isEmpty ? "Asia/Bangkok" : String(rawTz.prefix(64))
        self.prayerNotifyBefore15 = (try? c.decodeIfPresent(Bool.self, forKey: .prayerNotifyBefore15)) ?? true
        self.prayerNotifyOnTime = (try? c.decodeIfPresent(Bool.self, forKey: .prayerNotifyOnTime)) ?? true
        self.prayerSoundEnabled = (try? c.decodeIfPresent(Bool.self, forKey: .prayerSoundEnabled)) ?? true
        self.ramadanModeEnabled = (try? c.decodeIfPresent(Bool.self, forKey: .ramadanModeEnabled)) ?? false
        self.ramadanFastMask = Self.sanitizeMask(try? c.decodeIfPresent(String.self, forKey: .ramadanFastMask))
        self.ramadanJuzMask = Self.sanitizeMask(try? c.decodeIfPresent(String.self, forKey: .ramadanJuzMask))
    }

    public static let `default` = DeliSettings()
}

public struct DeliWidgetSnapshot: Codable, Sendable {
    public var events: [CalendarEvent]
    public var templates: [EventTemplate]
    public var notes: [String: DailyNote]
    public var reflections: [String: WeeklyReflection]
    public var settings: DeliSettings
    public var updatedAt: Date

    public init(
        events: [CalendarEvent],
        templates: [EventTemplate] = EventTemplate.defaults,
        notes: [String: DailyNote],
        reflections: [String: WeeklyReflection],
        settings: DeliSettings,
        updatedAt: Date = Date()
    ) {
        self.events = events
        self.templates = templates
        self.notes = notes
        self.reflections = reflections
        self.settings = settings
        self.updatedAt = updatedAt
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.events = (try? c.decode([CalendarEvent].self, forKey: .events)) ?? []
        self.templates = (try? c.decodeIfPresent([EventTemplate].self, forKey: .templates)) ?? EventTemplate.defaults
        self.notes = (try? c.decode([String: DailyNote].self, forKey: .notes)) ?? [:]
        self.reflections = (try? c.decode([String: WeeklyReflection].self, forKey: .reflections)) ?? [:]
        self.settings = (try? c.decode(DeliSettings.self, forKey: .settings)) ?? .default
        self.updatedAt = (try? c.decode(Date.self, forKey: .updatedAt)) ?? Date()
    }

    public static var sample: DeliWidgetSnapshot {
        let now = "2027-01-01T09:00:00Z"
        return DeliWidgetSnapshot(
            events: [
                CalendarEvent(id: "ev-ny-morning", title: "Slow New Year Morning & Tea", startDate: "2027-01-01", endDate: "2027-01-01", allDay: false, startTime: "09:00", endTime: "10:30", category: .mist, icon: .sun, note: "Write 2027 themes without rushing.", createdAt: now),
                CalendarEvent(id: "ev-retreat", title: "Coastal Cabin Reset", startDate: "2027-01-02", endDate: "2027-01-04", allDay: true, category: .moss, icon: .compass, note: "Three quiet days by the water.", createdAt: now),
                CalendarEvent(id: "ev-deep-1", title: "Deep Work: Q1 Architecture", startDate: "2027-01-05", endDate: "2027-01-05", allDay: false, startTime: "09:00", endTime: "11:30", category: .sage, icon: .laptop, createdAt: now),
                CalendarEvent(id: "ev-workout-1", title: "Morning Strength", startDate: "2027-01-06", endDate: "2027-01-06", allDay: false, startTime: "07:30", endTime: "08:30", category: .clay, icon: .dumbbell, createdAt: now),
                CalendarEvent(id: "ev-coffee-maya", title: "Coffee with Maya", startDate: "2027-01-07", endDate: "2027-01-07", allDay: false, startTime: "15:30", endTime: "16:30", category: .sand, icon: .coffee, createdAt: now),
                CalendarEvent(id: "ev-sprint-week", title: "Design Studio Focus Week", startDate: "2027-01-11", endDate: "2027-01-14", allDay: true, category: .sage, icon: .palette, createdAt: now),
                CalendarEvent(id: "ev-winter-trip", title: "Kyoto Winter Trip", startDate: "2027-01-22", endDate: "2027-01-26", allDay: true, category: .moss, icon: .plane, createdAt: now),
            ],
            templates: EventTemplate.defaults,
            notes: [
                "2027-01-01": DailyNote(
                    date: "2027-01-01",
                    content: "Starting **2027** gently. Less rushing, more spacious mornings.",
                    mood: .rested,
                    checklist: [
                        ChecklistItem(id: "c1", text: "Set 3 quiet intentions for 2027", done: true),
                        ChecklistItem(id: "c2", text: "Pack light for the coast", done: true),
                        ChecklistItem(id: "c3", text: "Read 30 pages before sleep", done: false),
                    ],
                    updatedAt: now
                ),
                "2027-01-05": DailyNote(
                    date: "2027-01-05",
                    content: "Protecting the 09:00–11:30 window made the whole day feel unhurried.",
                    mood: .focused,
                    checklist: [
                        ChecklistItem(id: "c1", text: "Finish Q1 outline during deep work block", done: true),
                        ChecklistItem(id: "c2", text: "20-minute afternoon walk", done: true),
                        ChecklistItem(id: "c3", text: "Close laptop by 6:00pm", done: true),
                    ],
                    updatedAt: now
                ),
            ],
            reflections: [
                "2027-W01": WeeklyReflection(
                    weekId: "2027-W01",
                    wins: "Eased into 2027 with intention instead of a frantic list.",
                    drained: "Late-night scrolling on New Year's Eve.",
                    nextFocus: "Protect the first 2 hours of every weekday for deep work.",
                    rating: 5,
                    updatedAt: now
                ),
                "2027-W02": WeeklyReflection(
                    weekId: "2027-W02",
                    wins: "Returned from the cabin rested and kept two deep-work mornings intact.",
                    drained: "Back-to-back afternoon errands on Thursday.",
                    nextFocus: "Batch small errands into a single Friday window.",
                    rating: 4,
                    updatedAt: now
                ),
            ],
            settings: .default,
            updatedAt: Date()
        )
    }
}
