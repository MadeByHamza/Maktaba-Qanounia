#!/usr/bin/env bash
# Print an APK's signer certificate SHA-256 and fail if it is not the Dostor release key.
set -euo pipefail
EXPECTED="B05612D66E636335B4742EAE96A300BC5823941D4E8DFADE76E0C981809D15B4"
APK="${1:?usage: tool/check_signer.sh <apk>}"
SDK="${ANDROID_SDK_ROOT:-$HOME/android-sdk}"
APKSIGNER="$(ls -d "$SDK"/build-tools/*/apksigner 2>/dev/null | sort -V | tail -1)"
[ -n "$APKSIGNER" ] || { echo "apksigner not found under $SDK/build-tools" >&2; exit 2; }
GOT="$("$APKSIGNER" verify --print-certs "$APK" | sed -n 's/^Signer #1 certificate SHA-256 digest: //p' | tr -d ':' | tr '[:lower:]' '[:upper:]')"
echo "apk:    $APK"
echo "signer: $GOT"
echo "expect: $EXPECTED"
if [ "$GOT" = "$EXPECTED" ]; then echo "OK: signed with the Dostor release key"; else echo "MISMATCH: do not deliver this file" >&2; exit 1; fi
