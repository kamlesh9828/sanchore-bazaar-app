#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter SDK नहीं मिला। Flutter install करके दोबारा चलाएँ।" >&2
  exit 127
fi
if [[ -z "${FIREBASE_WEB_API_KEY:-}" ]]; then
  echo "FIREBASE_WEB_API_KEY missing. Flutter Web ke liye alag Browser-restricted Firebase API key set karein; Android key ka fallback nahi hoga." >&2
  exit 2
fi
flutter pub get
flutter build web --release --dart-define="FIREBASE_WEB_API_KEY=${FIREBASE_WEB_API_KEY}"
