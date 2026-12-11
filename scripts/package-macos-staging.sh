#!/usr/bin/env bash
# Build ad-hoc-signed Arken.app and zip to ~/Desktop/Arken.zip (Debug, no install).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

DEST_ZIP="${1:-$HOME/Desktop/Arken.zip}"
DERIVED="build"
APP_NAME="Arken.app"
PRODUCT="$DERIVED/Build/Products/Debug/$APP_NAME"

echo "→ xcodegen"
xcodegen generate

echo "→ xcodebuild (adhoc Debug)"
xcodebuild \
  -project Strand.xcodeproj \
  -scheme Strand \
  -configuration Debug \
  -destination 'platform=macOS' \
  -derivedDataPath "$DERIVED" \
  CODE_SIGN_IDENTITY="-" \
  CODE_SIGNING_REQUIRED=NO \
  build

if [[ ! -d "$PRODUCT" ]]; then
  echo "Missing product: $PRODUCT" >&2
  exit 1
fi

echo "→ codesign check"
codesign -dvv "$PRODUCT" 2>&1 | head -5

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp -R "$PRODUCT" "$STAGE/"

rm -f "$DEST_ZIP"
ditto -c -k --sequesterRsrc --keepParent "$STAGE/$APP_NAME" "$DEST_ZIP"

echo "✓ Wrote $DEST_ZIP"
echo "  Bundle ID: com.noopapp.noop.staging — use scripts/build-install-mac.sh to install /Applications/Arken.app"