import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Layar pertama dari ikon maupun pintasan muka jam. Latihan berjarak satu ketukan (R1).
struct MenuView: View {
    @Environment(RuangJam.self) private var ruang

    var body: some View {
        NavigationStack {
            Group {
                if let saran = ruang.saran {
                    LayarJam(judul: "Teduh", bisaKembali: false) {
                        Tokoh(gambar: saran.tokoh, tinggi: 38)
                        Text(saran.nama).font(.headline)
                    } bawah: {
                        NavigationLink(value: Tujuan.latihan(saran)) {
                            LabelIkon(judul: "Mulai", gambar: .ikonPlay)
                        }
                        .buttonStyle(.krem)
                        NavigationLink("Pilih yang lain", value: Tujuan.daftar).buttonStyle(.gelap)
                    }
                } else {
                    DaftarJam(awal: true)
                }
            }
            .tujuanJam()
        }
        .fullScreenCover(item: ajakanDibuka) { satu in
            NavigationStack {
                Group {
                    // Isinya berganti sendiri saat penjelasan tiba, tanpa menyela latihan yang sudah dimulai.
                    switch satu {
                    case .ada(let ajakan): KenapaView(ajakan: ajakan)
                    case .menunggu(let id): MenungguPenjelasanView(ajakan: id)
                    }
                }
                .tujuanJam()
            }
            .environment(ruang)
        }
    }

    private var ajakanDibuka: Binding<RuangJam.AjakanDibuka?> {
        Binding {
            ruang.ajakanDibuka
        } set: { baru in
            if baru == nil { ruang.tutupAjakan() }
        }
    }
}
