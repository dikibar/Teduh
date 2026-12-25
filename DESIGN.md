# Sistem desain Teduh

Sumber: file Figma pemilik produk (layar "Breathing space" dan "Your week", mode terang saja). Mode gelap, layar lain, dan Apple Watch diturunkan dari sana.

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
| `Lavender`, `Aprikot` + `DiAtas…` | ECDFF7, FCE5D1 | 3B2C54, 4B3321 | lencana dan pil |
| `Sakelar` | 7A45C9 | sama | sakelar aktif |
| `BatangNapas`, `BatangSekitar`, `BatangPenanda` | BA7AFD, FBD140, 8FDC97 | sama | grafik mingguan saja |

Watch memakai latar hitam, `AccentColor` CDB0FF, dan `Aprikot` FFC08A.

Batang kuning dan hijau berkontras rendah di mode terang, sama seperti di Figma. Karena itu warnanya tidak pernah menjadi satu-satunya pembeda: ada keterangan, nilai VoiceOver, dan simbol saat Bedakan Tanpa Warna aktif.

## Huruf

SF Pro lewat gaya teks bawaan supaya mengikuti Dynamic Type: judul layar `.title.bold()`, bagian `.title3.bold()`, baris `.headline`, tombol `.callout` medium, keterangan `.subheadline`. Hanya sisa waktu memakai ukuran khusus, 62 pt, dengan `@ScaledMetric`.

## Komponen (`Teduh/Komponen`)

- `kartu(radius:)`: 22 untuk baris, 24 untuk grafik, 26 untuk petunjuk.
- `.pilTinta`, `.pilGaris`: tinggi minimum 56. Satu pil tinta per layar.
- `TombolBulat` 52 pt, `Lencana` dan `TandaBuka` 42 pt.
- `BarisBergambar`: langsung memulai latihan, jadi memakai tanda mulai, bukan panah. Gambar tetap seukuran aslinya; hanya langitnya mengikuti tinggi baris. Gambar pindah ke atas pada ukuran teks aksesibilitas.
- `LatarAwan`: latar sesi dan persiapan.
- Grafik mingguan: garis tipis berarti hari tanpa momen, kotak putus-putus berarti hari belum tiba. Keduanya lebih pendek dari satu momen.
- `BilahTab`: pengganti tampilan bilah tab; `TabView` tetap menyimpan keadaannya. Label tidak membesar, tetapi tahan lama menampilkan versi besar.

## Gambar

Karakter dan ikon diekspor dari Figma, dirender ulang 3x dengan latar transparan. Langit `KartuNapas` dan `KartuSekitar` dipisah menjadi warna `LangitNapas` dan `LangitSekitar`, yang redup di mode gelap. Ikon aplikasi memakai karakter yang sama. Jangan menggambar karakter baru di kode.

Lingkaran mangkuk ungu berarti Atur napas, matahari berarti Amati sekitar, bulan hanya untuk catatan jeda kecil.

## Gerak

Hanya karakter Atur napas yang bergerak, 4 detik per arah, mengikuti jam sesi sehingga ikut berhenti saat dijeda. Diam saat Kurangi Gerakan aktif. Pada ukuran teks aksesibilitas, gambar sesi disembunyikan supaya arahan dan waktu muat.
