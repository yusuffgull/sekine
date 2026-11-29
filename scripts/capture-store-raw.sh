#!/bin/sh
# Captures the raw 6.9" (1320x2868) screens used by generate-store-screenshots.sh from a
# DEBUG build on an iPhone 17 Pro Max simulator. Status bar is pinned to 9:41 / full battery.
# Usage: scripts/capture-store-raw.sh <simulator-udid> <path/to/Debug-iphonesimulator/Sekine.app>
#
# Data: real Diyanet İstanbul data for the everyday screens (-uiTestSeedIstanbul, needs
# network); Ramadan screens use the DEBUG `istanbul` fixture (2027 Ramadan, Adhan-computed
# times) pinned to 20 Feb 2027 16:05, so dates/hicri/times are mutually consistent.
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
xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged --batteryLevel 100 \
  --cellularBars 4 --wifiBars 3 --dataNetwork wifi --operatorName ""

shot() { # name, wait-seconds, launch args...
  name="$1"; wait="$2"; shift 2
  xcrun simctl terminate "$SIM" "$BID" 2>/dev/null || true
  xcrun simctl launch "$SIM" "$BID" -growth.significantOpenCount 0 "$@" >/dev/null
  sleep "$wait"
  xcrun simctl io "$SIM" screenshot "$TMP/$name.png" >/dev/null 2>&1
  cp "$TMP/$name.png" "$OUT/$name.png"
  echo "captured $name"
}

R="-uiTestRamadanFixture istanbul -uiTestNow 2027-02-20T16:05:00+03:00"
shot raw-home     12 -uiTestSeedIstanbul -uiTestTab home
shot raw-monthly  14 -uiTestSeedIstanbul -uiTestTab monthly -uiTestMonthOffset 1
shot raw-qibla     8 -uiTestSeedIstanbul -uiTestTab qibla
shot raw-kaza      8 -uiTestSeedIstanbul -uiTestSeedKaza -uiTestTab spiritual -uiTestShowKaza
# shellcheck disable=SC2086
shot raw-ramadan  10 $R -uiTestTab home
# shellcheck disable=SC2086
shot raw-imsakiye 10 $R -uiTestTab monthly -uiTestMonthOffset 3 -uiTestOpenImsakiye
# Live Activity lock-screen body (real IftarLockScreenView via ImageRenderer, DEBUG only).
shot raw-ignore    6 -uiTestSeedIstanbul -uiTestRenderLiveActivity
rm -f "$OUT/raw-ignore.png"
DATA=$(xcrun simctl get_app_container "$SIM" "$BID" data)
cp "$DATA/Documents/live-activity.png" "$OUT/raw-live-activity.png"
# The Ramadan fixture overwrote the shared widget cache: reinstall and leave real İstanbul
# data behind, so springboard / lock-screen widgets can be captured next (by hand).
xcrun simctl uninstall "$SIM" "$BID"
xcrun simctl install "$SIM" "$APP"
xcrun simctl launch "$SIM" "$BID" -growth.significantOpenCount 0 -uiTestSeedIstanbul >/dev/null
sleep 10
echo "OK: raw captures in $OUT"
