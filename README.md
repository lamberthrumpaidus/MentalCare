# MentalCare

**Sistem Pendamping Kesejahteraan Mental Berbasis Aplikasi Mobile**

MentalCare merupakan proyek pengembangan aplikasi berbasis Flutter yang dirancang untuk mendukung kesejahteraan mental mahasiswa melalui pendekatan pencatatan mandiri, edukasi, dan akses terhadap layanan konseling. Rancangan aplikasi mengintegrasikan interaksi pengguna dan administrator dalam suatu sistem informasi dengan antarmuka yang terstruktur dan berorientasi pada kebutuhan pengguna.

## Tujuan Pengembangan

Pengembangan MentalCare bertujuan menyediakan sarana digital untuk pencatatan suasana hati dan jurnal pribadi, latihan pernapasan terpandu, akses informasi seminar, pemesanan layanan konseling, serta pengelolaan administrasi layanan. Perancangan menekankan konsistensi antarmuka, kemudahan navigasi, dan pengelolaan data secara sistematis.

## Arsitektur dan Teknologi

| Teknologi | Fungsi |
| --- | --- |
| Flutter dan Dart | Pengembangan antarmuka dan logika aplikasi lintas platform. |
| SQLite (`sqflite`, `sqflite_common_ffi_web`) | Penyimpanan data lokal pada perangkat mobile dan browser. |
| `image_picker` | Pemanfaatan kamera dan galeri untuk dokumentasi bukti pembayaran. |
| `path_provider` | Pengelolaan lokasi penyimpanan berkas aplikasi. |
| `shared_preferences` | Penyimpanan preferensi bahasa pengguna. |
| Figma | Perancangan antarmuka dan prototipe interaktif. |

## Ruang Lingkup

Rancangan mencakup dua peran, yaitu pengguna dan administrator. Pengguna dapat mengakses pencatatan suasana hati, jurnal, latihan pernapasan, konseling, seminar, serta Ruang Aman. Administrator berperan dalam pengelolaan informasi layanan dan verifikasi transaksi.

Sumber utama implementasi berada di `app/` dan digunakan untuk Flutter Mobile maupun deployment Flutter Web ke Netlify. Antarmuka mengacu pada enam mockup dalam laporan ST407. Folder `web_preview/` dipertahankan sebagai arsip prototipe 170 frame.

## Batasan Pengembangan

MentalCare merupakan proyek akademik yang berfokus pada perancangan dan pengembangan prototipe aplikasi. Versi Web dirancang menggunakan SQLite WebAssembly dengan penyimpanan browser lokal. Bukti pembayaran disimpan sebagai data gambar lokal, sementara implementasi mobile menyimpan berkas pada direktori aplikasi. Autentikasi Admin bersifat lokal, tanpa verifikasi sisi server. Registrasi Pengguna memeriksa struktur email dan DNS MX domain, bukan kepemilikan kotak surat melalui OTP. Data layanan hanya untuk demonstrasi akademik; gunakan data fiktif, bukan informasi kesehatan pribadi atau transaksi nyata. Pengujian lintas platform, integrasi backend, sinkronisasi data, serta validasi keamanan dan privasi diperlukan sebelum penerapan dalam lingkungan produksi. Aplikasi ini tidak dimaksudkan sebagai alat diagnosis maupun pengganti layanan kesehatan mental profesional.

## Akses Produksi & Deployment

- **Website Utama**: [https://lamberthrumpaidus.tech/mentalcare](https://lamberthrumpaidus.tech/mentalcare)
- **Konfigurasi Netlify**: `netlify.toml` + `app/build-netlify.sh` (`--base-href="/mentalcare/"`)

## Pengembang

**Lamberth Paulinus Rumpaidus** — Create by LamberthRumpaidus

Profil GitHub utama: [lamberthrumpaidus](https://github.com/lamberthrumpaidus)

## Foto profil privat

Foto akun cloud terverifikasi disimpan di Supabase Storage bucket `mentalcare-avatars`, dengan satu objek `<auth.uid()>/avatar.png` per akun. Aplikasi memotong foto secara interaktif, mengubah ukuran menjadi 512 × 512 piksel PNG tanpa metadata foto asli, dan mengunggah melalui sesi pengguna. Batas bucket 2 MiB, tanpa URL publik. Foto dapat diganti/dihapus; avatar bawaan tersedia jika belum ada foto. Aturan SQL ada di `supabase/avatar_storage.sql` (sudah diterapkan pada proyek MentalCare; jangan jalankan ulang tanpa pemeriksaan). Mode lokal tidak menerima unggahan foto. Pengujian build dan dua akun nyata diperlukan sebelum rilis.
