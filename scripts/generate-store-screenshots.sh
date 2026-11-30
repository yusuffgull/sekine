#!/bin/sh
# Regenerates the App Store marketing screenshots (8 frames, story order) from raw captures.
#
# Sources (all in git):
#   store/screenshots/raw-*.png         6.9" raw captures — re-capture with
#                                       scripts/capture-store-raw.sh (+ raw-widgets-home.png by hand)
#   store/screenshots-watch/watch-home.png  Watch capture (422x514) at the same demo moment
#                                       (its simulator clock is covered with 10:30 in 5-watch.html)
#   fastlane/html-screens/frames/       one HTML file per frame + base.css + panorama.svg
#                                       (frames 1-3 share one 3960px panorama: day -> iftar -> night,
#                                       with the gold "day arc" signature line and six vakit dots)
# Rendering: WKWebView via scripts/html-to-png.swift — no external services, no Chrome.
# Outputs:
#   store/screenshots-marketing/      6.9" 1320x2868 — primary ASC upload
#   store/screenshots-marketing-6.5/  6.5" 1284x2778 — uniform resize of the same render
#   store/screenshots-watch/          Watch (422x514) raw captures, uploaded as-is
set -e

cd "$(dirname "$0")/.."

frames=fastlane/html-screens/frames
work=fastlane/html-screens/rendered
mkdir -p "$frames/assets" "$work" store/screenshots-marketing store/screenshots-marketing-6.5
cp store/screenshots/raw-*.png store/screenshots-watch/watch-home.png \
   Sekine/Resources/Assets.xcassets/AppIcon.appiconset/icon-1024.png "$frames/assets/"

# Replace the previous set entirely (names changed with the 1.11 redesign).
rm -f store/screenshots-marketing/*.png store/screenshots-marketing-6.5/*.png

for f in 1-hero 2-ramazan 3-bildirim 4-aylik 5-widget 6-watch 7-kible 8-kaza; do
  swift scripts/html-to-png.swift "$frames/$f.html" "$work/$f.png" 1320 2868
  # WKWebView snapshots at the display's backing scale (2x); normalize to exact ASC sizes.
  sips -z 2868 1320 "$work/$f.png" --out "store/screenshots-marketing/$f.png" >/dev/null
  sips -z 2778 1284 "$work/$f.png" --out "store/screenshots-marketing-6.5/$f.png" >/dev/null
done

echo "OK: marketing screenshots written to store/screenshots-marketing/ and store/screenshots-marketing-6.5/"
