import SwiftUI
import TeduhCore
import WatchKit

struct CekPesanView: View {
    @Environment(\.dismiss) private var tutup
    let orang: OrangTepercaya

    var body: some View {
        LayarJam(judul: "\(orang.nama)", bisaKembali: false) {
            Tokoh(gambar: .tokohOrang, tinggi: 50)
            Text("Cek di Pesan").font(.headline)
            Text("Teduh tidak tahu pesanmu sudah terkirim atau belum.")
                .font(.footnote)
                .foregroundStyle(Color(.teksLembut))
        } bawah: {
            Button("Selesai") { tutup() }.buttonStyle(.krem)
        }
    }
}
