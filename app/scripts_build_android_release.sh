#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter SDK नहीं मिला। Flutter install करके दोबारा चलाएँ।" >&2
  exit 127
fi
if [[ ! -f android/key.properties ]]; then
  echo "Release signing key नहीं मिली। android/key.properties.example को android/key.properties बनाकर अपनी निजी keystore जानकारी भरें। कोई debug-signed release नहीं बनाई जाएगी।" >&2
  exit 2
fi
flutter pub get
flutter build appbundle --release
