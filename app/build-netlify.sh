#!/usr/bin/env bash
set -euo pipefail
SDK="/tmp/mentalcare-flutter-3.50.0"
if [ ! -x "$SDK/bin/flutter" ]; then
  git clone --depth 1 --branch 3.50.0 https://github.com/flutter/flutter.git "$SDK"
fi
export PATH="$SDK/bin:$PATH"
flutter config --no-analytics
flutter create --platforms=web --project-name mentalcare --no-pub .
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter analyze --no-fatal-infos --no-fatal-warnings lib
flutter build web --release --base-href="${MC_BASE_HREF:-/mentalcare/}" \
  --dart-define=MENTALCARE_CLOUD="${MENTALCARE_CLOUD:-false}" \
  --dart-define=MC_CONFIRM_REDIRECT="${MC_CONFIRM_REDIRECT:-}"
test -s build/web/index.html
test -s build/web/sqlite3.wasm
test -s build/web/sqflite_sw.js
