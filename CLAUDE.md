# Teduh

Aplikasi iPhone dan Apple Watch untuk menandai momen dan memulai jeda singkat. Kebutuhan produk (R1–R10) ada di `Dokumen/PRD.md`, rencana teknis dan urutan langkah di `Dokumen/Requirement-Xcode.md`.

**Status:** Langkah 1 (fondasi) dan rancangan layar Langkah 3 selesai. Tampilan mengikuti Figma pemilik produk, lihat `DESIGN.md`. Layar masih rancangan: belum ada penyimpanan, HealthKit, atau sinkronisasi. Batas 60 detik dan getaran baru ada di latihan iPhone, belum di Watch.

## Aturan yang tidak boleh dilanggar

- Aktivitas di Watch tidak pernah menunggu iPhone, akun, internet, atau izin HealthKit.
- Waktu momen dan waktu sampel sensor selalu terpisah. Jangan menginterpolasi atau memperkirakan detak.
- Jangan menulis label emosi, diagnosis, skor kecemasan, atau jaminan aman, di UI maupun notifikasi.
- Angka tubuh tersembunyi secara default, termasuk dari VoiceOver, dan tidak pernah masuk log.
- Teduh hanya membaca Apple Health. Tidak ada CloudKit atau iCloud untuk data pengguna.
- Data simulasi (`AsalMomen.simulasi`) tidak dicampur dengan data nyata.
- Ajakan berbasis sensor (R9) hanya untuk riset. Jangan menambah izin notifikasi atau background delivery di MVP.

## Tech stack

| Kebutuhan | Pilihan |
|---|---|
| Bahasa dan UI | Swift 6, SwiftUI |
| Versi minimum | iOS 18, watchOS 11 |
| Pintasan muka jam | WidgetKit (statis) |
| Sesi 60 detik | `WKExtendedRuntimeSession`, mode mindfulness |
| Penyimpanan | SwiftData, lokal |
| Sinkronisasi | WatchConnectivity (`transferUserInfo` + konfirmasi sendiri) |
| Data tubuh | HealthKit, dibaca di iPhone saja |
| Grafik | Swift Charts; detak berupa titik tanpa garis |
| Uji | Swift Testing; XCTest untuk uji UI |
| Pihak ketiga | Tidak ada |

SwiftData, WatchConnectivity, dan HealthKit baru dipakai mulai Langkah 4–6.

## Struktur

- `Packages/TeduhCore`: model dan logika tanpa UI. Akses HealthKit dan WatchConnectivity berada di balik protokol, dengan implementasi di target aplikasi.
- `Teduh`, `Teduh Watch App`, `Teduh Watch Widget`: tampilan dan integrasi sistem.
- `Teduh/Komponen`: kartu, tombol, bilah tab, dan grafik mingguan.
- `Bersama`: nama, ikon, dan arahan, dipakai aplikasi iPhone dan Watch.
- `Teduh/Galeri`: data contoh dan daftar semua layar, hanya di build Debug. Buka satu layar dengan argumen `-layar <nama>`, atau `-layar galeri` untuk daftarnya.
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
