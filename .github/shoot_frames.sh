#!/usr/bin/env bash
# Runs on the emulator that the Screenshots workflow boots. Two phone sizes, the
# app data cleared before each shot so the welcome screen is the first-launch
# state, which is the state being photographed.
#
# Kept in a file rather than inline in the workflow because the emulator action
# feeds the script to `sh -c` line by line, so a shell function defined across
# several lines is not a function there, it is a syntax error.
set -euo pipefail

adb install -r build/app/outputs/flutter-apk/app-debug.apk
mkdir -p frames

shoot() {
  local w=$1 h=$2 name=$3
  adb shell wm size "${w}x${h}"
  adb shell wm density 480
  adb shell pm clear ma.dostor.app
  adb shell am start -n ma.dostor.app/.MainActivity
  sleep 15
  adb exec-out screencap -p > "frames/${name}.png"
  echo "shot ${name}: $(wc -c < "frames/${name}.png") bytes"
}

shoot 1080 2400 welcome-360x800
shoot 1290 2796 welcome-430x932

ls -l frames
