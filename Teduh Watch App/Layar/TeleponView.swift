import SwiftUI
import TeduhCore
import WatchKit

struct TeleponView: View {
    @Environment(\.dismiss) private var tutup
    let orang: OrangTepercaya

    var body: some View {
        LayarJam(judul: "\(orang.nama)") {
            Text("Telepon \(orang.nama)?").font(.title3.weight(.semibold))
            Text("Aplikasi Telepon akan terbuka.")
                .font(.footnote)
                .foregroundStyle(Color(.teksLembut))
        } bawah: {
            Button {
                if let alamat = orang.alamatTelepon { WKApplication.shared().openSystemURL(alamat) }
                tutup()
            } label: {
                LabelIkon(judul: "Buka Telepon", gambar: .ikonPhone)
            }
            .buttonStyle(.krem)
            Button("Batal") { tutup() }.buttonStyle(.gelap)
        }
    }
}
