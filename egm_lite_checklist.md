# Redesign tampilan Teduh mengikuti Figma

**Persetujuan:** pengguna memilih "Jalankan semua tahap" (checklist, exec, dan review) pada 25 Desember 2026.
**Baseline:** proyek bukan repositori Git. Isi awal disalin sebelum suntingan pertama.

## Sasaran

- [x] `Teduh/Assets.xcassets`, `Teduh Watch App/Assets.xcassets`, `Teduh Watch Widget/Assets.xcassets`: warna, karakter, ikon, dan ikon aplikasi baru. Mode gelap diturunkan sendiri karena Figma hanya memuat mode terang.
- [x] `Packages/TeduhCore`: `RingkasanMinggu` (R8) dan `PenghitungSesi` (jeda, lanjut, sisa waktu, fase napas), beserta ujinya.
- [x] `Teduh/Komponen`: kartu, tombol, lencana ikon, baris aktivitas, bilah tab.
- [x] `Teduh/Layar/LatihanView.swift`, `SesiLatihanView.swift`: dari layar "Breathing space".
- [x] `Teduh/Layar/MingguView.swift`: dari layar "Your week".
- [x] `Teduh/Layar` lainnya: Hari ini, detail, Tidur, Pengaturan, Persiapan memakai gaya yang sama.
- [x] `Teduh Watch App/Layar`, `Teduh Watch Widget`: warna dan karakter yang sama di latar hitam.
- [x] `TeduhUITests`: alur tab, sesi latihan, ringkasan minggu. Uji lama tetap lulus.
- [x] `CLAUDE.md`, `DESIGN.md`: catat gaya baru.

## Penyesuaian terhadap Figma yang sudah disepakati atau diwajibkan PRD

- Grafik energi diganti jumlah momen per hari, berwarna menurut aktivitas (keputusan pengguna).
- SF Pro, bukan Figtree (keputusan pengguna).
- 60 detik, bukan 5 menit. Sisa waktu bisa disembunyikan. Ada tombol Ganti (PRD bagian 5, R2).
- Tombol suara menjadi tombol getaran, karena Teduh tidak bersuara.
- "Quiet walks" menjadi Amati sekitar.

## Di luar lingkup

Penyimpanan, sinkronisasi, HealthKit, sesi mindfulness di Watch, dan getaran Watch (Langkah 4–6). Latihan di iPhone belum menyimpan hasilnya.

## Uji empiris tertunda

- `[⏳ ACK]` Getaran iPhone dan Watch hanya bisa dirasakan di perangkat asli.
- `[⏳ ACK]` Pengumuman VoiceOver tiap pergantian napas, layar yang tidak terkunci selama sesi, dan Kurangi Gerakan perlu dicoba di iPhone asli.
- `[⚠️ UNVERIFIED]` Irama 4 detik per arah menunggu tinjauan klinisi sebelum rilis.
- `[⏳ ACK]` Hak memakai karakter Figma, termasuk untuk ikon aplikasi, berdasarkan pernyataan pemilik produk. Simpan bukti lisensinya sebelum rilis.

## Hasil tinjauan terpisah

Dua peninjau baru memberi 17 temuan kode dan 8 temuan tampilan. Semua diperbaiki, kecuali sesi 60 detik yang berakhir setelah tarikan napas: iramanya menunggu klinisi. Perbaikan utama: layar tidak terkunci saat latihan, sesi dijeda saat aplikasi ditinggalkan, momen hari sebelumnya bisa dibuka, jumlah sesi per aktivitas tampil, dan sesi muat pada teks besar.

---

### 🔍 Assumption Lifecycle Legend:

- `[⚠️ UNVERIFIED]`: Siloed external contract. Requires indisputable evidence to verify.
- `[⏳ ACK]`: Acknowledged assumption. Factual evidence unavailable; risk accepted and opaque-box empirical test strictly scheduled.
