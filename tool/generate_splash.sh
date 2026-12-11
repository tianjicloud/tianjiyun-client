#!/usr/bin/env bash
# Renders the in-app splash screens: the background is a vector source, the
# glossy 3D emblem a raster composited on top (rsvg-convert will not load it).
set -euo pipefail
cd "$(dirname "$0")/.."
emblem='assets_source/images/icon/蓝色光泽无限云标志.png'
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
# The emblem's visible box in its 1254 px canvas, shadow included.
box_w=895 box_x=178 box_y=306 box_h=783
width=640 cx=540 cy=1170
size=$(( 1254 * width / box_w ))
x=$(( cx - (box_x + box_w / 2) * width / box_w ))
y=$(( cy - (box_y + box_h / 2) * width / box_w ))
for theme in light dark; do
  rsvg-convert "assets_source/images/splash/splash_$theme.svg" -o "$tmp/bg.png"
  magick "$tmp/bg.png" \( "$emblem" -resize "${size}x${size}" \) \
    -geometry "+$x+$y" -composite -quality 90 "assets/images/splash_$theme.jpg"
done
