# App Store Privacy Answers

**Data Not Collected.**

Verified against `Shared/Resources/PrivacyInfo.xcprivacy` and app entitlements:
- `NSPrivacyTracking`: `false`
- `NSPrivacyTrackingDomains`: empty array
- `NSPrivacyCollectedDataTypes`: empty array
- `NSPrivacyAccessedAPITypes`: `UserDefaults` (`CA92.1`), `FileTimestamp` (`C617.1`)
- macOS App Sandbox entitlements: `com.apple.security.app-sandbox`, `com.apple.security.files.user-selected.read-write`. No network entitlement.
- No analytics SDKs, no crash reporters, no ad frameworks, no accounts, no cloud sync.
- Saved words and drafts stay locally on device (and sync directly between paired iPhone and Apple Watch via WatchConnectivity).
