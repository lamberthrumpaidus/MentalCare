# MentalCare — Flutter Web

Implementasi Flutter Web berdasarkan **source asli prototype Figma MentalCare**, bukan portofolio Lamberth. Warna dasar biru muda, aksen toska, kartu putih, dan logo bunga dari artefak Figma dipertahankan.

## Lingkup implementasi

- **72 definisi layar dan state** yang diambil dari source Figma V6 (menjadi ±170 frame ketika digandakan ke Bahasa Indonesia dan English, termasuk jalur login dan latihan napas). Seluruh layar tersedia dalam `assets/data/screens.json`.
- Login email dan sandi dengan pilihan **Pengguna** (`mentalcare@gmail.com`) atau **Admin** (`Admin@mentalcare.co.id`), tanpa Google.
- Bahasa Indonesia dan English yang benar-benar berubah pada konten dan navigasi.
- Pengguna: beranda, cek perasaan, latihan napas 16 detik, layanan, konselor, jadwal, ringkasan pemesanan, pembayaran, seminar/tiket, Ruang Aman, jurnal, profil, notifikasi, pengaturan, pusat bantuan, dan privasi.
- Admin: dashboard, konselor, seminar, transaksi, pemesanan, pengguna, laporan, notifikasi, profil, pengaturan **tanpa Pusat Bantuan**.
- Interaksi: pilih konselor dan jadwal, formulir jurnal/cerita, tambah konselor dan seminar, alur verifikasi pembayaran, timer napas serta opsi tap satu hitungan.
- Responsif: sidebar untuk desktop/tablet lebar, bottom navigation untuk HP.

## Menjalankan di Chrome

Perlu **Flutter SDK** versi modern (direkomendasikan stable Flutter 3.27+), Chrome, dan Flutter Web aktif.

```bash
flutter doctor
flutter pub get
flutter create . --platforms=web
flutter run -d chrome
```

> `flutter create . --platforms=web` diperlukan jika struktur proyek awal belum mempunyai seluruh berkas bootstrap platform yang disediakan Flutter SDK pada mesinmu; tidak menghapus kode `lib/main.dart` dan aset yang disertakan. Periksa perubahan yang mungkin ditanyakan Flutter pada terminal sebelum menyetujui overwrite.

## Build untuk Netlify

```bash
flutter build web --release
```

Upload isi **`build/web/`** ke Netlify (drag-and-drop). Jangan mengunggah `lib/` atau `pubspec.yaml` sebagai website statis yang belum dibangun. File `web/_redirects` ikut disalin ke hasil build untuk fallback SPA.

## Akun contoh

| Role | Email |
|---|---|
| Pengguna | `mentalcare@gmail.com` |
| Admin | `Admin@mentalcare.co.id` |

Isikan kata sandi apa pun yang tidak kosong untuk menjelajahi UI. Ini **bukan autentikasi produksi**.

## Batasan yang perlu diketahui

- Data jurnal, komunitas, konselor, dan seminar ditambahkan **di memori browser selama aplikasi berjalan**, bukan ke database. Refresh akan mengembalikan data ke keadaan awal.
- Pembayaran, konfirmasi Admin, dan pemesanan adalah **alur interaksi antarmuka**, belum terhubung ke payment gateway, email, atau API konselor.
- Tidak ada autentikasi atau penyimpanan data pengguna yang aman. Sebelum layanan nyata diperlukan backend (contoh Firebase / Supabase), autentikasi, aturan akses Admin, validasi data, moderasi, dan integrasi pembayaran yang sah.
- Seluruh konten default Figma adalah konten contoh; jangan menganggap daftar konselor, harga, dan jadwal di sini sebagai informasi layanan aktif.
- Flutter SDK **tidak tersedia di lingkungan pembuatan paket ini**, sehingga proyek telah melalui pemeriksaan data dan struktur sumber, tetapi belum di-compile menjadi `build/web` atau diuji langsung menggunakan runtime Flutter.

## Struktur proyek

```
MentalCare_Flutter_Web/
├── lib/main.dart                  # Flutter UI & navigasi responsif
├── assets/data/screens.json      # definisi halaman dua bahasa dari Figma
├── assets/images/logo_bunga.png  # logo bunga asli
├── web/index.html                # shell Flutter Web
├── web/manifest.json             # PWA metadata
├── web/_redirects               # Netlify SPA fallback
├── test/widget_test.dart         # dua uji alur dasar (jalankan flutter test)
└── pubspec.yaml
```

## Sumber desain

Berdasarkan arsip `MentalCare_Figma_V6_Desain_Asli_Napas_Admin.zip` (definisi konten lengkap) dan `MentalCare_Figma_V11_Header_1945_Rapi.zip` (logo bunga terbaru), yang merupakan kelanjutan dari desain asli file Figma milik pengguna.
