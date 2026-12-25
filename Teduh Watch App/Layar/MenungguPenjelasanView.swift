import SwiftUI
import TeduhAplikasi
import TeduhCore

/// iPhone sedang jauh atau belum sempat mengirim alasannya. Latihan tidak perlu menunggu (R1).
struct MenungguPenjelasanView: View {
    @Environment(RuangJam.self) private var ruang
    let ajakan: Ajakan.ID

    var body: some View {
        let aktivitas = ruang.saran ?? .amatiSekitar
        ScrollView {
            VStack(spacing: 6) {
                Text("Penjelasannya belum sampai dari iPhone").font(.headline)
                Text("Kamu tetap bisa mulai sekarang.")
                    .font(.footnote)
                    .foregroundStyle(Color(.teksLembut))
                    .padding(.bottom, 6)
                TombolMulaiAjakan(ajakan: ajakan, aktivitas: aktivitas)
                NavigationLink("Pilih yang lain", value: Tujuan.daftar).buttonStyle(.gelap)
            }
            .multilineTextAlignment(.center)
        }
        .judulJam("Kenapa?")
    }
}
