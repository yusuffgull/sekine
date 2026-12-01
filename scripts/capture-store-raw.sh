#!/bin/sh
# Captures the raw 6.9" (1320x2868) screens used by generate-store-screenshots.sh from a
# DEBUG build on an iPhone 17 Pro Max simulator. Status bar is pinned to the demo moment / full battery.
# Usage: scripts/capture-store-raw.sh <simulator-udid> <path/to/Debug-iphonesimulator/Sekine.app>
#
# Data: real Diyanet İstanbul data for the everyday screens (-uiTestSeedIstanbul, needs
# network) at 10 Dec 2026 10:30; Ramadan screens use the DEBUG `istanbul` fixture (2027
# Ramadan, Adhan-computed times) pinned to 20 Feb 2027 16:30, so dates/hicri/times agree.
# The app publishes the -uiTestNow offset to the App Group (DEBUG), so widgets left on the
# springboard after this script show the same countdown as the app.
# Widgets on the springboard / lock screen cannot be added headlessly: they are captured by
# hand (see docs/store-submission.md) into store/screenshots/raw-widgets-*.png.
set -e
cd "$(dirname "$0")/.."

SIM="$1"; APP="$2"
[ -n "$SIM" ] && [ -n "$APP" ] || { echo "usage: $0 <udid> <Sekine.app>"; exit 1; }
BID=com.sekineapp.sekine
OUT=store/screenshots
TMP=$(mktemp -d)
mkdir -p "$OUT"

xcrun simctl bootstatus "$SIM" -b >/dev/null
xcrun simctl uninstall "$SIM" "$BID" 2>/dev/null || true   # clean state every run
xcrun simctl install "$SIM" "$APP"
bar() { xcrun simctl status_bar "$SIM" override --time "$1" --batteryState charged --batteryLevel 100 \
  --cellularBars 4 --wifiBars 3 --dataNetwork wifi --operatorName ""; }

shot() { # name, wait-seconds, launch args...
  name="$1"; wait="$2"; shift 2
  xcrun simctl terminate "$SIM" "$BID" 2>/dev/null || true
  xcrun simctl launch "$SIM" "$BID" -growth.significantOpenCount 0 "$@" >/dev/null
  sleep "$wait"
  xcrun simctl io "$SIM" screenshot "$TMP/$name.png" >/dev/null 2>&1
  cp "$TMP/$name.png" "$OUT/$name.png"
  echo "captured $name"
}

# One demo moment for every everyday frame (status bar, app, widgets and watch agree):
# 10 Dec 2026 10:30 İstanbul -> next prayer Öğle. Ramadan frames: 20 Feb 2027 16:30.
D="-uiTestSeedIstanbul -uiTestNow 2026-12-10T10:30:00+03:00"
R="-uiTestRamadanFixture istanbul -uiTestNow 2027-02-20T16:30:00+03:00 -uiTestSeedFasting"
bar 16:30
# shellcheck disable=SC2086
shot raw-ramadan  10 $R -uiTestTab home
# shellcheck disable=SC2086
shot raw-imsakiye 10 $R -uiTestTab monthly -uiTestOpenImsakiye
# Live Activity lock-screen body (real IftarLockScreenView via ImageRenderer, DEBUG only),
# remaining time = that day's Akşam - now. Rendered 10 s into 16:30, the same instant the
# home capture above is taken (wait 10), so "2 sa 20 dk" and "2:20:50" agree.
# shellcheck disable=SC2086
shot raw-ignore    6 $(echo "$R" | sed 's/16:30:00/16:30:10/') -uiTestRenderLiveActivity
rm -f "$OUT/raw-ignore.png"
DATA=$(xcrun simctl get_app_container "$SIM" "$BID" data)
cp "$DATA/Documents/live-activity.png" "$OUT/raw-live-activity.png"
# The Ramadan fixture overwrites the shared widget cache: reinstall, then capture the
# everyday screens with real İstanbul data and leave that state behind for the widgets.
xcrun simctl uninstall "$SIM" "$BID"
xcrun simctl install "$SIM" "$APP"
bar 10:30
# shellcheck disable=SC2086
shot raw-home     12 $D -uiTestTab home
# shellcheck disable=SC2086
shot raw-monthly  14 $D -uiTestTab monthly
# shellcheck disable=SC2086
shot raw-qibla     8 $D -uiTestTab qibla -uiTestHeading 152
# shellcheck disable=SC2086
shot raw-kaza      8 $D -uiTestSeedKaza -uiTestForcePremium -uiTestTab spiritual -uiTestShowKaza -uiTestFontScale large
# shellcheck disable=SC2086
shot raw-zikir     8 $D -uiTestTab spiritual -uiTestFontScale large
# shellcheck disable=SC2086
shot raw-tesbih    8 $D -tesbih.count 21 -tesbih.rounds 3 -uiTestTab spiritual -uiTestShowTesbih -uiTestFontScale large
# shellcheck disable=SC2086
shot raw-settings  8 $D -uiTestTab settings -uiTestScrollTo notifications
# Diaspora: real Diyanet Berlin data (ezanvakti district 11002), same date at 10:30 local.
# shellcheck disable=SC2086
shot raw-home-berlin    14 -uiTestSeedBerlin -uiTestNow 2026-12-10T10:30:00+01:00 -uiTestTab home
# shellcheck disable=SC2086
shot raw-monthly-berlin 10 -uiTestSeedBerlin -uiTestNow 2026-12-10T10:30:00+01:00 -uiTestTab monthly
# Berlin replaced the saved location: reinstall so the widgets show İstanbul again.
xcrun simctl uninstall "$SIM" "$BID"
xcrun simctl install "$SIM" "$APP"
# Widgets (frame 5) use their own moment so their data does not repeat frame 1: 14:40, before
# İkindi 15:22. Leave the app published at that moment, add the widgets by hand (see
# docs/store-submission.md), relaunch once more right before capturing raw-widgets-home.png.
W="-uiTestSeedIstanbul -uiTestNow 2026-12-10T14:40:00+03:00"
bar 14:40
# shellcheck disable=SC2086
xcrun simctl launch "$SIM" "$BID" -growth.significantOpenCount 0 $W >/dev/null
sleep 10
echo "OK: raw captures in $OUT"
