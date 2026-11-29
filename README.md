# MentalCare

**Sistem Pendamping Kesejahteraan Mental Berbasis Aplikasi Mobile**

MentalCare merupakan proyek pengembangan aplikasi berbasis Flutter yang dirancang untuk mendukung kesejahteraan mental mahasiswa melalui pendekatan pencatatan mandiri, edukasi, dan akses terhadap layanan konseling. Rancangan aplikasi mengintegrasikan interaksi pengguna dan administrator dalam suatu sistem informasi dengan antarmuka yang terstruktur dan berorientasi pada kebutuhan pengguna.

## Tujuan Pengembangan

Pengembangan MentalCare bertujuan menyediakan sarana digital untuk pencatatan suasana hati dan jurnal pribadi, latihan pernapasan terpandu, akses informasi seminar, pemesanan layanan konseling, serta pengelolaan administrasi layanan. Perancangan menekankan konsistensi antarmuka, kemudahan navigasi, dan pengelolaan data secara sistematis.

## Arsitektur dan Teknologi

| Teknologi | Fungsi |
| --- | --- |
| Flutter dan Dart | Pengembangan antarmuka dan logika aplikasi lintas platform. |
| SQLite (`sqflite`) | Penyimpanan dan pengelolaan data lokal pada implementasi mobile. |
| `image_picker` | Pemanfaatan kamera dan galeri untuk dokumentasi bukti pembayaran. |
| `path_provider` | Pengelolaan lokasi penyimpanan berkas aplikasi. |
| `shared_preferences` | Penyimpanan preferensi bahasa pengguna. |
| Figma | Perancangan antarmuka dan prototipe interaktif. |

## Ruang Lingkup

Rancangan mencakup dua peran, yaitu pengguna dan administrator. Pengguna dapat mengakses pencatatan suasana hati, jurnal, latihan pernapasan, konseling, seminar, serta Ruang Aman. Administrator berperan dalam pengelolaan informasi layanan dan verifikasi transaksi.

Paket sumber proyek disusun dalam dua bagian: `app/` untuk implementasi Flutter mobile dan desktop, serta `web_preview/` untuk prototipe Flutter Web. Versi web merupakan demonstrasi antarmuka dan interaksi, bukan implementasi yang sepenuhnya setara dengan versi mobile.

## Batasan Pengembangan

MentalCare merupakan proyek akademik yang berfokus pada perancangan dan pengembangan prototipe aplikasi. Autentikasi dan transaksi pada prototipe web bersifat simulatif. Pengujian lintas platform, integrasi backend, sinkronisasi data, serta validasi keamanan dan privasi diperlukan sebelum penerapan dalam lingkungan produksi. Aplikasi ini tidak dimaksudkan sebagai alat diagnosis maupun pengganti layanan kesehatan mental profesional.

## Pengembang

**Lamberth Paulinus Rumpaidus**

Profil GitHub utama: [lamberthrumpaidus](https://github.com/lamberthrumpaidus)
