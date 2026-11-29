#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if ! command -v flutter >/dev/null 2>&1; then
  echo 'Flutter belum tersedia di PATH. Lihat https://docs.flutter.dev/get-started/install'
  exit 1
fi
if [[ "$(uname)" == 'Darwin' ]]; then
  flutter create --project-name mentalcare --platforms=android,ios .
  python3 tools/patch_ios_plist.py
else
  flutter create --project-name mentalcare --platforms=android .
fi
flutter pub get
flutter analyze
printf '\nJalankan: flutter run\n'
