# MentalCare

**Sistem Pendamping Kesejahteraan Mental Berbasis Aplikasi Mobile**

MentalCare merupakan proyek pengembangan aplikasi berbasis Flutter yang dirancang untuk mendukung kesejahteraan mental mahasiswa melalui pendekatan pencatatan mandiri, edukasi, dan akses terhadap layanan konseling. Rancangan aplikasi mengintegrasikan interaksi pengguna dan administrator dalam suatu sistem informasi dengan antarmuka yang terstruktur dan berorientasi pada kebutuhan pengguna.

## Tujuan Pengembangan

Pengembangan MentalCare bertujuan menyediakan sarana digital untuk pencatatan suasana hati dan jurnal pribadi, latihan pernapasan terpandu, akses informasi seminar, pemesanan layanan konseling, serta pengelolaan administrasi layanan. Perancangan menekankan konsistensi antarmuka, kemudahan navigasi, dan pengelolaan data secara sistematis.

## Arsitektur dan Teknologi

| Teknologi | Fungsi |
| --- | --- |
| Flutter dan Dart | Pengembangan antarmuka dan logika aplikasi lintas platform. |
| SQLite (`sqflite`, `sqflite_common_ffi_web`) | Penyimpanan lokal untuk demonstrasi dan pengembangan. |
| Supabase | Mode cloud: autentikasi, verifikasi email, dan pemulihan kata sandi melalui layanan akun. |
| `image_picker` | Pemanfaatan kamera dan galeri untuk dokumentasi bukti pembayaran. |
| `path_provider` | Pengelolaan lokasi penyimpanan berkas aplikasi. |
| `shared_preferences` | Penyimpanan preferensi bahasa pengguna. |
| Figma | Perancangan antarmuka dan prototipe interaktif. |

## Ruang Lingkup

Rancangan mencakup dua peran, yaitu pengguna dan administrator. Pengguna dapat mengakses pencatatan suasana hati, jurnal, latihan pernapasan, konseling, seminar, serta Ruang Aman. Administrator berperan dalam pengelolaan informasi layanan dan verifikasi transaksi.

Sumber utama implementasi berada di `app/` dan digunakan untuk Flutter Mobile maupun deployment Flutter Web ke Netlify. Antarmuka mengacu pada enam mockup dalam laporan ST407. Folder `web_preview/` dipertahankan sebagai arsip prototipe 170 frame.

## Batasan Pengembangan

MentalCare adalah proyek aplikasi akademik dengan implementasi Flutter dan dua mode operasional. Mode cloud diaktifkan secara default oleh skrip build Netlify (`MENTALCARE_CLOUD=true`), menggunakan Supabase untuk layanan akun. Mode lokal adalah demonstrasi; autentikasi admin lokal bukan batas keamanan produksi. Jangan gunakan mode lokal untuk data kesehatan pribadi atau transaksi nyata.

Sebelum menerima pengguna nyata, verifikasi kebijakan akses database dan penyimpanan, isolasi data setiap pengguna, otorisasi admin pada server, pengiriman email, serta alur pemesanan dan pembatalan. Keberhasilan upload bukti bukan konfirmasi bahwa uang telah diterima. Jangan gunakan data konselor atau seminar contoh sebagai layanan profesional terverifikasi. Aplikasi ini tidak dimaksudkan sebagai alat diagnosis maupun pengganti layanan kesehatan mental profesional.

## Akses Produksi & Deployment

- **Website Utama**: [https://lamberthrumpaidus.tech/mentalcare](https://lamberthrumpaidus.tech/mentalcare)
- **Konfigurasi Netlify**: `netlify.toml` + `app/build-netlify.sh` (`--base-href="/mentalcare/"`)

## Pengembang

**Lamberth Paulinus Rumpaidus** — Create by LamberthRumpaidus

Profil GitHub utama: [lamberthrumpaidus](https://github.com/lamberthrumpaidus)

## Perpustakaan jurnal ilmiah dan instalasi web

Perpustakaan penelitian dapat dibuka dari halaman awal, beranda, dan menu Jurnal. Katalog mengambil penelitian tentang kesehatan mental mahasiswa dari Europe PMC. Skrip `python scripts/build_research_library.py --target 120` menyiapkan koleksi dwibahasa menggunakan Argos Translate (model Inggris–Indonesia), memeriksa lisensi CC BY, menolak naskah tanpa teks lengkap, dan menyimpan sumber XML serta terjemahan secara terpisah. Jalankan dari `app/` setelah memasang `argostranslate`. Hasil hanya dianggap memenuhi target setelah skrip selesai dengan sukses. Antarmuka mengutamakan bahasa Indonesia tanpa menyebut jumlah koleksi, serta menyediakan sakelar bahasa asli, atribusi, DOI, pencarian, kategori dan tahun. Terjemahan mesin bukan versi resmi penerbit dan belum ditinjau klinis. Rilis perpustakaan hanya diizinkan setelah verifikasi minimal 120 artikel unik dengan sumber XML, lisensi, pasangan blok terjemahan, dan hash sumber yang sesuai. Pembaca membagi naskah menjadi bagian berurutan tanpa meringkas teks, menyediakan daftar bagian, navigasi sebelumnya/berikutnya, ukuran huruf, indikator posisi, dan pemulihan posisi baca lokal. Gambar, PDF, serta lampiran tetap dapat diakses di publikasi resmi. Build Netlify menolak koleksi yang belum memenuhi pemeriksaan tersebut. Gambar dan tata letak PDF tetap tersedia di sumber asli, bukan diklaim sebagai salinan PDF di aplikasi. Jika layanan sumber tidak dapat diakses, pembaca memberi opsi coba lagi dan tautan resmi.

Build Netlify menyiapkan manifest PWA dengan scope relatif, mode standalone, ikon bunga vektor asli dalam PNG 192/512 px dan maskable, serta ikon Apple 180 px. Tombol Instal MentalCare menawarkan prompt browser jika tersedia atau petunjuk Android/iOS. Instalasi tidak berarti layanan cloud tersedia offline. Verifikasi manifest, ikon, instalasi fisik, dan pembaca pada deployment sebelum merilis.
