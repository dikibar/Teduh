import SwiftUI
import TeduhCore
import WatchKit

struct GetaranJam: View {
    let selesai: (StatusSesi) -> Void
    @State private var jam = PenghitungSesi(
        durasi: WaktuSesi.durasi(PenghitungSesi.durasiBawaan), mulai: .now)

    var body: some View {
        LayarJam(judul: "Getaran") {
            Tokoh(gambar: .tokohGetaran, tinggi: 66)
            Text("Rasakan getarannya").font(.body.weight(.medium))
        } bawah: {
            Button {
                selesai(.terputus)
            } label: {
                LabelIkon(judul: "Berhenti", gambar: .ikonStop)
            }
            .buttonStyle(.gelap)
        }
        .task {
            // Jarak tetap dan pelan; tidak perlu diikuti dengan napas.
            while !Task.isCancelled, !jam.habis(pada: .now) {
                WKInterfaceDevice.current().play(.click)
                // Pembatalan sudah diperiksa di syarat pengulangan.
                try? await Task.sleep(for: .seconds(1.6))
            }
            if !Task.isCancelled { selesai(.selesai) }
        }
    }
}
