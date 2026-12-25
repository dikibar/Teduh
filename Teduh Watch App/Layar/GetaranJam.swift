import SwiftUI
import TeduhCore

struct GetaranJam: View {
    let selesai: (StatusSesi) -> Void
    @State private var jam = PenghitungSesi(
        durasi: WaktuSesi.durasi(PenghitungSesi.durasiBawaan), mulai: .now)

    var body: some View {
        LayarJam(judul: "Getaran") {
            Tokoh(karakter: .getaran, lebar: 86)
            Text("Rasakan getarannya").font(.headline)
        } bawah: {
            Button {
                selesai(.terputus)
            } label: {
                LabelIkon(judul: "Berhenti", gambar: .ikonStop)
            }
            .buttonStyle(.gelap)
        }
        .task { if await GetaranPelan.jalankan(sampai: { jam.habis(pada: .now) }) { selesai(.selesai) } }
    }
}
