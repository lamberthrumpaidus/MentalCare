#!/usr/bin/env bash
set -euo pipefail
SDK="/tmp/mentalcare-flutter-3.50.0"
if [ ! -x "$SDK/bin/flutter" ]; then
  git clone --depth 1 --branch 3.50.0 https://github.com/flutter/flutter.git "$SDK"
fi
export PATH="$SDK/bin:$PATH"
flutter config --no-analytics
flutter create --platforms=web --project-name mentalcare --no-pub .
# Use the original flower vector for browser tab branding.
cp assets/images/logo_bunga_vector.svg web/favicon.svg
python3 - <<'PY'
from pathlib import Path
import re
p = Path('web/index.html')
s = p.read_text(encoding='utf-8')
s = re.sub(r'<link\b[^>]*\brel=["\'](?:shortcut icon|icon)["\'][^>]*>', '', s, flags=re.I)
s = re.sub(r'<title>.*?</title>', '<title>MentalCare</title>', s, flags=re.I | re.S)
s = s.replace('</head>', '  <link rel="icon" type="image/svg+xml" href="favicon.svg">\n</head>', 1)
p.write_text(s, encoding='utf-8')
PY
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter analyze --no-fatal-infos --no-fatal-warnings lib
flutter build web --release --base-href="${MC_BASE_HREF:-/mentalcare/}" \
  --dart-define=MENTALCARE_CLOUD="${MENTALCARE_CLOUD:-true}" \
  --dart-define=MC_CONFIRM_REDIRECT="${MC_CONFIRM_REDIRECT:-https://lamberthrumpaidus.tech/mentalcare/}"
test -s build/web/index.html
test -s build/web/favicon.svg
test -s build/web/sqlite3.wasm
test -s build/web/sqflite_sw.js
