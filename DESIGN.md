# Sistem desain Teduh

Sumber: file Figma pemilik produk, halaman Hifid (15 flow iPhone dan 5 flow Apple Watch) dan halaman Komponen. Aplikasi iPhone hanya punya mode terang (`UIUserInterfaceStyle = Light`), sama seperti Figma. Watch selalu berlatar hitam.

## Warna

Semua warna ada di `Teduh/Assets.xcassets`, satu nilai untuk setiap nama. Jangan menambah varian gelap, dan jangan menulis nilai langsung di kode.

| Nama | Terang | Dipakai untuk |
|---|---|---|
| `LatarTeduh` | FFFAF8 | latar layar |
| `KartuTeduh` + `GarisKartu` | FDF6F2, FFFFFF | kartu dan garis tepinya |
| `Lembut` | FFF6F1 | bilah tab, tombol bulat, pemilih minggu |
| `Tinta` + `DiAtasTinta` | 131313, FFFFFF | tombol utama, tab aktif |
| `TeksUtama`, `TeksKedua` | 0F0E10, 6A6664 | teks; `TeksKedua` menggantikan `.secondary` |
| `AccentColor` | 4A2389 | tombol teks dan tautan |
| `Lavender`, `Aprikot`, `MintLembut`, `Mawar`, `Mentega` + `DiAtas…` | ECDFF7, FCE5D1, DFF2E0, … | lencana, avatar, pilihan, latar sesi |
| `Toska` + `DiAtasToska` | D9F2EE, 0E4F4D | bekal |
| `Malam`, `GarisMalam`, `TeksMalam` | 221C4A, 8F83CC, C3B9CC | kartu, bilah tab, dan tombol di atas adegan malam |
| `Toska…`, `Krem…`, `Susun…` | pasangan gradasi | latar dan susunan rantang bekal |
| `Violet` | 7A5CF0 | garis pilihan, kemajuan, hari dengan ajakan |
| `Sakelar` | 7A5CF0 | sakelar aktif |
| `BatangMembantu`, `BatangBiasa`, `BatangKurang` | 8FDC97, FBD140, BA7AFD | grafik menit berlatih, menurut tanggapan |
| `BatangDetak`, `PolaPribadi` | CFB2FB, … | grafik detak saat diam |
| `Langit…` | satu per latihan | langit di balik karakter |

Kartu malam bukan mode gelap. Warnanya mengikuti adegan Beranda, bukan pengaturan perangkat, dan hanya ada di layar yang berlatar adegan malam.

Watch memakai latar hitam dan `AccentColor` CDB0FF.

Batang kuning dan hijau berkontras rendah di mode terang, sama seperti di Figma. Karena itu warnanya tidak pernah menjadi satu-satunya pembeda: ada keterangan, nilai VoiceOver, dan simbol saat Bedakan Tanpa Warna aktif.

## Huruf

SF Pro lewat gaya teks bawaan supaya mengikuti Dynamic Type: judul layar `.title.bold()`, bagian `.title3.bold()`, baris `.headline`, tombol `.callout` medium, keterangan `.subheadline`. Hanya sisa waktu memakai ukuran khusus, 62 pt, dengan `@ScaledMetric`.

## Komponen (`Teduh/Komponen`)

- `kartu(radius:)`: 22 untuk baris, 24 untuk grafik, 26 untuk petunjuk.
- `.pilTinta`, `.pilGaris`: tinggi minimum 56. Satu pil tinta per layar.
- `TombolBulat` 52 pt, `Lencana` 42 pt.
- `BarisBergambar`, `KartuLatihan`, `PetakLatihan`: latihan dengan karakternya. Gambar pindah ke atas atau hilang pada ukuran teks aksesibilitas.
- `BarisLencana`, `BarisSakelar`, `BarisInfo`, `KartuCatatan`: baris dengan ikon atau karakter kecil.
- `BarisPilihan`, `Kepingan`, `SusunanAlir`, `BilahKemajuan`: jawaban dan pilihan. Yang terpilih selalu punya tanda centang, bukan warna saja.
- `LayarSesi` + `PanggungTokoh`: kepala tetap, isi bisa digulir, tombol di dasar. `silang` untuk layar yang ditutup, bukan dikembalikan.
- Watch: `LayarJam`, `judulJam`, `BarisJam`, `LencanaJam`, `Tokoh`, `.krem` (utama), `.lavender`, `.gelap`, `.barisJam`. Ukurannya dari Figma untuk layar 46 mm; `UkuranJam` mengecilkan karakter dan tombol di jam yang lebih kecil supaya tombolnya tetap terlihat.
- `LatarAwan` dan `LatarToska`: latar sesi, dan latar bekal.
- `LayarAdegan` + `KartuAdegan`: adegan memenuhi layar, isinya di kartu bawah. Pada ukuran teks aksesibilitas menjadi layar gulir biasa.
- `KolomTulis`: tulisan pendek dengan batas panjang. `KertasTitipan` dan `SusunBekal`: satu khawatir dan satu rencana.
- `.pilTerang`, `.pilBahaya`, `.pilHapus`: di atas adegan, untuk menelepon 119, dan untuk menghapus.
- Grafik mingguan: garis tipis berarti hari tanpa latihan, kotak putus-putus berarti hari belum tiba. Keduanya lebih pendek dari satu menit.
- `RodaAngka`: roda jam dan menit yang berhenti di tengah. Sorotannya digambar layar yang memakainya; bagi VoiceOver ia satu nilai yang bisa dinaikkan dan diturunkan.
- `IsiSakelar`: isi `BarisSakelar` tanpa kartu. Dengan `buka`, teksnya membuka penjelasan dan hanya sakelarnya yang mengubah pilihan.
- `BilahTab`: pengganti tampilan bilah tab, turun di halaman dalam supaya tidak menutupi tombol di dasar; `TabView` tetap menyimpan keadaannya. Label tidak membesar, tetapi tahan lama menampilkan versi besar.

## Gambar

Adegan, ikon, karakter, dan peta diekspor dari Figma. Jangan menggambar karakter baru di kode. Peta di "Bagikan lokasi" hanya ilustrasi, bukan lokasi pengguna.

- **Karakter** (`Karakter`, `Bersama/Gerak/Tokoh.json`): bentuk vektor dan letaknya di tiap fase. Satu karakter untuk satu latihan (`Aktivitas.karakter`), ditambah stoples untuk Titip khawatir dan rantang untuk Bekal.
- **Adegan** (`Adegan…` di katalog aset): pohon, kolam, teras, meja, bukit, dan rak. Karakter, label, dan suasana diletakkan di atasnya dengan koordinat Figma 393 × 852.
- **Suasana** (`Suasana`, `Teduh/Gerak/Suasana.json`): daun, kunang-kunang, hujan, riak, uap, dan serbuk cahaya.

## Gerak

Gerak memberi kabar atau menemani. Tidak ada kilatan, getaran tanpa akhir, atau gerak yang menahan pengguna.

| Gerak | Nilai |
|---|---|
| Karakter dan suasana | Fase dan waktunya dari Figma, diputar `GambarGerak` |
| Tombol ditekan | kepekatan 60%, 0,12 detik |
| Pilihan, kepingan | 0,2 detik |
| Sakelar, titik hitung | pegas 0,3 detik |
| Penanda tab | bergeser 0,35 detik |
| Layar maju dan mundur | geser 0,3 detik |
| Beranda berganti adegan, Aku lagi panik | melarut 0,45 sampai 0,5 detik |
| Jeda dan lanjut | 0,35 detik |

- Gerak sesi mengikuti jam sesi, bukan putarannya sendiri, sehingga ikut berhenti saat dijeda.
- Angka waktu berganti tiap detik tanpa animasi.
- Saat Kurangi Gerakan aktif, karakter dan suasana diam dan geseran layar menjadi larutan 0,2 detik. Arahan napas tetap ada sebagai teks.
- Pada ukuran teks aksesibilitas, gambar sesi disembunyikan supaya arahan dan waktu muat.
