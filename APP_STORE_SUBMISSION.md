# deli · 2027 — Apple App Store Submission Playbook

This project (`deli-apple`) is pre-hardened to pass **Apple App Store Review** on the first submission:

- **Native SwiftUI + WidgetKit** (`DeliApp` + `DeliWidgets` Home Screen Small/Medium/Large & iPhone Lock Screen widgets) — satisfies **Guideline 4.2 (Minimum Functionality)**.
- **Works 100% Offline Without Forced Login** — satisfies **Guideline 5.1.1 (Data Collection & Storage)**.
- **Sign in with Apple + Sign in with Google** (`AppleSignInCoordinator.swift`, `DeliApp.entitlements`) — satisfies **Guideline 4.8 (Login Services)**.
- **In-App Account & Cloud Data Deletion** (`SettingsSheet.swift` → *Delete Account & Cloud Data*) — satisfies **Guideline 5.1.1(v) (Account Deletion)**.
- **Apple Required-Reason API Privacy Manifests** (`DeliApp/PrivacyInfo.xcprivacy` & `DeliWidgets/PrivacyInfo.xcprivacy`) — declares `CA92.1` App Group `UserDefaults` access.
- **Automatic Export Compliance** (`ITSAppUsesNonExemptEncryption = NO` in `DeliApp/Info.plist`) — skips encryption hold on TestFlight & App Store builds.
- **Live Privacy Policy & Support Pages** — already live at `https://deli-planner.cloud.run/privacy` and `https://deli-planner.cloud.run/support`.

---

## Free \$0 Option — Build & Sideload `.ipa` Without a \$99 Apple Account

If you do **not** want to pay Apple's \$99/year fee, `.github/workflows/ios-appstore.yml` automatically builds two **free downloadable `.ipa` files** on GitHub's cloud `macos-15` runner with **zero secrets required**:

1. Create a GitHub repository (note: **public** GitHub repositories get **unlimited free `macos-15` Actions minutes**; private repos use your free monthly GitHub Actions quota) and push the contents of `deli-apple` so `.github/workflows/ios-appstore.yml` is at the repo root.
2. Open **GitHub → Actions → Build deli 2027 Free Sideload .ipa & App Store Connect**. The workflow runs automatically on every push to `main`/`master` (or click **Run workflow**).
3. When finished (~4–6 minutes), scroll to **Artifacts** and download **`deli-2027-free-sideload-ipa`** (or push a git tag like `v1.0.0` to attach raw `.ipa` files directly to **GitHub Releases**):
   - **`deli-2027-sideload-with-widgets.ipa`** — Full native SwiftUI app **plus** Small, Medium, Large & Lock Screen WidgetKit widgets (*uses 2 of your 10 free weekly Apple App IDs in SideStore / AltStore*).
   - **`deli-2027-sideload-lite.ipa`** — Single-App-ID edition without app extensions (*uses only 1 free App ID; ideal for Sideloadly or when your 10-ID weekly quota is nearly full*).
4. Install onto your iPhone using any free Apple ID:
   - **SideStore** *(recommended — auto-refreshes the 7-day free Apple certificate on-device over Wi-Fi)*: Unzip in iPhone **Files** → open **SideStore → My Apps → `+`** → pick `deli-2027-sideload-with-widgets.ipa` → **Keep App Extensions**.
   - **AltStore**: Open **AltStore → My Apps → `+`** → pick `deli-2027-sideload-with-widgets.ipa`.
   - **Sideloadly** *(Windows / Mac)*: Connect iPhone, drag `deli-2027-sideload-lite.ipa` (or `-with-widgets.ipa`) into Sideloadly, sign with your free Apple ID, then trust your Apple ID once under **iPhone Settings → General → VPN & Device Management**.

---

## Step 1 — Paid Public App Store: Register Bundle IDs in Apple Developer Portal

1. Sign in at **https://developer.apple.com/account** (Apple Developer Program — \$99 USD/year).
2. Go to **Certificates, Identifiers & Profiles → Identifiers**:
   - **App Groups (`+`)**: Register `group.com.deli.planner2027` (or `group.com.<yourname>.deli2027` if already taken).
   - **App ID 1 (`+`)**: Register `com.deli.planner2027` (`DeliApp`) with capabilities:
     - **App Groups** → attach `group.com.deli.planner2027`
     - **Sign in with Apple** → Enabled (Primary App ID)
   - **App ID 2 (`+`)**: Register `com.deli.planner2027.widgets` (`DeliWidgets`) with capabilities:
     - **App Groups** → attach `group.com.deli.planner2027`
3. In **Firebase Console** (`https://console.firebase.google.com/project/atlantean-scarab-stpdm/authentication/providers`):
   - Under **Authentication → Sign-in method**, click **Add new provider → Apple → Enable → Save** so Firebase accepts native iOS Sign in with Apple tokens alongside Google Sign-In.

---

## Step 2A — Publishing From a Mac With Xcode 16 (5 Minutes)

```bash
brew install xcodegen
cd deli-apple
xcodegen generate
open Deli2027.xcodeproj
```

1. Select **Deli2027** in Xcode's left sidebar:
   - Click **DeliApp → Signing & Capabilities** → select your **Team**.
   - Click **DeliWidgets → Signing & Capabilities** → select the **same Team**.
2. In the top toolbar, set destination to **Any iOS Device (arm64)**.
3. Click **Product → Archive**.
4. When the Organizer window opens, click **Distribute App → App Store Connect → Upload**.
5. Within 5–10 minutes your build appears inside **App Store Connect → TestFlight & App Store**!

---

## Step 2B — Publishing Without a Mac (GitHub Actions Cloud Builder)

If you are on Windows, Linux, or iPad, `.github/workflows/ios-appstore.yml` also supports signed App Store uploads on GitHub's cloud `macos-15` runner:

1. Push the contents of `deli-apple` to a private GitHub repository.
2. In **App Store Connect → Users and Access → Integrations → App Store Connect API**, generate an **App Manager** API Key (`.p8` file) and note its **Issuer ID** and **Key ID**.
3. Add these repository secrets under **GitHub Repo → Settings → Secrets and variables → Actions**:
   - `APPLE_TEAM_ID`: Your 10-character Apple Developer Team ID
   - `BUILD_CERTIFICATE_BASE64`: Base64-encoded Apple Distribution `.p12` certificate
   - `P12_PASSWORD`: Password for the `.p12` file
   - `KEYCHAIN_PASSWORD`: Any random temporary password string
   - `APP_PROVISION_PROFILE_BASE64`: Base64-encoded App Store `.mobileprovision` for `com.deli.planner2027`
   - `WIDGET_PROVISION_PROFILE_BASE64`: Base64-encoded App Store `.mobileprovision` for `com.deli.planner2027.widgets`
   - `APPSTORE_ISSUER_ID`, `APPSTORE_KEY_ID`, `APPSTORE_PRIVATE_KEY` (contents of `AuthKey_XXXX.p8`)
4. Open **GitHub → Actions → Build deli 2027 Free Sideload .ipa & App Store Connect → Run workflow** → check **Sign & upload to TestFlight / App Store Connect**.

---

## Step 3 — Copy-Paste App Store Connect Listing Metadata

Create a new App in **https://appstoreconnect.apple.com** and paste these ready-made fields:

- **Name**: `deli · 2027 Calm Planner`
- **Subtitle** *(30 chars max)*: `Calendar, Notes & Prayer Time`
- **Primary Category**: `Productivity` *(Secondary: `Lifestyle`)*
- **Age Rating**: `4+` (No objectionable content, no ads, no unrestricted web access)
- **Privacy Policy URL**: `https://deli-planner.cloud.run/privacy`
- **Support URL**: `https://deli-planner.cloud.run/support`
- **Marketing URL**: `https://deli-planner.cloud.run`
- **Keywords** *(100 chars max)*: `2027,planner,calendar,daily notes,weekly reflection,hijri,prayer times,qibla,ramadan,widgets,minimal`

### Promotional Text
> A serene, pure-white 2027 planner uniting your monthly calendar, daily notes, weekly reflections, optional Hijri dates, Qibla compass, and live prayer countdown widgets.

### App Description
> deli · 2027 is a calm, minimal, ad-free personal planner designed to help you move through 2027 with clarity and intention.
>
> CALM 2027 CALENDAR & RECURRING EVENTS
> • Clean monthly grid with expandable inline week-row drawers—view events and write daily notes without leaving your month view.
> • Multi-day spanning event bands, custom color categories, minimal fine-line icons, reusable templates, and recurring schedules (Daily, Weekdays, Weekly, Biweekly, Monthly, Mondays & Thursdays).
> • 2027 Year Poster view highlighting busy days and weekly reflection streaks at a glance.
>
> DAILY NOTES & WEEKLY REFLECTIONS
> • Date-linked Daily Notes with mood/energy tags and a focused Daily 3 checklist that saves immediately as you type.
> • Dedicated Weekly Reflection workspace with structured prompts (Wins & Highlights, Lessons Learned, Focus for Next Week) and 1–5 weekly ratings.
>
> OPTIONAL ISLAMIC CALENDAR, QIBLA & PRAYER COUNTDOWN
> • Globally adjustable Hijri calendar (Umm al-Qura, Tabular, Astronomical) with ±2 day local moon-sighting offset and sacred observance highlights.
> • Offline astronomical solar Muslim prayer times (Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha) with Qibla bearing to Makkah and optional 15-minute-before and on-time local notifications.
> • Ramadan 2027 (1448 AH) mode with 30-day fasting and 30-Juz Qur'an progress tracking.
>
> HOME SCREEN & LOCK SCREEN WIDGETS
> • Includes Small, Medium, Large, and iPhone Lock Screen widgets for both your 2027 Calendar/Daily 3 and a live second-by-second Prayer Countdown timer.
>
> PRIVATE & OFFLINE-FIRST
> • Works completely offline on your device with no account required. Optional Sign in with Apple or Google keeps your 2027 planner synced across iPhone, iPad, Mac, and web. Zero ads, zero tracking.

---

## Step 4 — App Store Connect "App Privacy" Nutrition Label Answers

- **Do you or your third-party partners collect data from this app?** → **Yes** *(only when the user optionally signs in for Cloud Sync)*
- Select the following 4 data types (all marked **App Functionality only**, **Linked to User**, **NOT used for Tracking**):
  1. **Contact Info → Name**
  2. **Contact Info → Email Address**
  3. **Identifiers → User ID**
  4. **User Content → Other User Content** *(cloud-synced calendar events, daily notes, and weekly reflections)*

### App Review Notes (Paste into App Store Review Information → Notes)
> No sign-in is required to use deli · 2027: all calendar scheduling, recurring events, templates, daily notes, checklists, weekly reflections, Islamic Hijri dates, Qibla bearing, local prayer times, 15-minute/on-time notifications, and Home Screen/Lock Screen widgets work immediately offline.
>
> Optional Cloud Sync is available in Settings (top-right slider icon) via both Sign in with Apple and Sign in with Google. When signed in, users can permanently delete their account and all cloud data anytime via Settings → Account & Cloud Sync → Delete Account & Cloud Data.
