# Dua belas flow Figma di iPhone dan Apple Watch

**Persetujuan:** pengguna meminta "tolong implement", dengan commit setiap perubahan, push per flow, dan tanpa Claude sebagai kontributor (25 Desember 2026).

## Sasaran

- [x] iPhone 1, sambutan, enam pertanyaan, izin, saran pertama: `Teduh/Layar/Personalisasi`
- [x] iPhone 2, beranda dan latihan: `BerandaView`, `LatihanView`
- [x] iPhone 3, sesi latihan: `Teduh/Layar/Sesi`
- [x] iPhone 4, orang tepercaya: `Teduh/Layar/Orang`
- [x] iPhone 5, jurnal terpandu: `Teduh/Layar/Jurnal`
- [x] iPhone 6, ajakan: `Teduh/Layar/Ajakan`, `LayananAjakan`, `PenimbangAjakan`
- [x] iPhone 7, tinjauan dan profil: `TinjauanView`, `Teduh/Layar/Profil`
- [x] Watch 1, latihan; Watch 2, orang tepercaya; Watch 3, ajakan: `Teduh Watch App/Layar`
- [x] Dokumen: `CLAUDE.md`, `DESIGN.md`, `PRODUCT.md`

## Berbeda dari Figma

- Persetujuan "Boleh kirim bagian ini ke AI cloud?" tidak dibuat: nama penyedia dan kebijakannya masih kosong di Figma. Kalimat yang menyebut AI membaca tulisan diganti supaya benar.
- "Lokasimu belum ketemu" menjadi "Lokasimu belum bisa dibagikan" dan muncul saat iPhone luring, karena Teduh tidak membaca lokasi.
- "Belum terhubung" di Watch dibuka oleh pengguna: watchOS tidak memberi aplikasi biasa keadaan jaringan yang benar (TN3135).
- "Lokasi dan AI cloud" di Profil menjadi "Lokasi", dan baris Orang tepercaya saat luring tetap bisa dibuka.
- "Sisa waktu" di sesi napas dan relaksasi otot menjadi tombol "Sembunyikan waktu" (PRD).
- "Tandai momen" di Watch, Riwayat, bantuan medis, dan hapus riwayat tetap ada walau tidak digambar, karena diminta PRD.

## Uji empiris tertunda

- `[⏳ ACK]` iPhone dan Apple Watch asli: getaran, suara, sinkronisasi, detak di latar, notifikasi di Watch, Pesan dan Telepon, VoiceOver.
- `[⚠️ UNVERIFIED]` Ambang ajakan, lama tegang dan lemas, dan ritme napas menunggu klinisi.
- `[⏳ ACK]` Lisensi karakter Figma di repo publik dan ikon aplikasi, berdasarkan pernyataan pemilik produk.

## Hasil tinjauan terpisah

Dua peninjau baru, tanpa konteks pengerjaan, masing-masing memberi 15 temuan (25 Desember 2026). Yang terpenting, semuanya sudah diperbaiki:

- Ajakan jurnal membuka layar kosong di Watch.
- Menghapus riwayat membuka jalan untuk ajakan kedua di hari yang sama.
- Tulisan jurnal hilang bila pengguna kembali dari layar simpan lalu menulis lagi.
- Jeda lama dari Watch menimpa pilihan yang lebih baru di iPhone.
- Beranda luring menyatakan orang tepercaya tidak bisa dihubungi, padahal telepon dan SMS mungkin tetap bisa.

Tidak diubah: ejaan "hembuskan" mengikuti Figma; bentuk bakunya "embuskan".
