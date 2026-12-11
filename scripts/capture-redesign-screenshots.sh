#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
DESKTOP="$HOME/Desktop/NOOP-Redesign-Screenshots"
REPO_SHOTS="$ROOT/docs/redesign/screenshots"
STAGING=""
xcodegen generate
xcodebuild -project Strand.xcodeproj -scheme Strand -configuration Debug -destination 'platform=macOS' \
  -derivedDataPath "$ROOT/build" \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO build-for-testing
xcodebuild -project Strand.xcodeproj -scheme Strand -configuration Debug -destination 'platform=macOS' \
  -derivedDataPath "$ROOT/build" \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO \
  -only-testing:StrandTests/MacRedesignSnapshotTests/testWriteRedesignScreenshotsToDesktop \
  test-without-building
CONTAINER_CACHE="$HOME/Library/Containers/com.noopapp.noop.staging/Data/Library/Caches/NOOP-Redesign-Screenshots"
STAGING="$CONTAINER_CACHE"
if [[ ! -d "$STAGING" ]]; then
  STAGING="$HOME/Library/Caches/NOOP-Redesign-Screenshots"
fi
mkdir -p "$DESKTOP" "$REPO_SHOTS"
if compgen -G "$STAGING/*.png" > /dev/null; then
  cp -f "$STAGING"/*.png "$DESKTOP/"
  cp -f "$STAGING"/*.png "$REPO_SHOTS/"
  echo "✓ Wrote PNGs to $DESKTOP and $REPO_SHOTS"
else
  echo "No PNGs in $STAGING — check sandbox / test logs" >&2
  exit 1
fi