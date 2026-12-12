#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter SDK नहीं मिला। Flutter install करके दोबारा चलाएँ।" >&2
  exit 127
fi
flutter pub get
flutter build apk --debug
