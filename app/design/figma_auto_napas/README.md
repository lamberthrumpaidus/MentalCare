# Figma Design — Latihan Napas Otomatis 16 Detik

Plugin ini **bukan FigJam** dan **tidak mengubah bentuk desain utama**. Plugin menduplikasi satu frame Napas yang kamu pilih, lalu menambahkan area animasi kecil dengan warna MentalCare `#EAF5FF`, `#14B8A6` dan kartu putih. Logo, header, navigasi dan bagian lain pada frame sumber tetap mengikuti desain aslinya.

## Cara pakai

1. Buka file MentalCare **di editor Figma Design**.
2. Klik **frame Napas asli** (seluruh frame ukuran mobile), bukan teks atau iconnya saja.
3. Plugins → Development → Import plugin from manifest → pilih `manifest.json` dari folder ini.
4. Jalankan **MentalCare - Napas Otomatis 16 Detik**.
5. Di samping desain sebelumnya muncul section baru **MENTALCARE • NAPAS OTOMATIS 16 DETIK** berisi 17 layar ke samping.
6. Klik **Present** pada flow **MentalCare Napas Otomatis** untuk melihat peralihan otomatis.

## Apa yang berubah

- Setiap tahap maju otomatis dengan **After Delay**, bukan klik.
- 16 peralihan sekitar 1 detik termasuk durasi Smart Animate, sehingga lingkaran mengembang/mengecil.
- Empat tahap (Tarik → Tahan → Hembus → Istirahat) dengan countdown `04 → 01` dan total `00:16 → 00:00`.
- Selesai setelah satu putaran, tersedia tombol **Ulangi latihan**.
- Plugin juga menambahkan After Delay 0,2 detik ke frame Napas yang dipilih, supaya saat masuk ke halaman Napas asli, prototype beralih ke flow otomatis. Reaksi lama selain After Delay tetap dipertahankan.

## Batasan

- Di Figma, pergantian adalah animasi prototype berwaktu **sekitar 16 detik**, bukan jam internal realtime atau sensor fisiologis. Hitungan presisi dan animasi realtime berada di Flutter V2.
- Kode sudah diperiksa sintaks JavaScript, tetapi **belum diuji langsung di Figma pengguna**, karena batas penggunaan MCP Starter. Jalankan dan inspeksi sebelum presentasi.
