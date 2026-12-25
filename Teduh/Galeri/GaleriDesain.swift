#if DEBUG
    import SwiftUI
    import TeduhCore

    /// Daftar semua layar rancangan dengan data contoh. Tidak ikut dalam versi rilis.
    enum LayarContoh: String, CaseIterable, Identifiable {
        case persiapan, hariIni, hariIniKosong, latihan, sesiNapas, sesiSekitar, mingguan, mingguanKosong,
            riwayat
        case detailTertutup, detailTerbuka, detailKosong, detailGagal
        case tidur, tidurKosong, pengaturan

        var id: Self { self }

        var judul: String {
            switch self {
            case .persiapan: "Persiapan"
            case .hariIni: "Hari ini"
            case .hariIniKosong: "Hari ini, kosong"
            case .latihan: "Latihan"
            case .sesiNapas: "Sesi atur napas"
            case .sesiSekitar: "Sesi amati sekitar"
            case .mingguan: "Mingguan"
            case .mingguanKosong: "Mingguan, kosong"
            case .riwayat: "Riwayat"
            case .detailTertutup: "Detail, angka tertutup"
            case .detailTerbuka: "Detail, angka terbuka"
            case .detailKosong: "Detail, tanpa sampel"
            case .detailGagal: "Detail, gagal dibaca"
            case .tidur: "Tidur"
            case .tidurKosong: "Tidur, kosong"
            case .pengaturan: "Pengaturan"
            }
        }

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
        static let tidur = RingkasanNapasTidur(tanggal: .now, terendah: 13, tertinggi: 16.5, jumlahSampel: 21)
    }

    struct LayarContohView: View {
        let layar: LayarContoh

        var body: some View {
            switch layar {
            case .persiapan: PersiapanView(izinkan: {}, lanjutTanpaData: {})
            case .hariIni: utama(.hariIni)
            case .latihan: utama(.latihan)
            case .mingguan: utama(.mingguan)
            case .pengaturan: utama(.pengaturan)
            case .hariIniKosong: LayarUtama(momen: [], sinkronTerakhir: nil, tidur: nil)
            case .mingguanKosong: LayarUtama(momen: [], sinkronTerakhir: nil, tidur: nil, tabAwal: .mingguan)
            case .sesiNapas:
                SesiLatihanView(
                    aktivitasAwal: .aturNapas,
                    durasi: UserDefaults.standard.object(forKey: "durasiSesi") == nil
                        ? PenghitungSesi.durasiBawaan : UserDefaults.standard.double(forKey: "durasiSesi"))
            case .riwayat: NavigationStack { RiwayatView(momen: Contoh.momen) }
            case .sesiSekitar: SesiLatihanView(aktivitasAwal: .amatiSekitar)
            case .detailTertutup: detail(.ada(Contoh.detak), terbuka: false)
            case .detailTerbuka: detail(.ada(Contoh.detak), terbuka: true)
            case .detailKosong: detail(.kosong, terbuka: true)
            case .detailGagal: detail(.gagal, terbuka: true)
            case .tidur: NavigationStack { TidurView(ringkasan: Contoh.tidur) }
            case .tidurKosong: NavigationStack { TidurView(ringkasan: nil) }
            }
        }

        private func utama(_ tab: TabUtama) -> some View {
            LayarUtama(
                momen: Contoh.momen, sinkronTerakhir: Contoh.penanda, tidur: Contoh.tidur, asal: .simulasi,
                tabAwal: tab)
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
                    Button(layar.judul) { terpilih = layar }
                }
                .navigationTitle(Text(verbatim: "Galeri desain"))
            }
            .sheet(item: $terpilih) { LayarContohView(layar: $0) }
        }
    }

    #Preview("Galeri") { GaleriDesain() }
    #Preview("Mingguan") { LayarContohView(layar: .mingguan) }
    #Preview("Hari ini") { LayarContohView(layar: .hariIni) }
    #Preview("Detail tertutup") { LayarContohView(layar: .detailTertutup) }
    #Preview("Detail terbuka") { LayarContohView(layar: .detailTerbuka) }
    #Preview("Detail gagal") { LayarContohView(layar: .detailGagal) }
    #Preview("Tidur") { LayarContohView(layar: .tidur) }
    #Preview("Pengaturan") { LayarContohView(layar: .pengaturan) }
    #Preview("Persiapan") { LayarContohView(layar: .persiapan) }
#endif
