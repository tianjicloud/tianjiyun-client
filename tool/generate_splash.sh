#!/usr/bin/env bash
# Renders the in-app splash backgrounds and the emblem the splash draws on top.
# The emblem is its own asset so Flutter can place it exactly where Android 12+
# leaves the system splash logo (same crop, same width), with no jump between them.
set -euo pipefail
cd "$(dirname "$0")/.."
emblem='assets_source/images/icon/蓝色光泽无限云标志.png'
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
# The emblem's visible box in its 1254 px canvas, shadow included; the Android
# splash_logo and lib/widgets/brand_splash.dart both use exactly this crop.
box='895x783+178+306'
magick "$emblem" -crop "$box" +repage -resize 560x "assets/images/splash_emblem.png"
for theme in light dark; do
  rsvg-convert "assets_source/images/splash/splash_$theme.svg" -o "$tmp/bg.png"
  magick "$tmp/bg.png" -quality 90 "assets/images/splash_$theme.jpg"
done
