import Foundation

public enum PrayerSlotId: String, Codable, CaseIterable, Identifiable, Sendable {
    case fajr
    case sunrise
    case dhuhr
    case asr
    case maghrib
    case isha

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .fajr: return "Fajr"
        case .sunrise: return "Sunrise"
        case .dhuhr: return "Dhuhr"
        case .asr: return "Asr"
        case .maghrib: return "Maghrib"
        case .isha: return "Isha"
        }
    }

    public var sfSymbol: String {
        switch self {
        case .fajr: return "moon.stars"
        case .sunrise: return "sunrise"
        case .dhuhr: return "sun.max"
        case .asr: return "sun.haze"
        case .maghrib: return "sunset"
        case .isha: return "moon"
        }
    }

    public var isObligatory: Bool {
        self != .sunrise
    }
}

public struct PrayerSlot: Identifiable, Equatable, Sendable {
    public let id: PrayerSlotId
    public let label: String
    public let sfSymbol: String
    public let isObligatory: Bool
    public let time24: String
    public let formatted12h: String
    public let minutesFromMidnight: Int
    public let targetDate: Date
}

public struct DailyPrayerSchedule: Equatable, Sendable {
    public let dateKey: String
    public let timezoneId: String
    public let slots: [PrayerSlot]

    public var obligatorySlots: [PrayerSlot] {
        slots.filter(\.isObligatory)
    }
}

public struct NextPrayerCountdown: Equatable, Sendable {
    public let prayer: PrayerSlot
    public let targetDate: Date
    public let isTomorrow: Bool
    public let isWithin15Min: Bool
    public let remainingSeconds: Int
    public let scheduleToday: DailyPrayerSchedule
}

public struct PrayerNotificationTriggerItem: Equatable, Sendable {
    public let identifier: String
    public let triggerDate: Date
    public let title: String
    public let body: String
    public let isBefore15: Bool
}

public enum DeliPrayerTimes {
    private static func deg2rad(_ d: Double) -> Double { d * .pi / 180.0 }
    private static func rad2deg(_ r: Double) -> Double { r * 180.0 / .pi }

    private static func julianDate(year: Int, month: Int, day: Int) -> Double {
        var y = year
        var m = month
        if m <= 2 {
            y -= 1
            m += 12
        }
        let a = floor(Double(y) / 100.0)
        let b = 2.0 - a + floor(a / 4.0)
        return floor(365.25 * Double(y + 4716))
            + floor(30.6001 * Double(m + 1))
            + Double(day) + b - 1524.5
    }

    private static func sunPosition(jd: Double) -> (declination: Double, eqTime: Double) {
        let d = jd - 2451545.0
        var g = (357.529 + 0.98560028 * d).truncatingRemainder(dividingBy: 360.0)
        if g < 0 { g += 360.0 }
        var q = (280.459 + 0.98564736 * d).truncatingRemainder(dividingBy: 360.0)
        if q < 0 { q += 360.0 }

        var l = (q + 1.915 * sin(deg2rad(g)) + 0.020 * sin(deg2rad(2.0 * g)))
            .truncatingRemainder(dividingBy: 360.0)
        if l < 0 { l += 360.0 }

        let e = 23.439 - 0.00000036 * d
        let raRad = atan2(cos(deg2rad(e)) * sin(deg2rad(l)), cos(deg2rad(l)))
        var raHours = rad2deg(raRad) / 15.0
        if raHours < 0 { raHours += 24.0 }

        let decl = rad2deg(asin(sin(deg2rad(e)) * sin(deg2rad(l))))
        var eqt = q / 15.0 - raHours
        if eqt > 12.0 { eqt -= 24.0 }
        if eqt < -12.0 { eqt += 24.0 }
        return (decl, eqt)
    }

    private static func hourAngle(latitude: Double, declination: Double, altitudeDeg: Double) -> Double {
        let latRad = deg2rad(latitude)
        let decRad = deg2rad(declination)
        let altRad = deg2rad(altitudeDeg)
        let cosH = (sin(altRad) - sin(latRad) * sin(decRad)) / (cos(latRad) * cos(decRad))
        let clamped = max(-1.0, min(1.0, cosH))
        return rad2deg(acos(clamped)) / 15.0
    }

    private static func asrHourAngle(latitude: Double, declination: Double, shadowFactor: Double) -> Double {
        let latRad = deg2rad(latitude)
        let decRad = deg2rad(declination)
        let angle = atan(1.0 / (shadowFactor + tan(abs(latRad - decRad))))
        return hourAngle(latitude: latitude, declination: declination, altitudeDeg: rad2deg(angle))
    }

    private static func resolvedTimeZone(_ id: String) -> TimeZone {
        TimeZone(identifier: id) ?? .current
    }

    private static func calendar(for tz: TimeZone) -> Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz
        return cal
    }

    private static func format12h(minutes: Int) -> (time24: String, formatted12h: String) {
        let wrapped = ((minutes % 1440) + 1440) % 1440
        let h24 = wrapped / 60
        let m = wrapped % 60
        let time24 = String(format: "%02d:%02d", h24, m)
        let period = h24 >= 12 ? "pm" : "am"
        let h12 = h24 % 12 == 0 ? 12 : h24 % 12
        let formatted12h = String(format: "%d:%02d %@", h12, m, period)
        return (time24, formatted12h)
    }

    public static func schedule(for date: Date, settings: DeliSettings) -> DailyPrayerSchedule {
        let tz = resolvedTimeZone(settings.prayerTimezone)
        let cal = calendar(for: tz)
        let comps = cal.dateComponents([.year, .month, .day], from: date)
        let year = comps.year ?? 2027
        let month = comps.month ?? 1
        let day = comps.day ?? 1
        let dateKey = String(format: "%04d-%02d-%02d", year, month, day)

        var noonComps = DateComponents()
        noonComps.year = year
        noonComps.month = month
        noonComps.day = day
        noonComps.hour = 12
        noonComps.minute = 0
        noonComps.second = 0
        noonComps.timeZone = tz
        let localNoon = cal.date(from: noonComps) ?? date
        let tzOffsetHours = Double(tz.secondsFromGMT(for: localNoon)) / 3600.0

        let lat = max(-90.0, min(90.0, settings.prayerLatitude))
        let lng = max(-180.0, min(180.0, settings.prayerLongitude))
        let jd = julianDate(year: year, month: month, day: day) - lng / (15.0 * 24.0)
        let (decl, eqTime) = sunPosition(jd: jd)

        let solarNoon = 12.0 + tzOffsetHours - lng / 15.0 - eqTime
        let sunriseDelta = hourAngle(latitude: lat, declination: decl, altitudeDeg: -0.833)
        let fajrDelta = hourAngle(latitude: lat, declination: decl, altitudeDeg: -settings.prayerMethod.fajrAngle)
        let asrDelta = asrHourAngle(latitude: lat, declination: decl, shadowFactor: settings.prayerAsrMethod.shadowFactor)

        let fajrHours = solarNoon - fajrDelta
        let sunriseHours = solarNoon - sunriseDelta
        let dhuhrHours = solarNoon + 2.0 / 60.0 // 2-minute post-zenith safety buffer
        let asrHours = solarNoon + asrDelta
        let maghribHours = solarNoon + sunriseDelta

        let ishaHours: Double
        if let fixedMin = settings.prayerMethod.ishaFixedMinutes {
            ishaHours = maghribHours + Double(fixedMin) / 60.0
        } else {
            let ishaAngle = settings.prayerMethod.ishaAngle ?? 18.0
            let ishaDelta = hourAngle(latitude: lat, declination: decl, altitudeDeg: -ishaAngle)
            ishaHours = solarNoon + ishaDelta
        }

        let rawHours: [(PrayerSlotId, Double)] = [
            (.fajr, fajrHours),
            (.sunrise, sunriseHours),
            (.dhuhr, dhuhrHours),
            (.asr, asrHours),
            (.maghrib, maghribHours),
            (.isha, ishaHours),
        ]

        var midnightComps = DateComponents()
        midnightComps.year = year
        midnightComps.month = month
        midnightComps.day = day
        midnightComps.hour = 0
        midnightComps.minute = 0
        midnightComps.second = 0
        midnightComps.timeZone = tz
        let startOfDay = cal.date(from: midnightComps) ?? date

        let slots: [PrayerSlot] = rawHours.map { id, hours in
            let totalMins = max(0, min(1439, Int((hours * 60.0).rounded())))
            let (t24, t12) = format12h(minutes: totalMins)
            let slotDate = startOfDay.addingTimeInterval(TimeInterval(totalMins * 60))
            return PrayerSlot(
                id: id,
                label: id.label,
                sfSymbol: id.sfSymbol,
                isObligatory: id.isObligatory,
                time24: t24,
                formatted12h: t12,
                minutesFromMidnight: totalMins,
                targetDate: slotDate
            )
        }

        return DailyPrayerSchedule(dateKey: dateKey, timezoneId: tz.identifier, slots: slots)
    }

    public static func nextCountdown(from now: Date = Date(), settings: DeliSettings) -> NextPrayerCountdown {
        let todaySchedule = schedule(for: now, settings: settings)

        if let upcoming = todaySchedule.obligatorySlots.first(where: { $0.targetDate > now }) {
            let diff = max(0, Int(upcoming.targetDate.timeIntervalSince(now)))
            return NextPrayerCountdown(
                prayer: upcoming,
                targetDate: upcoming.targetDate,
                isTomorrow: false,
                isWithin15Min: diff <= 15 * 60,
                remainingSeconds: diff,
                scheduleToday: todaySchedule
            )
        }

        let tz = resolvedTimeZone(settings.prayerTimezone)
        let cal = calendar(for: tz)
        let tomorrowDate = cal.date(byAdding: .day, value: 1, to: now) ?? now.addingTimeInterval(86400)
        let tomorrowSchedule = schedule(for: tomorrowDate, settings: settings)
        let tomorrowFajr = tomorrowSchedule.obligatorySlots.first ?? todaySchedule.obligatorySlots[0]
        let diff = max(0, Int(tomorrowFajr.targetDate.timeIntervalSince(now)))

        return NextPrayerCountdown(
            prayer: tomorrowFajr,
            targetDate: tomorrowFajr.targetDate,
            isTomorrow: true,
            isWithin15Min: diff <= 15 * 60,
            remainingSeconds: diff,
            scheduleToday: todaySchedule
        )
    }

    public static func upcomingNotificationTriggers(
        from now: Date = Date(),
        days: Int = 5,
        settings: DeliSettings
    ) -> [PrayerNotificationTriggerItem] {
        guard settings.prayerTimesEnabled,
              settings.prayerNotifyBefore15 || settings.prayerNotifyOnTime else {
            return []
        }

        let tz = resolvedTimeZone(settings.prayerTimezone)
        let cal = calendar(for: tz)
        var items: [PrayerNotificationTriggerItem] = []

        for dayOffset in 0..<max(1, days) {
            guard let dayDate = cal.date(byAdding: .day, value: dayOffset, to: now) else { continue }
            let sched = schedule(for: dayDate, settings: settings)
            for slot in sched.obligatorySlots {
                if settings.prayerNotifyBefore15 {
                    let reminderDate = slot.targetDate.addingTimeInterval(-15 * 60)
                    if reminderDate > now.addingTimeInterval(2) {
                        items.append(
                            PrayerNotificationTriggerItem(
                                identifier: "deli-prayer-\(sched.dateKey)-\(slot.id.rawValue)-15m",
                                triggerDate: reminderDate,
                                title: "15 min until \(slot.label) · \(slot.formatted12h)",
                                body: "\(settings.prayerLocationName) — prepare quietly for \(slot.label) prayer.",
                                isBefore15: true
                            )
                        )
                    }
                }

                if settings.prayerNotifyOnTime {
                    if slot.targetDate > now.addingTimeInterval(2) {
                        items.append(
                            PrayerNotificationTriggerItem(
                                identifier: "deli-prayer-\(sched.dateKey)-\(slot.id.rawValue)-ontime",
                                triggerDate: slot.targetDate,
                                title: "Time for \(slot.label) Prayer · \(slot.formatted12h)",
                                body: "\(settings.prayerLocationName) — it is now time for \(slot.label).",
                                isBefore15: false
                            )
                        )
                    }
                }
            }
        }

        return Array(items.sorted { $0.triggerDate < $1.triggerDate }.prefix(54))
    }

    public static func qiblaBearing(latitude: Double, longitude: Double) -> (bearingDeg: Double, cardinal: String, distanceKm: Int) {
        let kaabaLat = 21.422487
        let kaabaLng = 39.826206
        let lat = max(-90.0, min(90.0, latitude))
        let lng = max(-180.0, min(180.0, longitude))

        let phi1 = deg2rad(lat)
        let phi2 = deg2rad(kaabaLat)
        let dLam = deg2rad(kaabaLng - lng)

        let y = sin(dLam) * cos(phi2)
        let x = cos(phi1) * sin(phi2) - sin(phi1) * cos(phi2) * cos(dLam)
        var brg = rad2deg(atan2(y, x)).truncatingRemainder(dividingBy: 360.0)
        if brg < 0 { brg += 360.0 }

        let dPhi = phi2 - phi1
        let a = sin(dPhi / 2) * sin(dPhi / 2) + cos(phi1) * cos(phi2) * sin(dLam / 2) * sin(dLam / 2)
        let c = 2 * atan2(sqrt(a), sqrt(max(0.0, 1.0 - a)))
        let distKm = Int((6371.0 * c).rounded())

        let dirs = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
        let idx = Int((brg / 22.5).rounded()) % 16
        return ((brg * 10).rounded() / 10, dirs[idx], distKm)
    }
}
