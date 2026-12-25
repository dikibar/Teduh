import SwiftUI
import TeduhAplikasi
import TeduhCore

struct LatihanView: View {
    @Environment(RuangTeduh.self) private var ruang
    let mulai: (Aktivitas) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                JudulLayar(judul: "Latihan", keterangan: Text("Pilih yang paling pas buatmu sekarang."))
                    .padding(.leading, 8)
                    .padding(.bottom, 2)
                PetakLatihan(
                    aktivitas: Aktivitas.allCases, keterangan: { $0.keterangan(ruang) }, buka: mulai)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background(Color(.latarTeduh))
    }
}
