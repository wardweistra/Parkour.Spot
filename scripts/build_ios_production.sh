#!/bin/bash

# Build the signed iOS archive + IPA for App Store Connect / TestFlight.
#
# Prerequisites:
#   - Apple Developer Program membership; DEVELOPMENT_TEAM set for the Runner
#     target (Xcode → Runner → Signing & Capabilities), automatic signing
#   - GOOGLE_MAPS_IOS_API_KEY in ios/Flutter/Secrets.xcconfig
#   - ios/Runner/GoogleService-Info.plist for the production Firebase project
#   - .env.production or .env with the shared Firebase variables
#
# Bump `version:` in pubspec.yaml first: App Store Connect rejects a build
# number it has seen for that version.

set -euo pipefail

cd "$(dirname "$0")/.."

echo "🚀 Building ParkourSpot iOS release for App Store Connect..."

if [ -f ".env.production" ]; then
    ENV_FILE=".env.production"
elif [ -f ".env" ]; then
    ENV_FILE=".env"
else
    echo "❌ No environment file found. Please create .env or .env.production"
    exit 1
fi
set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a

if ! grep -qE '^GOOGLE_MAPS_IOS_API_KEY *= *[^ ]+' ios/Flutter/Secrets.xcconfig 2>/dev/null; then
    echo "❌ GOOGLE_MAPS_IOS_API_KEY not set in ios/Flutter/Secrets.xcconfig (see Secrets.xcconfig.example)"
    exit 1
fi

# Native iOS Firebase uses the app ID and API key from GoogleService-Info.plist,
# not the web values in .env.
PLIST="ios/Runner/GoogleService-Info.plist"
if [ ! -f "$PLIST" ]; then
    echo "❌ $PLIST is missing"
    exit 1
fi
if [ "$(/usr/libexec/PlistBuddy -c 'Print :BUNDLE_ID' "$PLIST")" != "parkour.spot" ]; then
    echo "❌ $PLIST is not for bundle ID parkour.spot"
    exit 1
fi
IOS_APP_ID=$(/usr/libexec/PlistBuddy -c 'Print :GOOGLE_APP_ID' "$PLIST")
IOS_API_KEY=$(/usr/libexec/PlistBuddy -c 'Print :API_KEY' "$PLIST")
FIREBASE_APP_ID_IOS="${FIREBASE_APP_ID_IOS:-$IOS_APP_ID}"

required_vars=("FIREBASE_APP_ID_IOS" "FIREBASE_PROJECT_ID" "FIREBASE_MESSAGING_SENDER_ID")
for var in "${required_vars[@]}"; do
    if [ -z "${!var:-}" ]; then
        echo "❌ Missing required environment variable: $var"
        exit 1
    fi
done

VERSION=$(grep -E '^version:' pubspec.yaml | awk '{print $2}')
echo "✅ Configuration loaded from $ENV_FILE (version $VERSION)"

# `flutter build ipa` exits 0 when the archive succeeds but the signed export
# fails. Remove the previous IPA so a leftover can't pass for this build.
IPA_DIR="build/ios/ipa"
rm -f "$IPA_DIR"/*.ipa

echo "📱 Building IPA..."
flutter build ipa --release \
  --dart-define=USE_EMULATOR=false \
  --dart-define=FIREBASE_API_KEY="$IOS_API_KEY" \
  --dart-define=FIREBASE_APP_ID_IOS="$FIREBASE_APP_ID_IOS" \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID="$FIREBASE_MESSAGING_SENDER_ID" \
  --dart-define=FIREBASE_PROJECT_ID="$FIREBASE_PROJECT_ID" \
  --dart-define=FIREBASE_AUTH_DOMAIN="${FIREBASE_AUTH_DOMAIN:-}" \
  --dart-define=FIREBASE_STORAGE_BUCKET="${FIREBASE_STORAGE_BUCKET:-}" \
  --dart-define=FIREBASE_MEASUREMENT_ID="${FIREBASE_MEASUREMENT_ID:-}" \
  --dart-define=APPLE_SIGN_IN_ENABLED="${APPLE_SIGN_IN_ENABLED:-false}"

if ! compgen -G "$IPA_DIR/*.ipa" > /dev/null; then
    echo "❌ No IPA in $IPA_DIR: the signed export failed (see the errors above)." >&2
    echo "   Often a dropped connection or an expired Apple login (Xcode → Settings → Accounts)." >&2
    echo "   The archive may be fine: open build/ios/archive/Runner.xcarchive (Distribute App), or run this script again." >&2
    exit 1
fi

echo "🎉 iOS release build complete!"
echo "   Upload to TestFlight: ./scripts/upload_ios_testflight.py --notes \"What changed\""
echo "   Or by hand: open build/ios/archive/Runner.xcarchive (Xcode Organizer → Distribute App)"
