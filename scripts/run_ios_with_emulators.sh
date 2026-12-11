#!/bin/bash

# Run ParkourSpot on an iOS simulator/device against Firebase emulators.
# Prerequisites: ./scripts/start_emulators.sh in another terminal.
# The simulator reaches the emulators on 127.0.0.1 (the host's loopback).

set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f ".env.emulator" ]; then
  echo "Missing .env.emulator — copy from env.example or run scripts/run_local_with_emulators.sh once."
  exit 1
fi

# shellcheck disable=SC2046
export $(grep -v '^#' .env.emulator | xargs)

DEVICE="${1:-}"
if [ -z "$DEVICE" ]; then
  echo "Available devices:"
  flutter devices
  echo ""
  echo "Usage: $0 <device_id>"
  echo "Example: $0 \"iPhone 17\"   (boot one with: open -a Simulator)"
  exit 1
fi

PLIST="ios/Runner/GoogleService-Info.plist"
if [ ! -f "$PLIST" ]; then
  echo "Missing $PLIST — download it from Firebase Console → Project settings → iOS app parkour.spot."
  exit 1
fi

# Native Firebase reads GoogleService-Info.plist; the app only checks that an
# iOS app ID is configured.
if [ -z "${FIREBASE_APP_ID_IOS:-}" ]; then
  FIREBASE_APP_ID_IOS=$(/usr/libexec/PlistBuddy -c 'Print :GOOGLE_APP_ID' "$PLIST")
fi

echo "Starting Flutter on $DEVICE (USE_EMULATOR=true, Auth/Firestore via 127.0.0.1)..."
flutter run -d "$DEVICE" \
  --dart-define=USE_EMULATOR=true \
  --dart-define=FIREBASE_API_KEY="$FIREBASE_API_KEY" \
  --dart-define=FIREBASE_APP_ID_IOS="$FIREBASE_APP_ID_IOS" \
  --dart-define=FIREBASE_APP_ID_WEB="${FIREBASE_APP_ID_WEB:-}" \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID="$FIREBASE_MESSAGING_SENDER_ID" \
  --dart-define=FIREBASE_PROJECT_ID="$FIREBASE_PROJECT_ID" \
  --dart-define=FIREBASE_AUTH_DOMAIN="$FIREBASE_AUTH_DOMAIN" \
  --dart-define=FIREBASE_STORAGE_BUCKET="$FIREBASE_STORAGE_BUCKET" \
  --dart-define=FIREBASE_MEASUREMENT_ID="${FIREBASE_MEASUREMENT_ID:-}" \
  --dart-define=APPLE_SIGN_IN_ENABLED="${APPLE_SIGN_IN_ENABLED:-false}"
