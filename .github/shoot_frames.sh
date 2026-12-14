#!/usr/bin/env bash
# Runs on the emulator that the Screenshots workflow boots: shoot_frames.sh NAME
# where the emulator was started with a skin of that pixel size and density 480
# turns it into the phone size being photographed.
#
# Kept in a file rather than inline in the workflow because the emulator action
# feeds its script to sh -c line by line, so a shell function defined across
# several lines is not a function there, it is a syntax error.
set -euo pipefail

name=$1
adb install -r build/app/outputs/flutter-apk/app-debug.apk

adb shell wm density 480
# Fresh data, so the welcome screen is the first-launch state being photographed.
adb shell pm clear ma.dostor.app
adb shell am start -W -n ma.dostor.app/.MainActivity

# Watch the process while the app parses the library and paints: the time it
# disappears is the difference between a crash on the first frames and something
# killing it later.
echo "pid right after am start: $(adb shell pidof ma.dostor.app || echo none)"
for step in 1 2 3; do
  sleep 5
  echo "t+$((step * 5))s pid=$(adb shell pidof ma.dostor.app || echo none)"
done

if ! adb shell pidof ma.dostor.app > /dev/null; then
  echo "=== the app is not running. Its own lines, and the engine's:"
  adb logcat -d -v time 2>&1 \
    | grep -E 'ma\.dostor\.app|flutter|AndroidRuntime|libc|DEBUG|art ' \
    | tail -150 || true
  echo "=== process deaths, crashes and kills recorded by the system:"
  adb logcat -d -b events -v brief 2>&1 \
    | grep -E 'am_proc_died|am_kill|am_crash|am_anr|am_proc_start' \
    | tail -40 || true
  echo "=== memory when it died:"
  adb shell cat /proc/meminfo | head -5 || true
  echo "=== the APK's ABIs:"
  unzip -l build/app/outputs/flutter-apk/app-debug.apk 2>/dev/null \
    | grep -E 'lib/[^/]+/libflutter\.so' || true
  exit 1
fi

mkdir -p frames
adb exec-out screencap -p > "frames/${name}.png"
echo "shot ${name}: $(wc -c < "frames/${name}.png") bytes, $(adb shell wm size | tail -1)"
