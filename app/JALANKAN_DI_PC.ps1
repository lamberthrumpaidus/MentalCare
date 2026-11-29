# MentalCare – Windows desktop, with SQLite FFI and image file selection.
# Run from PowerShell inside the extracted project:
# powershell -ExecutionPolicy Bypass -File .\JALANKAN_DI_PC.ps1
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

function Run-Step([string]$Description, [string[]]$CmdArgs) {
  Write-Host "`n=== $Description ===" -ForegroundColor Cyan
  & flutter @CmdArgs
  if ($LASTEXITCODE -ne 0) { throw "Perintah flutter gagal: $Description (exit $LASTEXITCODE)" }
}

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  Write-Host 'Flutter belum ditemukan. Tambahkan C:\Users\LamPC\develop\flutter\bin ke PATH.' -ForegroundColor Red
  exit 1
}

Write-Host 'MentalCare Windows: cek kebutuhan build.' -ForegroundColor Green
Run-Step 'Aktifkan target Windows' @('config','--enable-windows-desktop')
Run-Step 'Periksa tooling Windows (perhatikan bagian Visual Studio)' @('doctor','-v')
Write-Host "`nPENTING: Jika Flutter doctor menunjukkan Visual Studio atau C++ belum lengkap," -ForegroundColor Yellow
Write-Host 'instal Visual Studio Community dengan workload Desktop development with C++.' -ForegroundColor Yellow

Run-Step 'Buat runner Windows tanpa menimpa source Dart' @('create','--project-name','mentalcare','--platforms=windows','.')
Run-Step 'Unduh dependensi proyek' @('pub','get')
Run-Step 'Jalankan aplikasi di Windows' @('run','-d','windows')
