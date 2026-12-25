import SwiftUI
import TeduhCore
import WatchKit

/// Tidak pernah menghalangi: sesi tetap tersimpan walau tanggapan dilewati.
struct TanggapanJam: View {
    let kirim: (Respons) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                Text("Latihannya membantu?")
                    .font(.headline)
                    .multilineTextAlignment(.center)

                Button("Membantu") { kirim(.membantu) }.buttonStyle(.lavender)
                Button("Biasa") { kirim(.biasa) }.buttonStyle(.gelap)
                Button("Kurang") { kirim(.kurangCocok) }.buttonStyle(.gelap)
                Button("Lewati") { kirim(.dilewati) }
                    .buttonStyle(.plain)
                    .foregroundStyle(Color(.teksLembut))
                    .frame(maxWidth: .infinity, minHeight: 40)
            }
        }
        .judulJam("Selesai", bisaKembali: false)
    }
}
