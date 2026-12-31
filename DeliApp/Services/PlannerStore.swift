import AuthenticationServices
import Foundation
import Observation
import FirebaseAuth
import FirebaseCore
import FirebaseFirestore
import GoogleSignIn
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

@Observable
@MainActor
public final class PlannerStore {
    public var events: [CalendarEvent]
    public var templates: [EventTemplate]
    public var notes: [String: DailyNote]
    public var reflections: [String: WeeklyReflection]
    public var settings: DeliSettings

    public var currentUser: User? = nil
    public var isSaving: Bool = false
    public var isDeletingAccount: Bool = false
    public var errorBanner: String? = nil

    private let databaseId = "deli-2027-db"
    private var authHandle: AuthStateDidChangeListenerHandle?
    private var listeners: [ListenerRegistration] = []
    private var seededUids: Set<String> = []
    private let appleSignInCoordinator = AppleSignInCoordinator()

    private var db: Firestore {
        Firestore.firestore(database: databaseId)
    }

    public init() {
        let cached = AppGroupStore.loadSnapshot()
        self.events = cached.events
        self.templates = cached.templates
        self.notes = cached.notes
        self.reflections = cached.reflections
        self.settings = cached.settings
        syncWidgetSnapshot()
        PrayerNotificationManager.shared.reschedule(settings: settings)
        startAuthListener()
    }

    public func startAuthListener() {
        guard authHandle == nil else { return }
        authHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.handleAuthChange(user: user)
            }
        }
    }

    private func handleAuthChange(user: User?) {
        detachFirestoreListeners()
        currentUser = user

        guard let user else {
            // Preserve local offline planner entries so deli works 100% offline without forcing account creation
            let local = AppGroupStore.loadSnapshot()
            events = local.events
            templates = local.templates
            notes = local.notes
            reflections = local.reflections
            settings = local.settings
            syncWidgetSnapshot()
            PrayerNotificationManager.shared.reschedule(settings: settings)
            return
        }

        let uid = user.uid

        // 1. User Settings (+ initial seed on very first sign-in)
        let settingsListener = db.collection("userSettings").document(uid)
            .addSnapshotListener { [weak self] snap, err in
                Task { @MainActor in
                    guard let self, !self.isDeletingAccount else { return }
                    if let err {
                        self.errorBanner = "Sync error: \(err.localizedDescription)"
                        return
                    }
                    guard let snap, snap.exists, let data = snap.data() else {
                        if !self.seededUids.contains(uid) {
                            self.seededUids.insert(uid)
                            await self.seedNewUser(uid: uid)
                        }
                        return
                    }
                    let rawOffset = data["islamicDayOffset"] as? Int ?? 0
                    let rawLat = (data["prayerLatitude"] as? NSNumber)?.doubleValue ?? 13.7563
                    let rawLng = (data["prayerLongitude"] as? NSNumber)?.doubleValue ?? 100.5018
                    self.settings = DeliSettings(
                        theme: .light,
                        accent: DeliAccent(rawValue: data["accent"] as? String ?? "sage") ?? .sage,
                        fontPairing: DeliFontPairing(rawValue: data["fontPairing"] as? String ?? "sans") ?? .sans,
                        todayMarker: DeliTodayMarker(rawValue: data["todayMarker"] as? String ?? "filled") ?? .filled,
                        weekStart: data["weekStart"] as? Int ?? 0,
                        islamicCalendarEnabled: data["islamicCalendarEnabled"] as? Bool ?? false,
                        islamicMethod: DeliIslamicMethod(rawValue: data["islamicMethod"] as? String ?? "umalqura") ?? .umalqura,
                        islamicDayOffset: max(-2, min(2, rawOffset)),
                        showIslamicEvents: data["showIslamicEvents"] as? Bool ?? true,
                        showWhiteDays: data["showWhiteDays"] as? Bool ?? true,
                        prayerTimesEnabled: data["prayerTimesEnabled"] as? Bool ?? true,
                        prayerMethod: DeliPrayerMethod(rawValue: data["prayerMethod"] as? String ?? "mabims") ?? .mabims,
                        prayerAsrMethod: DeliAsrMethod(rawValue: data["prayerAsrMethod"] as? String ?? "standard") ?? .standard,
                        prayerLocationName: data["prayerLocationName"] as? String ?? "Bangkok, Thailand",
                        prayerLatitude: rawLat,
                        prayerLongitude: rawLng,
                        prayerTimezone: data["prayerTimezone"] as? String ?? "Asia/Bangkok",
                        prayerNotifyBefore15: data["prayerNotifyBefore15"] as? Bool ?? true,
                        prayerNotifyOnTime: data["prayerNotifyOnTime"] as? Bool ?? true,
                        prayerSoundEnabled: data["prayerSoundEnabled"] as? Bool ?? true,
                        ramadanModeEnabled: data["ramadanModeEnabled"] as? Bool ?? false,
                        ramadanFastMask: data["ramadanFastMask"] as? String ?? String(repeating: "0", count: 30),
                        ramadanJuzMask: data["ramadanJuzMask"] as? String ?? String(repeating: "0", count: 30)
                    )
                    self.syncWidgetSnapshot()
                    PrayerNotificationManager.shared.reschedule(settings: self.settings)
                }
            }

        // 2. Events (filtered strictly by ownerId)
        let eventsListener = db.collection("events")
            .whereField("ownerId", isEqualTo: uid)
            .addSnapshotListener { [weak self] snap, err in
                Task { @MainActor in
                    guard let self, !self.isDeletingAccount else { return }
                    if let err {
                        self.errorBanner = "Could not load events: \(err.localizedDescription)"
                        return
                    }
                    self.events = snap?.documents.map { doc in
                        let d = doc.data()
                        return CalendarEvent(
                            id: doc.documentID,
                            title: d["title"] as? String ?? "",
                            startDate: d["startDate"] as? String ?? "2027-01-01",
                            endDate: d["endDate"] as? String ?? (d["startDate"] as? String ?? "2027-01-01"),
                            allDay: d["allDay"] as? Bool ?? false,
                            startTime: d["startTime"] as? String,
                            endTime: d["endTime"] as? String,
                            category: DeliCategory(rawValue: d["category"] as? String ?? "sage") ?? .sage,
                            icon: DeliEventIcon(rawValue: d["icon"] as? String ?? "none") ?? .none,
                            note: d["note"] as? String,
                            recurrence: DeliRecurrenceRule(rawValue: d["recurrence"] as? String ?? "none") ?? .none,
                            recurrenceUntil: d["recurrenceUntil"] as? String,
                            externalUid: d["externalUid"] as? String,
                            sourcePlatform: (d["sourcePlatform"] as? String).flatMap(DeliCalendarSourcePlatform.init(rawValue:)),
                            createdAt: d["createdAt"] as? String ?? ""
                        )
                    } ?? []
                    self.syncWidgetSnapshot()
                }
            }

        // 3. Templates
        let templatesListener = db.collection("templates")
            .whereField("ownerId", isEqualTo: uid)
            .addSnapshotListener { [weak self] snap, _ in
                Task { @MainActor in
                    guard let self, !self.isDeletingAccount else { return }
                    self.templates = snap?.documents.map { doc in
                        let d = doc.data()
                        return EventTemplate(
                            id: doc.documentID,
                            name: d["name"] as? String ?? "",
                            title: d["title"] as? String ?? "",
                            allDay: d["allDay"] as? Bool ?? false,
                            startTime: d["startTime"] as? String,
                            endTime: d["endTime"] as? String,
                            category: DeliCategory(rawValue: d["category"] as? String ?? "sage") ?? .sage,
                            icon: DeliEventIcon(rawValue: d["icon"] as? String ?? "none") ?? .none
                        )
                    } ?? EventTemplate.defaults
                    self.syncWidgetSnapshot()
                }
            }

        // 4. Daily Notes
        let notesListener = db.collection("dailyNotes")
            .whereField("ownerId", isEqualTo: uid)
            .addSnapshotListener { [weak self] snap, _ in
                Task { @MainActor in
                    guard let self, !self.isDeletingAccount else { return }
                    var map: [String: DailyNote] = [:]
                    for doc in snap?.documents ?? [] {
                        let d = doc.data()
                        guard let dateKey = d["date"] as? String else { continue }
                        let rawList = d["checklist"] as? [[String: Any]] ?? []
                        let checklist: [ChecklistItem] = (0..<3).map { i in
                            let item = i < rawList.count ? rawList[i] : [:]
                            return ChecklistItem(
                                id: "c\(i + 1)",
                                text: item["text"] as? String ?? "",
                                done: item["done"] as? Bool ?? false
                            )
                        }
                        map[dateKey] = DailyNote(
                            date: dateKey,
                            content: d["content"] as? String ?? "",
                            mood: (d["mood"] as? String).flatMap(DeliMood.init(rawValue:)),
                            checklist: checklist,
                            updatedAt: d["updatedAt"] as? String ?? ""
                        )
                    }
                    self.notes = map
                    self.syncWidgetSnapshot()
                }
            }

        // 5. Weekly Reflections
        let reflectionsListener = db.collection("weeklyReflections")
            .whereField("ownerId", isEqualTo: uid)
            .addSnapshotListener { [weak self] snap, _ in
                Task { @MainActor in
                    guard let self, !self.isDeletingAccount else { return }
                    var map: [String: WeeklyReflection] = [:]
                    for doc in snap?.documents ?? [] {
                        let d = doc.data()
                        guard let weekId = d["weekId"] as? String else { continue }
                        map[weekId] = WeeklyReflection(
                            weekId: weekId,
                            wins: d["wins"] as? String ?? "",
                            drained: d["drained"] as? String ?? "",
                            nextFocus: d["nextFocus"] as? String ?? "",
                            rating: d["rating"] as? Int,
                            updatedAt: d["updatedAt"] as? String ?? ""
                        )
                    }
                    self.reflections = map
                    self.syncWidgetSnapshot()
                }
            }

        listeners = [settingsListener, eventsListener, templatesListener, notesListener, reflectionsListener]
    }

    private func detachFirestoreListeners() {
        listeners.forEach { $0.remove() }
        listeners.removeAll()
    }

    public func syncWidgetSnapshot() {
        let snapshot = DeliWidgetSnapshot(
            events: events,
            templates: templates,
            notes: notes,
            reflections: reflections,
            settings: settings,
            updatedAt: Date()
        )
        AppGroupStore.saveSnapshot(snapshot)
    }

    // MARK: - Sign in with Apple (App Store Review Guideline 4.8)

    public func signInWithApple() async -> User? {
        if let existing = Auth.auth().currentUser { return existing }
        do {
            let applePayload = try await appleSignInCoordinator.performSignIn()
            let credential = OAuthProvider.appleCredential(
                withIDToken: applePayload.idToken,
                rawNonce: applePayload.rawNonce,
                fullName: applePayload.fullName
            )
            let authResult = try await Auth.auth().signIn(with: credential)
            if let fullName = applePayload.fullName {
                let formatted = PersonNameComponentsFormatter().string(from: fullName)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                if !formatted.isEmpty, (authResult.user.displayName ?? "").isEmpty {
                    let changeReq = authResult.user.createProfileChangeRequest()
                    changeReq.displayName = formatted
                    try? await changeReq.commitChanges()
                }
            }
            errorBanner = nil
            return authResult.user
        } catch let authErr as ASAuthorizationError where authErr.code == .canceled {
            return nil
        } catch {
            errorBanner = "Sign in with Apple failed: \(error.localizedDescription)"
            return nil
        }
    }

    // MARK: - Sign in with Google

    public func signInWithGoogle() async -> User? {
        if let existing = Auth.auth().currentUser { return existing }
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            errorBanner = "Missing Firebase CLIENT_ID in GoogleService-Info.plist."
            return nil
        }

        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config

        do {
            #if os(iOS)
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let rootVC = windowScene.windows.first(where: \.isKeyWindow)?.rootViewController else {
                errorBanner = "Could not locate active window for Google Sign-In."
                return nil
            }
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
            #elseif os(macOS)
            guard let window = NSApplication.shared.keyWindow ?? NSApplication.shared.windows.first else {
                errorBanner = "Could not locate active window for Google Sign-In."
                return nil
            }
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: window)
            #endif

            guard let idToken = result.user.idToken?.tokenString else {
                errorBanner = "Google Sign-In did not return an ID token."
                return nil
            }
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: result.user.accessToken.tokenString
            )
            let authResult = try await Auth.auth().signIn(with: credential)
            errorBanner = nil
            return authResult.user
        } catch {
            errorBanner = "Sign-in cancelled or failed: \(error.localizedDescription)"
            return nil
        }
    }

    public func signOut() {
        do {
            try Auth.auth().signOut()
            GIDSignIn.sharedInstance.signOut()
            errorBanner = nil
        } catch {
            errorBanner = error.localizedDescription
        }
    }

    // MARK: - In-App Account & Cloud Data Deletion (App Store Review Guideline 5.1.1(v))

    public func deleteAccountAndCloudData() async -> Bool {
        guard let user = Auth.auth().currentUser else { return false }
        let uid = user.uid
        isDeletingAccount = true
        isSaving = true
        detachFirestoreListeners()

        defer {
            isDeletingAccount = false
            isSaving = false
        }

        do {
            // 1. Delete all user-owned documents across every Firestore collection
            let collections = ["events", "templates", "dailyNotes", "weeklyReflections"]
            for col in collections {
                let snap = try await db.collection(col).whereField("ownerId", isEqualTo: uid).getDocuments()
                if !snap.documents.isEmpty {
                    let batch = db.batch()
                    for doc in snap.documents {
                        batch.deleteDocument(doc.reference)
                    }
                    try await batch.commit()
                }
            }
            try? await db.collection("userSettings").document(uid).delete()

            // 2. Delete the Firebase Authentication user record (re-authenticating if required by Firebase)
            do {
                try await user.delete()
            } catch let err as NSError where err.code == AuthErrorCode.requiresRecentLogin.rawValue {
                let usesApple = user.providerData.contains { $0.providerID == "apple.com" }
                if usesApple {
                    let applePayload = try await appleSignInCoordinator.performSignIn()
                    let cred = OAuthProvider.appleCredential(
                        withIDToken: applePayload.idToken,
                        rawNonce: applePayload.rawNonce,
                        fullName: applePayload.fullName
                    )
                    try await user.reauthenticate(with: cred)
                } else if let clientID = FirebaseApp.app()?.options.clientID {
                    GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
                    #if os(iOS)
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let rootVC = scene.windows.first(where: \.isKeyWindow)?.rootViewController {
                        let res = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
                        if let idTok = res.user.idToken?.tokenString {
                            let cred = GoogleAuthProvider.credential(
                                withIDToken: idTok,
                                accessToken: res.user.accessToken.tokenString
                            )
                            try await user.reauthenticate(with: cred)
                        }
                    }
                    #elseif os(macOS)
                    if let win = NSApplication.shared.keyWindow ?? NSApplication.shared.windows.first {
                        let res = try await GIDSignIn.sharedInstance.signIn(withPresenting: win)
                        if let idTok = res.user.idToken?.tokenString {
                            let cred = GoogleAuthProvider.credential(
                                withIDToken: idTok,
                                accessToken: res.user.accessToken.tokenString
                            )
                            try await user.reauthenticate(with: cred)
                        }
                    }
                    #endif
                }
                try await user.delete()
            }

            GIDSignIn.sharedInstance.signOut()
            seededUids.remove(uid)
            AppGroupStore.clearSnapshot()
            let fresh = DeliWidgetSnapshot.sample
            events = fresh.events
            templates = fresh.templates
            notes = fresh.notes
            reflections = fresh.reflections
            settings = fresh.settings
            currentUser = nil
            syncWidgetSnapshot()
            errorBanner = nil
            return true
        } catch {
            errorBanner = "Could not complete account deletion: \(error.localizedDescription)"
            handleAuthChange(user: Auth.auth().currentUser)
            return false
        }
    }

    // MARK: - Offline-First CRUD + Real-Time Firestore Cloud Sync When Signed In

    public func saveEvent(_ event: CalendarEvent) async {
        if let idx = events.firstIndex(where: { $0.id == event.id }) {
            events[idx] = event
        } else {
            events.append(event)
        }
        syncWidgetSnapshot()

        guard let user = Auth.auth().currentUser else { return }
        let now = ISO8601DateFormatter().string(from: Date())
        let payload = eventPayload(ownerId: user.uid, event: event, updatedAt: now)
        isSaving = true
        defer { isSaving = false }
        do {
            try await db.collection("events").document(event.id).setData(payload)
        } catch {
            errorBanner = error.localizedDescription
        }
    }

    public func deleteEvent(id: String) async {
        events.removeAll { $0.id == id }
        syncWidgetSnapshot()

        guard Auth.auth().currentUser != nil else { return }
        isSaving = true
        defer { isSaving = false }
        do {
            try await db.collection("events").document(id).delete()
        } catch {
            errorBanner = error.localizedDescription
        }
    }

    public func applyTemplate(_ tpl: EventTemplate, on dateKey: String) async {
        let ev = CalendarEvent(
            id: "ev-\(UUID().uuidString.prefix(10).lowercased())",
            title: tpl.title,
            startDate: dateKey,
            endDate: dateKey,
            allDay: tpl.allDay,
            startTime: tpl.allDay ? nil : tpl.startTime,
            endTime: tpl.allDay ? nil : tpl.endTime,
            category: tpl.category,
            icon: tpl.icon
        )
        await saveEvent(ev)
    }

    public func saveNote(_ note: DailyNote) async {
        var updated = note
        updated.updatedAt = ISO8601DateFormatter().string(from: Date())
        notes[note.date] = updated
        syncWidgetSnapshot()

        guard let user = Auth.auth().currentUser else { return }
        let docId = "\(user.uid)_\(note.date)"
        let payload = notePayload(ownerId: user.uid, note: updated)
        isSaving = true
        defer { isSaving = false }
        do {
            try await db.collection("dailyNotes").document(docId).setData(payload)
        } catch {
            errorBanner = error.localizedDescription
        }
    }

    public func saveReflection(_ reflection: WeeklyReflection) async {
        var updated = reflection
        updated.updatedAt = ISO8601DateFormatter().string(from: Date())
        reflections[reflection.weekId] = updated
        syncWidgetSnapshot()

        guard let user = Auth.auth().currentUser else { return }
        let docId = "\(user.uid)_\(reflection.weekId)"
        let payload = reflectionPayload(ownerId: user.uid, reflection: updated)
        isSaving = true
        defer { isSaving = false }
        do {
            try await db.collection("weeklyReflections").document(docId).setData(payload)
        } catch {
            errorBanner = error.localizedDescription
        }
    }

    public func updateSettings(_ next: DeliSettings) async {
        settings = next
        syncWidgetSnapshot()
        PrayerNotificationManager.shared.reschedule(settings: next)
        guard let user = Auth.auth().currentUser else { return }
        let now = ISO8601DateFormatter().string(from: Date())
        let payload = settingsPayload(ownerId: user.uid, settings: next, updatedAt: now)
        try? await db.collection("userSettings").document(user.uid).setData(payload)
    }

    // MARK: - Firestore Payload Builders (matching firestore.rules 1-to-1)

    private func settingsPayload(ownerId: String, settings s: DeliSettings, updatedAt: String) -> [String: Any] {
        let loc = s.prayerLocationName.trimmingCharacters(in: .whitespacesAndNewlines)
        let tz = s.prayerTimezone.trimmingCharacters(in: .whitespacesAndNewlines)
        return [
            "ownerId": ownerId,
            "theme": s.theme.rawValue,
            "accent": s.accent.rawValue,
            "fontPairing": s.fontPairing.rawValue,
            "todayMarker": s.todayMarker.rawValue,
            "weekStart": s.weekStart,
            "islamicCalendarEnabled": s.islamicCalendarEnabled,
            "islamicMethod": s.islamicMethod.rawValue,
            "islamicDayOffset": max(-2, min(2, s.islamicDayOffset)),
            "showIslamicEvents": s.showIslamicEvents,
            "showWhiteDays": s.showWhiteDays,
            "prayerTimesEnabled": s.prayerTimesEnabled,
            "prayerMethod": s.prayerMethod.rawValue,
            "prayerAsrMethod": s.prayerAsrMethod.rawValue,
            "prayerLocationName": loc.isEmpty ? "Bangkok, Thailand" : String(loc.prefix(80)),
            "prayerLatitude": max(-90.0, min(90.0, s.prayerLatitude)),
            "prayerLongitude": max(-180.0, min(180.0, s.prayerLongitude)),
            "prayerTimezone": tz.isEmpty ? "Asia/Bangkok" : String(tz.prefix(64)),
            "prayerNotifyBefore15": s.prayerNotifyBefore15,
            "prayerNotifyOnTime": s.prayerNotifyOnTime,
            "prayerSoundEnabled": s.prayerSoundEnabled,
            "ramadanModeEnabled": s.ramadanModeEnabled,
            "ramadanFastMask": s.ramadanFastMask,
            "ramadanJuzMask": s.ramadanJuzMask,
            "initialized": true,
            "updatedAt": String(updatedAt.prefix(40)),
        ]
    }

    private func eventPayload(ownerId: String, event: CalendarEvent, updatedAt: String) -> [String: Any] {
        let safeEnd = max(event.startDate, event.endDate)
        var map: [String: Any] = [
            "ownerId": ownerId,
            "title": String(event.title.trimmingCharacters(in: .whitespacesAndNewlines).prefix(160)),
            "startDate": event.startDate,
            "endDate": safeEnd,
            "allDay": event.allDay,
            "category": event.category.rawValue,
            "icon": event.icon.rawValue,
            "createdAt": String(event.createdAt.prefix(40)),
            "updatedAt": String(updatedAt.prefix(40)),
        ]
        if !event.allDay, let s = event.startTime, !s.isEmpty { map["startTime"] = s }
        if !event.allDay, let e = event.endTime, !e.isEmpty { map["endTime"] = e }
        if let n = event.note?.trimmingCharacters(in: .whitespacesAndNewlines), !n.isEmpty {
            map["note"] = String(n.prefix(500))
        }
        if event.recurrence != .none {
            map["recurrence"] = event.recurrence.rawValue
            if let u = event.recurrenceUntil, u >= event.startDate {
                map["recurrenceUntil"] = u
            }
        }
        if let ext = event.externalUid?.trimmingCharacters(in: .whitespacesAndNewlines), !ext.isEmpty {
            map["externalUid"] = String(ext.prefix(180))
        }
        if let plat = event.sourcePlatform {
            map["sourcePlatform"] = plat.rawValue
        }
        return map
    }

    private func notePayload(ownerId: String, note: DailyNote) -> [String: Any] {
        let items: [[String: Any]] = (0..<3).map { i in
            let item = i < note.checklist.count ? note.checklist[i] : ChecklistItem(id: "c\(i + 1)")
            return [
                "id": "c\(i + 1)",
                "text": String(item.text.prefix(200)),
                "done": item.done,
            ]
        }
        var map: [String: Any] = [
            "ownerId": ownerId,
            "date": note.date,
            "content": String(note.content.prefix(10000)),
            "checklist": items,
            "updatedAt": String(note.updatedAt.prefix(40)),
        ]
        if let mood = note.mood {
            map["mood"] = mood.rawValue
        }
        return map
    }

    private func reflectionPayload(ownerId: String, reflection: WeeklyReflection) -> [String: Any] {
        var map: [String: Any] = [
            "ownerId": ownerId,
            "weekId": reflection.weekId,
            "wins": String(reflection.wins.prefix(10000)),
            "drained": String(reflection.drained.prefix(10000)),
            "nextFocus": String(reflection.nextFocus.prefix(10000)),
            "updatedAt": String(reflection.updatedAt.prefix(40)),
        ]
        if let r = reflection.rating, (1...5).contains(r) {
            map["rating"] = r
        }
        return map
    }

    private func seedNewUser(uid: String) async {
        let now = ISO8601DateFormatter().string(from: Date())
        let currentEvents = events.isEmpty ? DeliWidgetSnapshot.sample.events : events
        let currentTemplates = templates.isEmpty ? EventTemplate.defaults : templates
        let currentNotes = notes.isEmpty ? DeliWidgetSnapshot.sample.notes : notes
        let currentReflections = reflections.isEmpty ? DeliWidgetSnapshot.sample.reflections : reflections
        let batch = db.batch()

        batch.setData(
            settingsPayload(ownerId: uid, settings: settings, updatedAt: now),
            forDocument: db.collection("userSettings").document(uid)
        )

        for tpl in currentTemplates {
            var map: [String: Any] = [
                "ownerId": uid,
                "name": tpl.name,
                "title": tpl.title,
                "allDay": tpl.allDay,
                "category": tpl.category.rawValue,
                "icon": tpl.icon.rawValue,
                "createdAt": now,
            ]
            if !tpl.allDay, let s = tpl.startTime { map["startTime"] = s }
            if !tpl.allDay, let e = tpl.endTime { map["endTime"] = e }
            batch.setData(map, forDocument: db.collection("templates").document("\(uid)_\(tpl.id)"))
        }

        for ev in currentEvents {
            let docId = ev.id.hasPrefix("ev-") ? ev.id : "\(uid)_\(ev.id)"
            batch.setData(
                eventPayload(ownerId: uid, event: ev, updatedAt: now),
                forDocument: db.collection("events").document(docId)
            )
        }

        for note in currentNotes.values {
            var n = note
            n.updatedAt = now
            batch.setData(
                notePayload(ownerId: uid, note: n),
                forDocument: db.collection("dailyNotes").document("\(uid)_\(note.date)")
            )
        }

        for refl in currentReflections.values {
            var r = refl
            r.updatedAt = now
            batch.setData(
                reflectionPayload(ownerId: uid, reflection: r),
                forDocument: db.collection("weeklyReflections").document("\(uid)_\(refl.weekId)")
            )
        }

        try? await batch.commit()
    }
}
