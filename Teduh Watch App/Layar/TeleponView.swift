import SwiftUI
import WatchKit

struct TeleponView: View {
    @Environment(\.dismiss) private var tutup
    let nama: String
    let alamat: URL?

    var body: some View {
        LayarJam(judul: "\(nama)") {
            Text("Telepon \(nama)?").font(.title3.weight(.semibold))
            Text("Aplikasi Telepon akan terbuka.")
                .font(.footnote)
                .foregroundStyle(Color(.teksLembut))
        } bawah: {
            Button {
                if let alamat { WKApplication.shared().openSystemURL(alamat) }
                tutup()
            } label: {
                LabelIkon(judul: "Buka Telepon", gambar: .ikonPhone)
            }
            .buttonStyle(.krem)
            Button("Batal") { tutup() }.buttonStyle(.gelap)
        }
    }
}
