# MentalCare

Aplikasi pendamping kesejahteraan mental mahasiswa, dengan alur Pengguna dan Admin. Proyek ini merupakan prototipe tugas kuliah, bukan layanan kesehatan produksi.

## Source Flutter

- `app/`: Flutter V2 untuk Android/iOS dan Windows, dengan penyimpanan SQLite, registrasi pengguna, jurnal, mood, latihan napas otomatis, konseling, seminar, dan verifikasi bukti pembayaran.
- `web_preview/`: prototipe Flutter Web berdasarkan rancangan MentalCare 170 frame. Data hanya berada dalam memori, autentikasi dan pembayaran merupakan simulasi. Tidak identik dengan versi mobile terbaru.

Petunjuk lengkap tersedia di masing-masing README. Folder platform yang belum ada harus dibuat menggunakan Flutter CLI.

## Build web untuk Netlify

Jalankan dari `web_preview/` dengan Flutter SDK yang kompatibel:

```sh
flutter create --platforms=web .
flutter pub get
flutter build web --release
```

Publikasikan isi `web_preview/build/web/` melalui Netlify. Source ini belum dikompilasi atau diuji ulang.

## Keamanan

Gunakan data fiktif saja. Akun contoh dan autentikasi simulasi tidak boleh digunakan untuk layanan nyata. Backend, otorisasi, perlindungan data pribadi, dan pengujian diperlukan sebelum deployment produksi.
