#!/bin/bash
# Capture the raw App Store screenshots on the iPhone and iPad simulators.
#
#   ./scripts/capture_store_screenshots.sh            # both devices
#   ./scripts/capture_store_screenshots.sh iphone     # one of: iphone, ipad, duo
#
# Runs integration_test/store_screenshots_test.dart against production data,
# signed out, and saves each screen to store/app-store/source/src/<device>/.
# Then frame them with store/app-store/source/render.sh. The simulators get a
# clean status bar (9:41, full battery); the test fakes the location (London's
# South Bank). Needs .env and ios/Runner/GoogleService-Info.plist like
# scripts/build_ios_production.sh.

set -euo pipefail
cd "$(dirname "$0")/.."

IPHONE_MODEL="iPhone 18 Pro Max"     # 1320x2868, App Store's 6.9" size
IPAD_MODEL="iPad Pro 13-inch (M5)"   # 2064x2752, App Store's 13" size
DUO_MODEL="iPhone Duo"               # inner 2007x2853, outer 1398x2034
TEST="integration_test/store_screenshots_test.dart"
OUT_ROOT="store/app-store/source/src"

DEVICES=("${@:-iphone ipad}")
read -r -a DEVICES <<<"${DEVICES[*]}"

set -a
# shellcheck disable=SC1091
source .env
set +a
PLIST="ios/Runner/GoogleService-Info.plist"
IOS_APP_ID=$(/usr/libexec/PlistBuddy -c 'Print :GOOGLE_APP_ID' "$PLIST")
IOS_API_KEY=$(/usr/libexec/PlistBuddy -c 'Print :API_KEY' "$PLIST")

udid_for() {
  xcrun simctl list devices available -j | python3 -c '
import json, sys
name = sys.argv[1]
for runtime, devices in json.load(sys.stdin)["devices"].items():
    if "iOS" in runtime:
        for d in devices:
            if d["name"] == name:
                print(d["udid"]); sys.exit(0)
sys.exit(1)' "$1"
}

# The UUID of iPhone Duo's inner (2007 wide) or outer (1398 wide) display.
duo_display() {
  local width
  case "$2" in inner) width=2007 ;; outer) width=1398 ;; esac
  xcrun simctl io "$1" enumerate | awk -v w="$width" '
    /UUID:/ { uuid = $2 }
    /Default width:/ && $3 == w { print uuid; exit }'
}

capture() {
  local device=$1 model udid out
  case "$device" in
    iphone) model=$IPHONE_MODEL ;;
    ipad) model=$IPAD_MODEL ;;
    duo) model=$DUO_MODEL ;;
    *) echo "❌ Unknown device: $device (iphone, ipad or duo)"; exit 1 ;;
  esac
  udid=$(udid_for "$model") || { echo "❌ No simulator named \"$model\" (Xcode → Devices)"; exit 1; }
  out="$OUT_ROOT/$device"
  mkdir -p "$out"
  echo "📱 $device: $model ($udid)"

  xcrun simctl boot "$udid" 2>/dev/null || true
  xcrun simctl bootstatus "$udid" -b >/dev/null
  xcrun simctl ui "$udid" appearance light
  xcrun simctl status_bar "$udid" override --time 9:41 --dataNetwork wifi \
    --wifiMode active --wifiBars 3 --cellularMode active --cellularBars 4 \
    --batteryState charged --batteryLevel 100
  # A fresh install: signed out, no saved filters. Location access is granted
  # when the test asks (STORE_GRANT), so no prompt covers the screens.
  xcrun simctl uninstall "$udid" parkour.spot 2>/dev/null || true
  local log="build/store_screenshots_$device.log"

  local shots=0
  mkdir -p build && : >"$log"
  while IFS= read -r line; do
    echo "$line" >>"$log"
    if [[ "$line" == *STORE_GRANT* ]]; then
      xcrun simctl privacy "$udid" grant location parkour.spot
      xcrun simctl location "$udid" set 51.5036,-0.1130
      echo "   📍 location access granted"
    elif [[ "$line" == *STORE_OFFLINE* ]]; then
      # A firewall (such as Intego) holds each fresh install offline until
      # it's allowed; the test waits for that.
      echo "   ⏳ no network: allow Runner in the firewall prompt, the test waits"
      osascript -e 'display notification "Allow Runner in the firewall prompt" with title "Store screenshots are waiting"' 2>/dev/null || true
    elif [[ "$line" == *STORE_ONLINE* ]]; then
      echo "   🌐 online"
    elif [[ "$line" =~ STORE_SHOT\ ([a-z_]+) ]]; then
      name=${BASH_REMATCH[1]}
      if [ "$device" = duo ]; then
        # Two displays: save each one, in duo-inner/ and duo-outer/.
        for display in inner outer; do
          mkdir -p "$OUT_ROOT/duo-$display"
          xcrun simctl io "$udid" screenshot --type=png \
            --display="$(duo_display "$udid" "$display")" \
            "$OUT_ROOT/duo-$display/$name.png" >/dev/null 2>&1
        done
      else
        xcrun simctl io "$udid" screenshot --type=png "$out/$name.png" >/dev/null 2>&1
      fi
      echo "   📸 $name"
      shots=$((shots + 1))
    elif [[ "$line" =~ (EXCEPTION|Test failed|Some tests failed|\[E\]|Error:) ]]; then
      echo "   $line"
    fi
  done < <(flutter test "$TEST" -d "$udid" \
    --dart-define=USE_EMULATOR=false \
    --dart-define=FIREBASE_API_KEY="$IOS_API_KEY" \
    --dart-define=FIREBASE_APP_ID_IOS="${FIREBASE_APP_ID_IOS:-$IOS_APP_ID}" \
    --dart-define=FIREBASE_MESSAGING_SENDER_ID="$FIREBASE_MESSAGING_SENDER_ID" \
    --dart-define=FIREBASE_PROJECT_ID="$FIREBASE_PROJECT_ID" \
    --dart-define=FIREBASE_AUTH_DOMAIN="${FIREBASE_AUTH_DOMAIN:-}" \
    --dart-define=FIREBASE_STORAGE_BUCKET="${FIREBASE_STORAGE_BUCKET:-}" \
    --dart-define=FIREBASE_MEASUREMENT_ID="${FIREBASE_MEASUREMENT_ID:-}" \
    --dart-define=APPLE_SIGN_IN_ENABLED="${APPLE_SIGN_IN_ENABLED:-false}" 2>&1)

  xcrun simctl status_bar "$udid" clear
  if [ "$shots" -lt 7 ]; then
    echo "❌ $device: only $shots of 7 screenshots; full log: $log"
    exit 1
  fi
  echo "✅ $device: $shots screenshots in $out"
}

for device in "${DEVICES[@]}"; do
  capture "$device"
done
echo "Next: store/app-store/source/render.sh"
