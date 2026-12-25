import SwiftUI
import TeduhAplikasi
import TeduhCore

struct PakaiBekalView: View {
    @Environment(RuangJam.self) private var ruang
    @Environment(JalurJam.self) private var jalur
    let bekal: Bekal

    /// Rencana yang tidak punya latihan cukup dibaca.
    private var tujuan: Tujuan? {
        if case .kirimPesan(let nama) = bekal.aku, let orang = ruang.orang.first(where: { $0.nama == nama }) {
            return .hubungi(orang)
        }
        return bekal.aku.aktivitas.map { .latihan($0) }
    }

    var body: some View {
        LayarJam(judul: "Bekal") {
            Text("Kalau \(bekal.kalau.sambungan) aku")
                .font(.body.weight(.medium))
                .foregroundStyle(Color(.teksLembut))
            Text(bekal.aku.ringkas).font(.title3.bold())
        } bawah: {
            if let tujuan {
                NavigationLink("Coba sekarang", value: tujuan).buttonStyle(.krem)
            } else {
                Button("Selesai") { jalur.pulang() }.buttonStyle(.krem)
            }
        }
    }
}
