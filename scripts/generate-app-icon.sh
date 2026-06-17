#!/usr/bin/env bash
# Generates all macOS AppIcon sizes from a 1024x1024 master PNG.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MASTER="${1:-$ROOT/packaging/icon-1024.png}"
ICONSET="$ROOT/LookJSON/Assets.xcassets/AppIcon.appiconset"

if [[ ! -f "$MASTER" ]]; then
  echo "Master icon not found: $MASTER" >&2
  exit 1
fi

WORK_MASTER="$MASTER"
if file -b --mime-type "$MASTER" | grep -q jpeg; then
  WORK_MASTER="$(mktemp /tmp/lookjson-icon.XXXXXX.png)"
  sips -s format png "$MASTER" --out "$WORK_MASTER" >/dev/null
fi

mkdir -p "$ICONSET"

declare -a SIZES=(
  "16:16x16"
  "32:16x16@2x"
  "32:32x32"
  "64:32x32@2x"
  "128:128x128"
  "256:128x128@2x"
  "256:256x256"
  "512:256x256@2x"
  "512:512x512"
  "1024:512x512@2x"
)

for entry in "${SIZES[@]}"; do
  px="${entry%%:*}"
  name="${entry##*:}"
  sips -z "$px" "$px" "$WORK_MASTER" --out "$ICONSET/icon_${name}.png" >/dev/null
done

[[ "$WORK_MASTER" != "$MASTER" ]] && rm -f "$WORK_MASTER"

cat > "$ICONSET/Contents.json" <<'JSON'
{
  "images" : [
    { "filename" : "icon_16x16.png", "idiom" : "mac", "scale" : "1x", "size" : "16x16" },
    { "filename" : "icon_16x16@2x.png", "idiom" : "mac", "scale" : "2x", "size" : "16x16" },
    { "filename" : "icon_32x32.png", "idiom" : "mac", "scale" : "1x", "size" : "32x32" },
    { "filename" : "icon_32x32@2x.png", "idiom" : "mac", "scale" : "2x", "size" : "32x32" },
    { "filename" : "icon_128x128.png", "idiom" : "mac", "scale" : "1x", "size" : "128x128" },
    { "filename" : "icon_128x128@2x.png", "idiom" : "mac", "scale" : "2x", "size" : "128x128" },
    { "filename" : "icon_256x256.png", "idiom" : "mac", "scale" : "1x", "size" : "256x256" },
    { "filename" : "icon_256x256@2x.png", "idiom" : "mac", "scale" : "2x", "size" : "256x256" },
    { "filename" : "icon_512x512.png", "idiom" : "mac", "scale" : "1x", "size" : "512x512" },
    { "filename" : "icon_512x512@2x.png", "idiom" : "mac", "scale" : "2x", "size" : "512x512" }
  ],
  "info" : { "author" : "xcode", "version" : 1 }
}
JSON

echo "Generated AppIcon.appiconset from $MASTER"