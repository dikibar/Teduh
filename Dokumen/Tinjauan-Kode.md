# Tinjauan kode, 25 Desember 2026

Seluruh kode dibaca pada commit `d52767c`: sekitar 11.000 baris Swift, termasuk uji. Nomor baris mengikuti commit itu. Perbaikannya mengikuti [Rancangan-Sistem.md](Rancangan-Sistem.md).

**Kesimpulan.** `TeduhCore` sudah bersih dan teruji. Masalah utamanya ada di luar paket itu: aturan yang hanya dijaga tampilan, bagian penyimpanan dan pengiriman tanpa uji, dan pola yang ditulis ulang.

## Bisa menghasilkan perilaku yang salah

| No | Temuan | Tempat | Status |
|---|---|---|---|
| 1 | Pembaca detak tidak menyaring sumber, padahal R4 meminta sampel Apple Watch | `PembacaHealthKit.swift:16` | Selesai, disaring di HealthKit. Belum diuji di perangkat |
| 2 | Momen dari Watch hilang bila iPhone gagal menyimpannya, karena Watch sudah menganggapnya terkirim | `Penghubung.swift:72`, `RuangJam.swift:158` | Selesai, dengan pengakuan dari iPhone. Belum diuji di perangkat |
| 3 | Syarat enam jawaban sebelum ajakan menyala hanya dijaga sakelar di Profil | `ProfilView.swift:144` | Selesai |
| 4 | "Jangan dulu" baru mematikan notifikasi bila layar ingat memanggil `cocokkanIzin` | `ProfilView.swift:207` | Selesai |
| 5 | Batas empat ajakan per minggu hilang setelah riwayat dihapus | `RuangTeduh.swift:238` | Selesai |
| 6 | Keluar dari Suara tenang dicatat selesai di Watch, tetapi terputus di iPhone | `AlurJam.swift:53`, `SuaraView.swift:10` | Disengaja: layar Watch tidak punya tombol Selesai. Alasannya sekarang tertulis di rancangan |
| 7 | Izin data detak yang gagal tidak dijelaskan; sakelarnya hanya kembali mati | `ProfilView.swift:153`, `AlurPersonalisasi.swift:283` | Selesai |
| 8 | Beranda selalu menulis "3 menit", walau durasi napas bisa diubah | `BerandaView.swift:73` | Selesai |
| 9 | Ajakan yang dibuka sebelum penjelasannya tiba tidak menampilkan apa pun di Watch | `RuangJam.swift:113` | Selesai, dengan layar tunggu |
| 10 | Hubungan orang tepercaya disimpan tanpa dipangkas, sehingga spasi menjadi baris kosong | `AlurOrang.swift:357` | Selesai |
| 11 | Tombol bawah di Hubungi dan Bagikan lokasi menutup isi pada teks besar | `AlurOrang.swift` | Selesai |
| 12 | Hitungan hari memakai kelipatan 86400, yang meleset saat pergantian waktu musim panas | `RuangTeduh.swift`, `LayananAjakan.swift`, `DataDetakView.swift`, `TinjauanView.swift` | Selesai |

Peninjau rancangan menambahkan lima temuan pada kode yang sama:

| No | Temuan | Tempat | Status |
|---|---|---|---|
| 25 | Berkas yang tadinya terkunci menimpa perubahan dari Watch saat terbaca lagi, termasuk jeda ajakan | `RuangTeduh.swift:49` | Selesai |
| 26 | Riwayat yang sudah dihapus bisa kembali bila waktu penghapusannya belum terbaca saat catatan lama tiba | `RuangTeduh.swift:225` | Selesai |
| 27 | Hapus riwayat meninggalkan salinan berkas rusak, yang bisa memuat angka detak | `Laci.swift:35` | Selesai |
| 28 | Jawaban ketepatan ajakan yang lama dari Watch bisa menimpa jawaban baru di iPhone | `RuangTeduh.swift:196` | Selesai |
| 29 | Ajakan yang sudah tampil tidak tercatat bila aplikasi dihentikan tepat sesudahnya, sehingga bisa muncul dua kali | `LayananAjakan.swift:136` | Selesai |

Saat perapian, uji di iOS 18.3 menemukan satu lagi:

| No | Temuan | Tempat | Status |
|---|---|---|---|
| 30 | Bilah tab menutupi tombol "Simpan" di Ubah jawaban pada iOS 18, sehingga jawaban tidak bisa diubah | `LayarUtama.swift` | Selesai |

## Membuat perubahan berikutnya berisiko

| No | Temuan | Status |
|---|---|---|
| 13 | `RuangTeduh`, `RuangJam`, dan `LayananAjakan` tidak punya uji, dan membuat HealthKit, notifikasi, serta WatchConnectivity sendiri | Selesai |
| 14 | Dua tampilan membuat pembaca HealthKit sendiri. Protokol `PembacaDetak` ada, tetapi tidak dipakai | Selesai |
| 15 | Tampilan mengubah pengaturan ajakan langsung, tanpa lewat method pemilik data | Selesai |
| 16 | Aturan berada di tampilan: saran saat tenang, "Aku belum tahu", rentang harian, dan sesi yang layak dicatat | Selesai |
| 17 | Kunci notifikasi dan pesan antarperangkat ditulis ulang sebagai teks di beberapa tempat | Selesai |
| 18 | Kegagalan ditelan tanpa penjelasan di `LayananAjakan`, `RuangTeduh`, `RuangJam`, dan `Penghubung` | Selesai, atau diberi alasan di kode |

## Berulang atau terlalu besar

| No | Temuan | Status |
|---|---|---|
| 19 | `AlurOrang.swift` memuat 14 tipe dalam 647 baris. Lima berkas lain memuat beberapa layar | Selesai |
| 20 | Cara menunggu sesi habis ditulis empat kali, dan format tanggal panjang sembilan kali | Selesai |
| 21 | Blok judul halaman diketik ulang di sekitar sepuluh layar | Selesai |
| 22 | Keadaan nonaktif tombol, kartu berwarna, dan ukuran tepi ditulis di tempat pemakaian | Selesai |
| 23 | `PersiapanView`, `TidurView`, dan enam aset ikut ke rilis tanpa pemakai | Selesai |
| 24 | Uji "jurnal tanpa menyimpan" berhenti di dialog dan tidak memeriksa hasilnya | Selesai |

## Belum dibangun, butuh keputusan produk

- **R5, laju napas saat tidur.** Tandanya P0 di PRD, tetapi yang ada hanya rancangan layarnya. Tidak ada kode yang membaca data tidur atau napas.
- **R7, status "Menunggu iPhone" di Watch.** Antreannya ada, tetapi pengguna tidak bisa melihat catatan mana yang belum sampai. Layarnya tidak ada di Figma.
- **R6, status penghapusan yang tertunda.** Watch tidak memberi tahu iPhone bahwa riwayat di jam sudah terhapus.
- **R3, menandai tanpa riwayat.** PRD meminta persetujuan sekali bila riwayat dimatikan. Pilihan mematikan riwayat belum ada.
- **Melewati langkah.** Amati sekitar dianggap selesai bila satu langkah dijalani. Relaksasi otot dianggap terputus bila bagian terakhir dilewati, walau bagian lain dijalani.

## Sudah konsisten dan dipertahankan

Setiap flow memakai enum `Langkah`, sesi dicatat sebelum tanggapan, teks domain berada di `Tipe+Tampilan.swift`, logika sesi berupa nilai murni yang menerima waktu, warna berasal dari katalog aset, dan tindakan menghapus selalu dikonfirmasi.
