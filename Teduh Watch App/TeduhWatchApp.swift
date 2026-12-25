import SwiftUI
import TeduhCore

@main
struct TeduhWatchApp: App {
    var body: some Scene {
        WindowGroup {
            #if DEBUG
                if let layar = UserDefaults.standard.string(forKey: "layar") {
                    LayarContoh(layar: layar)
                } else {
                    AkarJam()
                }
            #else
                AkarJam()
            #endif
        }
    }
}

private struct AkarJam: View {
    @State private var ruang = RuangJam()

    var body: some View {
        MenuView().environment(ruang)
    }
}

#if DEBUG
    /// Membuka satu layar langsung dengan data contoh: `-layar aturNapas`.
    struct LayarContoh: View {
        let layar: String
        @State private var ruang = RuangJam(
            contoh: KirimanKeJam(
                pesan: [
                    "Kamu pernah melewati ini. Pelan-pelan saja, satu hal dulu.",
                    "Minum air, lalu duduk sebentar.",
                ]
                .compactMap { PesanDiri(teks: $0, dibuat: .now) },
                saran: [.amatiSekitar, .getaranTenang], orang: Self.orang))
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
    }
#endif
