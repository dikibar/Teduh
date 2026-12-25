#if DEBUG
    import SwiftUI
    import TeduhCore

    /// Daftar semua layar rancangan dengan data contoh. Tidak ikut dalam versi rilis.
    enum LayarContoh: String, CaseIterable, Identifiable {
        case beranda, berandaPertanyaan, berandaLuring, latihan, tinjauan, tinjauanKosong, profil
        case pilihRitme, sesiNapas, sesiSekitar, sesiOtot, suara, pesan, pesanKosong, getaran, tanggapan
        case riwayat, detailTertutup, detailTerbuka, detailKosong, detailGagal, persiapan, tidur, tidurKosong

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
        static let tidur = RingkasanNapasTidur(tanggal: .now, terendah: 13, tertinggi: 16.5, jumlahSampel: 21)
    }

    struct LayarContohView: View {
        let layar: LayarContoh
        @State private var ruang: RuangTeduh

        init(layar: LayarContoh) {
            self.layar = layar
            _ruang = State(initialValue: Self.ruang(layar))
        }

        var body: some View {
            isi.environment(ruang).environment(Koneksi(tersambung: layar != .berandaLuring))
        }

        private static func ruang(_ layar: LayarContoh) -> RuangTeduh {
            switch layar {
            case .tinjauanKosong, .pesanKosong: RuangTeduh(contoh: [])
            case .berandaPertanyaan: RuangTeduh(contoh: [], jawaban: Contoh.jawabanSebagian)
            default: RuangTeduh(contoh: Contoh.momen, pesan: Contoh.pesan, jawaban: Contoh.jawaban)
            }
        }

        @ViewBuilder private var isi: some View {
            switch layar {
            case .beranda, .berandaPertanyaan, .berandaLuring: LayarUtama()
            case .latihan: LayarUtama(tabAwal: .latihan)
            case .tinjauan, .tinjauanKosong: LayarUtama(tabAwal: .tinjauan)
            case .profil: LayarUtama(tabAwal: .profil)
            case .pilihRitme: sesi(.aturNapas)
            case .sesiNapas:
                SesiNapasView(
                    jam: PenghitungSesi(durasi: 154, ritme: .lembut, mulai: .now), tutup: { _ in },
                    selesai: { _ in })
            case .sesiSekitar: sesi(.amatiSekitar)
            case .sesiOtot: sesi(.relaksasiOtot)
            case .suara: sesi(.suaraTenang)
            case .pesan, .pesanKosong: sesi(.pesanDiri)
            case .getaran: sesi(.getaranTenang)
            case .tanggapan: TanggapanView(aktivitas: .amatiSekitar) { _ in }
            case .riwayat: NavigationStack { RiwayatView(momen: Contoh.momen) }
            case .persiapan: PersiapanView(izinkan: {}, lanjutTanpaData: {})
            case .detailTertutup: detail(.ada(Contoh.detak), terbuka: false)
            case .detailTerbuka: detail(.ada(Contoh.detak), terbuka: true)
            case .detailKosong: detail(.kosong, terbuka: true)
            case .detailGagal: detail(.gagal, terbuka: true)
            case .tidur: NavigationStack { TidurView(ringkasan: Contoh.tidur) }
            case .tidurKosong: NavigationStack { TidurView(ringkasan: nil) }
            }
        }

        private func sesi(_ aktivitas: Aktivitas) -> some View {
            AlurLatihan(aktivitas: aktivitas, tutup: {}, pilihLain: {})
        }

        private func detail(_ detak: KeadaanDetak, terbuka: Bool) -> some View {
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
