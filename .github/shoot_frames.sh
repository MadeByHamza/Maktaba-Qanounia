#!/usr/bin/env bash
# Runs on the emulator that the Screenshots workflow boots: shoot_frames.sh NAME
# WIDTH HEIGHT, where the emulator was started with a skin of that pixel size and
# density 480 turns it into the phone size being photographed.
#
# Kept in a file rather than inline in the workflow because the emulator action
# feeds its script to sh -c line by line, so a shell function defined across
# several lines is not a function there, it is a syntax error.
set -euo pipefail

name=$1
adb install -r build/app/outputs/flutter-apk/app-debug.apk

adb shell wm density 480
# Fresh data, so the welcome screen is the first-launch state being photographed.
adb shell pm clear ma.maktabaqanounia.app
adb shell am start -W -n ma.maktabaqanounia.app/.MainActivity

# Give the app the time to parse the library and paint, then prove it is the
# thing on screen instead of photographing whatever else is there.
sleep 15
if ! adb shell pidof ma.maktabaqanounia.app > /dev/null; then
  echo "the app is not running; last log lines:"
  adb logcat -d -t 300
  exit 1
fi

mkdir -p frames
adb exec-out screencap -p > "frames/${name}.png"
echo "shot ${name}: $(wc -c < "frames/${name}.png") bytes, $(adb shell wm size | tail -1)"
