import Foundation
import UserNotifications

@MainActor
public final class PrayerNotificationManager {
    public static let shared = PrayerNotificationManager()

    private let identifierPrefix = "deli-prayer-"

    private init() {}

    public func reschedule(settings: DeliSettings) {
        let center = UNUserNotificationCenter.current()

        center.getPendingNotificationRequests { [identifierPrefix] requests in
            let oldIds = requests
                .map(\.identifier)
                .filter { $0.hasPrefix(identifierPrefix) }
            if !oldIds.isEmpty {
                center.removePendingNotificationRequests(withIdentifiers: oldIds)
            }

            guard settings.prayerTimesEnabled,
                  settings.prayerNotifyBefore15 || settings.prayerNotifyOnTime else {
                return
            }

            center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                guard granted else { return }
                let triggers = DeliPrayerTimes.upcomingNotificationTriggers(
                    from: Date(),
                    days: 5,
                    settings: settings
                )

                for item in triggers {
                    let content = UNMutableNotificationContent()
                    content.title = item.title
                    content.body = item.body
                    if settings.prayerSoundEnabled {
                        content.sound = .default
                    }
                    let comps = Calendar.current.dateComponents(
                        [.year, .month, .day, .hour, .minute, .second],
                        from: item.triggerDate
                    )
                    let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                    let req = UNNotificationRequest(
                        identifier: item.identifier,
                        content: content,
                        trigger: trigger
                    )
                    center.add(req)
                }
            }
        }
    }

    public func sendTestAlert(isBefore15: Bool, settings: DeliSettings) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            let countdown = DeliPrayerTimes.nextCountdown(from: Date(), settings: settings)
            let slot = countdown.prayer

            let content = UNMutableNotificationContent()
            if isBefore15 {
                content.title = "15 min until \(slot.label) · \(slot.formatted12h)"
                content.body = "\(settings.prayerLocationName) — preview of your 15-minute prayer reminder."
            } else {
                content.title = "Time for \(slot.label) Prayer · \(slot.formatted12h)"
                content.body = "\(settings.prayerLocationName) — preview of your on-time prayer alert."
            }
            if settings.prayerSoundEnabled {
                content.sound = .default
            }

            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1.5, repeats: false)
            let req = UNNotificationRequest(
                identifier: "deli-prayer-test-\(isBefore15 ? "15m" : "ontime")",
                content: content,
                trigger: trigger
            )
            center.add(req)
        }
    }
}
