# Teduh · Dari sinyal ke tindakan

**Konsep baru untuk Apple Watch dan iPhone · Nama kerja · 25 Desember 2026**

Bagaimana kalau pengguna cukup menandai **“sekarang”**, lalu jam membantunya mengambil satu langkah kecil? Ponsel menyimpan konteks untuk dilihat ketika pengguna sudah siap. Jika sensor belum sempat merekam apa pun, momen itu tetap berarti.

## Satu hari bersama Teduh

Bayangkan seseorang sedang menunggu giliran presentasi. Ia merasa berdebar dan tidak ingin membuka ponsel di depan rekan kerja. Ia mengetuk pintasan Watch, memilih **Amati sekitar**, lalu memperhatikan bentuk satu benda di meja. Ia menutup sesi tanpa mengisi pertanyaan. Malamnya, ia membuka detail momen di iPhone. Penanda pukul 14.06 tampil bersama aktivitas yang dipilihnya. Kalau penasaran, ia dapat membuka sampel detak di sekitar waktu itu.

Ini skenario rancangan. Pengalaman dan manfaatnya perlu diuji.

## Tiga gagasan untuk diuji

| Arah | Mekanisme | Kekuatan | Risiko dan keputusan |
|---|---|---|---|
| **Tandai momen** | Watch menyimpan waktu ketika pengguna memulai tindakan atau mengetuk penanda. iPhone mencari sampel terkait. | Aksi tersedia kapan pun dan pengalaman tetap tercatat walau sensor kosong. | Pengguna perlu memulai sendiri. **Jadikan inti MVP.** |
| **Ajakan yang bisa ditolak** | Perubahan relatif pada detak saat diam memunculkan kandidat ajakan. Model belajar kapan pengguna ingin diganggu. | Bisa membantu ketika pengguna lupa memulai sendiri. | Data bisa terlambat atau ajakan malah mencemaskan. **Uji simulasi dahulu.** |
| **Catatan yang bisa disembunyikan** | iPhone menampilkan aktivitas dan respons, lalu membuka lapisan sensor hanya atas permintaan. | Memberi ruang refleksi tanpa memaksakan angka. | Korelasi mudah dianggap sebab akibat. **Uji tampilan harian, tunda kesimpulan otomatis.** |

## Ide lanjutan yang layak dibandingkan

- **Hanya tandai.** Saat sedang bicara, pengguna belum tentu mau mengikuti latihan. Bandingkan pemakaian penanda saja dengan penanda otomatis saat latihan dimulai.
- **Latihan tanpa layar.** Coba pola getar singkat yang dipelajari saat tenang. Uji apakah pengguna bisa membedakan perubahan ritme tanpa menatap jam. Sediakan pilihan tanpa getaran.
- **Jendela pilihan sendiri.** Alih-alih menunggu perubahan sensor sepanjang hari, pengguna dapat menentukan jangka waktu ketika ia terbuka menerima ajakan. Bandingkan dengan pengingat terjadwal sederhana.
- **Alasan di balik ajakan.** Sediakan penjelasan atas permintaan dan tindakan “Jangan tawarkan lagi hari ini”. Uji apakah alasan membantu atau malah mendorong pemeriksaan detak.
- **Ringkasan dengan bukti.** Sajikan hitungan dari respons yang benar-benar diisi. Sembunyikan inferensi tentang pemicu saat data tipis. Jangan menyebut hari tanpa sesi sebagai hari bebas cemas.

## Eksplorasi visual

Tiga studi layar dibuat dengan ImageGen bawaan. Setiap studi mengeksplorasi hierarki yang berbeda. Warna, identitas, dan angka masih ilustratif. Data pada grafik merupakan simulasi. Layar ajakan menunjukkan konsep eksperimen dan memerlukan label simulasi saat digunakan dalam uji.

| 1 · Watch | 2 · iPhone | 3 · Watch |
|---|---|---|
| [Aksi cepat](Visual/01-Aksi.png) | [Tinjauan momen](Visual/02-Momen.png) | [Ajakan opsional](Visual/03-Ajakan.png) |

## Jalur keputusan produk

**Determine → Discover.** Tujuan terukur masih berupa usulan dan masalah belum diuji langsung dengan pengguna lokal. Gunakan [sintesis riset](Sintesis-Riset.md) untuk mengenali keterbatasan bukti, uji tiga gagasan di atas, lalu perbarui [PRD](PRD.md) berdasarkan perilaku peserta. Produk ini memerlukan uji teknis watchOS dan tinjauan profesional di luar kerangka kerja PM.

**Pertanyaan untuk sesi desain berikutnya**

> Dalam simulasi tenang, bandingkan cara orang membuka bantuan dari Watch tanpa menunggu sensor dengan cara mereka menanggapi ajakan. Catat salah tafsir, rasa terganggu dan tindakan pertama. Keputusan mana dalam PRD yang harus berubah berdasarkan temuan itu?
