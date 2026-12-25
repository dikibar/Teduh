# Teduh

Aplikasi iPhone dan Apple Watch untuk menandai momen dan memulai jeda singkat. Kebutuhan produk (R1–R10) ada di `Dokumen/PRD.md`, rencana teknis dan urutan langkah di `Dokumen/Requirement-Xcode.md`.

**Status:** Ke-12 flow Figma sudah dibuat di iPhone dan Watch, dengan penyimpanan, sinkronisasi, HealthKit, dan notifikasi. Belum diuji di perangkat asli: getaran, suara, pengiriman antarperangkat, detak di latar, dan penerusan notifikasi ke Watch. Ambang ajakan belum ditinjau klinisi.

## Aturan yang tidak boleh dilanggar

- Aktivitas di Watch tidak pernah menunggu iPhone, akun, internet, atau izin HealthKit.
- Waktu momen dan waktu sampel sensor selalu terpisah. Jangan menginterpolasi atau memperkirakan detak.
- Jangan menulis label emosi, diagnosis, skor kecemasan, atau jaminan aman, di UI maupun notifikasi.
- Angka tubuh tersembunyi secara default, termasuk dari VoiceOver, dan tidak pernah masuk log atau pratinjau notifikasi. Pengecualian dari Figma: halaman "Kenapa diajak?" dan "Data detak jantung" langsung menampilkannya karena pengguna baru saja membukanya.
- Teduh hanya membaca Apple Health. Tidak ada CloudKit atau iCloud untuk data pengguna.
- Data simulasi (`AsalMomen.simulasi`) tidak dicampur dengan data nyata.
- Ajakan (flow iPhone 6 dan Watch 3) mati sampai pengguna menjawab 6 pertanyaan dan menyalakan notifikasi serta data detak. Aturannya ada di `PenimbangAjakan`: paling banyak sekali sehari, dan bila datanya meragukan, tidak mengajak. PRD R9 masih menandainya riset; jangan dirilis sebelum klinisi dan peninjau privasi setuju.
- Teduh tidak pernah mengirim pesan, menelepon, atau membagikan lokasi sendiri, dan tidak menyatakan sesuatu sudah terkirim. Lokasi dipilih di aplikasi Pesan; Teduh tidak meminta izin lokasi.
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
| Suara | AVFoundation, berkas `Bersama/Suara` hasil sintesis sendiri |
| Menghubungi orang | MessageUI, pemilih kontak ContactsUI, tautan `sms:` dan `tel:` |
| Grafik | Swift Charts; detak berupa titik tanpa garis |
| Uji | Swift Testing; XCTest untuk uji UI |
| Pihak ketiga | Tidak ada |

## Struktur

- `Packages/TeduhCore`: model dan logika tanpa UI. Akses HealthKit dan WatchConnectivity berada di balik protokol, dengan implementasi di target aplikasi.
- `Teduh`, `Teduh Watch App`, `Teduh Watch Widget`: tampilan dan integrasi sistem.
- `Teduh/Komponen`: kartu, tombol, pilihan, rangka layar sesi, bilah tab, dan grafik mingguan.
- `Teduh/Data`: `RuangTeduh` (semua data di iPhone), `LayananAjakan`, `PembacaHealthKit`, `Koneksi`. Di Watch, padanannya `RuangJam`.
- `Teduh/Layar`: satu folder per flow Figma.
- `Bersama`: nama, karakter, suara, dan penghubung, dipakai aplikasi iPhone dan Watch.
- `Teduh/Galeri`: data contoh dan daftar semua layar, hanya di build Debug. Buka satu layar dengan argumen `-layar <nama>`, atau `-layar galeri` untuk daftarnya. Argumen uji lain: `-dataBaru 1` (penyimpanan kosong), `-lewatiSambutan 1`, `-durasiSesi <detik>`, `-kirimAjakan 1`.
- Folder target tersinkron otomatis dengan Xcode. File baru cukup diletakkan di foldernya.

## Perintah

```bash
swift test --package-path Packages/TeduhCore
xcodebuild test -project Teduh.xcodeproj -scheme "Teduh" -destination "platform=iOS Simulator,name=iPhone Air"
xcodebuild test -project Teduh.xcodeproj -scheme "Teduh Watch App" -destination "platform=watchOS Simulator,name=Apple Watch Series 12 (42mm)" -only-testing:"Teduh Watch AppTests" -only-testing:"Teduh Watch AppUITests"
xcrun swift-format lint --recursive .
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
