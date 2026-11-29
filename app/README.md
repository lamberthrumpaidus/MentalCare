# MentalCare — Implementasi Flutter

MentalCare merupakan aplikasi pendamping kesejahteraan mental mahasiswa yang dikembangkan berdasarkan dokumen rancangan proyek akhir ST407. Implementasi mengintegrasikan antarmuka pengguna dan administrator, pengelolaan data lokal, dan interaksi layanan dalam satu proyek Flutter.

## Autentikasi

Pengguna wajib mendaftarkan akun melalui formulir registrasi. Sistem memvalidasi struktur email, domain penerima email melalui DNS MX, data profil, kata sandi, dan keunikan akun. Pendaftaran tidak tersedia bagi administrator. Hanya identitas administrator yang telah ditetapkan dalam konfigurasi aplikasi yang dapat menggunakan jalur masuk Admin. Kredensial tidak ditampilkan dalam antarmuka atau dokumentasi.

Akun pengguna menggunakan PBKDF2-HMAC-SHA256 dengan salt acak. Pemeriksaan DNS hanya mengirimkan domain ke resolver publik; alamat email lengkap dan kata sandi tidak dikirimkan. Pemeriksaan domain tidak membuktikan kepemilikan kotak surat.

## Latihan pernapasan

Satu putaran terdiri atas empat fase masing-masing empat detik: tarik, tahan, hembus, dan istirahat. Animasi lingkaran mengikuti waktu tetap, sedangkan angka hitung mundur tidak berubah ukuran. Kontrol jeda, lanjutkan, dan ulangi tersedia tanpa ketukan per detik.

## Pengembangan

Gunakan Flutter SDK yang kompatibel dengan batasan versi pada `pubspec.yaml`.

```sh
flutter pub get
flutter analyze
flutter test
```

Untuk Android atau Windows, buat runner platform dengan Flutter CLI bila belum tersedia. Kamera perangkat didukung pada platform yang menyediakan akses kamera melalui `image_picker`. Pada browser dan desktop, dukungan kamera bergantung pada platform dan izin perangkat; pemilih foto tetap tersedia.

Deployment Netlify menggunakan `build-netlify.sh` untuk menyiapkan Flutter, SQLite WebAssembly, dan hasil kompilasi web.

## Batasan

Sistem masih menggunakan penyimpanan SQLite lokal. Verifikasi kepemilikan email melalui OTP, autentikasi administrator sisi server, sinkronisasi antarperangkat, dan pengamanan data produksi belum diimplementasikan. Gunakan data fiktif untuk demonstrasi akademik. Pemeriksaan otomatis dan pengujian perangkat tetap diperlukan.

Profil GitHub utama: [lamberthrumpaidus](https://github.com/lamberthrumpaidus).
