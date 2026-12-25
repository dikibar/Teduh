#if DEBUG
    import SwiftUI
    import TeduhAplikasi
    import TeduhCore

    /// Daftar semua layar rancangan dengan data contoh. Tidak ikut dalam versi rilis.
    enum LayarContoh: String, CaseIterable, Identifiable {
        case beranda, berandaKolam, berandaTeras, berandaMeja, berandaPertanyaan, berandaLuring,
            berandaTitipan,
            berandaBekal, aturBeranda
        case latihan, tinjauan, tinjauanKosong, profil
        case ritmeSendiri, nggakNyaman, jarangSarankan, musikku
        case pilihRitme, sesiNapas, sesiSekitar, sesiOtot, suara, pesan, pesanKosong, getaran, tanggapan
        case sambutan, tanyaSituasi, tanyaPengalaman, tanyaNapas, tanyaBantuan, tanyaTenang, tanyaAjakan,
            izin, saranPertama
        case aturAjakan, jamAjakan, tentangDetak, jedaSebentar
        case diajak, diajakAngka, diajakTerdahulu, diajakTanpaPola, jeda, dataDetak, tanggapanAjakan
        case orang, orangKosong, orangAtur, orangHubungi, lokasi, lokasiLangsung, lokasiLuring, setelahPesan
        case jurnalPilih, jurnalKhawatir, jurnalPilah, jurnalKecil, jurnalHasil
        case jurnalAwal, jurnalTulis, jurnalSimpan, jurnalTersimpan, jurnalBaca, jurnalHapus
        case panik, panikMalam, panikLihat, panikLantai, panikBekal, panikRasanya, panikMendingan, panikBerat,
            cekBadan, cariBantuan, telepon119
        case titip, titipTulis, titipJam, titipMuncul, titipSudah, titipDaftar, titipBuka, titipPilah,
            titipTutup, titipTerlewat, titipHapus
        case bekal, bekalKosong, bekalKalau, bekalAku, bekalTulis, bekalSiap, bekalPengingat, bekalLembar
        case riwayat, detailTertutup, detailTerbuka, detailKosong, detailGagal, tidur, tidurKosong
        case gerak, gerakDiam

        var id: Self { self }

        /// Dipakai untuk membuka satu layar langsung: `-layar detailTerbuka`.
        static var dariArgumen: LayarContoh? {
            UserDefaults.standard.string(forKey: "layar").flatMap(LayarContoh.init)
        }
    }

    enum Contoh {
        static let penanda = Calendar.current.date(bySettingHour: 14, minute: 6, second: 0, of: .now) ?? .now
        static let momen =
            [
                Momen(
                    waktu: penanda, asal: .simulasi,
                    sesi: Sesi(aktivitas: .amatiSekitar, status: .selesai, durasi: 60, respons: .membantu)),
                Momen(
                    waktu: penanda.addingTimeInterval(-9000), asal: .simulasi,
                    sesi: Sesi(aktivitas: .aturNapas, status: .terputus, durasi: 20)),
                Momen(waktu: penanda.addingTimeInterval(-18000), asal: .simulasi),
            ] + mingguIni
        /// Senin sampai kemarin, supaya ringkasan minggu punya bentuk.
        private static let mingguIni: [Momen] = {
            let kalender = Calendar.teduh
            guard let senin = kalender.dateInterval(of: .weekOfYear, for: penanda)?.start else { return [] }
            let isi: [(hari: Int, aktivitas: Aktivitas?, respons: Respons?)] = [
                (0, .aturNapas, .membantu), (0, nil, nil), (1, .amatiSekitar, .membantu),
                (1, .amatiSekitar, .kurangCocok), (1, .aturNapas, .membantu), (3, .aturNapas, .dilewati),
                (3, .aturNapas, .kurangCocok), (3, .amatiSekitar, .membantu), (3, nil, nil),
            ]
            return isi.compactMap { satu in
                guard let hari = kalender.date(byAdding: .day, value: satu.hari, to: senin),
                    let waktu = kalender.date(bySettingHour: 9 + satu.hari, minute: 20, second: 0, of: hari),
                    !kalender.isDate(waktu, inSameDayAs: penanda), waktu < penanda
                else { return nil }
                return Momen(
                    waktu: waktu, asal: .simulasi,
                    sesi: satu.aktivitas.map {
                        Sesi(aktivitas: $0, status: .selesai, durasi: 60, respons: satu.respons)
                    })
            }
        }()
        /// Contoh PRD: sampel pada 14.01 dan 14.12, tidak ada pada 14.06.
        static let detak = [
            SampelDetak(waktu: penanda.addingTimeInterval(-300), bpm: 84),
            SampelDetak(waktu: penanda.addingTimeInterval(360), bpm: 76),
        ]
        static let ajakan = [
            Ajakan(
                waktu: penanda.addingTimeInterval(120), waktuUkur: penanda, bpm: 92,
                pola: PolaPribadi(bawah: 68, atas: 80), aktivitas: .amatiSekitar, dibuka: true,
                ketepatan: .kurangPas),
            Ajakan(
                waktu: Calendar.teduh.hari(-3, dari: penanda),
                waktuUkur: Calendar.teduh.hari(-3, dari: penanda), bpm: 90,
                pola: PolaPribadi(bawah: 68, atas: 80), aktivitas: .amatiSekitar),
        ]
        static let pengaturanAjakan: PengaturanAjakan = {
            var hasil = PengaturanAjakan()
            hasil.notifikasi = true
            hasil.jamPilihan = JamPilihan(menyala: true)
            return hasil
        }()
        static let ajakanTanpaPola = Ajakan(
            waktu: penanda, waktuUkur: penanda, bpm: 92, pola: nil, aktivitas: .amatiSekitar)
        static let hariTanpa = [
            HariTanpaAjakan(waktu: Calendar.teduh.hari(-1, dari: penanda), alasan: .sedangBergerak)
        ]
        static let rentang: [RentangHari] = [(72, 90), (70, 80), (71, 83), (70, 91), (69, 79), (68, 78)]
            .enumerated().map { hari, nilai in
                RentangHari(
                    tanggal: Calendar.teduh.startOfDay(
                        for: Calendar.teduh.hari(hari - 6, dari: penanda)),
                    bawah: nilai.0, atas: nilai.1)
            }
        /// Nomor fiktif.
        static let orang = [
            OrangTepercaya(
                nama: "Rani", hubungan: "Kakak", nomor: "+62 555 0101",
                pesan: "Aku butuh teman bicara. Kamu bisa telepon sebentar?"),
            OrangTepercaya(
                nama: "Dimas", hubungan: "Teman dekat", nomor: "+62 555 0102",
                pesan: "Lagi berat nih. Temani ngobrol sebentar, ya?"),
            OrangTepercaya(
                nama: "Ibu", hubungan: "Keluarga", nomor: "+62 555 0103",
                pesan: "Bu, nanti telepon aku kalau sudah longgar, ya."),
        ].compactMap { $0 }
        static let sesiJurnal: SesiJurnal = {
            var sesi = SesiJurnal.baru
            sesi.jawab("Aku khawatir menghadapi presentasi besok.")
            sesi.jawab("Takut lupa urutan bahasannya di depan semua orang.")
            return sesi
        }()
        static let sesiTerarah: SesiTerarah = {
            var sesi = SesiTerarah()
            sesi.tulis("Takut lupa urutan bahasannya, dan takut orang-orang bosan.")
            sesi.pindahkan(1)
            sesi.langkah = LangkahKecil(isi: "Tulis tiga poin utama di kartu", kapan: .malamIni)
            return sesi
        }()
        static let jurnal: [Jurnal] = [
            Jurnal(dibuat: Calendar.teduh.hari(-1, dari: penanda), bagian: sesiJurnal.bagian),
            Jurnal(
                dibuat: Calendar.teduh.hari(-4, dari: penanda),
                bagian: [
                    .init(
                        pertanyaan: "Apa yang lagi kamu pikirkan?",
                        jawaban: "Rapat tadi lebih lancar dari yang kubayangkan.")
                ]),
            Jurnal(
                dibuat: Calendar.teduh.hari(-32, dari: penanda),
                bagian: [
                    .init(
                        pertanyaan: "Apa yang lagi kamu pikirkan?",
                        jawaban: "Ingin belajar bilang tidak tanpa merasa bersalah.")
                ]),
        ]
        static let pesan = [
            "Perasaan ini boleh ada. Aku tetap bisa memilih langkah kecil.",
            "Kamu sudah pernah melewati hari seperti ini.", "Pelan-pelan saja, satu hal dulu.",
            "Minum air, lalu duduk sebentar.",
        ].compactMap { PesanDiri(teks: $0, dibuat: penanda) }
        static let jawabanSebagian: Jawaban = {
            var hasil = Jawaban()
            hasil.situasi = [.presentasi, .sebelumTidur]
            hasil.pengalaman = [.berdebar, .pikiranBerputar]
            hasil.napas = .kurang
            return hasil
        }()
        static let jawaban: Jawaban = {
            var hasil = jawabanSebagian
            hasil.bantuan = [.amati, .getaran]
            hasil.waktuTenang = .malam
            hasil.ajakan = .boleh
            return hasil
        }()
        static let musik: [MusikPengguna.Daftar] = [
            .init(id: 1, nama: "Pulang pelan", jumlah: 12), .init(id: 2, nama: "Hujan sore", jumlah: 8),
            .init(id: 3, nama: "Piano malam", jumlah: 20),
        ]
        /// Keduanya sudah waktunya dibuka.
        static let titipan = ["Takut lupa bahan presentasi besok", "Belum balas pesan Dimas"].compactMap {
            Titipan(isi: $0, dibuat: .now - 3600 * 5, buka: .now - 60)
        }
        /// Satu yang sudah lewat waktunya, seperti di Figma 8.10.
        static let titipanTerlewat = ["Takut lupa bahan presentasi besok"].compactMap {
            Titipan(isi: $0, dibuat: .now - 3600 * 5, buka: .now - 40 * 60)
        }
        static let titipanMenunggu = [
            ("Takut lupa bahan presentasi besok", 1.0), ("Belum balas pesan Dimas", 1.5),
            ("Harus bayar listrik", 24),
        ].compactMap { Titipan(isi: $0, dibuat: .now, buka: .now + 3600 * $1) }
        static let sesiPanik = SesiTemani(bekal: [Bekal(kalau: .berdebar, aku: .sebutLima)])
        static let bekal = [
            Bekal(
                kalau: .presentasi, aku: .sendiri("baca kartu poinku dulu"),
                pengingat: .init(acara: .now + 15 * 60)),
            Bekal(kalau: .berdebar, aku: .sebutLima), Bekal(kalau: .susahTidur, aku: .minumAir),
        ]
        /// Temanya bisa dipilih dengan argumen `-tema malam`.
        static func beranda(_ layar: LayarContoh) -> PengaturanBeranda {
            var hasil = PengaturanBeranda()
            hasil.tema =
                UserDefaults.standard.string(forKey: "tema").flatMap(PengaturanBeranda.Tema.init) ?? .ikutJam
            hasil.tempat =
                switch layar {
                case .berandaKolam: .kolam
                case .berandaTeras: .teras
                case .berandaMeja: .meja
                default: nil
                }
            return hasil
        }
        static let tidur = RingkasanNapasTidur(tanggal: .now, terendah: 13, tertinggi: 16.5, jumlahSampel: 21)
    }

    struct LayarContohView: View {
        let layar: LayarContoh
        @State private var ruang: RuangTeduh

        init(layar: LayarContoh) {
            self.layar = layar
            _ruang = State(initialValue: Self.ruang(layar))
        }

        private var tinjauan: TinjauanDetak { TinjauanDetak(ruang: ruang, pembaca: PembacaContoh()) }

        var body: some View {
            isi.environment(ruang).environment(
                Koneksi(tersambung: layar != .berandaLuring && layar != .lokasiLuring)
            )
            .environment(MusikPengguna(contoh: Contoh.musik))
            .environment(tinjauan)
            .environment(
                LayananAjakan(
                    ruang: ruang, tinjauan: tinjauan, pembaca: PembacaContoh(), penyampai: PenyampaiContoh()))
        }

        private static func ruang(_ layar: LayarContoh) -> RuangTeduh {
            switch layar {
            case .tinjauanKosong, .pesanKosong, .orangKosong: RuangTeduh(contoh: [])
            case .berandaPertanyaan: RuangTeduh(contoh: [], jawaban: Contoh.jawabanSebagian)
            case .berandaTitipan: RuangTeduh(contoh: [], jawaban: Contoh.jawaban, titipan: Contoh.titipan)
            case .berandaBekal: RuangTeduh(contoh: [], jawaban: Contoh.jawaban, bekal: Contoh.bekal)
            case .bekalKosong: RuangTeduh(contoh: [], jawaban: Contoh.jawaban)
            case .titip, .titipDaftar:
                RuangTeduh(contoh: [], jawaban: Contoh.jawaban, titipan: Contoh.titipanMenunggu)
            case .titipTerlewat:
                RuangTeduh(contoh: [], jawaban: Contoh.jawaban, titipan: Contoh.titipanTerlewat)
            case .titipBuka: RuangTeduh(contoh: [], jawaban: Contoh.jawaban, titipan: Contoh.titipan)
            case .bekal, .bekalLembar:
                RuangTeduh(contoh: [], jawaban: Contoh.jawaban, bekal: Contoh.bekal)
            default:
                RuangTeduh(
                    contoh: Contoh.momen, pesan: Contoh.pesan, jawaban: Contoh.jawaban, ajakan: Contoh.ajakan,
                    hariTanpaAjakan: Contoh.hariTanpa, orang: Contoh.orang, jurnal: Contoh.jurnal,
                    detakMenyala: layar == .dataDetak, beranda: Contoh.beranda(layar))
            }
        }

        @ViewBuilder private var isi: some View {
            switch layar {
            case .beranda, .berandaKolam, .berandaTeras, .berandaMeja, .berandaPertanyaan, .berandaLuring,
                .berandaTitipan, .berandaBekal:
                LayarUtama()
            case .aturBeranda: LayarUtama(penutup: .aturBeranda)
            case .latihan: LayarUtama(tabAwal: .latihan)
            case .tinjauan, .tinjauanKosong: LayarUtama(tabAwal: .tinjauan)
            case .profil: LayarUtama(tabAwal: .profil)
            case .pilihRitme: sesi(.aturNapas)
            case .sesiNapas:
                SesiNapasView(
                    jam: PenghitungSesi(durasi: 154, ritme: .lembut, mulai: .now), tutup: { _ in },
                    selesai: { _ in }, berhenti: { _, _ in })
            case .ritmeSendiri:
                AlurNapas(awal: .ritmeSendiri, tutup: { _ in }, selesai: { _ in }, berhenti: { _, _ in })
            case .nggakNyaman: Color.gray.lembar(.constant(true)) { LembarNggakNyaman { _ in } }
            case .jarangSarankan:
                AlurLatihan(.jarangSarankan(.aturNapas), tutup: {}, pilihLain: {}, panik: {})
            case .musikku: SuaraView(sumber: .musikku, tutup: { _ in }, selesai: { _ in })
            case .sesiSekitar: sesi(.amatiSekitar)
            case .sesiOtot: sesi(.relaksasiOtot)
            case .suara: sesi(.suaraTenang)
            case .pesan, .pesanKosong: sesi(.pesanDiri)
            case .getaran: sesi(.getaranTenang)
            case .tanggapan: TanggapanView(aktivitas: .amatiSekitar) { _, _ in }
            case .tanggapanAjakan: TanggapanView(aktivitas: .amatiSekitar, dariAjakan: true) { _, _ in }
            case .sambutan: personalisasi(.sambutan)
            case .tanyaSituasi: personalisasi(.tanya(.situasi))
            case .tanyaPengalaman: personalisasi(.tanya(.pengalaman))
            case .tanyaNapas: personalisasi(.tanya(.napas))
            case .tanyaBantuan: personalisasi(.tanya(.bantuan))
            case .tanyaTenang: personalisasi(.tanya(.waktuTenang))
            case .tanyaAjakan: personalisasi(.tanya(.ajakan))
            case .izin: personalisasi(.izin)
            case .saranPertama: personalisasi(.saran)
            case .diajak: diajak(Contoh.ajakan[0], 120)
            case .diajakAngka: diajak(Contoh.ajakan[0], 120, terbuka: true)
            case .diajakTerdahulu: diajak(Contoh.ajakan[0], 9240, terbuka: true)
            case .diajakTanpaPola: diajak(Contoh.ajakanTanpaPola, 120, terbuka: true)
            case .aturAjakan: ajakan(.atur)
            case .jamAjakan: ajakan(.jam)
            case .tentangDetak: ajakan(.tentangDetak)
            case .jedaSebentar:
                JedaSebentarView(
                    aktivitas: .amatiSekitar, jam: JamPilihan(), waktu: .siang, tutup: {}, mulai: { _ in },
                    pilihLain: {})
            case .orang, .orangKosong: orang(.daftar)
            case .orangAtur: orang(.atur(Contoh.orang[1], baru: false))
            case .orangHubungi: orang(.hubungi(Contoh.orang[0], .pesan))
            case .lokasi, .lokasiLuring: orang(.lokasi(Contoh.orang[0]))
            case .lokasiLangsung: orang(.lokasiLangsung(Contoh.orang[0]))
            case .setelahPesan: orang(.sesudah(Contoh.orang[0]))
            case .jurnalPilih: jurnal(.pilih)
            case .jurnalKhawatir: jurnal(.khawatir)
            case .jurnalPilah: jurnal(.pilah)
            case .jurnalKecil: jurnal(.kecil)
            case .jurnalHasil: jurnal(.hasil)
            case .jurnalAwal: jurnal(.awal)
            case .jurnalTulis: jurnal(.menulis)
            case .jurnalSimpan: jurnal(.simpan)
            case .jurnalTersimpan: jurnal(.tersimpan(kembali: .pilih))
            case .jurnalBaca:
                AlurJurnalTersimpan(awal: .baca(Contoh.jurnal[0]), tutup: {}, tulis: {}, mulai: { _ in })
            case .jurnalHapus:
                Color.gray.lembar(.constant(true)) {
                    LembarHapusJurnal(tanggal: "22 Oktober", batal: {}, hapus: {})
                }
            case .panik: panik(.awal)
            case .panikMalam: panik(.awal, malam: true)
            case .panikLihat: panik(.cara(.lihat))
            case .panikLantai: panik(.cara(.lantai))
            case .panikBekal: panik(.cara(.bekal(Contoh.bekal[1])))
            case .panikRasanya: panik(.rasanya)
            case .panikMendingan:
                panik(
                    .mendingan,
                    sesi: {
                        var sesi = Contoh.sesiPanik
                        sesi.cukup()
                        return sesi
                    }())
            case .panikBerat: panik(.berat)
            case .cekBadan: panik(.cekBadan)
            case .cariBantuan: panik(.cariBantuan)
            case .telepon119:
                Color.gray.lembar(.constant(true)) { LembarHealing(telepon: {}, batal: {}) }
            case .titip: titip(.awal)
            case .titipDaftar: titip(.daftar)
            case .titipBuka, .titipTerlewat: titip(.buka)
            case .titipTulis: titip(.tulis("Takut lupa bahan presentasi besok"))
            case .titipJam:
                PilihJamView(draf: .constant(DrafTitipan(pada: .now)), kembali: {}, lanjut: {})
            case .titipMuncul:
                SaatMunculView(
                    draf: .constant(DrafTitipan(isi: "Contoh", pada: .now)), kembali: {}, masukkan: {})
            case .titipSudah:
                SudahDititipView(titipan: Array(Contoh.titipanMenunggu.prefix(1)), tutup: {}, ambilLagi: {})
            case .titipPilah:
                SesiStoples(Contoh.titipan, pada: .now).map {
                    PilahTitipanView(
                        titipan: Contoh.titipan[0], sesi: $0, kembali: {}, langkahKecil: {}, dibiarkan: {},
                        besok: {}, cerita: {})
                }
            case .titipTutup:
                TutupStoplesView(
                    langkah: LangkahKecil(isi: "Tulis tiga poin utama di kartu", kapan: .malamIni), tutup: {},
                    titipSisanya: {})
            case .titipHapus: HapusTitipanView(jumlah: 1, tutup: {}, hapus: {}, batal: {})
            case .bekal, .bekalKosong: AlurBekal(tutup: {}, pakai: { _ in })
            case .bekalKalau:
                PilihKalauView(draf: .constant(DrafBekal()), kembali: {}, tulis: {}, lanjut: {})
            case .bekalAku: PilihAkuView(draf: .constant(DrafBekal()), kembali: {}, tulis: {}, lanjut: {})
            case .bekalTulis:
                TulisBekalView(
                    draf: .constant(
                        DrafBekal(Bekal(kalau: .berdebar, aku: .sendiri("Aku nggak boleh cemas")))),
                    bagian: .aku, kembali: {}, lanjut: {})
            case .bekalSiap: AlurBekal(.siap(Contoh.bekal[1]), tutup: {}, pakai: { _ in })
            case .bekalPengingat:
                PengingatBekalView(draf: .constant(DrafBekal(Contoh.bekal[0]))) {}
            case .bekalLembar:
                Color.gray.lembar(.constant(true)) {
                    LembarBekal(bekal: Contoh.bekal[1], pakai: {}, ubah: {}, hapus: {})
                }
            case .jeda: Color.gray.sheet(isPresented: .constant(true)) { JedaAjakanView() }
            case .dataDetak:
                NavigationStack { DataDetakView() }
            case .riwayat: NavigationStack { RiwayatView(momen: Contoh.momen) }
            case .detailTertutup: detail(.ada(Contoh.detak), terbuka: false)
            case .detailTerbuka: detail(.ada(Contoh.detak), terbuka: true)
            case .detailKosong: detail(.kosong, terbuka: true)
            case .detailGagal: detail(.gagal, terbuka: true)
            case .tidur: NavigationStack { TidurView(ringkasan: Contoh.tidur) }
            case .tidurKosong: NavigationStack { TidurView(ringkasan: nil) }
            case .gerak: GaleriGerak()
            case .gerakDiam: GaleriGerak(diam: true)
            }
        }

        private func personalisasi(_ awal: AlurPersonalisasi.Langkah) -> some View {
            AlurPersonalisasi(awal: awal, tutup: {}, mulai: { _ in }, pilihLain: {})
        }

        private func panik(
            _ langkah: AlurPanik.Langkah, malam: Bool = false, sesi: SesiTemani = Contoh.sesiPanik
        ) -> some View {
            AlurPanik(langkah, sesi: sesi, malam: malam, tutup: {}, mulai: { _ in })
        }

        private func titip(_ awal: AlurTitip.Awal) -> some View {
            AlurTitip(awal, titipan: ruang.titipan, tutup: {}, mulai: { _ in })
        }

        private func orang(_ awal: AlurOrang.Langkah) -> some View {
            AlurOrang(awal: awal, tutup: {}, mulai: { _ in })
        }

        private func jurnal(_ awal: AlurJurnal.Langkah) -> some View {
            AlurJurnal(
                awal: awal, sesi: Contoh.sesiJurnal, terarah: Contoh.sesiTerarah, tutup: {}, catat: { _ in },
                mulai: { _ in })
        }

        private func ajakan(_ awal: AlurAjakan.Langkah) -> some View {
            AlurAjakan(awal: awal, pengaturan: Contoh.pengaturanAjakan, tutup: {}, lanjutkanPertanyaan: {})
        }

        private func diajak(_ ajakan: Ajakan, _ sesudah: TimeInterval, terbuka: Bool = false) -> some View {
            KenapaDiajakView(
                ajakan: ajakan, sekarang: ajakan.waktuUkur.addingTimeInterval(sesudah), tutup: {},
                mulai: { _ in }, pilihLain: {}, matikan: {}, angkaTerbuka: terbuka)
        }

        private func sesi(_ aktivitas: Aktivitas) -> some View {
            AlurLatihan(.latihan(aktivitas), tutup: {}, pilihLain: {}, panik: {})
        }

        private func detail(_ detak: KeadaanDetak<[SampelDetak]>, terbuka: Bool) -> some View {
            NavigationStack {
                DetailMomenView(momen: Contoh.momen[0], detak: detak, angkaAwalnyaTerbuka: terbuka)
            }
        }
    }

    struct GaleriDesain: View {
        @State private var terpilih: LayarContoh?

        var body: some View {
            NavigationStack {
                List(LayarContoh.allCases) { layar in
                    Button(layar.rawValue) { terpilih = layar }
                }
                .navigationTitle(Text(verbatim: "Galeri desain"))
            }
            .sheet(item: $terpilih) { LayarContohView(layar: $0) }
        }
    }

    #Preview("Galeri") { GaleriDesain() }
    #Preview("Beranda") { LayarContohView(layar: .beranda) }
    #Preview("Latihan") { LayarContohView(layar: .latihan) }
    #Preview("Sesi napas") { LayarContohView(layar: .sesiNapas) }
#endif
