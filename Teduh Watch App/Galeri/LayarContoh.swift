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
                orang: orang, bekal: bekal,
                titipan: ["titipSiap", "titipWaktunya"].contains(layar) ? [titipan] : [])
        }

        private static let bekal = [
            Bekal(kalau: .berdebar, aku: .sebutLima), Bekal(kalau: .presentasi, aku: .minumAir),
            Bekal(kalau: .susahTidur, aku: .rasakanLantai),
        ]
        // Isinya tidak kosong, jadi selalu terbentuk.
        private static let titipan = Titipan(
            isi: "Takut lupa bahan presentasi", dibuat: .now, buka: .now.addingTimeInterval(-60))!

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
                    PanggungJam { AlurJam(aktivitas: aktivitas) }
                } else {
                    switch layar {
                    case "tanggapan": PanggungJam { TanggapanJam { _ in } }
                    case "penanda": PanggungJam { PenandaView() }
                    case "ajakan": NotifikasiAjakan(jenis: .detak)
                    case "ajakanJam": NotifikasiAjakan(jenis: .jamPilihan)
                    case "ajakanBekal": NotifikasiAjakan(jenis: .bekal)
                    case "panik": PanggungJam { AlurPanikJam() }
                    case "panikLihat": PanggungJam { AlurPanikJam(.lihat) }
                    case "panikGetaran": PanggungJam { AlurPanikJam(.getaran) }
                    case "panikRasanya": PanggungJam { AlurPanikJam(.rasanya) }
                    case "bantuan": PanggungJam { AlurPanikJam(.bantuan) }
                    case "cekBadan": PanggungJam { AlurPanikJam(.cekBadan) }
                    case "titip", "titipWaktunya": PanggungJam { AlurTitipJam() }
                    case "titipHasil": PanggungJam { AlurTitipJam(.hasil(Self.titipan.isi)) }
                    case "titipSudah": PanggungJam { AlurTitipJam(.dititip(Self.titipan)) }
                    case "bekal": PanggungJam { DaftarBekalJam() }
                    case "pakaiBekal": PanggungJam { PakaiBekalView(bekal: Self.bekal[0]) }
                    case "kenapa": kenapa(Self.ajakan())
                    case "kenapaMenunggu":
                        PanggungJam { MenungguPenjelasanView(ajakan: UUID()) }
                    case "kenapaJurnal": kenapa(Self.ajakan(aktivitas: .jurnal))
                    case "kenapaTerdahulu": kenapa(Self.ajakan(umur: 9000))
                    case "kenapaTanpaPola": kenapa(Self.ajakan(pola: nil))
                    case "waktuAjakan": PanggungJam { WaktuAjakanView { _ in } }
                    case "jeda": PanggungJam { JedaJam() }
                    case "hubungi": PanggungJam { CaraMenghubungiView(orang: Self.orang[0]) }
                    case "telepon":
                        PanggungJam { TeleponView(nama: "Rani", alamat: Self.orang[0].alamatTelepon) }
                    case "lokasi": PanggungJam { LokasiJam(orang: Self.orang[0]) }
                    case "cekPesan": PanggungJam { CekPesanView(orang: Self.orang[0]) }
                    case "belumTerhubung": PanggungJam { BelumTerhubungView() }
                    case "pilih", "titipSiap": PanggungJam { DaftarJam() }
                    default: MenuView()
                    }
                }
            }
            .environment(ruang)
        }

        private func kenapa(_ ajakan: Ajakan) -> some View {
            PanggungJam { KenapaView(ajakan: ajakan) }
        }
    }
#endif
