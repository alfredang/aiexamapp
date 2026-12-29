# Changelog

All notable changes to **TIA Exams** are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). The section matching the
`MARKETING_VERSION` being submitted is published verbatim as the App Store
**What's New** by the `ios-auto-release` CI pipeline (`scripts/ci_submit.py`); edits
land here, not in App Store Connect.

## [Unreleased]

## [1.9] - 2026-12-29 (build 23)

**What's New (user-facing):**
> AI Exams is now TIA Exams, with a new name and a new app icon in the same style as our other Tertiary apps. The Terms of use are now linked in Account.

### Changed
- New app icon: "TIA" over "Exams" on deep blue, matching TC LMS SG. It is drawn by
  `scripts/make_icon.swift`; the old answer-sheet SVG source is gone.
- The app is now called "TIA Exams" on the home screen and in the Face ID and lock messages
  (it was "AI Exams"). Build 22, with the new icon and the old name, was replaced before review.
- The App Store title is now "TIA Exams" (it was "Certificate Practice Exams"), matching Google
  Play. The subtitle stays "AI practice exams". Same build 23, resubmitted.

### Added
- Terms of use link in Account, under Privacy policy.

## [1.8] - 2026-12-04 (build 21)

**What's New (user-facing):**
> Unlock AI Exams with Face ID, and choose how long you stay signed in: 1, 3, 7 or 30 days.

### Added
- Face ID unlock (Touch ID on devices that have it, with your passcode as a fallback).
  Turn it on in Account > Security, or when asked after you sign in. When it is on,
  the app asks for Face ID when it opens and after 30 seconds or more in the background,
  including over an exam in progress. Sign out is always available on the lock screen.
- Stay signed in for 1, 3, 7 or 30 days (default 30), in Account > Security or on the
  sign-in screen. Account shows when your sign-in ends; changing it counts from now.
- Practice exams opened from the TC LMS app sign you in to the same account
  (`aiexams://signin` link). This starts working once the website's matching update is live.

### Unchanged
- Sign in with an emailed 6-digit code, Sign in with Apple, Sign in with Google, and
  password sign-in for the review account.

## [1.7] - 2026-11-23 (build 20)

**What's New (user-facing):**
> My Exams and History now refresh when you return to the app, so question counts and scores always match the website.

### Fixed
- My Exams and History reload whenever the app comes back to the foreground. Before, a list
  loaded before a question bank changed kept its old figures (CCAR-P showed 63 questions
  after the bank grew to 113) until you pulled to refresh.

## [1.6] - 2026-11-22 (build 19)

**What's New (user-facing):**
> Sign in with Google now lets you choose which Google account to use, so you can sign in with your work or personal account.

### Fixed
- Sign in with Google now lets you choose which Google account to use, so you can
  pick your work or personal account instead of being signed in to the last one.

## [1.5] - 2026-10-30 (build 18)

### Added
- Sign in with Apple and Sign in with Google, alongside the email code. Both use the
  same account as the Tertiary Exams website.

### Changed
- New look matching the Tertiary Exams website: Tertiary Exams logo, light theme
  only, blue launch screen and brand-blue accents throughout.

## [1.3] - 2026-10-25

### Added
- Sign in with a 6-digit code sent to your email — no password needed. Creating an
  account takes just your full name and email. Password sign-in is still available.
- History tab: best, average and latest score for each certification, the exam
  domains to focus on, and every attempt you've taken.
- Full score report after every attempt: correct/total with PASS or FAIL, results by
  exam domain (weakest first), and a review of every question against the answer key,
  filterable by All, Missed and Flagged. Retake in one tap.
- Exam mode now works like the live test: countdown timer, Flag for review, a Review
  Screen (Completed / Flagged / Incomplete) and automatic submission when time runs out.
- Practice mode: check each answer to see whether it's right, the explanation and its
  exam domain; jump to any question from the question grid.
- Multiple-select ("Select TWO answers") and sequencing questions.
- Resume an unfinished attempt straight from My Exams.

### Changed
- The app now focuses on taking the practice exams linked to your account. The catalog
  and free teasers were removed.
- Your session is stored in the iOS Keychain.

### Removed
- The role-gated staff features (expense/medical claims with camera receipt capture,
  timesheet clock in/out) shipped in 1.1 — they were built for the wrong app and belong
  in the separate **Tertiary HRMS** app. This app is exam practice only.

## [1.1] - 2026-07-03

### Added
- Staff tab (visible to staff, intern, and contractor accounts): submit expense and
  medical claims by photographing the receipt with the camera.
- Timesheet clock in/out for part-time contractors and interns, with live shift timer,
  weekly hours, and recent shifts.

## [1.0.1] - 2026-06-20

### Changed
- Renamed the app on the App Store to **Certificate Practice Exams** for clearer discovery.

## [1.0] - 2026-06-20

### Added
- Sign in / register and take practice exams against entitlements owned on the website.
- Browse the exam catalog and your purchased library.
- Practice mode with answer explanations; timed Exam mode.
- Free teaser attempts for previewing an exam.
- In-app account deletion (Account tab).
