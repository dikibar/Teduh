#if DEBUG
    import SwiftUI
    import TeduhAplikasi
    import TeduhCore

    /// Membuka satu layar langsung dengan data contoh: `-layar aturNapas`.
    struct LayarContoh: View {
        let layar: String
        @State private var ruang: RuangJam

        init(layar: String) {
            self.layar = layar
            _ruang = State(
                initialValue: RuangJam(contoh: Self.kiriman(layar), ponselTerjangkau: layar != "tanpaPonsel"))
        }

        private static func kiriman(_ layar: String) -> KirimanKeJam {
            KirimanKeJam(
                pesan: [
                    "Kamu pernah melewati ini. Pelan-pelan saja, satu hal dulu.",
                    "Minum air, lalu duduk sebentar.",
                ]
                .compactMap { PesanDiri(teks: $0, dibuat: .now) },
                saran: layar == "tanpaPonsel" ? [] : [.amatiSekitar, .getaranTenang], ajakan: ajakan(),
                orang: orang)
        }

        private static func ajakan(
            umur: TimeInterval = 120, pola: PolaPribadi? = PolaPribadi(bawah: 68, atas: 80),
            aktivitas: Aktivitas = .amatiSekitar
        ) -> Ajakan {
            let ukur = Date.now.addingTimeInterval(-umur)
            return Ajakan(waktu: ukur, waktuUkur: ukur, bpm: 92, pola: pola, aktivitas: aktivitas)
        }

        /// Nomor fiktif.
        static let orang = [
            OrangTepercaya(nama: "Rani", hubungan: "Kakak", nomor: "+62 555 0101"),
            OrangTepercaya(nama: "Dimas", hubungan: "Teman dekat", nomor: "+62 555 0102"),
            OrangTepercaya(nama: "Ibu", hubungan: "Keluarga", nomor: "+62 555 0103"),
        ].compactMap { $0 }

        var body: some View {
            Group {
                if let aktivitas = Aktivitas(rawValue: layar) {
                    NavigationStack { AlurJam(aktivitas: aktivitas).tujuanJam() }
                } else {
                    switch layar {
                    case "tanggapan": NavigationStack { TanggapanJam { _ in } }
                    case "penanda": NavigationStack { PenandaView() }
                    case "ajakan": NotifikasiAjakan()
                    case "kenapa": kenapa(Self.ajakan())
                    case "kenapaMenunggu":
                        NavigationStack { MenungguPenjelasanView(ajakan: UUID()).tujuanJam() }
                    case "kenapaJurnal": kenapa(Self.ajakan(aktivitas: .jurnal))
                    case "kenapaTerdahulu": kenapa(Self.ajakan(umur: 9000))
                    case "kenapaTanpaPola": kenapa(Self.ajakan(pola: nil))
                    case "waktuAjakan": NavigationStack { WaktuAjakanView { _ in } }
                    case "jeda": NavigationStack { JedaJam() }
                    case "hubungi": NavigationStack { CaraMenghubungiView(orang: Self.orang[0]).tujuanJam() }
                    case "telepon": NavigationStack { TeleponView(orang: Self.orang[0]) }
                    case "lokasi": NavigationStack { LokasiJam(orang: Self.orang[0]) }
                    case "cekPesan": NavigationStack { CekPesanView(orang: Self.orang[0]) }
                    case "belumTerhubung": NavigationStack { BelumTerhubungView() }
                    case "pilih": NavigationStack { DaftarJam() }
                    default: MenuView()
                    }
                }
            }
            .environment(ruang)
        }

        private func kenapa(_ ajakan: Ajakan) -> some View {
            NavigationStack { KenapaView(ajakan: ajakan).tujuanJam() }
        }
    }
#endif
