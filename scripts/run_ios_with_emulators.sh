#!/bin/bash

# Run ParkourSpot on an iOS simulator/device against Firebase emulators.
# Prerequisites: ./scripts/start_emulators.sh in another terminal.
# The simulator reaches the emulators on 127.0.0.1 (the host's loopback).
# A physical iPhone can't, so for a device that isn't a simulator the app is
# pointed at this Mac's Wi-Fi address instead (override with EMULATOR_HOST=…).
# The phone has to be on the same network, and allow Local Network access
# when iOS asks.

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

if [ -z "${EMULATOR_HOST:-}" ]; then
  if xcrun simctl list devices | grep -F -- "$DEVICE" | grep -qv "unavailable"; then
    EMULATOR_HOST="127.0.0.1"
  else
    EMULATOR_HOST=$(ipconfig getifaddr en0 || ipconfig getifaddr en1 || true)
    if [ -z "$EMULATOR_HOST" ]; then
      echo "\"$DEVICE\" looks like a physical device, but this Mac has no Wi-Fi address."
      echo "Set EMULATOR_HOST to an address the phone can reach."
      exit 1
    fi
  fi
fi

echo "Starting Flutter on $DEVICE (USE_EMULATOR=true, emulators via $EMULATOR_HOST)..."
flutter run -d "$DEVICE" \
  --dart-define=USE_EMULATOR=true \
  --dart-define=EMULATOR_HOST="$EMULATOR_HOST" \
  --dart-define=FIREBASE_API_KEY="$FIREBASE_API_KEY" \
  --dart-define=FIREBASE_APP_ID_IOS="$FIREBASE_APP_ID_IOS" \
  --dart-define=FIREBASE_APP_ID_WEB="${FIREBASE_APP_ID_WEB:-}" \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID="$FIREBASE_MESSAGING_SENDER_ID" \
  --dart-define=FIREBASE_PROJECT_ID="$FIREBASE_PROJECT_ID" \
  --dart-define=FIREBASE_AUTH_DOMAIN="$FIREBASE_AUTH_DOMAIN" \
  --dart-define=FIREBASE_STORAGE_BUCKET="$FIREBASE_STORAGE_BUCKET" \
  --dart-define=FIREBASE_MEASUREMENT_ID="${FIREBASE_MEASUREMENT_ID:-}" \
  --dart-define=APPLE_SIGN_IN_ENABLED="${APPLE_SIGN_IN_ENABLED:-false}"
