import Foundation

public struct WeekDescriptor: Identifiable, Equatable, Sendable {
    public var id: String { weekId }
    public let weekId: String // 2027-W01 .. 2027-W53
    public let weekNumber: Int
    public let days: [String] // 7 YYYY-MM-DD keys
    public let startKey: String
    public let endKey: String
    public let label: String
}

public struct MonthDayCell: Identifiable, Equatable, Sendable {
    public var id: String { key }
    public let key: String
    public let dayNumber: Int
    public let inCurrentMonth: Bool
}

public struct MonthWeekRow: Identifiable, Equatable, Sendable {
    public var id: String { week.weekId }
    public let week: WeekDescriptor
    public let days: [MonthDayCell]
}

public struct MultiDayBand: Identifiable, Equatable, Sendable {
    public var id: String { "\(event.id)-\(startCol)-\(lane)" }
    public let event: CalendarEvent
    public let startCol: Int
    public let endCol: Int
    public let span: Int
    public let lane: Int
    public let continuesLeft: Bool
    public let continuesRight: Bool
}

public enum DeliDates {
    public static let plannerYear = 2027

    public static let monthNames = [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]

    public static let monthShort = [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun",
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ]

    private static var utcCalendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }

    public static func weekdayLabels(weekStart: Int) -> [String] {
        weekStart == 1
            ? ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
            : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    }

    public static func weekdayInitials(weekStart: Int) -> [String] {
        weekStart == 1
            ? ["M", "T", "W", "T", "F", "S", "S"]
            : ["S", "M", "T", "W", "T", "F", "S"]
    }

    public static func toDateKey(year: Int, monthIndex: Int, day: Int) -> String {
        String(format: "%04d-%02d-%02d", year, monthIndex + 1, day)
    }

    public static func parseDateKey(_ key: String) -> (year: Int, monthIndex: Int, day: Int) {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return (plannerYear, 0, 1) }
        return (parts[0], parts[1] - 1, parts[2])
    }

    public static func utcDate(from key: String) -> Date {
        let (y, m, d) = parseDateKey(key)
        var comps = DateComponents()
        comps.year = y
        comps.month = m + 1
        comps.day = d
        comps.hour = 12
        return utcCalendar.date(from: comps) ?? Date()
    }

    public static func key(from utcDate: Date) -> String {
        let c = utcCalendar.dateComponents([.year, .month, .day], from: utcDate)
        return toDateKey(year: c.year ?? plannerYear, monthIndex: (c.month ?? 1) - 1, day: c.day ?? 1)
    }

    public static func addDays(_ dateKey: String, delta: Int) -> String {
        let base = utcDate(from: dateKey)
        let shifted = utcCalendar.date(byAdding: .day, value: delta, to: base) ?? base
        return key(from: shifted)
    }

    /// 0 = Sunday .. 6 = Saturday
    public static func dayOfWeek(_ dateKey: String) -> Int {
        let wd = utcCalendar.component(.weekday, from: utcDate(from: dateKey))
        return wd - 1
    }

    public static func daysInMonth(year: Int = plannerYear, monthIndex: Int) -> Int {
        let d = utcDate(from: toDateKey(year: year, monthIndex: monthIndex, day: 1))
        return utcCalendar.range(of: .day, in: .month, for: d)?.count ?? 30
    }

    /// Uses real local date when in 2027, or anchors calmly to 2027-01-01 before 2027.
    public static func effectiveTodayKey(referenceDate: Date = Date()) -> String {
        let localCal = Calendar.current
        let c = localCal.dateComponents([.year, .month, .day], from: referenceDate)
        if c.year == plannerYear, let m = c.month, let d = c.day {
            return toDateKey(year: plannerYear, monthIndex: m - 1, day: d)
        }
        return "2027-01-01"
    }

    public static func formatLongDate(_ dateKey: String) -> String {
        let f = DateFormatter()
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "EEEE, MMMM d, yyyy"
        return f.string(from: utcDate(from: dateKey))
    }

    public static func formatWeekdayShort(_ dateKey: String) -> String {
        let f = DateFormatter()
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "EEE"
        return f.string(from: utcDate(from: dateKey))
    }

    public static func formatWeekdayFull(_ dateKey: String) -> String {
        let f = DateFormatter()
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "EEEE"
        return f.string(from: utcDate(from: dateKey))
    }

    public static func formatShortDate(_ dateKey: String) -> String {
        let (_, m, d) = parseDateKey(dateKey)
        return "\(monthShort[max(0, min(11, m))]) \(d)"
    }

    public static func formatTime(_ hhmm: String?) -> String {
        guard let hhmm, !hhmm.isEmpty else { return "" }
        let parts = hhmm.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return hhmm }
        let h = parts[0], m = parts[1]
        let suffix = h >= 12 ? "pm" : "am"
        let h12 = h % 12 == 0 ? 12 : h % 12
        return m == 0 ? "\(h12)\(suffix)" : String(format: "%d:%02d%@", h12, m, suffix)
    }

    public static func all2027Weeks(weekStart: Int) -> [WeekDescriptor] {
        let jan1 = "2027-01-01"
        let dow = dayOfWeek(jan1) // Friday = 5
        let offset = (dow - weekStart + 7) % 7
        let firstStart = addDays(jan1, delta: -offset)

        return (0..<53).map { i in
            let startKey = addDays(firstStart, delta: i * 7)
            let days = (0..<7).map { addDays(startKey, delta: $0) }
            let endKey = days[6]
            let weekNum = i + 1
            let weekId = String(format: "2027-W%02d", weekNum)
            let sp = parseDateKey(startKey)
            let ep = parseDateKey(endKey)
            let label: String
            if sp.year != ep.year {
                label = "\(monthShort[sp.monthIndex]) \(sp.day), \(sp.year) – \(monthShort[ep.monthIndex]) \(ep.day), \(ep.year)"
            } else if sp.monthIndex == ep.monthIndex {
                label = "\(monthShort[sp.monthIndex]) \(sp.day) – \(ep.day), \(ep.year)"
            } else {
                label = "\(monthShort[sp.monthIndex]) \(sp.day) – \(monthShort[ep.monthIndex]) \(ep.day), \(ep.year)"
            }
            return WeekDescriptor(
                weekId: weekId,
                weekNumber: weekNum,
                days: days,
                startKey: startKey,
                endKey: endKey,
                label: label
            )
        }
    }

    public static func monthWeeks(monthIndex: Int, weekStart: Int) -> [MonthWeekRow] {
        let firstKey = toDateKey(year: plannerYear, monthIndex: monthIndex, day: 1)
        let lastKey = toDateKey(year: plannerYear, monthIndex: monthIndex, day: daysInMonth(monthIndex: monthIndex))
        return all2027Weeks(weekStart: weekStart)
            .filter { $0.endKey >= firstKey && $0.startKey <= lastKey }
            .map { week in
                let cells = week.days.map { k -> MonthDayCell in
                    let p = parseDateKey(k)
                    return MonthDayCell(
                        key: k,
                        dayNumber: p.day,
                        inCurrentMonth: p.year == plannerYear && p.monthIndex == monthIndex
                    )
                }
                return MonthWeekRow(week: week, days: cells)
            }
    }

    public static func diffDays(_ startKey: String, _ endKey: String) -> Int {
        let a = utcDate(from: startKey)
        let b = utcDate(from: endKey)
        return Int(((b.timeIntervalSince(a)) / 86400.0).rounded())
    }

    public static func matchesRecurrence(anchorKey: String, candidateKey: String, rule: DeliRecurrenceRule) -> Bool {
        if candidateKey < anchorKey { return false }
        if candidateKey == anchorKey { return true }
        switch rule {
        case .none:
            return false
        case .daily:
            return true
        case .weekdays:
            let dow = dayOfWeek(candidateKey)
            return (1...5).contains(dow)
        case .mon_thu:
            let dow = dayOfWeek(candidateKey)
            return dow == 1 || dow == 4
        case .weekly:
            return diffDays(anchorKey, candidateKey) % 7 == 0
        case .biweekly:
            return diffDays(anchorKey, candidateKey) % 14 == 0
        case .monthly:
            return parseDateKey(candidateKey).day == parseDateKey(anchorKey).day
        }
    }

    public static func occurs(event: CalendarEvent, on dateKey: String) -> Bool {
        if event.recurrence == .none {
            return event.startDate <= dateKey && event.endDate >= dateKey
        }
        let until: String
        if let u = event.recurrenceUntil, u >= event.startDate {
            until = u
        } else {
            until = "2027-12-31"
        }
        let span = min(14, max(0, diffDays(event.startDate, event.endDate)))
        for off in 0...span {
            let occStart = off == 0 ? dateKey : addDays(dateKey, delta: -off)
            if occStart < event.startDate || occStart > until { continue }
            if matchesRecurrence(anchorKey: event.startDate, candidateKey: occStart, rule: event.recurrence) {
                return true
            }
        }
        return false
    }

    public static func events(on dateKey: String, from allEvents: [CalendarEvent]) -> [CalendarEvent] {
        allEvents
            .filter { occurs(event: $0, on: dateKey) }
            .sorted { a, b in
                if a.isMultiDay != b.isMultiDay { return a.isMultiDay }
                if a.allDay != b.allDay { return a.allDay }
                return (a.startTime ?? "99:99") < (b.startTime ?? "99:99")
            }
    }

    public static func layoutMultiDayBands(weekDays: [String], events: [CalendarEvent]) -> [MultiDayBand] {
        guard let weekStart = weekDays.first, let weekEnd = weekDays.last else { return [] }
        let overlapping = events
            .filter { $0.isMultiDay && $0.startDate <= weekEnd && $0.endDate >= weekStart }
            .sorted { a, b in
                if a.startDate != b.startDate { return a.startDate < b.startDate }
                return a.endDate > b.endDate
            }

        var laneEnds: [Int] = []
        var bands: [MultiDayBand] = []

        for ev in overlapping {
            let clampedStart = max(ev.startDate, weekStart)
            let clampedEnd = min(ev.endDate, weekEnd)
            guard let sCol = weekDays.firstIndex(of: clampedStart),
                  let eCol = weekDays.firstIndex(of: clampedEnd) else { continue }

            var assigned = -1
            for lane in 0..<laneEnds.count where laneEnds[lane] < sCol {
                assigned = lane
                laneEnds[lane] = eCol
                break
            }
            if assigned == -1 {
                assigned = laneEnds.count
                laneEnds.append(eCol)
            }

            bands.append(MultiDayBand(
                event: ev,
                startCol: sCol,
                endCol: eCol,
                span: eCol - sCol + 1,
                lane: assigned,
                continuesLeft: ev.startDate < weekStart,
                continuesRight: ev.endDate > weekEnd
            ))
        }
        return bands
    }
}
