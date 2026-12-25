# Teduh

Aplikasi iPhone dan Apple Watch untuk menandai momen dan memulai jeda singkat. Kebutuhan produk (R1–R10) ada di `Dokumen/PRD.md`, rencana teknis dan urutan langkah di `Dokumen/Requirement-Xcode.md`.

**Status:** Semua layar di halaman Hifid Figma sudah dibuat di iPhone (flow 1–15) dan Watch (W1–W5) beserta geraknya, kecuali persetujuan AI cloud, dengan penyimpanan, sinkronisasi, HealthKit, dan notifikasi. Belum diuji di perangkat asli: getaran, suara, Apple Music, dikte di Watch, pengiriman antarperangkat, detak di latar, dan penerusan notifikasi ke Watch. Ambang ajakan belum ditinjau klinisi.

## Cara menulis kode

Setiap perubahan mengikuti `Dokumen/Rancangan-Sistem.md` (clean architecture dan clean code). Baca sebelum menulis kode. Bila perlu menyimpang, ubah dokumen itu di commit yang sama dan tulis alasannya. Ringkasnya:

- Ketergantungan selalu menuju Domain: tampilan → `TeduhAplikasi` → `TeduhCore`. HealthKit, notifikasi, dan WatchConnectivity hanya ada di adaptor, dan adaptor hanya dibuat di `Inti` dan `IntiJam`.
- Syarat, ambang, dan perhitungan ditulis di `TeduhCore` beserta ujinya. Tampilan hanya membaca keadaan dan memanggil method.
- Satu layar untuk satu berkas. Pakai komponen dan gaya yang ada sebelum membuat yang baru.
- `try?` dan `catch` selalu punya alasan: ditampilkan, dicoba lagi, atau diabaikan dengan komentar.
- Perbaikan bug dimulai dari uji yang gagal.
- iPhone hanya punya mode terang. Jangan menambah varian warna gelap.

## Aturan yang tidak boleh dilanggar

- Aktivitas di Watch tidak pernah menunggu iPhone, akun, internet, atau izin HealthKit.
- Waktu momen dan waktu sampel sensor selalu terpisah. Jangan menginterpolasi atau memperkirakan detak.
- Jangan menulis label emosi, diagnosis, skor kecemasan, atau jaminan aman, di UI maupun notifikasi.
- Angka tubuh tersembunyi secara default, termasuk dari VoiceOver, dan tidak pernah masuk log atau pratinjau notifikasi. Pengecualian dari Figma: halaman "Data detak jantung" langsung menampilkannya karena pengguna baru saja membukanya. Di "Kenapa diajak?" angkanya tertutup sampai pengguna memilih "Lihat angkanya".
- Teduh hanya membaca Apple Health. Tidak ada CloudKit atau iCloud untuk data pengguna.
- Data simulasi (`AsalMomen.simulasi`) tidak dicampur dengan data nyata.
- Semua ajakan mati sampai pengguna menyalakannya, dan totalnya paling banyak sekali sehari. Yang dipilih pengguna sendiri, yaitu jam pilihan dan pengingat bekal, diatur di `JamPilihan` dan `Pengingat`, dan tidak pernah jatuh di jam tenang.
- Ajakan dari detak masih percobaan. Ia baru bisa menyala setelah penjelasannya dibaca, 6 pertanyaan dijawab, serta notifikasi dan data detak diizinkan. Aturannya ada di `PenimbangAjakan`: bila datanya meragukan, tidak mengajak. PRD R9 masih menandainya riset; jangan dirilis sebelum klinisi dan peninjau privasi setuju.
- Teduh tidak pernah mengirim pesan, menelepon, atau membagikan lokasi sendiri, dan tidak menyatakan sesuatu sudah terkirim. Lokasi dipilih di aplikasi Pesan; Teduh tidak meminta izin lokasi.
- Layar "Lagi panik" selalu bisa dibuka dari Beranda, dan bantuan orang serta 119 terjangkau dari layar pertamanya. Isinya tidak dicatat sebagai momen.
- Isi titipan dan bekal tidak pernah masuk notifikasi, log, atau kiriman ke AI. Titipan dihapus sesudah dibahas.
- Jurnal hanya di memori sampai pengguna memilih menyimpannya. Isinya tidak dipakai untuk saran, tidak dikirim ke Watch, dan tidak dikirim ke AI. Persetujuan AI cloud di Figma belum dibuat karena penyedianya belum ditentukan.

## Tech stack

| Kebutuhan | Pilihan |
|---|---|
| Bahasa dan UI | Swift 6, SwiftUI |
| Versi minimum | iOS 18, watchOS 11 |
| Pintasan muka jam | WidgetKit (statis) |
| Sesi 60 detik | `WKExtendedRuntimeSession`, mode mindfulness |
| Penyimpanan | Satu berkas JSON per jenis data lewat `Laci`, lokal, tidak ikut cadangan iCloud |
| Sinkronisasi | WatchConnectivity: keadaan terakhir ke Watch lewat `updateApplicationContext`, catatan ke iPhone lewat `transferUserInfo` |
| Data tubuh | HealthKit, dibaca di iPhone saja, dengan background delivery untuk ajakan |
| Ajakan | UserNotifications, notifikasi lokal |
| Suara | AVFoundation, berkas `Bersama/Suara` hasil sintesis sendiri; daftar putar pengguna lewat MediaPlayer (`Teduh/Data/MusikPengguna.swift`) |
| Karakter dan suasana | Bentuk vektor dari Figma dalam JSON, dilukis `Canvas` |
| Ucapan di Watch | `TextFieldLink` bawaan sistem, tanpa izin mikrofon |
| Menghubungi orang | MessageUI, pemilih kontak ContactsUI, tautan `sms:` dan `tel:` |
| Grafik | Swift Charts; detak berupa titik tanpa garis |
| Uji | Swift Testing; XCTest untuk uji UI |
| Pihak ketiga | Tidak ada |

## Struktur

- `Packages/TeduhCore/Sources/TeduhCore`: Domain. Model dan aturan murni.
- `Packages/TeduhCore/Sources/TeduhAplikasi`: `RuangTeduh` (semua data di iPhone), `RuangJam` (data di Watch), `LayananAjakan`, `TinjauanDetak`, `Laci` (penyimpanan), dan `Protokol.swift`.
- `Teduh/Data`: adaptor `PembacaHealthKit` dan `PenyampaiNotifikasi`, serta `Koneksi`. `Bersama/PenghubungWatch` adaptor WatchConnectivity untuk kedua aplikasi.
- `Teduh/Inti.swift` dan `Teduh Watch App/IntiJam.swift`: perakit, satu-satunya tempat adaptor dibuat.
- `Teduh/Komponen`: kartu, tombol, pilihan, gaya teks, ukuran, rangka layar sesi, bilah tab, dan grafik mingguan.
- `Teduh/Layar`: satu folder per flow Figma.
- `Bersama`: nama, karakter, perpindahan layar (`Rute`), suara, jam sesi, dan penghubung, dipakai aplikasi iPhone dan Watch.
- `Teduh/Galeri`: data contoh dan daftar semua layar, hanya di build Debug. Buka satu layar dengan argumen `-layar <nama>`, atau `-layar galeri` untuk daftarnya. Tema Beranda dipilih dengan `-tema pagi|siang|malam|ikutJam`. Watch punya argumen `-layar` yang sama, daftarnya di `LayarContoh`. Argumen uji lain: `-dataBaru 1` (penyimpanan kosong), `-lewatiSambutan 1`, `-durasiSesi <detik>`, `-kirimAjakan 1`.
- Folder target tersinkron otomatis dengan Xcode. File baru cukup diletakkan di foldernya.

## Perintah

```bash
swift test --package-path Packages/TeduhCore
xcodebuild test -project Teduh.xcodeproj -scheme "Teduh" -destination "platform=iOS Simulator,name=iPhone Air"
xcodebuild test -project Teduh.xcodeproj -scheme "Teduh Watch App" -destination "platform=watchOS Simulator,name=Apple Watch Series 12 (42mm)" -only-testing:"Teduh Watch AppTests" -only-testing:"Teduh Watch AppUITests"
xcrun swift-format lint --recursive .
Alat/periksa-lapisan.sh
```

Scheme Watch juga memuat uji iPhone. Tanpa `-only-testing`, menjalankan kedua scheme bersamaan membuat keduanya berebut Simulator iPhone.

Simulator tidak mendukung `transferUserInfo`, background delivery, atau getaran nyata. Jangan menyatakan R4, R5, atau R7 lulus tanpa uji di perangkat.

## Git

- Commit setiap perubahan atau pembuatan, satu commit untuk satu perubahan, dengan pesan berbahasa Indonesia yang menjelaskan alasannya.
- Push ke `main` satu kali per flow Figma, setelah flow itu selesai dan ujinya lulus.
- Jangan menambahkan Claude sebagai kontributor: tanpa baris `Co-Authored-By` dan tanpa atribusi AI di pesan commit atau PR.
- Repo `dikibar/Teduh` publik, sesuai keputusan pemilik produk. Semua yang di-push bisa dibaca siapa saja.
- Jangan commit kunci rahasia, data tubuh asli, atau file `xcuserdata`. Jangan force push.

## Gaya

- Ikuti `DESIGN.md`. Pakai warna dari katalog aset, bukan nilai langsung. Huruf SF Pro lewat gaya teks bawaan.
- Nama domain dan teks UI berbahasa Indonesia, sapaan "kamu". Teks UI ditulis langsung sebagai literal SwiftUI dan masuk ke `Localizable.xcstrings`.
- Ubah capability, entitlement, atau Info.plist hanya bila ada requirement yang memintanya, dan sebutkan requirement-nya.
- Bundle ID `com.example` hanya sementara.
