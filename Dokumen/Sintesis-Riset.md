# Teduh · Sintesis riset

**25 Desember 2026 · Riset sekunder · 0 wawancara pengguna Teduh**

## Keputusan yang didukung bukti

**Mulai dari momen yang dirasakan pengguna.** Seseorang bisa merasakan jantung berdebar ketika jam belum mencatat sampel baru. Di sisi lain, angka yang baru masuk belum menjelaskan mengapa jantung berdebar. Beberapa pemakai merasa terbantu saat melihat angka, sementara yang lain justru mengeceknya berulang kali. Teduh perlu menyediakan tindakan langsung di pergelangan, lalu memberi pemilik jam pilihan untuk melihat kembali pengukuran di iPhone. Uji AI pada pertanyaan yang dapat dijawab pengguna sendiri, yaitu apakah sebuah ajakan datang pada waktu yang mereka inginkan.

## 1. Pertanyaan dan metode

Kapan perubahan sinyal tubuh berguna untuk menawarkan bantuan, dan kapan menampilkan sinyal itu justru mengganggu? Sasaran awal yang diasumsikan ialah orang dewasa berbahasa Indonesia yang menggunakan iPhone dan Apple Watch. Produk masih berupa konsep.

- **Hipotesis awal dari brief.** H1, sensor dapat memberi tahu kapan seseorang membutuhkan bantuan. H2, pemantauan memudahkan orang memahami pengalamannya. H3, tindakan singkat di Watch berguna saat sulit berkonsentrasi.
- **Cara memilih bukti.** Penelusuran terarah hingga tanggal dokumen mencakup dokumentasi Apple, PubMed dan jurnal ilmiah, Kemenkes, WHO, App Store, serta utas publik tentang pemantauan detak dan kecemasan. Studi dipilih karena membahas validitas sinyal, efek pemantauan atau alternatif tindakan. Kutipan dipilih untuk menguji pandangan yang berlawanan. Tidak dilakukan tinjauan sistematis baru.
- **Satuan analisis.** Lima potongan pengalaman publik dari empat utas dan satu halaman ulasan. Satu potongan per sumber. Identitas unik, diagnosis, negara, serta keterwakilan penulis tidak diverifikasi. Hitungan di bawah menunjukkan jejak bukti yang dipilih, bukan frekuensi masalah di pasar. Sampel klinis, ulasan, dan spesifikasi teknis dihitung terpisah.

## 2. Apa yang benar-benar diceritakan orang

| Kode dan sumber | Potongan asli | Observasi dan kaitan dengan hipotesis |
|---|---|---|
| [U1 · r/Anxiety](https://www.reddit.com/r/Anxiety/comments/1kyosqr/) | “a cycle of check, panic, repeat” | Penulis menggambarkan siklus pengecekan berulang. Menantang H2. |
| [U2 · r/Anxiety](https://www.reddit.com/r/Anxiety/comments/1lccbya/) | “I no longer feel monitored all the time” | Setelah melepas jam, penulis merasa tekanan untuk mencapai angka tertentu berkurang. Menantang H2. |
| [U3 · r/AppleWatchFitness](https://www.reddit.com/r/AppleWatchFitness/comments/1jyalty/thinking_of_getting_an_apple_watch_just_for/) | “my apple watch has helped me to stop worrying” | Komentator membandingkan sensasi dengan hasil ukur dan merasa terbantu. Mendukung H2 untuk sebagian orang. |
| [U4 · r/AppleWatch](https://www.reddit.com/r/AppleWatch/comments/1pk5y3m/) | “it keeps telling me I’m anxious when I’m not” | Seorang komentator merasa label aplikasi tidak sesuai dengan pengalamannya. Menantang H1. Kinerja aplikasi tersebut tidak diverifikasi. |
| [U5 · ulasan DARE, Trouble logging in](https://apps.apple.com/us/app/dare-anxiety-panic-relief/id1034311206?platform=iphone&see-all=reviews) | “Frustrating when i needed it most I can’t get in” | Setelah lama tidak membuka aplikasi, pengulas kesulitan masuk ketika perlu bantuan. Mendukung pentingnya akses, belum membuktikan keunggulan Watch. |

U1 dan U2 merupakan unggahan spontan. U3 dan U4 merupakan tanggapan dalam diskusi. U5 merupakan ulasan sukarela. Tidak ada yang diwawancarai oleh tim. Keluhan tersebut berfungsi sebagai petunjuk untuk merancang pengujian.

## 3. Kapan sensor bisa dipercaya

| Bukti terverifikasi | Arti bagi produk | Batas kesimpulan |
|---|---|---|
| **S1** · [Apple tentang detak jantung](https://support.apple.com/id-id/120277) menjelaskan bahwa selang sampel latar bergantung pada aktivitas. [HealthKit untuk watchOS](https://developer.apple.com/documentation/healthkit/hkhealthstore/enablebackgrounddelivery%28for%3Afrequency%3Awithcompletion%3A%29) membatasi pembaruan latar. Sampel detak biasa tidak ada dalam daftar pengecualian segera. | Waktu diukur, waktu diterima, dan waktu ditampilkan berbeda. Tampilkan waktu sampel dan uji jeda pada perangkat asli. | Aplikasi tidak dapat menjamin prompt seketika sepanjang hari. Kejadian detak tinggi bawaan Apple punya arti tersendiri. Jangan mengalihfungsikannya menjadi tanda panik. |
| **S2** · [Apple tentang tidur](https://support.apple.com/id-id/guide/watch/crpxel1lvun9/watchos) mendokumentasikan laju napas selama tidur. [HealthKit](https://developer.apple.com/documentation/healthkit/hkquantitytypeidentifier/respiratoryrate) menyediakan sampel diskret. | Pisahkan ringkasan tidur dari panduan ritme ketika terjaga. Pastikan asal dan konteks sampel sebelum memberi label tidur. | Dokumentasi ini tidak menjamin aliran napas langsung saat cemas. Mengikuti animasi juga tidak membuktikan pola napas aktual. |
| **S3** · [Tinjauan sistematis 26 studi](https://www.nature.com/articles/s43856-025-01234-6) melaporkan variasi sensor, dataset, metode dan hasil. Banyak analisis bersifat retrospektif. [Tinjauan lain atas 21 studi](https://pubmed.ncbi.nlm.nih.gov/37938883/) menyoroti batas kesiapan klinis. | Uji model pada keputusan menerima ajakan. Pisahkan data masa depan dari data latih. | Kedua tinjauan mungkin tumpang tindih. Akurasi penelitian tidak dapat dipindahkan ke Teduh atau disamakan dengan prediksi serangan panik. |
| **S4** · [Studi retrospektif pada pasien fibrilasi atrium](https://pubmed.ncbi.nlm.nih.gov/39011944/) mencakup 172 orang, termasuk 83 pengguna wearable. Kelompok pengguna lebih sering melaporkan perhatian berlebih pada gejala. | Pantau rasa terganggu dan keinginan mengecek ulang, selain kecepatan akses. | Populasi berbeda, usia rata-rata 72,6 tahun. Hubungan observasional ini tidak membuktikan sebab akibat. |
| **S5** · [Kemenkes tentang berdebar](https://keslan.kemkes.go.id/view_artikel/2979/berdebar-kapan-harus-periksa) menjelaskan beberapa kemungkinan penyebab, termasuk aktivitas dan kondisi kesehatan. | Jangan memberi kepastian “kamu aman” atau menyimpulkan penyebab dari detak. | Sensor konsumen tidak menggantikan penilaian tenaga kesehatan. |
| **S6** · [Meta-analisis latihan napas](https://pubmed.ncbi.nlm.nih.gov/36624160/) menemukan efek rata-rata kecil hingga sedang pada kecemasan yang dilaporkan sendiri dalam 20 studi. [Uji acak 400 peserta](https://pubmed.ncbi.nlm.nih.gov/38092805/) tidak menemukan keunggulan ritme yang diteliti atas kontrol aktif. | Tawarkan ritme opsional dan pilihan mengamati sekitar, terinspirasi [panduan WHO tentang grounding](https://cdn.who.int/media/docs/default-source/thailand/doing-what-matters-in-times-of-stress-eng.pdf#page=124). | Tidak ada bukti di sini yang menguji latihan Teduh 60 detik pada serangan panik. Jangan menjanjikan penurunan gejala. |

## 4. Prioritas masalah dan peluang

Urutan mempertimbangkan besarnya konsekuensi, kekuatan bukti, dan seberapa langsung desain dapat mengurangi hambatan. Rumusan kebutuhan adalah interpretasi tim.

| Prioritas dan permukaan | Sinyal dan keyakinan | Kebutuhan yang diduga | Keputusan untuk diuji |
|---|---|---|---|
| **1 · Salah membaca keadaan** di notifikasi Watch. Dampak sangat tinggi. | 1/5 potongan, U4. S1, S3, S5 kuat untuk batas inferensi. Frekuensi lokal belum diketahui. | Saya ingin menentukan sendiri apakah perubahan tubuh ini perlu ditanggapi. | Hindari label emosi. Uji ajakan netral secara simulasi, dengan tombol lewati dan kendali mematikan. |
| **2 · Dukungan tidak bisa dibuka** ketika dibutuhkan. Dampak tinggi. | 1/5, U5. Bukti pengalaman tipis, batas koneksi terdokumentasi oleh [Apple](https://developer.apple.com/documentation/watchconnectivity/transferring-data-with-watch-connectivity). | Saya ingin langsung melakukan sesuatu sekalipun ponsel tertinggal. | Simpan dua aktivitas di Watch. Tes tanpa koneksi, login, dan akses data kesehatan. |
| **3 · Angka mengundang pemeriksaan berulang** di Watch atau iPhone. Dampak tinggi. | 2/5, U1–U2. U3 memberi bukti berlawanan dan S4 bersifat tidak langsung. Keyakinan sedang pada adanya perbedaan preferensi. | Saya ingin menentukan kapan siap melihat data tubuh. | Mulai dengan angka tertutup. Uji apakah pilihan melihat dan menyembunyikannya mudah ditemukan. |
| **4 · Kurang konteks setelah momen berlalu** di iPhone. Dampak sedang. | 1/5, U3 mendukung manfaat melihat angka. Belum ada bukti langsung untuk tinjauan tertunda. | Saya ingin mengingat apa yang saya rasakan dan apa yang saya lakukan saat itu. | Uji riwayat dengan dan tanpa titik detak. Tanyakan maknanya sebelum memberi penjelasan. |

## 5. Alternatif yang sudah tersedia

| Alternatif | Hal yang sudah ditawarkan | Pertanyaan pembeda untuk Teduh |
|---|---|---|
| [Apple Mindfulness](https://support.apple.com/en-euro/guide/watch/apd371dfe3d7/watchos) | Sesi Breathe dan Reflect langsung di Watch. | Apakah menandai waktu lalu memilih aksi lebih berguna daripada membuka Breathe langsung? |
| [StressWatch](https://apps.apple.com/us/app/stresswatch-ai-stress-monitor/id6444737095) | Menurut deskripsi pengembang, aplikasi memakai HRV dan detak istirahat serta memberi pengingat. | Apakah pengguna lebih nyaman menerima tawaran yang bisa ditolak tanpa melihat skor? |
| [DARE](https://apps.apple.com/us/app/dare-panic-anxiety-relief/id1034311206) | Sumber bantuan untuk kecemasan dan panik, termasuk konten SOS. | Apakah dua pilihan yang langsung tersedia cukup saat orang sedang sulit fokus? |

Perbandingan menggunakan dokumentasi dan halaman produk publik. Belum ada pengujian langsung antarproduk. Pembeda yang diusulkan adalah **menyandingkan momen yang ditandai sendiri dengan sampel yang memang tersedia**, sambil mempertahankan pilihan untuk tidak melihat angka.

## 6. Riset berikutnya dan keputusan yang bisa berubah

**Minggu pertama.** Rekrut secara sukarela 6–8 pengguna dewasa berbahasa Indonesia. Sertakan orang yang rutin melihat detak dan yang pernah menyembunyikannya. Mulai dari pengalaman nyata yang bersedia mereka ceritakan. Jangan sengaja memicu kecemasan. Gunakan data fiktif berlabel untuk tugas simulasi. Peserta boleh melewati pertanyaan, berhenti, dan meminta penghapusan catatan.

1. “Terakhir kali kamu ingin berhenti sejenak, apa yang pertama kamu lakukan? Apa yang membuatnya mudah atau sulit?”
2. “Ceritakan saat angka di jam membantu atau justru mengganggu. Apa yang kamu lakukan setelah melihatnya?”
3. “Bayangkan kamu sedang duduk setelah naik tangga. Jam menampilkan ‘Mau jeda sebentar?’ Menurutmu, kenapa ini muncul?”
4. “Ponsel ada di ruangan lain. Tunjukkan cara memulai aktivitas tanpa fokus pada napas, lalu hentikan.”
5. “Sekarang lihat catatan pukul 14.06. Apa yang diukur saat itu? Apa yang tidak bisa kamu simpulkan?”

**Putaran berikutnya.** Bandingkan alur manual dengan ajakan simulasi dalam urutan bergantian. Bandingkan juga riwayat aktivitas saja dengan riwayat bersensor. Catat tindakan pertama, salah tap, durasi, ucapan spontan, salah tafsir, serta kasus yang membantah hipotesis. Laporkan jumlah peserta unik per tema berikut penyebutnya. Jika ada yang menafsirkan ajakan sebagai diagnosis, hentikan uji ajakan dan revisi bahasanya.

**Riset lebih panjang.** Ukur ketersediaan sampel dan keterlambatan aktual di watchOS. Baru kemudian pertimbangkan studi persetujuan terpisah tentang kecocokan waktu ajakan. Jika waktu datang data tidak memadai, pertahankan tinjauan retrospektif. Jika pengguna merasa lebih aman tanpa angka, pertahankan kemampuan menyembunyikannya sepenuhnya.

## 7. Batas bukti

Belum ada hasil uji Teduh, wawancara lokal, data akurasi, bukti permintaan pasar, ataupun hasil klinis. Belum diketahui apakah prompt diperlukan, apakah pengguna bersedia tidur dengan jam, atau apakah AI memberi nilai tambah. Pengalaman pengguna dengan disabilitas, pengguna yang menghindari wearable, dan pandangan klinisi Indonesia masih perlu dikumpulkan. Bukti saat ini cukup untuk memprioritaskan [prototipe dan pengujian](PRD.md), belum cukup untuk klaim deteksi.
