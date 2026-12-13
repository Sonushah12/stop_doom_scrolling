# Unscroll

Formerly BrainBloom. Users can switch the launcher name and icon between Unscroll, Stillpoint and BrainBloom in Settings (Android).

A private, offline-first Flutter wellbeing app built from the supplied Brainrot analysis. Android is the primary implementation and device-verification target. The original `D:\getx_boilerplate-main` template remains unchanged.

## Implemented offline experience

- Six-step onboarding with honest estimates, a named companion, optional permission explanations and real Android app selection.
- A growing companion with five emotional states and collection milestones.
- Focus sessions with saved absolute end times, process-restart recovery, exactly-once completion credit and early-ending confirmation.
- Recurring routines, weekdays, overnight rules, enable/disable, editing and deletion.
- Android foreground usage insights, seven-day charts, recent focus sessions and shareable aggregate summaries.
- An event-driven native accessibility blocker, breathing pause, increasing intention friction, five-minute passes and an explicit strict-mode emergency unlock.
- Mindful-minute alternatives: breathe, stretch and reflect. The exercise pauses in the background.
- App-private Hive storage, reduced motion, light/dark appearance, goals, names, JSON export and confirmed reset.
- A native Android home-screen widget and optional completion notifications. Focus expiration is determined by the saved end time; notification delivery can be delayed by Android's power policy.

There are no accounts, analytics, paid gates or sample usage statistics. Google AdMob serves a banner (hidden on the Focus tab), a native ad on Insights and an optional rewarded ad that adds +10 companion health for the day. Ads load only after Google's consent flow allows them; the rest of the app works offline. `lib/core/ads/ads.dart`, `AndroidManifest.xml` and `ios/Runner/Info.plist` currently use Google's public test IDs and must be replaced with real AdMob IDs before release. Android cloud backup is disabled for app data. Export is a user-initiated share action. Hive data is stored in app-private storage; no separate encryption claim is made.

## Clean architecture, without unnecessary layers

```text
lib/
  app/                       # Composition root, startup, lifecycle, navigation
  core/
    theme/                   # Semantic dark/light colors and typography
    widgets/                 # Cards, layout, feedback, drawn companion
  features/
    wellbeing/
      domain/                # Immutable profile, session, schedule, usage, growth
      data/                  # Hive repository / testable storage contract
      presentation/          # State controller with injected storage/platform
    onboarding/              # Product screens; no database calls in views
    home/
    focus/
    apps/
    schedules/
    insights/
    collection/
    settings/
  platform/                  # Typed Dart interface for native capabilities
android/app/src/main/kotlin/com/boilerplate/stop_doom_scrolling/
  MainActivity.kt            # Channel dispatch; worker-thread usage processing
  BlockRules.kt              # Persistent native rules and day counters
  BloomAccessibilityService.kt # Window events + native pause UI
  FocusAlarm.kt              # Optional completion notification / boot recovery
  BloomWidget.kt             # Lightweight widget without a Flutter engine
 test/
  domain/ data/ presentation/ widgets/ support/
backend/                     # Optional aggregate-only squad schema; not deployed
 design-system/brainbloom/   # Mobile UX decisions and semantic tokens
 ios/ScreenTimeExtensions/  # iOS preparation and setup limitations
```

Data flows from the injected repository into the controller and then views. Pure business rules are testable without Flutter channels. No service locator, code-generation stack, global event bus, redundant DTO pair or one-line use-case wrapper is required. Flutter ChangeNotifier/ListenableBuilder updates are scoped; the app root rebuilds only for theme/onboarding changes. Focus display ticks affect only the active focus view; one controller deadline callback credits completion even from another screen. Companion repaints are isolated and stop for reduced motion/backgrounding. Native enforcement works independently of Flutter while accessibility is enabled.

Hive uses box `brainbloom_v1`, a versioned profile record, immutable models and awaited `put` + `flush`. Native SharedPreferences are a compact enforcement/widget mirror rather than a second product database. On launch/resume, Hive preferences are mirrored to native code. Completed sessions are deduplicated by start ID; history is bounded to one year. Avoid a full event ledger unless future product requirements need it.

## Build and run

```sh
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --profile --target-platform android-arm64
flutter run --profile -d 1baa8028
```

Connected target at implementation time: RMX1911, Android 10/API 29, arm64. Profile mode uses AOT compilation and permits profiling. Before distribution, build a release APK/app bundle with your own organization identifier and release signing. The template's debug signing remains for local testing only.

The Android profile build is installed and running on RMX1911. Automated and physical-device results are recorded in [device validation](docs/device-check/VALIDATION.md), including session restoration, completion away from the Focus screen and Hive data retained after an APK update.

The three Dart entry files use the same offline bootstrap. There is no invented dev/prod API configuration for an app that has no backend yet.

## Android permissions and limits

The app presents its disclosure before opening accessibility settings. You enable/revoke permissions using Android's UI; they are not silently granted. Usage access is separate. App blocking reads package names from window-state events only: window-content retrieval is disabled. Phone/dialer, launcher, permission panels and system settings are excluded from the picker. Battery restrictions on some OEM phones may stop accessibility and should be reviewed in Settings.

Always-pause mode applies friction all day. With it off, selected apps pause during focus or enabled routines. Rules use local time; overnight windows belong to the day they start. The native service uses hash-set membership and rechecks time boundaries only while a selected app is foreground. A pass may expire within the 15-second boundary check cadence. A user can always disable permission; this is motivational friction, not tamper-proof parental control.

Usage aggregates are computed on a background worker in one chronological pass over Android events. Some system/OEM event histories differ from Digital Wellbeing reports. Permission-denied states are explicit and never filled with fabricated charts. Widget health is a snapshot of the most recent app synchronization; Android updates widgets periodically and when preferences change.

## iOS and cloud preparation

See `ios/ScreenTimeExtensions/README.md` for Apple authorization, opaque selection, entitlements and extension targets. The iOS bridge and extension sources are prepared but are not compiled/tested on an iPhone here. iOS scheduling, private usage reports, WidgetKit and complete background expiry need a Mac, actual extension targets, signing and physical-device validation before iOS parity can be claimed.

See `backend/README.md` for Supabase's protected aggregate schema and purchase integration plan. The migration has not been deployed or tested against a live database. No RevenueCat credentials or store products are configured; no fake subscriptions are exposed in the offline app.

## Research and skills

Installed and consulted: official Flutter architecture and responsive-layout skills, UI/UX Pro Max mobile/Flutter guidance, and Supabase Postgres best practices. Sources:

- https://github.com/flutter/agent-plugins
- https://docs.flutter.dev/app-architecture/recommendations
- https://docs.flutter.dev/perf/best-practices
- https://github.com/nextlevelbuilder/ui-ux-pro-max-skill
- https://github.com/supabase/agent-skills
- https://developer.android.com/reference/android/app/usage/UsageStatsManager
- https://developer.android.com/reference/android/accessibilityservice/AccessibilityService
- https://developer.apple.com/documentation/familycontrols

Stitch was unnecessary: the mobile design is implemented directly with a consistent theme, bundled OFL Nunito font, accessible adaptive controls and a code-drawn companion.
