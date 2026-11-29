@echo off
setlocal
cd /d "%~dp0"
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter belum terpasang atau belum ditambahkan ke PATH.
  echo Kunjungi https://docs.flutter.dev/get-started/install/windows/mobile
  exit /b 1
)
echo Menyiapkan struktur Android...
flutter create --project-name mentalcare --platforms=android .
if errorlevel 1 exit /b 1
echo Mengambil dependensi...
flutter pub get
if errorlevel 1 exit /b 1
echo Memeriksa source...
flutter analyze
if errorlevel 1 echo Periksa pesan flutter analyze di atas.
echo.
echo Untuk menjalankan: flutter run
echo Untuk membangun APK: flutter build apk --release
endlocal
