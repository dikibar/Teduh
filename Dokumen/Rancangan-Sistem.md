# Rancangan sistem Teduh

Dokumen ini menetapkan cara kode Teduh disusun. Semua perubahan mengikutinya. Bila sebuah perubahan perlu menyimpang, ubah dokumen ini dalam commit yang sama dan tulis alasannya.

Kebutuhan produk (R1 sampai R10) ada di [PRD.md](PRD.md), tampilan di [DESIGN.md](../DESIGN.md), dan hasil review yang mendasari dokumen ini di [Tinjauan-Kode.md](Tinjauan-Kode.md).

## 1. Masalah

Teduh adalah aplikasi iPhone dan Apple Watch untuk menandai momen dan memulai latihan singkat. Semua flow Figma sudah berjalan. Review pada 25 Desember 2026 menemukan tiga hal yang membuat perubahan berikutnya berisiko:

- **Aturan penting tersebar.** Syarat "ajakan mati sampai 6 pertanyaan dijawab" hanya dijaga sakelar di layar Profil.
- **Bagian yang paling berisiko tidak teruji.** Penyimpanan data, antrean kiriman, dan izin langsung memanggil HealthKit, notifikasi, dan WatchConnectivity.
- **Hal yang sama ditulis dengan cara berbeda.**

## 2. Tujuan dan batas

**Tujuan**

1. Setiap aturan punya satu tempat, dan tempat itu bisa diuji di Mac tanpa Simulator.
2. Tampilan tidak mengenal HealthKit, WatchConnectivity, notifikasi, atau berkas.
3. Dua orang yang menambah fitur serupa menghasilkan susunan yang sama.

**Bukan tujuan**

- Mengubah tampilan atau teks yang sudah sesuai Figma.
- Menambah pustaka pihak ketiga atau kerangka arsitektur.
- Membangun kebutuhan P0 yang belum ada. Daftarnya ada di Tinjauan-Kode.md dan menunggu keputusan pemilik produk.

**Istilah**

| Istilah | Arti |
|---|---|
| Momen | Satu waktu yang ditandai pengguna, dengan atau tanpa latihan |
| Tanggapan | Penilaian pengguna sesudah latihan: membantu, biasa, atau kurang |
| Ajakan | Notifikasi yang menawarkan latihan setelah `PenimbangAjakan` menilai sampel detak. Paling banyak sekali sehari, dan paling banyak empat hari dalam tujuh hari |
| Penjelasan ajakan | Isi layar "Kenapa diajak?" yang dikirim iPhone ke Watch |
| Jam pilihan | Pengingat berlatih di hari dan jam yang dipilih pengguna, tanpa data detak |
| Undangan | Kartu di aplikasi untuk ajakan, jam pilihan, atau pengingat bekal yang baru dibuka |
| Jeda | Waktu tanpa ajakan yang dipilih pengguna |
| Titipan | Satu khawatir yang disimpan di stoples sampai jam yang dipilih, lalu dihapus sesudah dibahas |
| Bekal | Satu rencana "kalau …, aku …" yang ditulis waktu tenang |
| Tempat | Adegan di Beranda tempat satu karakter tinggal, misalnya pohon atau kolam |
| Tawaran | Kartu di Tinjauan yang menawarkan latihan disarankan lebih sering |
| Pemilik | Objek yang memegang data pengguna di satu perangkat |

## 3. Lapisan

```text
Tampilan     Teduh/Layar, Teduh/Komponen, Teduh Watch App/Layar
   │         membaca keadaan, memanggil tindakan
   ▼
Aplikasi     TeduhAplikasi: pemilik, layanan, penyimpanan, protokol
   │         mengurus urutan: terapkan aturan, simpan, kabari
   ▼
Domain       TeduhCore: model dan aturan murni

Adaptor      Teduh/Data, Bersama: mengisi protokol milik Aplikasi
Perakit      Inti (iPhone), IntiJam (Watch): satu-satunya tempat adaptor dibuat
```

Ketergantungan selalu menuju Domain.

| Lapisan | Boleh mengimpor | Tidak boleh |
|---|---|---|
| Domain | Foundation | Observation, berkas, jaringan, UI, teks untuk pengguna |
| Aplikasi | Foundation, Observation, Domain | UI, HealthKit, UserNotifications, WatchConnectivity, teks untuk pengguna |
| Adaptor | Kerangka yang dibungkusnya, Aplikasi, Domain | Aturan produk |
| Tampilan | SwiftUI, Charts, Aplikasi, Domain | Membuat adaptor, membaca berkas, memakai `Inti` |

**Yang menjaga batas ini**

- Kompiler menjaga dua hal: Domain tidak bisa mengimpor Aplikasi, dan tampilan tidak bisa mengubah anggota yang tidak `public`. Karena itu keduanya menjadi dua target di paket `Packages/TeduhCore`.
- `Alat/periksa-lapisan.sh` menjaga sisanya, yaitu impor dan nama yang dilarang di setiap folder. Skrip ini gagal bila ada pelanggaran.

**Pengecualian yang disengaja.** Kemampuan sistem yang tidak memuat aturan produk dipakai langsung, tanpa protokol: suara, getaran, sesi panjang Watch, pemilih kontak, Pesan, telepon, musik pengguna (`MusikPengguna`), dan `Koneksi`. Widget muka jam hanya berupa pintasan statis dan tidak memakai lapisan Aplikasi.

## 4. Protokol dan adaptor

Protokol dibuat hanya bila lapisan Aplikasi membutuhkan sistem luar. Semuanya `@MainActor` dan berada di `TeduhAplikasi/Protokol.swift`. Nama adaptor memakai nama teknologinya.

| Protokol | Tugas | Adaptor |
|---|---|---|
| `PembacaDetak` | Izin, sampel dalam rentang, sampel terbaru, dan kabar sampel baru | `PembacaHealthKit` |
| `PenyampaiAjakan` | Izin, menampilkan notifikasi, dan menjadwalkan pengingat yang dipilih pengguna | `PenyampaiNotifikasi` |
| `PenghubungPerangkat` | Keadaan terakhir, catatan, dan pengakuan antarperangkat | `PenghubungWatch` |

- Tiruan untuk uji berada di `TeduhAplikasiTests`. Contoh untuk galeri berada di `Teduh/Galeri`.
- Notifikasi yang dibuka pengguna masuk lewat closure `saatDibuka` yang dipasang perakit sebelum peluncuran selesai.
- `pantau` menerima closure `async`. Adaptor baru mengonfirmasi ke HealthKit sesudah closure itu selesai, supaya aplikasi tidak dihentikan di tengah pemeriksaan.
- `PembacaHealthKit` hanya mengembalikan sampel yang direkam Apple Watch (R4), disaring sebelum batas jumlah diterapkan.

Berkas tidak memakai protokol. `Laci` dan `BerkasTeduh` diuji dengan folder sementara, sehingga yang diuji adalah kegagalan tulis yang sebenarnya.

## 5. Pemilik dan layanan

| Tipe | Peran | Isi |
|---|---|---|
| `RuangTeduh` | Pemilik di iPhone | Semua data pengguna |
| `RuangJam` | Pemilik di Watch | Momen, antrean, dan kiriman terakhir dari iPhone |
| `LayananAjakan` | Layanan di iPhone | Izin dan pemeriksaan sampel baru. Datanya di `RuangTeduh` |
| `TinjauanDetak` | Layanan di iPhone | Membaca sampel untuk layar. Datanya tidak disimpan |

- Properti pemilik `private(set)`. Tampilan mengubahnya lewat method yang bernama sesuai niatnya, misalnya `jedaAjakan(_:)`.
- Method pemilik memanggil aturan Domain, menyimpan, lalu mengabari perangkat lain. Syarat dan perhitungannya berada di Domain.
- `@State` di tampilan hanya untuk keadaan layar: langkah alur, teks yang belum disimpan, jam sesi, dan hasil `TinjauanDetak`.
- Pilihan yang hanya mengubah satu tampilan, yaitu sisa waktu dan panduan suara, boleh memakai `@AppStorage`. Pilihan yang ikut menentukan isi atau hitungan disimpan pemilik.
- `RuangTeduh` sengaja tidak dipecah. Kiriman ke Watch, hapus riwayat, dan saran memerlukan beberapa jenis data sekaligus.

## 6. Aliran data

**Mencatat latihan.** Sesi dicatat dan disimpan sebelum tanggapan ditanyakan, supaya tanggapan yang dilewati tidak menghilangkan sesi.

**Watch ke iPhone.** Catatan dianggap sampai setelah iPhone mengakuinya, bukan setelah sistem selesai mengirim.

```text
Watch                                    iPhone
tulis antrean, lalu catatan
kirimCatatan(isi, tanda) ──────────────▶ terapkan, lalu tulis berkas
                                         hasilnya sudah pasti: akui(tanda)
keluarkan tanda dari antrean ◀────────── pengakuan
```

1. Kedua arah memakai `transferUserInfo`, yang diantrekan sistem dan tidak saling menimpa.
2. `tanda` berbeda untuk setiap isi. Untuk momen, tandanya ID dan nomor revisi.
3. iPhone mengakui catatan yang hasilnya sudah pasti: tersimpan, sudah pernah diterima, sudah lebih lama dari data yang ada, atau riwayatnya sudah dihapus.
4. iPhone tidak menerapkan dan tidak mengakui catatan bila berkas tujuannya sedang tidak terbaca atau gagal ditulis. Catatan yang tidak dikenali juga tidak diakui.
5. Watch mengirim ulang isi antreannya saat koneksi aktif, saat aplikasi dibuka, saat iPhone kembali terjangkau, dan saat ada catatan baru.
6. Isi antrean yang lewat 30 hari dibuang. Bila berkas antrean tidak terbaca, semua momen dianggap belum terkirim.

**iPhone ke Watch.** Hanya keadaan terakhir (`KirimanKeJam`), lewat `updateApplicationContext`. Jawaban personalisasi, jurnal, dan pesan untuk orang tepercaya tidak pernah ikut. Angka tubuh hanya ikut bersama ajakan yang memakainya.

**Hapus riwayat.** iPhone menyimpan waktu penghapusan, `hapusSebelum`. Momen sebelum waktu itu ditolak, juga setelah berkas dibaca ulang. Nilainya hanya boleh maju. Selama berkasnya tidak terbaca, iPhone tidak mengirim keadaan apa pun ke Watch.

**Ajakan.** Sampel baru membangunkan `LayananAjakan`, `PenimbangAjakan` memutuskan, dan ajakan dicatat sebelum notifikasinya dibuat. Bila notifikasinya gagal, catatannya dibatalkan. Urutan ini mencegah ajakan kedua bila aplikasi dihentikan di antaranya. Notifikasi tidak pernah memuat angka.

**Jam pilihan dan pengingat bekal.** Pengguna sendiri yang memilih jamnya, jadi hanya perlu izin notifikasi, bukan 6 jawaban atau data detak. `LayananAjakan` menyusun ulang semua jadwal setiap kali pilihannya berubah. Keduanya dihitung sebagai ajakan hari itu, sehingga batas sekali sehari tetap berlaku untuk semuanya.

**Titipan.** Titipan yang sudah dibahas langsung dihapus dari berkas. Tidak ada notifikasi untuk stoples yang siap dibuka; Beranda yang mengingatkan saat aplikasi dibuka.

**Titipan dari Watch.** Titipan baru, yang dipindah, dan yang selesai dibahas langsung berlaku di Watch, lalu mengantre seperti catatan lain. Hanya kabar terakhir untuk satu titipan yang disimpan. Selama belum diakui, kabar itu diterapkan lagi di atas setiap keadaan yang tiba dari iPhone.

**Nilai dari dua perangkat.** Jeda dan ketepatan ajakan bisa diubah dari iPhone dan Watch. Keduanya membawa waktu perubahan, dan yang terbaru menang.

## 7. Penyimpanan dan galat

- Satu berkas JSON untuk setiap jenis data, lewat `Laci`. Berkas yang tidak terbaca tidak pernah ditimpa.
- Properti baru di tipe yang disimpan harus opsional. Setelah aplikasi dirilis, properti yang diganti tetap dibaca dan diubah ke bentuk baru, dan nilai mentah enum tidak diganti namanya. Pelanggaran membuat berkas lama terbaca sebagai rusak.
- Riwayat dan ajakan disimpan 30 hari (`Riwayat.lama`).
- Hapus riwayat juga membuang salinan berkas rusak. Yang tersisa hanya waktu, tanpa angka: ajakan dalam tujuh hari terakhir, dan latihan dalam satu jam terakhir. Tanpa sisa ini, batas ajakan bisa dilewati dengan menghapus riwayat.

Setiap galat mendapat satu dari tiga perlakuan. `try?` dan `catch` kosong tanpa salah satunya tidak diterima.

| Perlakuan | Dipakai bila | Contoh |
|---|---|---|
| Ditampilkan | Pengguna bisa bertindak | "Data belum bisa dibaca" dengan tombol Coba lagi |
| Dicoba lagi | Akan pulih sendiri | Berkas gagal ditulis, kiriman belum diakui |
| Diabaikan dengan komentar | Tidak mengubah hasil bagi pengguna | Berkas yang akan dihapus memang tidak ada |

Data tubuh, isi jurnal, nama, dan nomor tidak pernah masuk log.

## 8. Aturan menulis kode

**Penempatan**

| Yang ditulis | Tempat |
|---|---|
| Ambang, syarat, urutan, dan perhitungan tanggal | Domain, sebagai fungsi yang menerima `pada kini: Date` |
| "Setelah X, simpan dan kabari" | Pemilik di lapisan Aplikasi |
| Teks untuk nilai Domain | `Tipe+Tampilan.swift`, `switch` tanpa `default` |
| Angka di dalam teks | Diambil dari nilai Domain, bukan diketik ulang |
| Tampilan yang dipakai dua flow | `Komponen` |
| Gaya judul, keterangan, dan tanggal | `Komponen/Teks.swift` |
| Dipakai iPhone dan Watch | `Bersama` |

**Berkas dan nama**

- Satu layar untuk satu berkas. Bagian kecil yang hanya dipakai layar itu boleh ikut sebagai `private struct`.
- Berkas dipecah bila mengerjakan lebih dari satu hal, bukan karena jumlah barisnya.
- Nama tipe dan fungsi berbahasa Indonesia. Fungsi memakai kata kerja. Nilai benar atau salah memakai keadaan, misalnya `dijeda` dan `lengkap`.
- Komentar menjelaskan alasan dan menyebut nomor kebutuhan. Komentar yang mengulang kode dihapus.
- Kode tanpa pemakai di aplikasi rilis dihapus. Rancangan yang menunggu keputusan produk disimpan di `Galeri`, di dalam `#if DEBUG`.
- Hitungan hari memakai `Calendar.teduh`, bukan kelipatan 86400, karena satu hari tidak selalu 24 jam.

**Pola layar**

- `Alur…` memiliki enum `Langkah` dan berpindah di antaranya. Layar anak menerima nilai dan closure, dan tidak berpindah sendiri.
- Langkahnya disimpan di `Rute` dan ditampilkan `PanggungAlur`: `maju` menggeser ke kiri, `mundur` ke kanan, dan `larut` memudar. Layar tidak membuat transisi antarlangkah sendiri. Isi langkah dibuat di `body` alurnya, supaya selalu membaca keadaan terbaru.
- Di Watch, `PanggungJam` memiliki tumpukan navigasinya dan `Tujuan` menyebut semua layarnya. Alur yang selesai memanggil `JalurJam.pulang()` untuk kembali ke layar pertama, atau menutup layar yang dibuka dari notifikasi.
- Nama closure: `tutup`, `kembali`, `mulai`, `selesai`, `pilihLain`.
- `LayarUtama` memiliki satu enum `Penutup` untuk layar penuh. Penutup ditumpuk di `ZStack`, bukan `fullScreenCover`, karena di Figma ia memudar. Setiap pembukaan mendapat tanda baru, dan layar yang sedang memudar tidak menerima sentuhan. `NavigationLink` memakai nilai bertipe.
- Layar dengan adegan memakai `LayarAdegan` dan `KartuAdegan`. Adegan yang gelap di atas melapor lewat `AtasGelap`, supaya jam dan baterai tetap terbaca.
- Data yang dimuat memakai `KeadaanDetak<Isi>`: `mati`, `memuat`, `kosong`, `ada`, `gagal`.
- `BilahTab` mengambang di atas isi tab. Setiap tab yang bisa digulir memakai `diAtasBilahTab()`, karena `safeAreaInset` di luar `NavigationStack` tidak sampai ke isinya di iOS 18.
- `LayarSesi` memakai `bawahTergulir` bila isi layar harus terbaca sebelum pengguna memilih.
- Latihan dicatat bila berlangsung sedikitnya `Sesi.durasiMinimal`. Statusnya `selesai` bila waktunya habis atau pengguna menyelesaikannya, dan `terputus` bila ditinggalkan. Suara tenang di Watch tidak punya akhir dan tidak punya tombol Selesai, jadi keluar darinya berarti selesai.
- Izin yang ditolak selalu dijelaskan, dengan jalan ke Pengaturan.

**Tampilan**

- Hanya mode terang di iPhone. Watch selalu berlatar hitam.
- Warna dari katalog aset, ukuran yang berulang dari `Ukuran`, dan huruf dari gaya teks bawaan.

## 9. Uji

| Lapisan | Alat | Yang wajib diuji |
|---|---|---|
| Domain | Swift Testing, di Mac | Setiap aturan, termasuk batasnya |
| Aplikasi | Swift Testing, di Mac, dengan protokol tiruan dan folder sementara | Antrean dan pengakuan, hapus riwayat, syarat ajakan, izin ditolak, berkas tidak terbaca |
| Adaptor | Perangkat asli | HealthKit, notifikasi, WatchConnectivity |
| Tampilan | XCTest UI di Simulator | Satu jalur utama tiap flow, dan aturan privasi yang terlihat |

Perbaikan bug dimulai dari uji yang gagal di lapisan paling bawah yang bisa menunjukkannya.

**Sebuah perubahan selesai bila** uji paket lulus, uji UI flow yang disentuh lulus, `Alat/periksa-lapisan.sh` dan `swift-format lint` bersih, katalog teks sesuai kode, dan layar yang berubah sudah dilihat di Simulator.

## 10. Alternatif yang ditolak

| Pilihan | Alasan ditolak |
|---|---|
| Satu target paket, aturan lapisan hanya di dokumen | Tampilan bisa mengubah data langsung, seperti yang terjadi sebelum review ini |
| Satu target paket untuk setiap fitur | Fitur berbagi momen, saran, dan kiriman. Batasnya akan lebih banyak daripada isinya |
| ViewModel untuk setiap layar | Keadaan bersama sudah dimiliki `RuangTeduh`. ViewModel hanya meneruskan panggilan |
| Kelas terpisah untuk setiap use case | Sebagian besar hanya satu baris. Method pada pemilik lebih mudah dibaca |
| SwiftData | Data kecil dan dibaca utuh. Berkas JSON sudah menangani berkas rusak dan perangkat terkunci |
| Menganggap `didFinish transfer` sebagai bukti sampai | Sistem melaporkannya sebelum iPhone menyimpan |
| Pengakuan lewat `updateApplicationContext` | Hanya keadaan terakhir yang sampai. Pengakuan bisa tertimpa bila iPhone diluncurkan ulang sebelum Watch menerimanya |

## 11. Risiko

| Risiko | Penanganan |
|---|---|
| Penyaring sumber Apple Watch membuang sampel yang sah | Dipastikan di perangkat asli. Akibatnya "Belum ada data", bukan angka yang salah |
| Pengakuan tidak pernah tiba | Kiriman ulang aman karena digabung menurut ID dan revisi. Antrean dibuang setelah 30 hari |
| Simulator tidak menjalankan `transferUserInfo` | Protokol diuji dengan tiruan. R7 tetap menunggu uji perangkat |
| iPhone dan Watch memakai versi yang berbeda | Keduanya satu paket aplikasi, jadi selisihnya singkat. Isi yang tidak dikenali tidak mengubah data |
| Ambang ajakan belum ditinjau klinisi | Ambang hanya ada di `PenimbangAjakan` dan `PolaPribadi` |
