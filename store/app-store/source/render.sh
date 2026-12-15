#!/bin/bash
# Frame the App Store screenshots from frame.html (captions in its FRAMES list,
# shared with the Play listing). Raw captures in src/iphone and src/ipad come
# from scripts/capture_store_screenshots.sh. Output: ../graphics/<device>/<N>.png,
# uploaded by scripts/upload_app_store_listing.py. Also renders header.html, the
# universal header and search results asset, to ../graphics/header.png: upload
# that one by hand in App Store Connect.
set -euo pipefail
cd "$(dirname "$0")"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
render() {
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files \
    --force-device-scale-factor=1 --virtual-time-budget=8000 --window-size="$2" \
    --screenshot="$3" "file://$PWD/$1" 2>/dev/null
}
for device in iphone ipad; do
  case "$device" in iphone) size=1320,2868 ;; ipad) size=2064,2752 ;; esac
  mkdir -p "../graphics/$device"
  for i in 0 1 2 3 4 5 6; do
    render "frame.html?device=$device&i=$i" "$size" "../graphics/$device/$((i+1)).png"
  done
done
# The universal creative asset (product page header and search results).
render header.html 5244,2950 "../graphics/header.png"
echo "Rendered to ../graphics"
