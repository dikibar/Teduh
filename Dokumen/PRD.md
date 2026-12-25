# Teduh · Product Requirements Document

**v0.1 · 25 Desember 2026 · iOS dan watchOS · Usulan untuk diuji**

Pemilik keputusan produk belum ditetapkan. Peninjau yang diusulkan meliputi desainer, pengembang iOS/watchOS, peneliti UX, praktisi kesehatan mental, dan penanggung jawab privasi. Versi awal ini merumuskan konsep baru dengan fokus sensor dan aksi cepat.

## 1. Ringkasan

Saat merasakan perubahan tubuh, pengguna bisa langsung memulai latihan singkat dari Apple Watch atau cukup menandai waktunya. iPhone mempertemukan catatan itu dengan sampel detak jantung dari Apple Health dan menampilkan konteks tidur secara terpisah. Hipotesis produk yang paling penting adalah **pengguna dapat mengambil tindakan yang dipilihnya dalam 10 detik, meski data sensor kosong**. AI akan diuji untuk mempelajari kapan pengguna menginginkan ajakan. Aksi manual tetap bisa digunakan tanpa model.

> **Keputusan MVP** · Bangun alur manual dan tinjauan sensor. Uji ajakan otomatis dengan simulasi yang diberi label. Jangan merilis notifikasi berbasis sensor sebelum kelayakan dan dampaknya diuji.

## 2. Masalah dan dasar keputusan

Orang yang merasakan perubahan tubuh mungkin perlu bertindak sebelum sempat membuka ponsel atau memahami grafik. Pengukuran jam bisa jarang, dan angka yang sama bisa terasa menenangkan bagi seseorang tetapi mengganggu orang lain. Bila akses ke latihan menunggu data atau izin, produk berisiko gagal tepat saat diperlukan.

| Dasar dalam [sintesis riset](Sintesis-Riset.md) | Konsekuensi di PRD |
|---|---|
| S1–S2 · Selang sampel berubah dan konteks pengukuran napas terbatas | R1, R4, R5. Pisahkan waktu aksi dari waktu pengukuran. |
| U1–U4 dan S3–S5 · Respons terhadap angka beragam, interpretasi sensor tidak pasti | R6, R8, R9. Sembunyikan angka secara default dan batasi peran AI. |
| U5 dan S6 · Hambatan akses, bukti latihan beragam | R1–R3. Berikan dua pilihan lokal dan cara berhenti. |

**Asumsi berisiko tertinggi.** Pengguna ingin menyandingkan pengalaman dengan data sensor. Nilai tambah ini harus dibuktikan terhadap riwayat aktivitas sederhana. Belum ada wawancara atau data penggunaan Teduh.

## 3. Pengguna dan kebutuhan

**Sasaran awal yang diusulkan** adalah pengguna dewasa berbahasa Indonesia dengan Apple Watch dan iPhone berpasangan, yang kadang merasa cemas atau kewalahan. Tidak perlu memasukkan diagnosis. Dua profil berikut merupakan hipotesis perilaku yang dapat muncul pada orang yang sama.

- **Saat butuh ruang di tempat ramai.** Pengguna ingin tindakan senyap yang bisa dimulai tanpa mengetik, membaca angka, atau membuka HP.
- **Saat ingin memahami kejadian.** Pengguna ingin tahu kapan ia mengambil jeda, aktivitas yang dilakukannya, dan data mana yang benar-benar direkam jam. Ia bisa memilih melihat catatan saja.

Pemantauan ditujukan kepada pemilik perangkat. Akses pihak lain, pemantauan keluarga, dan portal klinisi berada di luar lingkup.

## 4. Strategi dan batas keberhasilan

Apple sudah menawarkan [latihan napas di Watch](https://support.apple.com/en-euro/guide/watch/apd371dfe3d7/watchos). Aplikasi seperti [StressWatch](https://apps.apple.com/us/app/stresswatch-ai-stress-monitor/id6444737095) menawarkan interpretasi metrik. Alasan menguji Teduh adalah kemungkinan bahwa **penanda waktu pribadi** lebih berguna daripada grafik harian tanpa konteks. Pengguna bisa mencatat momen tanpa perlu membenarkan perasaannya lewat angka.

Keputusan investasi setelah prototipe ialah melanjutkan integrasi sensor, menyederhanakan menjadi aktivitas lokal, atau menghentikan konsep jika akses dan tinjauan tidak memberi nilai lebih. Belum ada dasar untuk proyeksi pasar, harga, atau target penjualan.

## 5. Pengalaman inti

### Sebelum dibutuhkan

Di iPhone, pengguna mencoba kedua aktivitas. Teduh menjelaskan data apa yang dapat dibaca. Pengguna boleh memilih **Lanjut tanpa data**. Akses detak, akses napas dan tidur, lalu partisipasi eksperimen ditawarkan terpisah ketika relevan. Layar utama Watch bisa dibuka dari ikon aplikasi atau pintasan pada muka jam yang mendukungnya.

### Saat terasa sesuatu

1. Dari muka jam, ketuk pintasan Teduh. Menu utama langsung menampilkan **Atur napas** dan **Amati sekitar**. **Tandai momen** menyimpan waktu tanpa menjalankan latihan. Tidak ada skor, hitung mundur wajib, atau pertanyaan yang menghalangi tindakan.
2. **Atur napas** menampilkan panduan visual dan getaran opsional selama 60 detik. Teks awal berbunyi “Ikuti senyamannya saja.” Tidak perlu menahan napas atau mencapai target tertentu. **Ganti** dan **Selesai** dapat diakses sepanjang sesi.
3. **Amati sekitar** menampilkan satu arahan setiap kali, misalnya “Pilih satu benda di dekatmu”, kemudian “Perhatikan warna atau bentuknya”. Pengguna bisa memilih alternatif sentuhan, melewati langkah, atau berhenti. Tidak ada suara otomatis.
4. Setelah sesi, tawarkan **Membantu**, **Kurang cocok**, atau **Lewati**. Aksi dan waktu tersimpan walau umpan balik dilewati jika riwayat aktif. Pilihan **Tanpa riwayat** membuang data sesi setelah selesai.

### Saat membuka iPhone

**Hari ini** menampilkan waktu sinkronisasi terakhir, daftar momen, dan tombol mulai latihan. **Detail momen** memisahkan tiga hal, yaitu catatan pengguna, aktivitas yang dijalankan, dan pengukuran Apple Watch. Angka baru tampil setelah **Lihat data tubuh**. **Tidur** menampilkan laju napas saat tidur bila data memenuhi syarat. **Pengaturan** memuat kendali izin, tampilan angka, riwayat, dan hapus data.

**Contoh simulasi.** Pengguna menandai pukul 14.06. Jam mencatat detak pada 14.01 dan 14.12. Tinjauan memperlihatkan dua titik serta penanda pada 14.06. Jika penanda dipilih, tulis “Tidak ada sampel tepat pada waktu ini.” Tidak ada perkiraan detak pada 14.06 atau klaim bahwa latihan menurunkannya.

### Ajakan proaktif dalam eksperimen

Ketika ada kandidat yang memenuhi syarat, tampilkan “Mau jeda sebentar?” dengan **Mulai** untuk membuka dua aksi dan **Lewati** untuk menutupnya. Penjelasan opsional berbunyi “Ada perubahan dari pola detak yang biasa tercatat saat kamu diam. Kamu yang menentukan apakah perlu jeda.” Tanpa interaksi, ajakan kedaluwarsa dan tidak dikirim ulang. Hanya gunakan penjelasan ini jika alasan tersebut benar. Di prototipe tampilkan **Simulasi** secara persisten.

## 6. Ukuran keberhasilan

Semua angka adalah **target uji yang diusulkan**. Nilai awal belum diukur. Mulai dengan 8 orang dalam simulasi kondisi tenang. Gunakan satu percobaan utama per orang. Catat gagal dan batal di penyebut. Bila jumlah peserta berubah, laporkan hitungan aktual dan tetapkan kembali kriteria sebelum tes.

| Ukuran | Cara menghitung | Sasaran dan tindak lanjut |
|---|---|---|
| **Akses cepat** | Dari aba-aba saat muka jam siap dengan pintasan terpasang hingga arahan pertama yang benar tampil, tanpa bantuan fasilitator | ≥7 dari 8 berhasil dalam ≤10 detik dan ≤2 ketukan. Jika gagal, sederhanakan pintasan sebelum mengembangkan AI. |
| **Kendali** | Peserta yang bisa mengganti aktivitas lalu menghentikan sesi sendiri | 8 dari 8. Setiap kegagalan berhenti perlu perbaikan dan tes ulang. |
| **Pemahaman sensor** | Peserta yang membedakan waktu penanda dan waktu sampel serta mengenali napas tidur | ≥7 dari 8. Jika ada yang menganggap tampilan sebagai diagnosis atau jaminan aman, hentikan uji fitur terkait. |
| **Manfaat tinjauan** | Bandingkan riwayat dengan dan tanpa sensor. Tukar urutan untuk separuh peserta. Minta alasan konkret. | ≥5 dari 8 menjelaskan manfaat tambahan yang sesuai data. Jika kurang, sederhanakan tinjauan dan uji ulang. |
| **Keandalan** | 20 sesi uji offline, termasuk aplikasi ditutup dan sinkronisasi berulang. Hitung ID unik sesudah koneksi pulih dan transfer selesai. | 20/20 dapat dimulai. Semua sesi yang disimpan muncul sekali, tanpa data yang sudah dihapus. |
| **Kenyamanan** | Catat rasa terganggu, dorongan mengecek ulang, dan permintaan berhenti per kondisi | Hentikan sesi bila peserta meminta atau tampak tidak nyaman. Tinjau setiap sinyal dampak buruk sebelum melanjutkan. |

Jangan memakai penurunan detak, jumlah episode yang “terdeteksi”, atau waktu menatap layar sebagai indikator keberhasilan. Delapan partisipan membantu menemukan masalah kegunaan, tanpa membuktikan efektivitas klinis.

## 7. Persyaratan dan kriteria penerimaan

**P0** wajib untuk uji inti. **P1** adalah perluasan yang diuji terpisah. **Riset** hanya boleh muncul dalam simulasi atau studi yang disetujui. Prioritas ini adalah usulan.

| ID | Kebutuhan pengguna | Lulus jika |
|---|---|---|
| R1 · P0 | Saya dapat bertindak dari Watch | [Pintasan Watch](https://developer.apple.com/documentation/widgetkit/widgets-and-complications-collection) membuka menu lokal. Satu ketukan tambahan memulai aktivitas. Tanpa iPhone, akun, internet, atau izin HealthKit, kedua aktivitas tetap berfungsi. |
| R2 · P0 | Saya ingin menentukan cara dan durasi | Getaran dapat dimatikan. Teks tetap terbaca saat gerak dikurangi. Ganti menghentikan panduan lama. Selesai segera menghentikan semua getaran Teduh. Sesi yang terputus tidak ditandai selesai. |
| R3 · P0 | Saya dapat menandai tanpa menjawab | Menandai menyimpan waktu kejadian dan menyediakan Urungkan. Memulai aktivitas juga mencatat waktu. Ketukan ganda tidak membuat duplikat. Jika riwayat mati, penanda meminta persetujuan sekali untuk menyimpan momen itu saja. |
| R4 · P0 | Saya dapat meninjau detak di iPhone | Baca sampel Apple Watch dari HealthKit dalam jendela 10 menit sebelum sampai 10 menit sesudah penanda, dibatasi waktu saat ini. Tampilkan titik, satuan bpm, sumber dan waktu ukur. Tidak ada interpolasi. Bila kosong, tampilkan “Belum ada data pada rentang ini.” |
| R5 · P0 | Saya dapat melihat laju napas pada konteks yang benar | Baca respiratoryRate dan sleepAnalysis atas izin pengguna. Pilih sampel Watch dalam interval tidur teridentifikasi, kecualikan waktu terjaga, dan hilangkan duplikasi. Tampilkan tanggal tidur terakhir, rentang kali/menit dan jumlah sampel. Satu sampel tampil sendiri. Tanpa konteks yang dapat diverifikasi, sembunyikan ringkasan. |
| R6 · P0 | Saya mengendalikan data pribadi | Angka tersembunyi saat pertama dibuka. Sembunyikan angka juga menghapusnya dari bacaan VoiceOver. Cabut akses lalu buka kembali dan pastikan angka lama hilang. Hapus riwayat membersihkan kedua perangkat setelah sinkron tanpa mengubah Apple Health. |
| R7 · P0 | Saya tahu apakah catatan sudah terkirim | Watch menyimpan antrean sampai iPhone mengakui penerimaan. Status “Menunggu iPhone” berubah setelah konfirmasi. Transfer berulang dengan ID identik tidak menggandakan entri. |
| R8 · P1 | Saya ingin memahami tindakan saya | Ringkasan tujuh hari menampilkan hitungan per aktivitas dan respons eksplisit, misalnya “2 dari 3 tanggapan untuk Amati sekitar ditandai membantu”. Respons kosong dikecualikan. Tampilkan jumlah yang dilewati terpisah. |
| R9 · Riset | Saya dapat menolak ajakan | Fitur mati secara default. Pengguna bisa melewati, menjeda atau menonaktifkannya. Penonaktifan membatalkan ajakan tertunda. Tidak ada notifikasi jika data basi, gerakan tidak jelas, atau aturan privasi tidak terpenuhi. |
| R10 · P0 | Saya bisa bernavigasi dengan kemampuan berbeda | Uji VoiceOver, teks besar, Reduce Motion, jam kecil, getaran mati, dan kontrol satu tangan. Label tidak terpotong, alasan tidak disampaikan lewat warna saja, dan tombol berhenti selalu terjangkau. |

### Data dan sinkronisasi

- **HealthKit** menjadi sumber sampel. iPhone membaca sesuai kebutuhan saat layar dibuka atau disegarkan. Simpan waktu sampel terpisah dari waktu sinkronisasi catatan. Query kosong bisa berarti akses tidak tersedia atau memang tidak ada sampel. [Apple membatasi informasi tentang izin baca](https://developer.apple.com/documentation/healthkit/hkauthorizationstatus). Jangan simpulkan bahwa izin ditolak. Jika terjadi kesalahan teknis, sediakan **Coba lagi**.
- **WatchConnectivity** menangani peristiwa Teduh. Gunakan [transferUserInfo untuk antrean dan updateApplicationContext untuk pengaturan terbaru](https://developer.apple.com/documentation/watchconnectivity/transferring-data-with-watch-connectivity). Pesan langsung boleh mempercepat pembaruan jika perangkat terjangkau. Penyimpanan lokal mendahului transfer. Gunakan ID unik, revisi dan penanda penghapusan. Peristiwa yang datang terlambat tidak boleh memulihkan data yang dihapus.
- **Catatan minimum** terdiri atas ID, waktu UTC dan zona saat kejadian, asal manual atau simulasi, aktivitas, status, durasi, respons opsional dan revisi. Pisahkan data simulasi dari data nyata. Hindari mengirim sampel mentah melalui antrean atau log analitik. Bila jam berganti zona, urutkan dengan waktu UTC dan tampilkan zona asal.
- **Penyimpanan yang diusulkan** menggunakan perlindungan data perangkat. Riwayat bergulir 30 hari, dapat dihapus lebih awal. Simpan status penghapusan sampai diterima perangkat pasangan atau hingga pasangan direset. Status penghapusan tertunda harus terlihat. Singkirkan data sensitif dari pencadangan awan aplikasi, tangkapan pratinjau, dan notifikasi. Nonaktifkan pelatihan serta bersihkan model lokal ketika persetujuan dicabut.

### Eksperimen AI untuk memilih waktu ajakan

**Pertanyaan model** ialah “Apakah pengguna menginginkan ajakan pada momen seperti ini?” Pertanyaan tersebut bisa dinilai dengan jawaban pengguna. Model tidak menentukan apakah ia sedang cemas.

1. **Uji kelayakan tanpa notifikasi.** Dengan izin studi terpisah, catat waktu sampel dan waktu penerimaan pada perangkat nyata. Hitung berapa banyak momen bertanda yang memiliki sampel sesuai konteks dalam dua menit sebelumnya dan sudah diterima saat itu. Sampel setelah peristiwa hanya untuk tinjauan. Ukur juga latensi median, persentil ke-90 dan penggunaan baterai dibandingkan hari tanpa pengamatan.
2. **Buat aturan pembanding.** Contoh parameter simulasi awal adalah minimal 30 sampel diam pada ≥7 hari berbeda dalam 14 hari sebelumnya. Gunakan persentil ke-90 pribadi untuk menyusun kandidat perubahan detak saat diam. Bila riwayat tipis, [konteks gerak](https://developer.apple.com/documentation/healthkit/hkmetadatakeyheartratemotioncontext) hilang, pengguna aktif, sedang tidur, sesi berlangsung, atau sampel berumur lebih dari dua menit, lewati kandidat. Ini parameter eksperimen, tanpa arti klinis.
3. **Uji tanpa mengganggu.** Dalam sesi peninjauan sukarela, campurkan kandidat dan contoh waktu diam biasa. Tanyakan “Saat itu, apakah kamu ingin ditawari jeda?” Gunakan **Ya** dan **Tidak** sebagai label. Abaikan **Tidak ingat**, respons kosong, dan notifikasi yang dibiarkan. Tandai bahwa ingatan retrospektif dapat bias. Pisahkan respons terhadap waktu dari penilaian manfaat latihan.
4. **Bandingkan** aturan tetap dengan regresi logistik berregularisasi yang dijalankan lokal. Fitur hanya memakai data yang tersedia sebelum keputusan, seperti selisih detak terhadap median pribadi, waktu lokal, dan jarak sejak ajakan terakhir. Tanpa cukup contoh dua kelas, gunakan mode manual. Dilarang menggunakan data tidur mendatang atau respons sesi berjalan.
5. **Evaluasi** pada periode akhir yang dipisah secara kronologis per pengguna. Bandingkan jumlah ajakan yang diinginkan dibagi ajakan berlabel, proporsi waktu yang diinginkan namun terlewat pada sampel evaluasi, dan ajakan tidak diinginkan per hari. Samakan batas ajakan kedua pendekatan. Laporkan cakupan label, hasil per orang, dan ketidakpastian. Hasil simulasi hanya menguji logika.
6. **Syarat lanjut yang diusulkan.** Bila kurang dari separuh momen bertanda punya sampel tepat waktu, hentikan jalur proaktif berbasis detak latar. Lanjut ke uji terbatas hanya jika model mengurangi ajakan tidak diinginkan tanpa mengurangi cakupan dibanding aturan, data memadai, dan peninjauan keselamatan selesai. Uji awal maksimal satu ajakan per hari pada jam yang dipilih. Matikan jika ajakan memperkuat kekhawatiran. Jika aturan sederhana setara, pertahankan aturan atau mode manual.

Kendala utama adalah [batas pengiriman HealthKit di latar](https://developer.apple.com/documentation/healthkit/hkhealthstore/enablebackgrounddelivery%28for%3Afrequency%3Awithcompletion%3A%29). Nilai eksperimen tetap ada bila hasilnya menunjukkan bahwa sistem perlu menahan diri. Jangan menggunakan sesi olahraga fiktif untuk meningkatkan frekuensi pengukuran.

## 8. Batas produk

- Tidak ada diagnosis, skor kecemasan, prediksi serangan panik, pengukuran napas terjaga secara kontinu, ataupun jaminan pemantauan darurat.
- HRV [SDNN](https://developer.apple.com/documentation/healthkit/hkquantitytypeidentifier/heartratevariabilitysdnn) hanya kandidat riset lanjutan. Tambahkan jika ada manfaat terukur di luar detak dan konteks gerak. Jangan meminta izin ini dalam MVP.
- Chatbot terapi, pemberian saran obat, berbagi otomatis ke orang lain, audio streaming, akun wajib, dan sinkronisasi server berada di luar cakupan. Notifikasi medis bawaan Apple tidak diubah atau ditafsirkan ulang.

## 9. Risiko dan rencana uji

**Keselamatan.** Layar bantuan dapat dibuka tanpa menuntaskan latihan. Usulan teks untuk ditinjau klinisi berbunyi “Teduh tidak dapat menilai keadaan darurat. Jika kamu mengalami nyeri dada mendadak yang menetap atau sangat sulit bernapas, segera cari bantuan medis darurat setempat.” Jangan menempatkan latihan sebagai prasyarat bantuan. Rujukan gejala berasal dari [NHS tentang nyeri dada](https://www.nhs.uk/symptoms/chest-pain/) dan [kesulitan bernapas](https://www.nhs.uk/symptoms/shortness-of-breath/). Lokalisasi layanan perlu diverifikasi sebelum peluncuran.

**Privasi.** [UU No. 27 Tahun 2022 Pasal 4](https://jdih.kemenkeu.go.id/api/download/46c17b53-4a45-411c-9b76-c6799e5769fc/UU_Nomor_27_Tahun_2022%20Perlindungan%20Data%20Pribadi.pdf#page=5) menggolongkan informasi kesehatan sebagai data pribadi spesifik. Periksa dasar pemrosesan, pemberitahuan privasi, penarikan persetujuan, penghapusan, dan kebutuhan penilaian dampak dengan penanggung jawab privasi. Tinjau [App Review Guidelines bagian 1.4 dan 5.1.3](https://developer.apple.com/app-store/review/guidelines/). Hindari pelacak iklan dan penyimpanan data kesehatan pribadi aplikasi di iCloud. Klasifikasi produk dan kepatuhan belum dinilai secara formal.

**Urutan kerja yang diusulkan** bergantung pada tersedianya pasangan perangkat fisik, izin pengembangan, peserta sukarela dan peninjau yang relevan. Durasi proyek belum disepakati.

| Tahap | Penanggung jawab yang diusulkan | Bukti sebelum lanjut |
|---|---|---|
| A · Uji teknis | Pengembang iOS dan watchOS | Catat ketersediaan detak dan napas tidur, latensi, efek layar mati, izin terbatas, jam tidak dikenakan, dan antrean terputus. Pisahkan data demo dari hasil perangkat. |
| B · Aksi dan riwayat | Desainer dan pengembang | Dua aktivitas berjalan lokal, penanda tersimpan, penghapusan konsisten dan aksesibilitas diuji. |
| C · Uji kegunaan | Peneliti UX dan peninjau klinis | Jalankan skenario dalam [panduan riset](Sintesis-Riset.md). Tinjau salah tafsir dan kebutuhan data sebelum memutuskan fitur berikutnya. |
| D · AI dalam studi terpisah | Peneliti ML dan penanggung jawab privasi | Dokumentasi sumber data, protokol persetujuan, perbandingan aturan dengan model dan keputusan lanjut atau berhenti. |

## 10. Keputusan yang masih terbuka

1. **Nilai sensor** · Apakah peserta dapat menjelaskan apa yang mereka pelajari dari data tanpa menarik kesimpulan keliru? Jika tidak, ubah prioritas ke riwayat tindakan.
2. **Ketepatan waktu** · Berapa proporsi momen dengan sampel yang sudah diterima tepat waktu pada setiap kombinasi perangkat? Putuskan dukungan versi OS setelah pengujian.
3. **Penerimaan ajakan** · Dalam konteks apa pengguna benar-benar menginginkannya? Bila opsi manual lebih disukai, biarkan ajakan mati.
4. **Peluncuran** · Siapa penanggung jawab klinis dan privasi, berapa kapasitas tim, dan wilayah mana yang akan dilayani? Tunda klaim publik hingga jawaban tersebut jelas.

**Penilaian draf.** Bagian paling siap diuji ialah alur manual dan kondisi gagal. Bagian dengan bukti terlemah ialah manfaat ajakan personal. Keputusan pertama yang disarankan adalah menguji akses dua ketukan dan mengukur umur sampel di perangkat nyata sebelum melatih model.
