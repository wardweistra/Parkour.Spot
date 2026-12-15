# Phase 2 — iOS MVP

Parent: [native-android-ios.md](native-android-ios.md) · Prior: [phase-1-android-mvp.md](phase-1-android-mvp.md)

**Goal:** the iOS app does what the Android app and the PWA do (maps, sign-in, photos, location, push, shared links, share sheet, App Check), and a TestFlight build can go to App Review.

**Defaults:**
- Bundle ID: `parkour.spot`; Firebase iOS app `1:999200005209:ios:ff99a9aac3ff2902926548`
- Minimum iOS 15.0 (required by `google_maps_flutter_ios_sdk9`)
- Swift Package Manager only (no CocoaPods)

## Checklist

### Code (done 2026-12-11)

- [x] Build on current Flutter stable / Xcode 27: drop the CocoaPods integration (the build stopped at "CocoaPods not installed"; every plugin is a Swift package now), commit `Package.resolved`
- [x] Bundle `GoogleService-Info.plist`: it was on disk but not in the Xcode project, so it never reached the app and `Firebase.initializeApp()` would have failed on launch
- [x] Maps SDK key: `GOOGLE_MAPS_IOS_API_KEY` in gitignored `ios/Flutter/Secrets.xcconfig` → `GMSApiKey` in `Info.plist` → `GMSServices.provideAPIKey` in `AppDelegate`
- [x] Google Sign-In: reversed client ID URL scheme in `Info.plist`
- [x] Push: enabled on iOS (`WebPushSubscriptionService.isSupportedPlatform`), `aps-environment` entitlement, `remote-notification` background mode. Backend already sends `apns` payloads for `platform: ios`
- [x] App Check: App Attest with DeviceCheck fallback (release), debug provider (debug); App Attest entitlement
- [x] Universal Links: `applinks:parkour.spot` entitlement, `web/.well-known/apple-app-site-association` (excludes Hosting-only paths, so they open in Safari), Hosting content type; `FlutterDeepLinkingEnabled` off so only `app_links` routes links (as on Android)
- [x] Password AutoFill with passwords saved on parkour.spot (`webcredentials`)
- [x] External links: `LSApplicationQueriesSchemes` for `instagram`, `mailto`, `webcal` (`canLaunchUrl` is false for unlisted schemes)
- [x] Branding: single-size app icon with dark and tinted variants (from `assets/images/logo-square*.svg`); display name `Parkour·Spot`, as on Android
- [x] Analytics: no advertising ID, no ad personalization (as on Android)
- [x] `PrivacyInfo.xcprivacy` (no tracking; collected data per the privacy policy); `ITSAppUsesNonExemptEncryption = NO`
- [x] `CFBundleLocalizations` for the six app languages
- [x] Sign in with Apple on all platforms (`AuthService.signInWithApple`), behind `APPLE_SIGN_IN_ENABLED`
- [x] `FIREBASE_APP_ID_IOS` in `AppConfig` / `firebase_options.dart` (iOS no longer throws)
- [x] Scripts: `run_ios_with_emulators.sh`, `build_ios_production.sh`
- [x] Fixed for Android too: `/email/unsubscribe` and year-review share images opened the app on "Page not found"

### Console / account (done 2026-12-12, except App Store Connect)

- [x] Enroll in the Apple Developer Program; team `CAVZ5DP8U5` picked in Xcode (`DEVELOPMENT_TEAM`)
- [x] Team ID in `apple-app-site-association`; Hosting deployed. Apple's CDN serves it (`https://app-site-association.cdn-apple.com/a/v1/parkour.spot`)
- [x] One Apple key for APNs, DeviceCheck and Sign in with Apple. APNs is **production only**, so Firebase Cloud Messaging only has the production key: push reaches TestFlight / App Store builds, not builds run from Xcode or `flutter run` (those use the APNs sandbox). To test push from Xcode, add Sandbox to the key or make a sandbox key and upload it as the development key in Firebase
- [x] App Check: App Attest + DeviceCheck registered for the iOS app; debug token of the iPhone 17 simulator registered. A new simulator or reinstall prints a new token (`log show` for `App Check debug token`). Enforcement stays off until `placesAppCheck.missing` stops appearing for iOS in the Functions logs
- [x] iOS-restricted Maps key → `ios/Flutter/Secrets.xcconfig`
- [x] Firebase Auth: Apple enabled with Services ID + key (also needed for token revocation on iOS); `noreply@parkour.spot` registered for Apple's private relay; `APPLE_SIGN_IN_ENABLED=true`. Sign in with Apple works on the web
- [x] App Store Connect: app record created (2026-12-13)
- [ ] App Store Connect before review, by hand: privacy answers (match `PrivacyInfo.xcprivacy` and the privacy policy), age rating, a production review account for Apple (`ASC_REVIEW_*` in `.env`)
- [x] Listing (text, URLs, categories, content rights) as code: `store/app-store/listing-en-US.md`, uploaded by `scripts/upload_app_store_listing.py` (README "Publishing to the App Store")
- [x] Screenshots for iPhone and iPad (the app keeps `TARGETED_DEVICE_FAMILY` `1,2`): `scripts/capture_store_screenshots.sh` + `store/app-store/source/render.sh`
- [x] Production release script: `scripts/release_ios_app_store.py` (version, build, What's New, App Review details, submit, release)
- [x] First build: 0.2.12 (21) built with `scripts/build_ios_production.sh` and uploaded from Xcode Organizer (2026-12-13). Signed with Apple Distribution, `aps-environment` production. Xcode's "Upload Symbols Failed" warnings for Google's binary frameworks are expected
- [x] Upload script: `scripts/upload_ios_testflight.py` (App Store Connect API key, see README "Publishing to TestFlight")
- [ ] TestFlight: internal group with testers; App Store Connect API key for the upload script
- [ ] App Check enforcement for iOS, once the logs are clean

### Before App Review (open)

- [x] **In-app account deletion** (guideline 5.1.1(v)). Account → Settings → Delete account calls `deleteMyAccount` (#392). Accounts with Apple linked confirm with Apple and the app revokes their Apple tokens first. Revocation needs the Sign in with Apple key in the Firebase Apple provider; check it on a device once enrollment is done
- [x] Privacy policy: iOS app, App Attest / DeviceCheck, Sign in with Apple, Apple as a provider (2026-12-11)
- [x] Localized permission prompts: `ios/Runner/<lang>.lproj/InfoPlist.strings` for camera, photos and location in the six app languages (2026-12-12). Keep `en` in step with `Info.plist`
- [ ] Device check on a TestFlight build: native Sign in with Apple, deleting an Apple account (token revocation), Google sign-in, push, Universal Links, App Attest, camera and photo upload, map

## Verified so far (2026-12-11)

`flutter analyze`, `flutter test` (833 passing), `flutter build ios --debug --no-codesign`, `flutter build web --wasm` (ships `apple-app-site-association`), `npm run lint` in `functions/`. On an iPhone 17 simulator (iOS 27.2) against the emulators: the app launches, Firebase initializes from the bundled plist, Firestore loads spots, and the location prompt shows the `Parkour·Spot` name and usage text. The map is blank there because no iOS Maps key was set. Sign-in, push, links and camera were not exercised.

## Verified 2026-12-12

Debug build on the iPhone 17 simulator against production Firebase: App Check's debug provider prints its token, which is now registered. `flutter build ios --simulator --debug` bundles `InfoPlist.strings` for en, de, es, fr, nl and pt.

## Verification

| Check | How |
|-------|-----|
| Compile | `flutter build ios --debug --no-codesign` |
| Simulator | `./scripts/run_ios_with_emulators.sh "iPhone 17"` |
| Maps | Set the Maps key; Explore shows tiles |
| Google Sign-In | Continue with Google → returns to the app signed in |
| Apple Sign-In | `APPLE_SIGN_IN_ENABLED=true`, Apple provider enabled → native sheet |
| Push | Enable in account settings; admin test send; tap opens the route (simulators receive APNs on Apple silicon) |
| Universal Links | `xcrun simctl openurl booted https://parkour.spot/spot/<id>` (needs the real Team ID in the deployed AASA) |
| App Check | Functions logs show no `placesAppCheck.missing` for iOS |
