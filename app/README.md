# MentalCare — Windows Desktop (Flutter V2)

Ini **proyek Flutter lengkap yang sudah disesuaikan untuk berjalan di PC Windows 11**, tanpa emulator Android dan tanpa bingkai iPhone di dalam aplikasi. Source V2 tetap memiliki Buat Akun Pengguna, login User/Admin, Napas otomatis, jurnal, konseling, seminar, foto bukti pembayaran, transaksi Admin, dan bahasa ID/EN.

## Penting sebelum menjalankan

Untuk **Flutter Windows desktop**, instal **Visual Studio Community** (bukan Visual Studio Code) dengan workload **Desktop development with C++**, termasuk MSVC C++ compiler, Windows SDK, dan CMake Tools for Windows. Flutter SDK saja **tidak cukup** untuk mengompilasi aplikasi Windows.

- Panduan resmi: https://docs.flutter.dev/platform-integration/windows/setup
- Download Visual Studio Community: https://visualstudio.microsoft.com/downloads/

## Perintah di PC Windows

1. Ekstrak ZIP terbaru ke misalnya `D:\MentalCare_PC` (jangan ditumpuk di folder V2 lama).
2. Buka PowerShell di folder proyek (yang berisi `pubspec.yaml`).
3. Jalankan berurutan:

```powershell
flutter config --enable-windows-desktop
flutter doctor -v
flutter create --project-name mentalcare --platforms=windows .
flutter pub get
flutter run -d windows
```

Atau jalankan skrip:

```powershell
powershell -ExecutionPolicy Bypass -File .\JALANKAN_DI_PC.ps1
```

Perintah `flutter create` hanya **membuat folder runner `windows/`**. Untuk memulihkan aplikasi atau mengganti kode di proyek lama, simpan backup dahulu.

## Perubahan dibanding paket V2

- SQLite untuk Windows menggunakan `sqflite_common_ffi`, initialized sebelum `LocalRepository.init()`.
- Database tetap berada di folder Dokumen aplikasi, sehingga penyimpanan jurnal, mood, registrasi, transaksi, dan status pembayaran bisa digunakan di Windows.
- Kamera fisik HP hanya aktif di Android/iOS. **Di PC Windows, unggah bukti pembayaran dengan memilih file foto** melalui dialog Windows. Tidak mengklaim fitur webcam Windows yang belum diimplementasikan.
- Orientasi portrait dan system bar kustom hanya dipanggil pada Android/iOS. Di PC aplikasi menjadi jendela desktop biasa (tanpa mockup iPhone).

## Login pengujian

- Pengguna: `mentalcare@gmail.com`
- Admin: `Admin@mentalcare.co.id`
- Sandi contoh: `MentalCare123!`

Pengguna juga dapat membuat akun baru yang disimpan lokal menggunakan SQLite dengan PBKDF2-HMAC-SHA256 dan salt.

## Keterbatasan

- Visual Studio C++ wajib agar build Windows berjalan.
- Folder `windows/` dibuat oleh Flutter CLI **di komputer kamu**. SDK Flutter tidak tersedia di lingkungan penyusunan dokumen ini, sehingga aplikasi Windows belum berhasil dikompilasi/diuji di sini.
- Data SQLite di Windows tersimpan lokal dan tidak otomatis tersinkron ke HP lain.
- Pembayaran dan autentikasi masih alur lokal untuk tugas kuliah, bukan layanan produksi.

---

# MentalCare — Flutter V2 (Buat Akun + Napas Otomatis)

**Ini proyek Flutter lengkap, bukan potongan kode.** Desain aplikasi tetap menggunakan warna `#EAF5FF` dan `#14B8A6`, logo bunga MentalCare, kartu putih, serta status bar bawaan perangkat. **Tidak ada bingkai iPhone, Cosmic Orange, atau angka jam buatan di dalam aplikasi.**

## Pembaruan V2

### 1. Buat akun khusus Pengguna

- Halaman **Pilih jenis akun → Buat akun Pengguna** atau **Login Pengguna → Belum punya akun? Buat Akun**.
- Isi nama lengkap, email, kata sandi (minimal 8 karakter), dan konfirmasi kata sandi.
- Ada tombol **lihat/sembunyikan** untuk kata sandi dan konfirmasi.
- Validasi email, nama, kata sandi, dan kecocokan konfirmasi; email duplikat ditolak.
- Akun baru disimpan **lokal di SQLite**. Email otomatis dinormalisasi ke huruf kecil agar pencarian tidak peka huruf besar-kecil.
- Kata sandi akun baru tidak disimpan sebagai teks biasa. Digunakan **PBKDF2-HMAC-SHA256 dengan salt acak** per akun melalui package `cryptography`.
- Setelah pendaftaran, halaman Login Pengguna ditampilkan dengan email yang baru dibuat sudah terisi; masukkan kata sandi untuk login.
- **Admin tidak punya fitur daftar** dan alamat `Admin@mentalcare.co.id` tetap dikhususkan untuk Admin.
- Akun contoh sebelumnya `mentalcare@gmail.com` dan `Admin@mentalcare.co.id` tetap berfungsi dengan sandi `MentalCare123!` untuk pengujian tugas.

### 2. Latihan Napas tanpa tap

- Ketika tab **Napas** dibuka, animasi dimulai **secara otomatis**.
- Total **16 detik**, terdiri atas 4 detik Tarik → 4 detik Tahan → 4 detik Hembuskan → 4 detik Istirahat.
- Lingkaran **membesar** pada saat tarik napas, **tetap** saat tahan, **mengecil** saat hembus, lalu **diam** saat istirahat.
- Angka detik, nama tahap, progress bar empat tahap, dan waktu tersisa berubah otomatis tanpa mengetuk layar.
- Tombol **Jeda/Lanjutkan** dan **Mulai dari awal** tersedia; tombol *Tap · 1 hitungan* lama dihapus.
- Setelah selesai 16 detik muncul **Selesai** dan tombol Ulangi.
- Ketika tab Napas ditinggalkan, penghitungan direset; masuk ke tab itu lagi memulai putaran baru.
- Bahasa Indonesia/English tetap mengikuti pengaturan.

## Fitur yang tetap ada

- Login Pengguna/Admin, Beranda, konseling, jadwal, pemesanan, foto bukti pembayaran melalui kamera/galeri, verifikasi Admin, seminar, jurnal, pencatatan mood, Ruang Aman, laporan sederhana, pengaturan bahasa.
- Penyimpanan aplikasi menggunakan SQLite; foto pembayaran disalin ke direktori dokumen aplikasi.
- Bantuan hanya ada untuk Pengguna (bukan Admin).

## Cara menjalankan proyek di Windows 11

1. Ekstrak ZIP ke folder misalnya `D:\\MentalCare_Flutter_V2`.
2. Instal Flutter SDK dan Android Studio/Android SDK bila belum ada.
3. Dari folder proyek, jalankan `setup_windows.bat`, atau:

```powershell
flutter create --project-name mentalcare --platforms=android .
flutter pub get
flutter analyze
flutter test
flutter run
```

4. Hubungkan HP Android dengan USB debugging atau nyalakan emulator.
5. Untuk menghasilkan APK:

```powershell
flutter build apk --release
```

Proyek ini menyediakan sumber Flutter (`lib/`, `assets/`, `test/`) dan skrip setup. Folder Android/iOS native akan dibuat lewat `flutter create` seperti pada proyek sebelumnya.

## Database & pembaruan dari versi sebelumnya

`LocalRepository` menaikkan versi SQLite dari **1 ke 2** dan menambahkan tabel `user_accounts` melalui `onUpgrade`. Tabel lama seperti `moods`, `journals`, `bookings`, dan `seminars` tidak dihapus. Nama, email, hash, dan salt tersimpan di perangkat **yang sama**.

> Untuk pengujian fitur keamanan nyata, akun perlu backend, autentikasi server, reset kata sandi, perlindungan data, dan kontrol akses. SQLite lokal saja tidak menyinkronkan akun antar-HP. Password contoh Admin masih hardcoded khusus demonstrasi tugas; jangan gunakan sebagai sistem keamanan produksi.

## Validasi

Kode diperiksa secara statis, skema migrasi diuji menggunakan SQLite, dan disediakan widget test untuk formulir daftar dan animasi Napas. **Flutter SDK belum tersedia di lingkungan penyusunan**, sehingga `flutter analyze`, `flutter test`, dan `flutter build apk` tetap harus dijalankan di komputer yang terinstal Flutter sebelum aplikasi dianggap terkompilasi.
