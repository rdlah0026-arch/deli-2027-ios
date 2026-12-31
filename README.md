# deli · 2027 — Universal Apple App (iOS, iPadOS & macOS) + WidgetKit

Native SwiftUI companion app and **Small, Medium, and Large** WidgetKit widgets for **deli · 2027**, pre-configured to sync in real time with your live web app (**https://deli-planner.cloud.run**) via Firebase Auth (Google Sign-In) and your named Firestore Enterprise database (`deli-2027-db` in project `atlantean-scarab-stpdm`).

## Included Widgets (`DeliWidgets`)

### 1. `deli · 2027` Calendar Widgets (`DeliCalendarWidget`)
- **Small Widget (`systemSmall`)**: Calm Today card featuring weekday, date numeral, optional Hijri date, mood pill, next scheduled event, and Daily 3 completion dots.
- **Medium Widget (`systemMedium`)**: Two-column split showing month/date/mood on the left and today's top events + Daily 3 checklist on the right.
- **Large Widget (`systemLarge`)**: Full serene monthly mini-calendar with your chosen Today marker style (Underline, Outline, or Filled), event & daily-note indicator dots, reflection-week highlights, and a bottom Today strip.
- **iPhone Lock Screen Widgets**: Circular, Rectangular, and Inline accessory widgets.

### 2. `deli · Prayer Countdown` Widgets (`DeliPrayerWidget`)
- **Live Home Screen & Lock Screen Countdown**: Uses Apple's SpringBoard-driven `Text(targetDate, style: .timer)` for a zero-battery second-by-second countdown to the next obligatory Muslim prayer (`Fajr`, `Dhuhr`, `Asr`, `Maghrib`, `Isha`) on a pure `#FFFFFF` white canvas.
- **Small, Medium, Large & Lock Screen Sizes**: Highlights when a prayer is **≤15 minutes away** and displays your local 5-prayer (plus `Sunrise`) timetable.
- **15-Min Before & On-Time Local Alerts**: `PrayerNotificationManager` automatically schedules native iOS/macOS notifications 15 minutes before prayer time and at exact prayer time based on your selected city and calculation standard (defaulting to `Bangkok, Thailand` · `MABIMS`).

Every edit in **deli** automatically writes an updated snapshot to the shared App Group (`group.com.deli.planner2027`), reschedules local prayer alerts, and refreshes all widgets via `WidgetCenter.shared.reloadAllTimelines()`.

## Free \$0 `.ipa` Builder (SideStore / AltStore / Sideloadly) & App Store Kit
- **Free \$0 Cloud `.ipa` Build (No Mac & No \$99 Apple Account)**: Push this folder to GitHub — `.github/workflows/ios-appstore.yml` automatically builds two downloadable `.ipa` artifacts (`deli-2027-sideload-with-widgets.ipa` and `deli-2027-sideload-lite.ipa`) with **zero secrets required**, ready to sideload with **SideStore**, **AltStore**, or **Sideloadly**.
- **Public Apple App Store Submission**: See **[APP_STORE_SUBMISSION.md](APP_STORE_SUBMISSION.md)** for the full App Store Review checklist (Sign in with Apple, offline-first persistence, in-app account deletion, `PrivacyInfo.xcprivacy` manifests, copy-paste App Store Connect metadata, and TestFlight upload steps).

---

## Building on Your Mac with Xcode

> **Requires:** macOS 14+ and Xcode 16+ (targeting iOS 17+ / iPadOS 17+ / macOS 14+).

### 1. Copy `deli-apple` to your Mac and generate the Xcode project
Install [XcodeGen](https://github.com/yonaskolb/XcodeGen) (one-time) and generate `Deli2027.xcodeproj`:

```bash
brew install xcodegen
cd deli-apple
xcodegen generate
open Deli2027.xcodeproj
```

### 2. Add Poppins Font Files (Optional — automatic system fallback included)
`Info.plist` is already configured for **Poppins** (`Poppins-Regular.ttf`, `Poppins-Medium.ttf`, `Poppins-SemiBold.ttf`).
1. Download **Poppins** from Google Fonts (`https://fonts.google.com/specimen/Poppins`).
2. Drag `Poppins-Regular.ttf`, `Poppins-Medium.ttf`, and `Poppins-SemiBold.ttf` into Xcode and check **both** `DeliApp` and `DeliWidgets` under **Target Membership**.
*(If omitted, `DeliTypography` gracefully falls back to Apple's clean system font.)*

### 3. Select Your Apple Developer Team & App Group
1. In Xcode, select the **Deli2027** project → **DeliApp** target → **Signing & Capabilities** → pick your personal **Team** (a free Apple ID works for installing onto your own iPhone/iPad/Mac).
2. Repeat on the **DeliWidgets** target using the **same Team**.
3. If Xcode says `com.deli.planner2027` or `group.com.deli.planner2027` is unavailable under your Team, update the Bundle Identifier prefix and App Group string in both entitlements files and `Shared/Utilities/AppGroupStore.swift` (and update the bundle ID in Firebase Console if changed).

### 4. Run & Add Widgets
1. Select your iPhone, iPad, or **My Mac** destination in Xcode and press **⌘R**.
2. Sign in with the same Google Account you use on **https://deli-planner.cloud.run** — your 2027 events, daily notes, moods, Daily 3 intentions, weekly reflections, and settings sync immediately.
3. On iPhone/iPad: long-press the Home Screen → **Edit → Add Widget → deli · 2027** → choose **Small**, **Medium**, or **Large**.
4. On Mac: right-click the Desktop → **Edit Widgets → deli · 2027** → add **Small**, **Medium**, or **Large**.
