import SwiftUI
import TeduhCore

/// Terpisah dari manfaat latihan, dan boleh dilewati.
struct WaktuAjakanView: View {
    let kirim: (KetepatanWaktu?) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                Text("Ajakannya tadi pas?").font(.headline).multilineTextAlignment(.center).padding(
                    .bottom, 4)
                Button("Waktunya pas") { kirim(.pas) }.buttonStyle(.lavender)
                Button("Kurang pas") { kirim(.kurangPas) }.buttonStyle(.gelap)
                Button("Lewati") { kirim(nil) }.buttonStyle(.gelap)
            }
        }
        .judulJam("Waktu ajakan", bisaKembali: false)
    }
}
