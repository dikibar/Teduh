import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Mencatat waktu ini saja (R3). Tersimpan begitu layar terbuka dan bisa diurungkan.
struct PenandaView: View {
    @Environment(RuangJam.self) private var ruang
    @Environment(\.dismiss) private var tutup
    @State private var waktu = Date.now
    @State private var tercatat: Momen.ID?

    var body: some View {
        LayarJam(judul: "Momen", bisaKembali: false) {
            Image(.ikonCheck)
                .resizable()
                .frame(width: 28, height: 28)
                .foregroundStyle(Color(.lila))
                .accessibilityHidden(true)
            Text("Ditandai pukul \(waktu, format: .dateTime.hour().minute())").font(.headline)
            if ruang.gagalMenyimpan {
                Text("Belum tersimpan. Kosongkan ruang di jam, lalu coba lagi.")
                    .font(.footnote)
                    .foregroundStyle(Color(.teksLembut))
            }
        } bawah: {
            Button("Selesai") { tutup() }.buttonStyle(.krem)
            Button("Urungkan") {
                if let tercatat { ruang.urungkan(tercatat) }
                tutup()
            }
            .buttonStyle(.gelap)
        }
        .onDisappear { ruang.selesaiMenandai() }
        .onAppear {
            if tercatat == nil { tercatat = ruang.tandai(pada: waktu) }
        }
    }
}
