#!/usr/bin/env bash
# Regenerates every raster brand asset from the SVG masters in docs/design-system/brand.
# Requires: rsvg-convert (librsvg). macOS: `brew install librsvg`; Debian/Ubuntu: `apt install librsvg2-bin`.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BRAND="$ROOT/docs/design-system/brand"
MOBILE="$ROOT/apps/mobile"
ADMIN="$ROOT/apps/admin"
BG="#100D20"

command -v rsvg-convert >/dev/null || { echo "rsvg-convert is required (librsvg)"; exit 1; }

png() { # svg width out [background]
  mkdir -p "$(dirname "$3")"
  if [[ -n "${4:-}" ]]; then rsvg-convert -w "$2" -h "$2" -b "$4" "$1" -o "$3"; else rsvg-convert -w "$2" -h "$2" "$1" -o "$3"; fi
}

# ---- Brand exports ----
png "$BRAND/soul-icon.svg" 1024 "$BRAND/export/soul-icon-1024.png"
png "$BRAND/soul-icon-fullbleed.svg" 512 "$BRAND/export/soul-store-icon-512.png"
png "$BRAND/soul-mark.svg" 512 "$BRAND/export/soul-mark-512.png"
rsvg-convert -w 1520 -h 400 "$BRAND/soul-logo-horizontal.svg" -o "$BRAND/export/soul-logo-horizontal.png"
# Social avatars (profile pictures on social networks): full-bleed square, platforms crop to a circle.
png "$BRAND/soul-icon-fullbleed.svg" 400 "$BRAND/export/social-avatar-400.png"

# ---- Flutter in-app assets ----
cp "$BRAND/soul-mark.svg" "$MOBILE/assets/brand/soul_mark.svg"
cp "$BRAND/soul-icon.svg" "$MOBILE/assets/brand/soul_icon.svg"

# ---- Android launcher icons (legacy + adaptive) ----
RES="$MOBILE/android/app/src/main/res"
declare -A LEGACY=([mdpi]=48 [hdpi]=72 [xhdpi]=96 [xxhdpi]=144 [xxxhdpi]=192)
declare -A ADAPTIVE=([mdpi]=108 [hdpi]=162 [xhdpi]=216 [xxhdpi]=324 [xxxhdpi]=432)
declare -A SPLASH=([mdpi]=96 [hdpi]=144 [xhdpi]=192 [xxhdpi]=288 [xxxhdpi]=384)
for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  png "$BRAND/soul-icon.svg" "${LEGACY[$d]}" "$RES/mipmap-$d/ic_launcher.png"
  png "$BRAND/soul-adaptive-foreground.svg" "${ADAPTIVE[$d]}" "$RES/mipmap-$d/ic_launcher_foreground.png"
  png "$BRAND/soul-mark.svg" "${SPLASH[$d]}" "$RES/drawable-$d/splash_logo.png"
done

# ---- iOS app icon (no alpha allowed → full-bleed with solid background) ----
ICONSET="$MOBILE/ios/Runner/Assets.xcassets/AppIcon.appiconset"
for spec in 20:1 20:2 20:3 29:1 29:2 29:3 40:1 40:2 40:3 60:2 60:3 76:1 76:2 83.5:2 1024:1; do
  size="${spec%%:*}"; scale="${spec##*:}"
  px=$(python3 -c "print(int(round(float('$size')*$scale)))")
  png "$BRAND/soul-icon-fullbleed.svg" "$px" "$ICONSET/Icon-App-${size}x${size}@${scale}x.png" "$BG"
done
# Strip alpha channel for App Store validation.
if command -v convert >/dev/null; then
  for f in "$ICONSET"/*.png; do convert "$f" -background "$BG" -alpha remove -alpha off "$f"; done
fi

# ---- iOS launch image ----
LAUNCH="$MOBILE/ios/Runner/Assets.xcassets/LaunchImage.imageset"
png "$BRAND/soul-mark.svg" 120 "$LAUNCH/LaunchImage.png"
png "$BRAND/soul-mark.svg" 240 "$LAUNCH/LaunchImage@2x.png"
png "$BRAND/soul-mark.svg" 360 "$LAUNCH/LaunchImage@3x.png"

# ---- Admin ----
mkdir -p "$ADMIN/public/brand"
cp "$BRAND/soul-icon.svg" "$BRAND/soul-mark.svg" "$ADMIN/public/brand/"
# Installable admin app (PWA) icons
png "$BRAND/soul-icon.svg" 192 "$ADMIN/public/brand/icon-192.png"
png "$BRAND/soul-icon.svg" 512 "$ADMIN/public/brand/icon-512.png"
png "$BRAND/soul-icon-fullbleed.svg" 512 "$ADMIN/public/brand/icon-maskable-512.png"
png "$BRAND/soul-icon-fullbleed.svg" 180 "$ADMIN/public/brand/apple-touch-icon.png" "$BG"

echo "✓ Brand assets regenerated"
