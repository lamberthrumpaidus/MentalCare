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
python3 -m venv /tmp/mentalcare-icon-venv
/tmp/mentalcare-icon-venv/bin/pip install --disable-pip-version-check 'CairoSVG==2.8.2'
/tmp/mentalcare-icon-venv/bin/python scripts/prepare_web.py
cp scripts/install.js web/install.js
python3 - <<'PY'
from pathlib import Path
import re
p = Path('web/index.html')
s = p.read_text(encoding='utf-8')
s = re.sub(r'<link\b[^>]*\brel=["\'](?:shortcut icon|icon)["\'][^>]*>', '', s, flags=re.I)
s = re.sub(r'<title>.*?</title>', '<title>MentalCare</title>', s, flags=re.I | re.S)
s = re.sub(r'<link\b[^>]*\brel=["\'](?:apple-touch-icon|manifest)["\'][^>]*>', '', s, flags=re.I)
s = re.sub(r'<meta\b[^>]*\bname=["\'](?:apple-mobile-web-app-capable|apple-mobile-web-app-title|theme-color)["\'][^>]*>', '', s, flags=re.I)
s = s.replace('</head>', '''  <link rel="icon" type="image/svg+xml" href="favicon.svg">
  <link rel="manifest" href="manifest.json">
  <link rel="apple-touch-icon" sizes="180x180" href="apple-touch-icon.png">
  <meta name="apple-mobile-web-app-capable" content="yes">
  <meta name="apple-mobile-web-app-title" content="MentalCare">
  <meta name="theme-color" content="#0D9488">
  <script src="install.js"></script>
</head>''', 1)
p.write_text(s, encoding='utf-8')
PY
python3 scripts/build_research_library.py --target 120 --verify-only
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter analyze --no-fatal-infos --no-fatal-warnings lib
flutter test test/research_test.dart test/counseling_schedule_test.dart
flutter build web --release --base-href="${MC_BASE_HREF:-/mentalcare/}" \
  --dart-define=MENTALCARE_CLOUD="${MENTALCARE_CLOUD:-true}" \
  --dart-define=MC_CONFIRM_REDIRECT="${MC_CONFIRM_REDIRECT:-https://lamberthrumpaidus.tech/mentalcare/}"
test -s build/web/index.html
test -s build/web/favicon.svg
test -s build/web/manifest.json
test -s build/web/install.js
test -s build/web/apple-touch-icon.png
test -s build/web/icons/Icon-192.png
test -s build/web/icons/Icon-512.png
test -s build/web/icons/Icon-maskable-512.png
test -s build/web/sqlite3.wasm
test -s build/web/sqflite_sw.js
