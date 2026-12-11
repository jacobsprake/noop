#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
DESKTOP="$HOME/Desktop/NOOP-Redesign-Screenshots"
REPO_SHOTS="$ROOT/docs/redesign/screenshots"
APP_NAME="Arken"
BUNDLE_ID="com.noopapp.noop.staging"
CONTAINER="$HOME/Library/Containers/$BUNDLE_ID/Data/Library/Application Support/RedesignDemo"
CAPTURES="$CONTAINER/captures"
STORE_DB="$CONTAINER/OpenWhoop/whoop.sqlite"

mkdir -p "$DESKTOP" "$REPO_SHOTS"

xcodegen generate
xcodebuild -project Strand.xcodeproj -scheme Strand -configuration Debug -destination 'platform=macOS' \
  -derivedDataPath "$ROOT/build" \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO build

APP="$ROOT/build/Build/Products/Debug/$APP_NAME.app"
[[ -d "$APP" ]] || { echo "Missing $APP" >&2; exit 1; }

killall "$APP_NAME" 2>/dev/null || true
sleep 0.5

# Fresh isolated demo DB inside the app sandbox (never Jacob's real OpenWhoop tree).
rm -f "$STORE_DB" "$STORE_DB-wal" "$STORE_DB-shm"
rm -rf "$CAPTURES"
mkdir -p "$CAPTURES"

capture() {
  local outfile="$1"
  local nav="$2"
  local rel="captures/$(basename "$outfile")"
  echo "→ Capturing $nav → $(basename "$outfile")"
  rm -f "$CAPTURES/$(basename "$outfile")"
  open -W -n "$APP" --args --demo-redesign --demo-seed --demo-nav "$nav" --demo-capture "$rel"
  local src="$CAPTURES/$(basename "$outfile")"
  if [[ ! -f "$src" ]]; then
    echo "Capture failed for $nav (no file at $src)" >&2
    exit 1
  fi
  cp -f "$src" "$outfile"
  cp -f "$src" "$DESKTOP/$(basename "$outfile")"
}

capture "$REPO_SHOTS/01-Today-Dark.png" "today"
capture "$REPO_SHOTS/02-Live-Dark.png" "live"
capture "$REPO_SHOTS/03-Recovery-Dark.png" "recovery"
capture "$REPO_SHOTS/04-Strain-Dark.png" "strain"
capture "$REPO_SHOTS/05-Sleep-Dark.png" "sleep"
capture "$REPO_SHOTS/06-Trends-Dark.png" "trends"
capture "$REPO_SHOTS/07-Customise-Dark.png" "customise"
capture "$REPO_SHOTS/08-Settings-Appearance-Dark.png" "settings"
capture "$REPO_SHOTS/09-Today-Warm-Light.png" "today-light"
capture "$REPO_SHOTS/10-Pairing-Dark.png" "pairing"
capture "$REPO_SHOTS/14-Arken-Heatmaps-Recovery-Year.png" "heatmaps"

echo "✓ Wrote 11 window PNGs to $DESKTOP and $REPO_SHOTS"