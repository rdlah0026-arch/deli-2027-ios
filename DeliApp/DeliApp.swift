import SwiftUI
import FirebaseCore
import GoogleSignIn

@main
struct DeliApp: App {
    @State private var store: PlannerStore
    @State private var deepLinkDate: String? = nil

    init() {
        FirebaseApp.configure()
        _store = State(initialValue: PlannerStore())
    }

    var body: some Scene {
        WindowGroup {
            ContentView(store: store, deepLinkDate: $deepLinkDate)
                .preferredColorScheme(.light)
                .onOpenURL { url in
                    if GIDSignIn.sharedInstance.handle(url) {
                        return
                    }
                    // Handle WidgetKit deep links: deli2027://date/2027-01-01 or deli2027://prayers
                    if url.scheme == "deli2027" {
                        if url.host == "date" {
                            let dateKey = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                            if dateKey.count == 10 {
                                deepLinkDate = dateKey
                            }
                        } else if url.host == "prayers" {
                            if !store.settings.prayerTimesEnabled {
                                var next = store.settings
                                next.prayerTimesEnabled = true
                                Task { await store.updateSettings(next) }
                            }
                            deepLinkDate = DeliDates.effectiveTodayKey()
                        }
                    }
                }
        }
        #if os(macOS)
        .defaultSize(width: 980, height: 760)
        #endif
    }
}
