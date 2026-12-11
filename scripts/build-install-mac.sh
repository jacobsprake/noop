#!/usr/bin/env bash
# Build Release Arken.app (com.noopapp.noop.staging), ad-hoc sign, install to /Applications, zip Desktop.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP_NAME="Arken.app"
EXEC_NAME="Arken"
BUNDLE_ID="com.noopapp.noop.staging"
INSTALL_PATH="/Applications/$APP_NAME"
DESKTOP_ZIP="${1:-$HOME/Desktop/Arken.zip}"
DERIVED="build"
PRODUCT="$DERIVED/Build/Products/Release/$APP_NAME"

echo "→ xcodegen"
xcodegen generate

echo "→ xcodebuild Release (adhoc)"
xcodebuild \
  -project Strand.xcodeproj \
  -scheme Strand \
  -configuration Release \
  -destination 'platform=macOS' \
  -derivedDataPath "$DERIVED" \
  CODE_SIGN_IDENTITY="-" \
  CODE_SIGNING_REQUIRED=NO \
  DEBUG_INFORMATION_FORMAT=dwarf \
  build

if [[ ! -d "$PRODUCT" ]]; then
  echo "Missing product: $PRODUCT" >&2
  exit 1
fi

# Verify bundle id before touching /Applications.
ACTUAL_ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$PRODUCT/Contents/Info.plist")"
if [[ "$ACTUAL_ID" != "$BUNDLE_ID" ]]; then
  echo "Refusing to install: expected bundle id $BUNDLE_ID, got $ACTUAL_ID" >&2
  exit 1
fi

echo "→ quit running Arken"
killall "$EXEC_NAME" 2>/dev/null || true
sleep 0.4

if [[ -d "$INSTALL_PATH" ]]; then
  INSTALLED_ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$INSTALL_PATH/Contents/Info.plist" 2>/dev/null || true)"
  if [[ -n "$INSTALLED_ID" && "$INSTALLED_ID" != "$BUNDLE_ID" ]]; then
    echo "Refusing to replace non-Arken app at $INSTALL_PATH (bundle id $INSTALLED_ID)" >&2
    exit 1
  fi
  rm -rf "$INSTALL_PATH"
fi

echo "→ install $INSTALL_PATH"
ditto "$PRODUCT" "$INSTALL_PATH"

echo "→ codesign check"
codesign -dvv "$INSTALL_PATH" 2>&1 | head -5

rm -f "$DESKTOP_ZIP"
ditto -c -k --sequesterRsrc --keepParent "$INSTALL_PATH" "$DESKTOP_ZIP"

echo "✓ Installed $INSTALL_PATH"
echo "✓ Wrote $DESKTOP_ZIP"
echo "  Bundle ID: $BUNDLE_ID (OpenWhoop data path unchanged)"
echo "  Does not modify ~/Downloads/NOOP Staging.app or other NOOP installs."