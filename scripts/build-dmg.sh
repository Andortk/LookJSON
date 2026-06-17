#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCHEME="LookJSON"
PROJECT="$ROOT/LookJSON.xcodeproj"
BUILD_DIR="$ROOT/build"
STAGING_DIR="$ROOT/build/dmg-staging"
APP_NAME="LookJSON"
VERSION="${1:-1.0.0}"
DMG_PATH="$ROOT/${APP_NAME}-${VERSION}-macOS-arm64.dmg"
BACKGROUND="$ROOT/packaging/dmg-background.png"
VOLUME_NAME="LookJSON"

if [[ ! -f "$ROOT/packaging/icon-1024.png" ]]; then
  echo "Missing packaging/icon-1024.png" >&2
  exit 1
fi

chmod +x "$ROOT/scripts/generate-app-icon.sh"
"$ROOT/scripts/generate-app-icon.sh" "$ROOT/packaging/icon-1024.png"

if [[ ! -f "$BACKGROUND" ]]; then
  python3 "$ROOT/scripts/generate-dmg-background.py"
fi

# Release any stale installer mounts
shopt -s nullglob
for mount in /Volumes/${VOLUME_NAME}*; do
  if [[ -d "$mount" ]]; then
    hdiutil detach "$mount" -force -quiet 2>/dev/null || true
  fi
done
shopt -u nullglob

rm -rf "$STAGING_DIR"
mkdir -p "$STAGING_DIR"

xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -arch arm64 \
  ONLY_ACTIVE_ARCH=YES \
  CODE_SIGN_IDENTITY="-" \
  CODE_SIGNING_ALLOWED=YES \
  SYMROOT="$BUILD_DIR" \
  build

APP_PATH="$(find "$BUILD_DIR" -path "*/Release/${APP_NAME}.app" -maxdepth 6 | head -n 1)"
if [[ -z "$APP_PATH" ]]; then
  echo "Could not locate built app" >&2
  exit 1
fi

ditto "$APP_PATH" "$STAGING_DIR/${APP_NAME}.app"
codesign --force --deep --sign - "$STAGING_DIR/${APP_NAME}.app"

rm -f "$DMG_PATH" "$ROOT/build/${APP_NAME}.tmp.dmg"

create-dmg \
  --volname "$VOLUME_NAME" \
  --volicon "$ROOT/packaging/icon-1024.png" \
  --background "$BACKGROUND" \
  --window-pos 140 120 \
  --window-size 660 400 \
  --icon-size 96 \
  --icon "${APP_NAME}.app" 170 200 \
  --hide-extension "${APP_NAME}.app" \
  --app-drop-link 490 200 \
  --no-internet-enable \
  "$DMG_PATH" \
  "$STAGING_DIR/${APP_NAME}.app"

echo "Created $DMG_PATH"
du -sh "$STAGING_DIR/${APP_NAME}.app" "$DMG_PATH"