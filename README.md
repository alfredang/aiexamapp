# TIA Exams iOS

Native SwiftUI client for Tertiary Exams mobile practice.

<a href="https://apps.apple.com/us/app/id6781995308">
  <img src="https://developer.apple.com/assets/elements/badges/download-on-the-app-store.svg" alt="Download on the App Store" height="48">
</a>

**Now live on the App Store** → [Certificate Practice Exams](https://apps.apple.com/us/app/id6781995308)

Android counterpart: [aiexamapp_android](https://github.com/alfredang/aiexamapp_android) — same design and features, live on [Google Play](https://play.google.com/store/apps/details?id=sg.com.tertiarycourses.aiexams) as `sg.com.tertiarycourses.aiexams`.

<p>
  <img src="docs/app-screenshot.png" alt="TIA Exams — My Exams" width="280">
</p>

## Scope

The app is for customers to take the practice exams they already own, on the move.
Buying, vouchers and account administration happen on the website; the app has no
catalog, checkout or admin features.

- Sign in with a 6-digit email code, **Sign in with Apple** or **Sign in with Google** (or a
  password); create an account with full name + email. Google runs through the website's own
  login in an ephemeral `ASWebAuthenticationSession` with PKCE (`/api/mobile/auth/google/*`),
  Apple through `/api/mobile/auth/apple` — see `AIExams/Services/SocialSignIn.swift`.
- **Face ID unlock** (Touch ID / passcode fallback) — optional, offered once after sign-in;
  locks on launch and after 30 s or more in the background, over everything including a
  running exam (`AIExams/Views/LockView.swift`).
- **Stay signed in** for 1, 3, 7 or 30 days (default 30), chosen on the sign-in screen or in
  Account (`AIExams/Services/SessionPolicy.swift`).
- **TC LMS hand-off** — `aiexams://signin?ticket=…` signs in as the LMS learner
  (`/api/mobile/auth/ticket`).
- **My Exams** — every practice exam linked to the account, with best/latest score and
  one tap into **Exam mode** (timed) or **Practice mode**; resume unfinished attempts.
- **Exam mode** — countdown, Flag for review, Review Screen, auto-submit at time-up.
- **Practice mode** — check each answer for the explanation and exam domain.
- **Results** — PASS/FAIL, per-domain breakdown, full answer review, Retake.
- **History** — best/average/latest per certification and every attempt.
- **Account** — Security (stay signed in, Face ID), sign out, delete account, privacy policy, terms of use.

## Build

The Xcode project is generated with XcodeGen:

```sh
xcodegen generate
xcodebuild -project AIExams.xcodeproj -scheme AIExams -destination 'generic/platform=iOS Simulator' build CODE_SIGNING_ALLOWED=NO
```

### Test

Unit tests (`AIExamsTests`, session and lock timing) and UI tests (`AIExamsUITests`, the
sign-in screen) run on iPhone and iPad simulators:

```sh
xcodebuild test -project AIExams.xcodeproj -scheme AIExams \
  -destination 'platform=iOS Simulator,name=AI Exams iPhone 17 Pro Max' \
  -destination 'platform=iOS Simulator,name=AI Exams iPad Pro 13' -derivedDataPath build/test
```

### Install on a connected iPhone

```sh
xcodebuild -project AIExams.xcodeproj -scheme AIExams -configuration Debug \
  -destination 'id=<device-udid>' -allowProvisioningUpdates -derivedDataPath build
xcrun devicectl device install app --device <device-udid> \
  build/Build/Products/Debug-iphoneos/AIExams.app
```

The app points at `https://exams.tertiaryinfotech.com` by default in `AIExams/Services/APIClient.swift`.
