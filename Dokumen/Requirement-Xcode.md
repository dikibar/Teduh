# Teduh · Requirement untuk membangun di Xcode

**v0.1 · 25 Desember 2026 · Turunan dari PRD v0.1, Konsep, dan Sintesis Riset**

> Susunan kode dan penyimpanan di dokumen ini, termasuk usulan SwiftData, sudah digantikan oleh [Rancangan-Sistem.md](Rancangan-Sistem.md). Syarat Xcode, izin, dan urutan langkahnya masih berlaku.

Dokumen ini menjawab apa saja yang harus ada, dikonfigurasi, dan diputuskan sebelum serta selama Teduh dibangun. Kebutuhan produknya tetap mengacu ke PRD (R1–R10). Butir bertanda **[usulan]** adalah pilihan teknis saya yang masih bisa diganti.

## 1. Yang dibangun

| Masuk MVP (P0) | Setelah MVP (P1) | Hanya riset |
|---|---|---|
| R1–R7 dan R10: dua aktivitas dan penanda di Watch, tinjauan detak dan napas tidur di iPhone, kendali data, sinkronisasi, aksesibilitas | R8: ringkasan tujuh hari | R9: ajakan berbasis sensor, hanya sebagai simulasi berlabel |

Tiga aturan yang memengaruhi semua kode:

1. **Aksi manual tidak pernah menunggu apa pun.** Aktivitas di Watch jalan tanpa iPhone, akun, internet, atau izin HealthKit.
2. **Waktu penanda dan waktu sampel selalu terpisah.** Tidak ada interpolasi.
3. **Tidak ada klaim emosi, diagnosis, atau jaminan aman** di teks, notifikasi, maupun nama variabel yang bisa bocor ke UI.

## 2. Kesiapan saat ini

Hasil pemeriksaan Mac ini pada 25 Desember 2026.

| Kebutuhan | Status | Keterangan |
|---|---|---|
| Xcode dan SDK | ✅ Siap | Xcode 27.0, Swift 6.4, SDK iOS 27 dan watchOS 27. Sudah memenuhi syarat unggah App Store (minimal Xcode 26). |
| Simulator | ✅ Siap | iOS 27.0 dan 18.3, watchOS 27.0 dan 11.2. Tiga pasangan iPhone–Watch sudah ada. |
| Alat Swift | ✅ Siap | `swift-format` dan SourceKit-LSP sudah termasuk di Xcode. |
| Identitas penandatanganan | ✅ Ada 1 | Belum diketahui apakah berasal dari akun gratis atau berbayar. |
| iPhone fisik | ⚠️ Sebagian | iPhone 15 pernah dipasangkan, sekarang tidak terhubung. Developer Mode perlu dicek. |
| Apple Watch fisik | ❓ Belum diketahui | **Wajib** untuk R4, R5, R7, dan Tahap A di PRD. |
| Apple Developer Program | ❓ Belum diketahui | Akun gratis cukup untuk mencoba di perangkat sendiri, tetapi profilnya kedaluwarsa tiap 7 hari. TestFlight dan App Store butuh akun berbayar. |

### Yang bisa dan tidak bisa diuji di Simulator

| Bisa | Harus di perangkat fisik |
|---|---|
| Tampilan, navigasi, alur aktivitas, Dynamic Type, ukuran jam kecil | Antrean `transferUserInfo`. Apple menyatakan Simulator tidak mendukungnya. |
| Penyimpanan lokal, logika penghapusan, logika duplikasi | Getaran dan sesi saat pergelangan turun |
| Tinjauan detak dengan data contoh yang dimasukkan ke HealthKit Simulator | Umur sampel, latensi, dan ketersediaan detak yang sebenarnya |
| Pintasan muka jam (tampilan dan tautan) | Pengiriman latar HealthKit, yang juga tidak didukung Simulator |

## 3. Struktur proyek

**Template:** watchOS → App → *Watch App with New Companion iOS App*.

```text
Teduh.xcodeproj
├── Teduh                  iOS      Hari ini, Detail momen, Tidur, Pengaturan
├── Teduh Watch App        watchOS  Menu, Atur napas, Amati sekitar, Umpan balik
├── Teduh Watch Widget     watchOS  Pintasan muka jam (WidgetKit)
├── TeduhTests / UITests
└── Packages/TeduhCore     Swift package, tanpa UI
    ├── Model              Momen, Aktivitas, Respons, revisi, tanda hapus
    ├── Riwayat            simpan, hapus, batas 30 hari, mode tanpa riwayat
    ├── Sinkronisasi       antrean, konfirmasi, buang duplikat
    ├── Tubuh              protokol pembaca detak dan napas + versi data contoh
    └── Sesi               mesin status latihan
```

Logika diletakkan di `TeduhCore` supaya bisa diuji cepat di Mac tanpa Simulator. HealthKit dan WatchConnectivity berada di balik protokol. Tanpa itu, R7 tidak bisa diuji sama sekali di Simulator.

### Pengaturan dasar **[usulan]**

| Pengaturan | Nilai | Alasan |
|---|---|---|
| Versi minimum | iOS 18, watchOS 11 | Menjangkau jam yang lebih lama. Runtime uji 18.3 dan 11.2 sudah terpasang. |
| Bahasa kode | Swift 6, SwiftUI | Pemeriksaan konkurensi ketat membantu di callback WatchConnectivity. |
| Penyimpanan | SwiftData, tanpa CloudKit | Tersedia di kedua platform. App Review melarang data kesehatan pribadi di iCloud. |
| Grafik | Swift Charts, titik saja | R4 melarang interpolasi, jadi tanpa garis penghubung. |
| Dependensi pihak ketiga | Tidak ada | Mengurangi risiko privasi. |
| Bahasa aplikasi | Indonesia, lewat String Catalog | Semua teks terkumpul di satu tempat untuk ditinjau klinisi. |
| Bundle ID | `<domain>.teduh`, `.watchkitapp`, `.watchkitapp.widget` | Bundle ID Watch dan widget harus berawalan ID aplikasi iOS. |

## 4. Capability, izin, dan Info.plist

| Target | Tambahkan | Untuk |
|---|---|---|
| iOS | Capability **HealthKit** | R4, R5 |
| iOS | `NSHealthShareUsageDescription` | Tanpa ini aplikasi *crash* saat meminta izin |
| iOS | Hapus `healthkit` dari *Required device capabilities* | "Lanjut tanpa data" harus tetap berfungsi |
| Watch | Background Modes → **Mindfulness** | Sesi 60 detik tetap di depan ketika layar mati (batas Apple: 1 jam) |
| Watch | **Supports Running Without iOS App Installation** | R1 |
| Watch dan widget | App Groups, hanya jika widget perlu membaca data | Pintasan statis tidak membutuhkannya |

**Jangan ditambahkan di MVP:**

- `NSHealthUpdateUsageDescription`: Teduh tidak menulis ke Apple Health.
- HealthKit Background Delivery dan izin notifikasi: baru diperlukan untuk R9.
- HealthKit di target Watch: MVP membaca sampel di iPhone saja.
- Izin HRV: dikecualikan PRD.

**Tipe HealthKit yang dibaca:** `heartRate`, diminta saat *Lihat data tubuh* pertama kali; `respiratoryRate` dan `sleepAnalysis`, diminta saat membuka *Tidur*.

## 5. Dari PRD ke implementasi

| ID | Kebutuhan teknis | Bukti lulus |
|---|---|---|
| R1 | Widget `accessoryCircular`, `accessoryCorner`, `accessoryRectangular` membuka menu. Aktivitas dimulai satu ketukan kemudian. | Uji UI: 2 ketukan. Mode pesawat, iPhone mati. |
| R2 | `WKExtendedRuntimeSession`, getaran `WKInterfaceDevice.play`, Reduce Motion. Sesi yang diputus sistem atau tombol Crown ditandai *terputus*. | Uji unit mesin status, uji fisik getaran |
| R3 | Momen disimpan sebelum layar latihan muncul. ID unik, penahan ketukan ganda, Urungkan. | Uji unit |
| R4 | `HKSampleQuery` ±10 menit, dibatasi waktu sekarang, sumber disaring ke Apple Watch | Uji unit dengan data contoh, lalu uji fisik |
| R5 | Irisan sampel napas dengan interval tidur (`asleep*`), tanpa `awake` dan `inBed` | Uji unit: tumpang tindih, terbangun, duplikat, satu sampel |
| R6 | Angka tertutup secara default dan hilang dari VoiceOver. Data lama tidak disimpan setelah izin dicabut. | Uji UI dan VoiceOver |
| R7 | `transferUserInfo` + konfirmasi dari iPhone. Status baru berubah setelah konfirmasi, bukan setelah terkirim. | 20 sesi di perangkat fisik |
| R10 | VoiceOver, teks terbesar, jam 40 mm, tanpa getaran, satu tangan | Daftar periksa per layar |

**Data dan privasi**

- Tanda hapus disimpan sampai perangkat pasangan mengonfirmasi. Peristiwa terlambat dengan ID yang sudah dihapus harus ditolak.
- iPhone bisa menerima data Watch saat terkunci. Perlindungan file perlu mengizinkan penulisan pada kondisi itu, dan ini harus diuji di perangkat. **[usulan]**
- HealthKit terenkripsi saat iPhone terkunci, jadi pembacaan dilakukan ketika layar dibuka.
- Basis data dikecualikan dari cadangan. Log tidak memuat angka tubuh atau isi momen.
- Untuk rilis: kebijakan privasi (wajib bagi aplikasi HealthKit), *privacy manifest*, dan App Privacy.

## 6. Temuan yang perlu diperbaiki di dokumen produk

1. **Getaran bisa mengosongkan data detak.** Dokumentasi Apple menyebut HealthKit berhenti mengumpulkan detak selama mesin getar bekerja. *Atur napas* dengan getaran mungkin menghasilkan lebih sedikit sampel. Ukur di Tahap A.
2. **Riset ajakan butuh persetujuan etik.** App Review 5.1.3 mewajibkan persetujuan peserta dan komite etik independen untuk aplikasi yang melakukan riset kesehatan pada manusia. Tahap D di PRD baru menyebut protokol persetujuan.
3. **Studi layar iPhone bertentangan dengan PRD.** Gambar menampilkan angka langsung dan titik detak tepat di 14.06. PRD meminta angka tertutup, dan contohnya justru tidak punya sampel pada 14.06.
4. **Tiga identitas visual berbeda.** Hijau mint, ungu, dan jingga, dengan logo yang berlainan. Pilih satu sebelum membuat komponen.
5. **"Mulai latihan" di iPhone belum punya requirement.** Tombolnya ada di PRD bagian 5, tetapi tidak ada di R1–R10. Tetapkan cakupannya atau keluarkan dari MVP.

## 7. Tahapan

Setiap langkah selesai hanya bila buktinya ada.

| # | Langkah | Hasil | Selesai bila |
|---|---|---|---|
| 0 | **Keputusan** | Jawaban bagian 8 | Keputusan 1–5 terisi |
| 1 | **Fondasi** | Proyek, 3 target, `TeduhCore`, capability, `CLAUDE.md` | Semua target berhasil dibangun dan terbuka di pasangan Simulator |
| 2 | **Uji teknis (Tahap A)** | Aplikasi ukur kecil: umur sampel, getaran, antrean, layar mati | Hasil dari jam asli tercatat |
| 3 | **Desain** | Satu identitas, token warna dan tipe, semua layar dan kondisi kosong/gagal | Layar Watch lolos di 40 mm dengan teks besar |
| 4 | **Aksi di Watch** (R1–R3) | Menu, dua aktivitas, penanda, pintasan | 2 ketukan, tanpa koneksi, sesi terputus tercatat benar |
| 5 | **Riwayat dan sinkronisasi** (R6, R7) | Simpan, hapus, antrean, *Hari ini* | 20/20 sesi muncul sekali, data terhapus tidak kembali |
| 6 | **Data tubuh** (R4, R5) | *Detail momen* dan *Tidur* | Kosong, izin dicabut, dan terkunci tertangani |
| 7 | **Aksesibilitas dan keselamatan** (R10) | Audit dan teks bantuan yang ditinjau klinisi | Daftar periksa bersih |
| 8 | **Uji kegunaan (Tahap C)** | TestFlight untuk 8 peserta | Dibandingkan dengan target PRD bagian 6 |
| 9 | **Keputusan lanjut** | R8, simulasi R9, atau sederhanakan | Keputusan tertulis |

Langkah 2 tidak menahan langkah 3 dan 4. Hasilnya harus ada sebelum langkah 6, karena menentukan apakah tinjauan sensor layak dilanjutkan.

## 8. Keputusan yang dibutuhkan

| # | Pertanyaan | Default bila belum dijawab |
|---|---|---|
| 1 | Ada Apple Watch fisik? Model dan versi watchOS? | Mulai di Simulator, langkah 2 ditunda |
| 2 | Akun Apple Developer gratis atau berbayar? | Gratis dulu, berbayar sebelum langkah 8 |
| 3 | Versi minimum iOS 18 dan watchOS 11? | Ya |
| 4 | Domain untuk bundle ID? | `com.example` sementara, wajib diganti sebelum TestFlight |
| 5 | Identitas visual yang dipilih? | Ditentukan di langkah 3 |
| 6 | Siapa peninjau klinis dan privasi? | Wajib terisi sebelum langkah 8 |

## 9. Setup Claude Code untuk proyek ini

Disusun mengikuti `claude-automation-recommender` dari plugin `claude-code-setup`. Skill itu hanya memberi rekomendasi, jadi butir di bawah **belum dipasang**.

### Profil

Swift 6 · SwiftUI · HealthKit · WatchConnectivity · WidgetKit. Belum ada kode, sehingga rekomendasi didasarkan pada PRD.

### Plugin dan server MCP

- **`xcode` dari Apple** (prioritas utama). Memberi Claude akses ke build, uji, pratinjau SwiftUI, log, dan dokumentasi Apple. Termasuk skill SwiftUI, VoiceOver, Dynamic Type, dan kontras yang langsung relevan dengan R10. Server MCP-nya sudah termasuk. Xcode harus terbuka dan mungkin meminta izin untuk agen eksternal.
- **`swift-lsp`** (opsional). Navigasi simbol dan diagnostik Swift.

```bash
claude plugin install xcode@claude-plugins-official
```

### Hook

- **Rapikan Swift otomatis.** Setelah Edit/Write pada `*.swift`, jalankan `xcrun swift-format`.
- **Minta konfirmasi untuk berkas sensitif.** Sebelum mengubah `*.entitlements`, `Info.plist`, atau `PrivacyInfo.xcprivacy`, karena perubahan di sana berarti izin baru.

### Subagent

- **`peninjau-klaim-dan-privasi`** (hanya baca). Mencari label emosi, klaim aman, angka tubuh di log, dan kebocoran VoiceOver saat angka disembunyikan.
- **`peninjau-aksesibilitas-watch`** (hanya baca). Memeriksa R10 di setiap layar.

### Skill

- **`wearable-prompt-review`** sudah ada di folder Teduh. Pindahkan ke `.claude/skills/` untuk langkah 9.
- **`uji-perangkat`** (dipanggil manual). Daftar uji fisik dan format pencatatan untuk langkah 2 dan 5.

## Sumber

Apple Developer, dibuka 25 Desember 2026: [enableBackgroundDelivery](https://developer.apple.com/documentation/healthkit/hkhealthstore/enablebackgrounddelivery%28for%3Afrequency%3Awithcompletion%3A%29) · [transferUserInfo](https://developer.apple.com/documentation/watchconnectivity/wcsession/transferuserinfo%28_%3A%29) · [Extended runtime sessions](https://developer.apple.com/documentation/watchkit/using-extended-runtime-sessions) · [Haptic play](https://developer.apple.com/documentation/watchkit/wkinterfacedevice/play%28_%3A%29) · [Privasi HealthKit](https://developer.apple.com/documentation/healthkit/protecting-user-privacy) · [Menyiapkan HealthKit](https://developer.apple.com/documentation/healthkit/setting-up-healthkit) · [Aplikasi Watch independen](https://developer.apple.com/documentation/watchos-apps/creating-independent-watchos-apps) · [Akun developer](https://developer.apple.com/help/account/basics/about-your-developer-account/) · [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) · [Syarat unggah](https://developer.apple.com/news/upcoming-requirements/)
