# BrainBloom device validation

Validated on 7 October 2026 against RMX1911, serial `1baa8028`, Android 10/API 29, arm64. Final profile APK was installed successfully and launched on the phone. This is a local testing build, not a signed store release.

## Automated checks

- Flutter analyzer: no issues.
- Complete suite: 17 tests passed, including actual Hive close/reopen persistence, schedule boundaries, overnight weekday handling, session deduplication, save failures, usage parsing and adaptive layouts.
- After the final theme correction, all five widget tests passed again: phone portrait, 2x text, landscape, tablet, and onboarding.
- Final Android profile APK build: successful.

## Physical device observations

- Onboarding, Garden, Focus, Plans, Insights, Settings and the installed-app picker rendered on the phone.
- The native accessibility pause screen appeared with the companion and escape/pass controls. Full escalation, emergency-pass expiry and overnight enforcement were not separately exercised on the phone.
- Insights displayed Android usage measurements. No fabricated usage history was used.
- A running 15-minute focus session restored with its remaining deadline after an app process restart.
- The session completed while the Focus screen was closed. Insights showed 15 minutes completed.
- Reinstalling the final APK with `adb install -r` retained the selected app and completed 15-minute focus history, verifying Hive persistence on the device.
- Selected navigation icon contrast was corrected after physical visual review and verified in the final installed APK.
- Scoped `flutter:E` and `AndroidRuntime:E` log checks for both tested app processes returned no error entries.

Android reported accessibility disabled after the force-stop test. Re-enable **Mindful app blocking** through BrainBloom Settings and Android's permission UI to resume native blocking; usage access remained enabled. No permission was silently granted through ADB.

The initial cold launch and update cold launch varied substantially; no controlled startup/frame benchmark was performed, so these checks do not establish a specific performance SLA.

Screenshots are saved locally in this directory and ignored by Git because they include device status, installed-app names and usage totals. iOS sources and optional cloud SQL have not been compiled/deployed or validated on their target platforms; see their respective setup documents.
