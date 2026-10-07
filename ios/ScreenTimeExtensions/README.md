# iOS Screen Time preparation (not device-verified)

Runner contains the Flutter channel bridge, authorization, Apple's opaque-token picker and ManagedSettings shielding. It requires iOS 16+, the Family Controls development entitlement, an App Group matching the constant in the bridge, and real Apple signing. Raw per-app usage is intentionally not returned to Flutter: implement Apple's DeviceActivityReport extension for private iOS reports.

The extension source files are prepared here but are not yet Xcode targets. On a Mac:

1. Open Runner.xcworkspace and select your signing team.
2. Register the App Group `group.com.boilerplate.stopdoomscrolling` and Family Controls capability for Runner and each extension. Replace the placeholder organization identifiers consistently before distribution.
3. Add Device Activity Monitor, Shield Configuration and Shield Action extension targets in Xcode. Assign each prepared source only to its own target and set Info.plist principal class to ActivityMonitor, BloomShieldConfiguration or BloomShieldAction respectively (with module-qualified names).
4. Give all three targets the same App Group and Family Controls entitlement. Embed them in Runner and validate on a physical iPhone.
5. Add DeviceActivityReport and WidgetKit targets for private usage visualization and a live widget before claiming iOS parity.
6. Request Apple's Family Controls distribution entitlement for every required target before App Store distribution.

Current limitations: short focus sessions (<15 minutes) are unshielded on app resume rather than through DeviceActivity's minimum scheduling interval; full iOS background expiry requires a validated native strategy. Schedule monitoring requires the extension target above. The iOS shield closes the app; the Android friction ladder is not presented as implemented on iOS. Emergency cancellation is available in the main app/settings. iOS reports and widgets are not connected yet. No iPhone/macOS toolchain is available in this workspace, so these sources are preparation, not a tested iOS release.
