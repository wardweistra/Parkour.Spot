# 🏃‍♂️ Parkour·Spot

A cross-platform Flutter application for discovering, reporting, and rating parkour spots. Built with Firebase backend services and modern Flutter architecture.

**🌐 Web app**: [https://Parkour.Spot](https://Parkour.Spot)

**📱 Native apps**: [App Store](https://apps.apple.com/us/app/parkour-spot/id6846769050) (iPhone and iPad) · [Google Play](https://play.google.com/store/apps/details?id=parkour.spot) (Android)

## ✨ Features

- **🔐 User Authentication** - Sign up, login, and profile management
- **📍 Spot Discovery** - Browse and search parkour spots
- **🗺️ Interactive Maps** - View spots on maps with location data
- **📱 Add New Spots** - Report new parkour locations with photos
- **⭐ Rating System** - Rate and review spots
- **📱 Web, Android and iOS** - One Flutter codebase: an installable web app, plus native apps from Google Play and the App Store
- **☁️ Cloud Backend** - Firebase-powered with real-time data sync

## 🚀 Development

### **Prerequisites**
- **Flutter SDK**: 3.47.0 or higher (current stable recommended)
- **Dart SDK**: 3.13.0 or higher
- **Firebase CLI**: Latest version
- **Node.js**: 18.0.0 or higher

### **Setup**

#### 1. **Clone the Repository**
```bash
git clone <your-repo-url>
cd Parkour.Spot
```

#### 2. **Run Setup Script**
```bash
chmod +x setup.sh
./setup.sh
```

The setup script will:
- Check Flutter and Firebase CLI installation
- Install Flutter dependencies
- Initialize Firebase project
- Configure FlutterFire
- Initialize emulator seed data (for local development)

### **Local Development**

There are two development flows depending on whether you have access to the production Firebase project:

#### **Option 1: Using Firebase Emulators (Recommended for Most Developers)**

This is the recommended approach for most developers. No Firebase production access required.

```bash
# Terminal 1: Start Firebase emulators
./scripts/start_emulators.sh

# Terminal 2: Run the app with emulators
./scripts/run_local_with_emulators.sh

# About site from checked-in fixtures (no production database, no emulators)
./scripts/run_about_local.sh
```

**🌱 Emulator Seed Data**: When you start emulators for the first time, seed data from `scripts/seed-data/` is automatically copied to `.firebase/emulator-data/`. This gives you a working dataset with test users, spots, and other sample data to develop with. Your changes are automatically saved when you stop the emulators.

**Seed data reference.** The committed export includes at least four users and sample content:

- **user@parkour.spot** — Password: `user@parkour.spot`. Regular user.
- **moderator@parkour.spot** — Password: `moderator@parkour.spot`. Moderator.
- **admin@parkour.spot** — Password: `admin@parkour.spot`. Admin.
- **google@parkour.spot** — Sign in with Google (not email/password). Regular user.

There are at least two parkour spots in Évry-Courcouronnes, France.

**🖥️ Emulator UI** (http://localhost:4000): The Firebase Emulator Suite provides a web UI for managing your local emulators. Use it to:
- **Create users**: Go to Authentication → Users → Add user (email/password)
- **Verify email**: Open a user → Edit → toggle "Email verified" on
- **View Firestore data**: Browse collections and documents
- **Inspect Storage**: See uploaded files
- **Debug Functions**: View logs and trace invocations

#### **Option 2: Using Firebase Production Instance**

**Only for developers with access to the production Firebase project.**

1. **Environment Configuration**
```bash
cp env.example .env
# Edit .env with your Firebase configuration
```

Required environment variables:
```bash
# Firebase Configuration
FIREBASE_API_KEY=your_api_key_here
FIREBASE_APP_ID_WEB=your_web_app_id_here
FIREBASE_MESSAGING_SENDER_ID=your_sender_id_here
FIREBASE_PROJECT_ID=your_project_id_here
FIREBASE_AUTH_DOMAIN=parkour.spot
FIREBASE_STORAGE_BUCKET=your_project_id.firebasestorage.app
FIREBASE_MEASUREMENT_ID=your_measurement_id_here
```

2. **Run the App**
```bash
./scripts/run_production.sh
```

The crawlable about site can be served the same way, reading production Firestore snapshots instead of `about/fixtures/`. Add `GOOGLE_APPLICATION_CREDENTIALS` to `.env` (see `env.example`), then:

```bash
./scripts/run_about_production.sh
```

### **Backend Google Maps API Key**

The autocomplete and geocoding features use a server-side Google Maps API key via Firebase Functions secrets. Make sure to set the secret in your Firebase project:

```bash
firebase functions:secrets:set GOOGLE_MAPS_API_KEY
```

This key should have at least the following APIs enabled:

- Places API
- Geocoding API

The Flutter client calls callable functions `placesAutocomplete`, `placeDetails`, `geocodeCoordinates`, and `reverseGeocodeAddress`, which proxy Google APIs securely using the backend key.

### **Email (Brevo)**

Personalized email (first: the yearly review, "Wrapped") goes out through Brevo's transactional API from Cloud Functions. Set two secrets:

```bash
firebase functions:secrets:set BREVO_API_KEY            # Brevo → SMTP & API → API keys
firebase functions:secrets:set EMAIL_UNSUBSCRIBE_SECRET # e.g. `openssl rand -base64 32`; never rotate casually, it signs every unsubscribe link already sent
```

Mail is sent from `noreply@parkour.spot` (on the domain authenticated in Brevo) with replies going to `parkour.spot@wardweistra.nl`; both are set in `functions/lib/brevo.js`.

- **Queue:** Admin → Email campaigns. Pick a year, start time and daily cap (Brevo's free plan: 300/day, the default), send yourself a test, then queue. `processEmailCampaignsScheduled` sends every 10 minutes within the cap. Recipients are everyone with contributions that year (`userStats`). At send time, people who opted out, have no verified email, or have nothing to show are skipped.
- **Opt-out:** `users/{uid}.emailPrefs.newsletter` (missing = on). New accounts choose at sign-up (checkbox, on by default; recorded with `newsletterUpdatedAt`). Toggle in Settings → Notifications → Email, or via the signed link and one-click `List-Unsubscribe` header in every email (`/email/unsubscribe` → `emailUnsubscribe`).
- **Locally:** without `BREVO_API_KEY` in the emulator, sends are logged as `[brevo dry-run]` and recorded as sent.
- **Adding email for other events:** add a category to `EMAIL_CATEGORIES` in `functions/lib/email-preferences.js` (default off), a toggle next to the newsletter one, and an email channel in `lib/deliver-notification.js` that checks `isEmailCategoryEnabled` and uses `unsubscribeUrl` for that category.

### **Account deletion**

Account → Settings → Delete account calls `deleteMyAccount` (`functions/lib/account-deletion.js`), as Google Play and the App Store require. The user confirms with their password or by signing in with Google again, or with Apple when Apple is linked: then the app also revokes its Apple tokens first (`lib/services/apple_token_revocation.dart`: the authorization code on iOS, the access token on Android and the web), as App Review asks. A failed revocation is logged and doesn't stop the deletion; the function rejects sign-ins older than five minutes and refuses admin accounts. It deletes the personal data, clears the name and photo from what stays on the map (spots, events, ratings, public lists, edit log, reports, activity feed; the random user ID stays on those), and deletes the Auth account last, so a failed run can be retried. `deletedAccounts/{uid}` keeps triggers from rebuilding `userStats` for the deleted account. What is deleted and what stays is promised on about.parkour.spot/delete-account and in the privacy policy: when a new collection stores personal data, add it to the function and keep those pages in step.

### **Firebase Web API key (public client identifier)**

The Firebase **Web** API key in `FIREBASE_API_KEY` is a public client identifier. Background FCM requires it inside generated `web/firebase-messaging-sw.js` (gitignored; rebuilt by `scripts/generate-firebase-messaging-sw.js`). Security scanners that report this as a leaked GCP key are false positives: the key cannot be removed from the service worker, and data access is enforced by Auth, App Check, and Firestore/Storage rules.

That browser key is restricted in [Google Cloud credentials](https://console.cloud.google.com/apis/credentials?project=parkourspot-93c90):

- **Application restrictions:** HTTP referrers for `https://parkour.spot/*`, `https://www.parkour.spot/*`, Firebase Hosting defaults, and local web (`http://localhost:*/*`, `http://127.0.0.1:*/*`).
- **API restrictions:** Firebase/Auth/FCM APIs only. Do **not** enable Maps, Places, or Geocoding on this key.

Keep Maps on the separate browser key in `web/index.html` / `functions/html-template.js`, the Android Maps key (`GOOGLE_MAPS_ANDROID_API_KEY`), the iOS Maps key (`GOOGLE_MAPS_IOS_API_KEY`), and the Functions secret `GOOGLE_MAPS_API_KEY`. Native Android and iOS Firebase use the keys in `google-services.json` / `GoogleService-Info.plist`, not the web key.

### **Android App Check**

The Android app activates App Check on startup (`lib/main.dart`), matching the web app's reCAPTCHA Enterprise setup, so callables that spend Maps quota can be enforced for both clients (`ENFORCE_PLACES_APP_CHECK` in `functions/index.js`). It is skipped when `USE_EMULATOR=true`.

- **Release builds** use **Play Integrity**. In Firebase Console → App Check → Apps, register the Android app `parkour.spot` with the SHA-256 of the Play **App signing** certificate (and the upload key for locally installed release builds).
- **Debug/profile builds** use the debug provider. The first run prints a debug token to logcat (`adb logcat | grep -i "debug secret"`); add it under App Check → Apps → `parkour.spot` → Manage debug tokens.

Until the app is registered, token requests fail and the app keeps working as long as enforcement is off. Do not switch enforcement on before `placesAppCheck.missing` stops appearing for Android in the Functions logs.

### **Android signing certificates**

Builds installed from Google Play are re-signed by Play with the **app signing key**, not the upload key. Native Google services and Android App Links check that certificate, so every signing key must be registered in three places:

| Key | Where it comes from |
| --- | --- |
| Debug | `~/.android/debug.keystore` on each developer machine (`flutter run`) |
| Upload | `android/keystore/upload-keystore.jks` (`scripts/build_android_production.sh`, local release installs) |
| Play app signing | Play Console → Protected with Play → App signing (all Play tracks) |

1. **Firebase Console** → Project settings → Android app `parkour.spot` → SHA certificate fingerprints: add the **SHA-1 and SHA-256**. SHA-1 creates the Android OAuth client that **Sign in with Google** needs; SHA-256 is used by App Check (Play Integrity).
2. **Google Cloud Console** → Credentials → **ParkourSpot Android Maps key** → Android apps: add the **SHA-1** with package `parkour.spot`. Without it the **map stays blank** (`Authorization failure` in logcat).
3. **`web/.well-known/assetlinks.json`** (served at `https://parkour.spot/.well-known/assetlinks.json`): the **SHA-256** in colon-separated form (`80:5A:…`). Without it `https://parkour.spot/...` links open in the browser instead of the app ("0 verified links" under the app's **Open by default** settings). Play Console → Grow users → **Deep links** → Add domain generates this file with all current fingerprints; copy it from there. It also grants `get_login_creds`, so saved logins are shared between the website and the app. Deploy with `firebase deploy --only hosting:app`.

The Play app signing key has been rotated once (Play Console lists a **previous** key and a post-quantum key next to the current one). Keep the fingerprints of all of them registered: Play signs for Android 13+ with the current key and for older Android versions with the previous key. Use **Copy all certificate fingerprints** on the App signing page. After a future key change there, register the new fingerprints in all three places again.

To check App Links: `https://digitalassetlinks.googleapis.com/v1/statements:list?source.web.site=https://parkour.spot&relation=delegate_permission/common.handle_all_urls` must list the statements without errors (Google caches the file for about 10 minutes). Devices verify on install and update; force it with `adb shell pm verify-app-links --re-verify parkour.spot` and inspect with `adb shell pm get-app-links parkour.spot`. Only `parkour.spot` is in the manifest's App Links filter: `www.parkour.spot` redirects, and Android does not follow redirects when verifying.

Symptoms of a missing registration on a Play install: blank maps, and Google Sign-In failing with `UNREGISTERED_ON_API_CONSOLE` in `adb logcat | grep Auth.Api.Credentials` (the app only sees a cancellation).

### **Publishing to Google Play**

`scripts/upload_android_play.py` uploads `build/app/outputs/bundle/release/app-release.aab` through the Google Play Developer API and releases it to a track. It runs with [uv](https://docs.astral.sh/uv/), which installs its Python dependencies on first run.

```bash
./scripts/build_android_production.sh                        # bump `version:` in pubspec.yaml first
./scripts/upload_android_play.py --dry-run                   # upload + validate, then discard
./scripts/upload_android_play.py --notes "Bug fixes"         # internal testing (default track)
./scripts/upload_android_play.py --track alpha               # closed testing; also beta, production
./scripts/upload_android_play.py --track production --status inProgress --rollout 0.1
./scripts/upload_android_play.py --promote --track alpha     # release the already-uploaded pubspec version to closed testing, no rebuild
```

It refuses a version code that Play already has and a bundle whose version code does not match `pubspec.yaml`. Store listing, content rating and data safety still go through Play Console.

One-time setup:

1. **Google Cloud** (project `parkourspot-93c90`): enable the **Google Play Android Developer API**, create a service account (no project roles needed), and create a **JSON key** for it.
2. Save the key as `play-service-account.json` in the repo root (gitignored), or point `PLAY_SERVICE_ACCOUNT_JSON` at it.
3. **Play Console** → Users and permissions → **Invite new users**: add the service account's email, give it access to Parkour.Spot with **Release to testing tracks** (and **Release to production** if it should publish there).

Permissions can take a few minutes to apply. Until the app has passed its first production review, Play may only accept draft releases from the API: then use `--status draft` and roll out in Play Console.

### **Android cleartext (debug/profile only)**

`android/app/src/debug/AndroidManifest.xml` and `profile/` set `usesCleartextTraffic="true"` so debug/profile builds can talk to local Firebase emulators over HTTP (`10.0.2.2`). The release manifest does not allow cleartext and does not disable TLS certificate validation. Scanner findings that call this "improper SSL certificate validation" should be accepted as a local-emulator exception.

### **Gradle lockfiles**

`android/gradle.lockfile` and `android/app/gradle.lockfile` pin the Android Gradle dependency graph (including transitives) for reproducible builds and SCA. Do not edit them by hand. Locking is **lenient** so AGP/Kotlin can resolve slightly different graphs per task without failing the build. After changing Android Gradle plugins or Flutter plugins that ship native Android libraries, regenerate:

```bash
flutter build apk --config-only
cd android && ./gradlew :app:assembleDebug :app:assembleRelease --write-locks
```

Use Java 17 or 21 (`flutter config --jdk-dir` / `JAVA_HOME`).

The Flutter engine artifacts (`io.flutter:*`) are deliberately **not** locked (`ignoredDependencies` in `android/app/build.gradle.kts`). Their version is the engine revision of the installed Flutter SDK. If the lockfile pins a revision from another SDK version, Gradle packages that engine with Dart code compiled by yours, and the app shows a blank screen on launch with `Invalid kernel binary format version` in logcat.

### **Android build toolchain**

The Android project follows the versions in the current Flutter stable template: Gradle 9.5.0 (`android/gradle/wrapper/gradle-wrapper.properties`), Android Gradle Plugin 9.3.1 and Kotlin 2.4.20 (`android/settings.gradle.kts`). Flutter 3.50 refuses to build with anything below Gradle 9.3.1 / AGP 9.1.1 / Kotlin 2.4.10, so keep these at or above the minimums of the Flutter stable you build with (same channel as CI and Cloud Agents). `android.builtInKotlin=false` and `android.newDsl=false` in `android/gradle.properties` are set by the Flutter tool; leave them in place. When a later Flutter stable raises its minimums, bump these three versions together and regenerate the lockfiles.

### **iOS app**

The iOS project uses **Swift Package Manager** only: every plugin ships as a Swift package, so there is no Podfile and CocoaPods is not needed. `ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved` pins the native dependency graph (the iOS counterpart of the Gradle lockfiles); Xcode updates it when plugins change, so commit it with the `pubspec.lock` change.

Two local files are gitignored and must exist before building:

| File | What |
|------|------|
| `ios/Runner/GoogleService-Info.plist` | Firebase Console → Project settings → iOS app `parkour.spot` (`…:ios:ff99a9aac3ff2902926548`). Native Firebase reads it; the build fails without it. |
| `ios/Flutter/Secrets.xcconfig` | Copy `Secrets.xcconfig.example` and set `GOOGLE_MAPS_IOS_API_KEY`: a separate Maps key, restricted to **iOS apps** with bundle ID `parkour.spot` and to the **Maps SDK for iOS**. Without it the map stays blank. |

Run against the emulators on a simulator (`xcrun simctl list devices` for IDs; install a runtime with `xcodebuild -downloadPlatform iOS`). The simulator reaches the emulators on `127.0.0.1`.

```bash
./scripts/start_emulators.sh                     # other terminal
./scripts/run_ios_with_emulators.sh "iPhone 17"
```

**Apple Developer setup** (needed for devices, push, Universal Links, Sign in with Apple and the App Store):

1. Enroll in the Apple Developer Program. In Xcode → Runner target → Signing & Capabilities pick the team (automatic signing). This writes `DEVELOPMENT_TEAM` into `project.pbxproj` and registers the App ID `parkour.spot` with the capabilities in `ios/Runner/Runner.entitlements`: Push Notifications, Associated Domains, Sign in with Apple and App Attest.
2. Replace `TEAMID` in `web/.well-known/apple-app-site-association` with the Team ID and deploy Hosting. Check what Apple's CDN serves: `https://app-site-association.cdn-apple.com/a/v1/parkour.spot` (it caches for up to a day).
3. **Push:** create an APNs authentication key (Keys → +, Apple Push Notifications service) and upload the `.p8` in Firebase Console → Project settings → Cloud Messaging → Apple app configuration.
4. **App Check:** Firebase Console → App Check → Apps → iOS app: register **App Attest**, and **DeviceCheck** (needs a DeviceCheck key) for devices without App Attest. Debug builds use the debug provider; register the token the app prints in the Xcode console on first run. Do not switch enforcement on before `placesAppCheck.missing` stops appearing for iOS in the Functions logs.

**Universal Links** cover all of `https://parkour.spot` except the paths Hosting serves itself (auth action links, `/api`, `/calendar`, sitemaps, unsubscribe, share images), which the AASA file excludes so they open in Safari. Keep that list in step with `lib/utils/app_link_paths.dart` (Android has no exclusions and uses that list to open them in an in-app web view). The same file's `webcredentials` entry lets iOS Password AutoFill offer passwords saved for parkour.spot.

**Google Sign-In** returns to the app through the URL scheme in `ios/Runner/Info.plist` (`CFBundleURLTypes`), which is the `REVERSED_CLIENT_ID` from `GoogleService-Info.plist`. Update both together if the iOS OAuth client changes.

**Privacy:** `ios/Runner/PrivacyInfo.xcprivacy` declares the data the app collects, mirroring the privacy policy; keep the App Store Connect privacy answers in step with it. Analytics never collects the advertising ID (`GOOGLE_ANALYTICS_ADID_COLLECTION_ENABLED` in `Info.plist`).

**Release:** `./scripts/build_ios_production.sh` (bump `version:` in `pubspec.yaml` first) builds `build/ios/ipa/` and an archive; upload with `scripts/upload_ios_testflight.py` (see "Publishing to TestFlight"), or by hand with Xcode Organizer (`open build/ios/archive/Runner.xcarchive`, then Distribute App → App Store Connect) or Apple's Transporter app. Xcode's "Upload Symbols Failed" warnings for Firebase and Google frameworks are expected: Google ships those binaries without dSYMs.

### **Publishing to TestFlight**

`scripts/upload_ios_testflight.py` uploads `build/ios/ipa/*.ipa` with Apple's `altool`, waits for App Store Connect to process it, and hands it to TestFlight groups through the App Store Connect API. It runs with [uv](https://docs.astral.sh/uv/), like the Play script.

```bash
./scripts/build_ios_production.sh                                 # bump `version:` in pubspec.yaml first
./scripts/upload_ios_testflight.py --dry-run                      # validate the IPA with Apple, upload nothing
./scripts/upload_ios_testflight.py --notes "What changed"         # upload, wait, set What to Test (en-US)
./scripts/upload_ios_testflight.py --group "Team"                 # also add the build to a TestFlight group
./scripts/upload_ios_testflight.py --promote --group "Beta testers"  # give the uploaded pubspec build to another group, no upload
```

It refuses a build number App Store Connect already has and an IPA whose version does not match `pubspec.yaml`. Internal groups with automatic distribution get every processed build without `--group` (the script says so and skips them). Apple's API can't add builds to internal groups without it: do that in App Store Connect. Adding a build to an external group also submits it for Beta App Review, which needs TestFlight → Test Information filled in (contact, and a sign-in Apple can use). For the App Store listing and production releases, see "Publishing to the App Store".

One-time setup:

1. **App Store Connect** → Users and Access → Integrations → App Store Connect API: generate a **Team key** with the **App Manager** role. Download the `.p8` (only possible once).
2. Save it as `AuthKey_<KEY_ID>.p8` in the repo root (all `.p8` files are gitignored), or point `ASC_KEY_PATH` at it (then also set `ASC_KEY_ID`).
3. Add `ASC_ISSUER_ID=<issuer ID>` (shown above the key list) to `.env`, or export it.

### **Publishing to the App Store**

Three scripts take an iOS release from TestFlight to the App Store; they share the API key of "Publishing to TestFlight" (`scripts/app_store_connect.py`).

```bash
./scripts/capture_store_screenshots.sh              # raw screenshots on the iPhone 18 Pro Max and iPad Pro 13" simulators
./scripts/capture_store_screenshots.sh duo          # and on iPhone Duo (unfold it in portrait in Device Hub first)
store/app-store/source/render.sh                    # frame them: store/app-store/graphics/{iphone,ipad,duo}/, plus header.png
./scripts/upload_app_store_listing.py --dry-run     # check the listing and graphics, list what would change
./scripts/upload_app_store_listing.py               # text, categories, content rights, screenshots (iPhone Duo too) and the header
./scripts/release_ios_app_store.py --dry-run        # what preparing the pubspec version would set
./scripts/release_ios_app_store.py --notes "What changed" --submit   # attach the build, What's New, App Review details, submit
./scripts/release_ios_app_store.py --release-now    # release an approved version (the default --release manual)
./scripts/release_ios_app_store.py --status         # versions and review state
```

- **Listing:** `store/app-store/listing-<locale>.md` holds the name, subtitle, promotional text, description, keywords, URLs, and (in en-US) the categories and the third-party content declaration. The script writes to the App Store version being prepared; nothing is public until that version is released. Screenshot sets are replaced as a whole, and skipped when App Store Connect already has the same files.
- **Screenshots:** `integration_test/store_screenshots_test.dart` drives the app (production data, signed out) through the seven screens of the Play listing; `capture_store_screenshots.sh` takes each with `xcrun simctl io`, which includes the native map. `frame.html` frames them like the Play graphics at Apple's sizes (1320×2868 for iPhone, 2064×2752 for iPad; Apple scales them down for smaller devices). The app supports iPad (`TARGETED_DEVICE_FAMILY` `1,2`), so both sets are required.
- **Release:** `release_ios_app_store.py` creates the App Store version for the pubspec version (or renames the one being prepared), attaches the pubspec build (upload it with `upload_ios_testflight.py` first), sets What's New (not on the first release, which Apple doesn't allow), and the App Review details. `--release manual` (default) waits for `--release-now` after approval, `after-approval` goes live when approved, `phased` rolls an update out over 7 days.
- **App Review details:** the reviewer notes are `store/app-store/review-notes.md`. Contact and demo account come from `.env` (never committed): `ASC_REVIEW_FIRST_NAME`, `ASC_REVIEW_LAST_NAME`, `ASC_REVIEW_PHONE`, `ASC_REVIEW_EMAIL`, `ASC_REVIEW_DEMO_USER`, `ASC_REVIEW_DEMO_PASSWORD`. The demo account is a real production account Apple can sign in with.
- **Still in App Store Connect:** App Privacy (Apple has no API for it; keep it in step with `PrivacyInfo.xcprivacy` and the privacy policy), the age rating questionnaire, and pricing and availability.

### **Sign in with Apple**

`AuthService.signInWithApple` uses the native Apple sheet on iOS, a popup on web and Apple's web flow in a browser tab on Android. The **Continue with Apple** button only shows when the app is built with `APPLE_SIGN_IN_ENABLED=true`; every build and run script passes it through from `.env` / `.env.emulator`. Turn it on once the provider is set up:

1. Firebase Console → Authentication → Sign-in method → **Apple**: enable. This is enough for signing in on iOS.
2. Web and Android also need Apple's web flow. In Apple Developer → Identifiers create a **Services ID**, enable Sign in with Apple on it with domains `parkour.spot` and `parkourspot-93c90.firebaseapp.com` and return URLs `https://parkour.spot/__/auth/handler` (web, whose `authDomain` is `parkour.spot`) and `https://parkourspot-93c90.firebaseapp.com/__/auth/handler` (Android: the native SDK uses the project's default auth domain). Without the second, Android shows Apple's "invalid_request: Invalid web redirect url". Create a **key** with Sign in with Apple. Enter the Services ID, Team ID, Key ID and private key in the Firebase Apple provider. Revoking Apple tokens when an account is deleted needs this key on every platform, iOS included.
3. **Private relay email:** people who hide their email get a `@privaterelay.appleid.com` address. Apple only forwards mail from registered senders: add `noreply@parkour.spot` (and the domain) under Certificates, Identifiers & Profiles → Services → Sign in with Apple for Email Communication, or Brevo and Firebase Auth emails to those users bounce.

Signing in with Apple when an account with the same email already exists (Google or password) fails with `account-exists-with-different-credential`; the login screen asks the user to use their original method.

### **Common Workflows**

#### **Production Build**
```bash
# Build the Flutter app for production
./scripts/build_production.sh

# Build the iOS IPA for App Store Connect / TestFlight (see "iOS app")
./scripts/build_ios_production.sh

# Upload it to TestFlight (see "Publishing to TestFlight")
./scripts/upload_ios_testflight.py --notes "What changed"

# Build the signed Android App Bundle for Google Play
# (bump `version:` in pubspec.yaml first; output: build/app/outputs/bundle/release/app-release.aab)
./scripts/build_android_production.sh

# Upload it to the internal testing track (see "Publishing to Google Play")
./scripts/upload_android_play.py --notes "What changed"

# Build about.parkour.spot from Firestore snapshots
./scripts/build_about_production.sh
```

#### **Firebase Deployment**
```bash
# Bind hosting targets once per machine (required; .firebaserc is gitignored)
# Create the second Hosting site in Firebase Console first (e.g. parkourspot-about),
# then attach custom domain about.parkour.spot to that site.
firebase target:apply hosting app <default-hosting-site-id>
firebase target:apply hosting about <about-hosting-site-id>

# Deploy the Flutter app (WASM) hosting target
./scripts/build_production.sh
firebase deploy --only hosting:app

# Deploy the crawlable about site from Firestore snapshots
./scripts/build_about_production.sh
firebase deploy --only hosting:about

# Deploy both hosting targets
firebase deploy --only hosting

# Deploy functions (includes nightly about snapshots + sitemap jobs)
firebase deploy --only functions

# Deploy indexes
firebase deploy --only firestore:indexes
```

#### **about.parkour.spot**

Static Astro site in `about/`. Once per night, Cloud Function `generateAboutSnapshotsScheduled` (00:30 UTC) writes Firestore `snapshots/**` (Admin-only) and dispatches GitHub Actions `about-rebuild`. That single dispatch is the only automatic deploy: the workflow rebuilds from snapshots and deploys `hosting:about`. Monitor via Actions → **About site deploy** run history and Functions logs for `generateAboutSnapshotsScheduled`; recover with **Run workflow** or the admin callable `generateAboutSnapshots`.

**URL map (geo paths match the app):**

| about.parkour.spot | parkour.spot |
| --- | --- |
| `/nl` | `/nl` |
| `/nl/amsterdam` | `/nl/amsterdam` |
| `/events/{slug}` | `/event/{eventId}` |
| `/lists/{slug}` | `/list/{listId}` |

**Secrets / setup**

- Functions secret `GITHUB_ABOUT_DEPLOY_TOKEN` — GitHub PAT that can send `repository_dispatch` to this repo.
- Optional env `ABOUT_GITHUB_REPO` (default `wardweistra/Parkour.Spot`).
- GitHub Actions secrets: `FIREBASE_SERVICE_ACCOUNT`, `FIREBASE_PROJECT_ID`, `FIREBASE_HOSTING_SITE_APP`, `FIREBASE_HOSTING_SITE_ABOUT`.
- Force rebuild: Actions → “About site deploy” → Run workflow, or admin callable `generateAboutSnapshots`.

Local snapshot preview: `./scripts/run_about_production.sh` (production Firestore snapshots). Fixture preview: `./scripts/run_about_local.sh`.

### **Other Development Scripts**
```bash
# Development build
./scripts/build_development.sh
```

### **Testing**

- **Flutter/Dart** (unit tests for `lib/` utilities and widgets):
  ```bash
  flutter test
  ```

- **Cloud Functions** (unit tests for helper logic in `functions/`):
  ```bash
  cd functions && npm test
  ```

- **About site** (Astro build against fixtures):
  ```bash
  cd about && npm ci && npm run build:fixtures
  ```

### **Emulator Data Management**

The project includes seed data for Firebase emulators to help new developers get started quickly. Test accounts and sample spots are documented in the **Seed data reference** subsection under **Option 1: Using Firebase Emulators** above.

**Available Scripts:**
```bash
# Reset emulator data to seed data
./scripts/clear_emulator_data.sh

# Update seed data from current emulator data
./scripts/update_seed_data.sh

# Export emulator data manually (if needed)
./scripts/export_emulator_data.sh
```

**How It Works:**
- **Seed Data**: Located in `scripts/seed-data/`, this is committed to the repository and provides initial test data
- **Emulator Data**: Located in `.firebase/emulator-data/` (gitignored), this is your local development data
- **Auto-Initialization**: When you run `./scripts/start_emulators.sh` for the first time, seed data is automatically copied to emulator data
- **Auto-Export**: When you stop emulators (Ctrl+C), your data is automatically exported to `.firebase/emulator-data/`
- **Reset**: Use `./scripts/clear_emulator_data.sh` to reset your emulator data back to seed data
- **Update Seed**: Use `./scripts/update_seed_data.sh` to update the seed data that new developers will receive

## 🏗️ Architecture

```
[Flutter App (Mobile/Web)] 
    ↕️
[REST API (Cloud Functions)] 
    ↕️
[Database (Firestore)] 
    ↕️
[Cloud Storage (Firebase Storage)] 
    ↕️
[Authentication (Firebase Auth)]
```

### REST API and MCP

External machine clients can read spots, spot lists and events, and write private spot and event drafts, via:

- **REST:** `GET https://parkour.spot/api/v1/spots` (name search `q` or bounds), `GET https://parkour.spot/api/v1/spots/:spotId`, and `GET https://parkour.spot/api/v1/spot-lists/:listId/spots` (every spot on a public or unlisted list, in list order)
- **REST, events:** `GET https://parkour.spot/api/v1/events` (search by `q`, `spotId` and/or bounds) and `GET https://parkour.spot/api/v1/events/:eventId`
- **REST, drafts:** `GET` and `POST https://parkour.spot/api/v1/spot-drafts`, `GET` and `PATCH https://parkour.spot/api/v1/spot-drafts/:draftId`, `POST https://parkour.spot/api/v1/spot-drafts/:draftId/photos`, and the same under `/event-drafts`
- **MCP:** `POST https://parkour.spot/mcp` (Streamable HTTP JSON-RPC) with tools `search_spots`, `get_spot`, `list_spot_list_spots`, `search_events`, `get_event`, `create_spot_draft`, `update_spot_draft`, `get_spot_draft`, `list_spot_drafts`, `create_event_draft`, `update_event_draft`, `get_event_draft`, `list_event_drafts`, and `create_draft_photo_upload`

`list_spot_list_spots` takes `listId`. Private lists and unknown ids both return not found. Spots keep list order; a section entry note is returned as `listNote`. Missing spot documents are omitted.

Both require an API key from **Admin → API clients** (`X-API-Key` or `Authorization: Bearer ps_…`). Usage is counted per client; there is no hard rate limit yet.

Each key has grants, set in **Admin → API clients → Edit grants**. A call without the needed grant returns 403; MCP lists only the tools the key may call.

| Grant | REST | MCP tools |
|-------|------|-----------|
| `spots` | `/spots`, `/spots/:spotId` | `search_spots`, `get_spot` |
| `spot-lists` | `/spot-lists/:listId/spots` | `list_spot_list_spots` |
| `events` | `/events`, `/events/:eventId` | `search_events`, `get_event` |
| `spot-drafts` | `/spot-drafts`, `/spot-drafts/:draftId`, `/spot-drafts/:draftId/photos` | `create_spot_draft`, `update_spot_draft`, `create_draft_photo_upload`, `get_spot_draft`, `list_spot_drafts` |
| `event-drafts` | `/event-drafts`, `/event-drafts/:draftId`, `/event-drafts/:draftId/photos` | `create_event_draft`, `update_event_draft`, `create_draft_photo_upload`, `get_event_draft`, `list_event_drafts` |

A key can be linked to a Parkour·Spot user, when it is created or later with **Link user** in its menu. The link shows whose key it is and gives no extra access, except that `spot-drafts` and `event-drafts` need it: drafts go to that user.

Keys from before grants existed count as `spots` and `spot-lists`. New keys start with `spots`. Grants control the API only: events are also publicly readable in Firestore.

`/events` needs at least one of `q` (2+ characters; every word must match the start of a word in the title or city), `spotId` (events linked to that spot; unknown spot is 404), or `minLat`, `maxLat`, `minLng`, `maxLng` (events on the map in that area). Every parameter given must match. Results are sorted by start time and include imports still awaiting moderator review, but never hidden events or duplicates. `limit` defaults to 50 (at most 100); `totalCount` counts all matches.

Searches return upcoming and ongoing events. `includePast=true` adds past events, and only works with `spotId`: name and area search cover upcoming events only. An event without an end time counts as past once it starts, as in the app.

The MCP tools `search_events` and `get_event` return the same data. `search_events` takes `query` (as `q`), `spotId`, the four bounds, `includePast` (a boolean) and `limit`.

An event read by id may be a duplicate; it then has `duplicateOf`. Events include their `spotIds`, `spotListIds` and `parkourScoreEventIds`; a private list stays unreadable through `/spot-lists/:listId/spots`. `supaTakeoverId` is the SUPA Takeover the event stands for: its own, or for an original that has none, that of a takeover import marked as its duplicate (hidden duplicates don't count; with several, the lowest event id wins), as the event page shows it. It is null otherwise.

#### Spot and event drafts

A key with the `spot-drafts` or `event-drafts` grant must be linked to a user. Its drafts land in that user's **Drafts** (`users/{uid}/drafts`), where only they can see them. They finish and submit the spot or event in the app; the API cannot publish or submit. A key sees only drafts it created, and can have 50 open at a time, spots and events together.

```bash
curl -X POST https://parkour.spot/api/v1/event-drafts \
  -H "Authorization: Bearer ps_…" \
  -H "Idempotency-Key: spring-jam-2027" \
  -H "Content-Type: application/json" \
  -d '{"title": "Spring Jam", "schedule": {"startAt": "2027-05-30T14:00:00+02:00"}, "spotIds": ["…"]}'

curl -X POST https://parkour.spot/api/v1/spot-drafts \
  -H "Authorization: Bearer ps_…" \
  -H "Idempotency-Key: harbour-wall" \
  -H "Content-Type: application/json" \
  -d '{"name": "Harbour wall", "location": {"latitude": 51.5, "longitude": -0.11}, "goodFor": ["vaults"]}'
```

- Every spot field is optional: `name`, `description`, `location` (`latitude`, `longitude`, optional `address`), `spotAccess`, `spotFeatures`, `spotFacilities` and `goodFor`. The response has `missing` and `url` as below.
- Every event field is optional: `title`, `description`, `websiteUrl`, `schedule`, and one of `location` (`latitude`, `longitude`, optional `address`), `spotIds` or `spotListIds`. The response lists what is `missing` and has the `url` that opens the draft.
- `schedule` is `startAt`, `endAt`, `isDateOnly` and `timeZone`, replaced as a whole. All-day events take dates (`2027-05-30`) and need a `timeZone`; others take date-times with an offset.
- `Idempotency-Key` (`idempotencyKey` in MCP) is required. Repeating it returns the first draft (200 instead of 201). After that draft is submitted or deleted, it returns 409.
- `PATCH` changes only the given fields; `null` clears one. It can overwrite edits the user made in the app.
- Photos: over REST, `POST` the image file as the raw body to `/spot-drafts/:draftId/photos` or `/event-drafts/:draftId/photos` with the key and a `Content-Type` like `image/jpeg` (`curl --data-binary @photo.jpg`). In MCP, `create_draft_photo_upload` returns a link that takes one photo the same way without a key, once, within 10 minutes; a refused photo leaves the link usable. The client must be able to send HTTP requests itself.
- JPEG, PNG, WebP or GIF, at most 20 MB, 64 megapixels and 20 photos per draft. A photo is stored as a JPEG of at most 1920 px without metadata such as GPS. Sending the same file twice adds it once.
- Links are kept as token hashes in `draftPhotoUploads`; a TTL policy in `firestore.indexes.json` clears expired ones.
- Photos are stored in `userDrafts/{uid}/{draftId}/`, readable by the owner only, and deleted with the draft.

Example remote MCP client config (do not commit real keys):

```json
{
  "mcpServers": {
    "parkourspot": {
      "url": "https://parkour.spot/mcp",
      "headers": {
        "Authorization": "Bearer ps_…"
      }
    }
  }
}
```

Deploy the endpoint with functions and app hosting, e.g. `firebase deploy --only functions:mcpServer,hosting:app`. Against emulators, call the `mcpServer` function URL directly.

### Spot sync sources

External spot lists are imported through Firestore `syncSources` and Cloud Functions (`checkAndRunAutoSyncs`, `syncSingleSource`). Supported types:

- **File** (`sourceType: file`, default) — Google My Maps KMZ/KML or uMap GeoJSON via `kmzUrl`
- **OpenStreetMap** (`sourceType: openstreetmap`) — Overpass query for `sport=parkour` worldwide
- **Naver map** (`sourceType: navermap`) — Shared Naver Map bookmark list via `kmzUrl` (share page, share id, or maps-bookmark API URL). Matching uses `spotSourceExternalId` (`bookmark/123`).

After deploying functions and indexes, create the OSM source in **Admin → Sync sources** (type OpenStreetMap, weekly auto-sync schedules). See `AGENTS.md` for the recommended cron expressions and first-sync steps.

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── spot.dart            # Parkour spot model
│   ├── user.dart            # User model
│   └── rating.dart          # Rating model
├── services/                 # Business logic
│   ├── auth_service.dart    # Authentication
│   ├── spot_service.dart    # Spot management
│   └── share_service_*.dart # Platform-specific sharing
├── screens/                  # UI screens
│   ├── auth/                # Login/signup
│   ├── spots/               # Spot-related screens
│   └── profile/             # User profile
├── widgets/                  # Reusable components
└── router/                  # Navigation and routing
```

## 🗄️ Data Models

### **Spots Collection**
```json
{
  "name": "String",
  "description": "String", 
  "location": "GeoPoint",
  "imageUrls": "List<String>?",
  "rating": "Double?",
  "ratingCount": "Int?",
  "tags": "List<String>?",
  "createdBy": "String",
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp"
}
```

### **Users Collection**
```json
{
  "id": "String",
  "email": "String",
  "displayName": "String?",
  "photoURL": "String?",
  "createdAt": "Timestamp",
  "lastLoginAt": "Timestamp",
  "favoriteSpots": "List<String>?"
}
```

### **Ratings Collection**
```json
{
  "id": "String",
  "spotId": "String",
  "userId": "String",
  "rating": "Double",
  "createdAt": "Timestamp?",
  "updatedAt": "Timestamp?"
}
```

## 🔑 Key Dependencies

- **firebase_core**: Firebase initialization
- **firebase_auth**: User authentication
- **cloud_firestore**: Database operations
- **firebase_storage**: Image storage
- **cloud_functions**: Backend functions
- **provider**: State management
- **geolocator**: Location services
- **image_picker**: Photo selection

## 🔧 Troubleshooting

### **Common Issues**


#### **Firebase Configuration**
- Ensure `.env` file exists with correct values
- Run `flutterfire configure` if Firebase options are missing
- Check Firebase project permissions

#### **Web Build Issues**
```bash
flutter config --enable-web
flutter clean
flutter build web
```

### **Useful Commands**
```bash
# Clean build
flutter clean
flutter pub get

# Check Flutter doctor
flutter doctor

# Update Flutter
flutter upgrade
```

## 📱 Platform Support

| Platform | Status | Notes |
|----------|--------|-------|
| **Web** | ✅ Ready | Firebase Hosting + PWA |
| **Mobile Web** | ✅ Ready | Works on iOS Safari, Android Chrome |
| **PWA** | ✅ Ready | Installable on mobile devices |
| **Android** | ✅ Ready | [Google Play](https://play.google.com/store/apps/details?id=parkour.spot) (`parkour.spot`) |
| **iOS** | ✅ Ready | [App Store](https://apps.apple.com/us/app/parkour-spot/id6846769050), iPhone and iPad (see "iOS app") |

## 🤝 Contributing

1. **Fork** the repository
2. **Create** a feature branch
3. **Make** your changes
4. **Test** thoroughly on all platforms
5. **Submit** a pull request

### **Code Style**
- Follow [Flutter Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use meaningful variable and function names
- Add comments for complex logic
- Keep functions small and focused
- Cloud Functions: run `cd functions && npm run lint` before committing (same check as CI). Enable the shared pre-commit hook once with `./scripts/setup_git_hooks.sh`.

### **Testing**
- Write unit tests for services
- Test UI components with widget tests
- Ensure all new features have tests

## 📚 Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Flutter Widget Catalog](https://flutter.dev/docs/development/ui/widgets)

## 📄 License

This project is licensed under the MIT License.

---

**Built with ❤️ using Flutter and Firebase**
