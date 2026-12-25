# Sistem desain Teduh

Sumber: file Figma pemilik produk, tujuh flow iPhone (mode terang saja) dan tiga flow Apple Watch. Mode gelap diturunkan sendiri.

## Warna

Semua warna ada di `Teduh/Assets.xcassets` dan punya pasangan gelap. Jangan menulis nilai langsung di kode.

| Nama | Terang | Gelap | Dipakai untuk |
|---|---|---|---|
| `LatarTeduh` | FFFAF8 | 17131A | latar layar |
| `KartuTeduh` + `GarisKartu` | FDF6F2, FFFFFF | 231D28, 332B3A | kartu dan garis tepinya |
| `Lembut` | FFF6F1 | 2B2431 | bilah tab, tombol bulat, pemilih minggu |
| `Tinta` + `DiAtasTinta` | 131313, FFFFFF | F6EEF9, 17131A | tombol utama, tab aktif |
| `TeksUtama`, `TeksKedua` | 0F0E10, 6A6664 | F7F1FA, BDB2C2 | teks; `TeksKedua` menggantikan `.secondary` |
| `AccentColor` | 4A2389 | DCC6FF | tombol teks dan tautan |
| `Lavender`, `Aprikot`, `MintLembut`, `Mawar`, `Mentega` + `DiAtas…` | ECDFF7, FCE5D1, DFF2E0, … | redup | lencana, avatar, pilihan, latar sesi |
| `Violet` | 7A5CF0 | 9B84F5 | garis pilihan, kemajuan, hari dengan ajakan |
| `Sakelar` | 7A5CF0 | sama | sakelar aktif |
| `BatangMembantu`, `BatangBiasa`, `BatangKurang` | 8FDC97, FBD140, BA7AFD | sama | grafik menit berlatih, menurut tanggapan |
| `BatangDetak`, `PolaPribadi` | CFB2FB, … | redup | grafik detak saat diam |
| `Langit…` | satu per latihan | 14% | langit di balik karakter |

Watch memakai latar hitam, `AccentColor` CDB0FF, dan `Aprikot` FFC08A.

Batang kuning dan hijau berkontras rendah di mode terang, sama seperti di Figma. Karena itu warnanya tidak pernah menjadi satu-satunya pembeda: ada keterangan, nilai VoiceOver, dan simbol saat Bedakan Tanpa Warna aktif.

## Huruf

SF Pro lewat gaya teks bawaan supaya mengikuti Dynamic Type: judul layar `.title.bold()`, bagian `.title3.bold()`, baris `.headline`, tombol `.callout` medium, keterangan `.subheadline`. Hanya sisa waktu memakai ukuran khusus, 62 pt, dengan `@ScaledMetric`.

## Komponen (`Teduh/Komponen`)

- `kartu(radius:)`: 22 untuk baris, 24 untuk grafik, 26 untuk petunjuk.
- `.pilTinta`, `.pilGaris`: tinggi minimum 56. Satu pil tinta per layar.
- `TombolBulat` 52 pt, `Lencana` dan `TandaBuka` 42 pt.
- `BarisBergambar`, `KartuLatihan`, `PetakLatihan`: latihan dengan karakternya. Gambar pindah ke atas atau hilang pada ukuran teks aksesibilitas.
- `BarisLencana`, `BarisSakelar`, `BarisInfo`, `KartuCatatan`: baris dengan ikon atau karakter kecil.
- `BarisPilihan`, `Kepingan`, `SusunanAlir`, `BilahKemajuan`: jawaban dan pilihan. Yang terpilih selalu punya tanda centang, bukan warna saja.
- `LayarSesi` + `PanggungTokoh`: kepala tetap, isi bisa digulir, tombol di dasar. `silang` untuk layar yang ditutup, bukan dikembalikan.
- Watch: `LayarJam`, `judulJam`, `.krem` (utama), `.lavender`, `.gelap`.
- `LatarAwan`: latar sesi dan persiapan.
- Grafik mingguan: garis tipis berarti hari tanpa latihan, kotak putus-putus berarti hari belum tiba. Keduanya lebih pendek dari satu menit.
- `BilahTab`: pengganti tampilan bilah tab; `TabView` tetap menyimpan keadaannya. Label tidak membesar, tetapi tahan lama menampilkan versi besar.

## Gambar

Karakter, ikon, dan peta diekspor dari Figma. Jangan menggambar karakter baru di kode. Peta di "Bagikan lokasi" hanya ilustrasi, bukan lokasi pengguna.

Satu karakter untuk satu latihan (`Aktivitas.tokoh`, `Bersama/Tokoh.xcassets`): hijau Amati sekitar, ungu Latihan napas, biru lembut Getaran tenang, jingga Relaksasi otot, merah muda Suara tenang, amplop Pesan untuk diri, berdua Orang tepercaya, buku Jurnal terpandu.

## Gerak

Hanya karakter Latihan napas yang bergerak, mengikuti ritme pilihan pengguna dan jam sesi sehingga ikut berhenti saat dijeda. Diam saat Kurangi Gerakan aktif. Pada ukuran teks aksesibilitas, gambar sesi disembunyikan supaya arahan dan waktu muat.
