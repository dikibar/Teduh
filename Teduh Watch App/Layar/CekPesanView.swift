import SwiftUI
import TeduhCore
import WatchKit

struct CekPesanView: View {
    @Environment(JalurJam.self) private var jalur
    let orang: OrangTepercaya

    var body: some View {
        LayarJam(judul: "\(orang.nama)", bisaKembali: false) {
            Tokoh(karakter: .orang, lebar: 62)
            Text("Cek di Pesan").font(.headline)
            Text("Teduh tidak tahu pesanmu sudah terkirim atau belum.")
                .font(.footnote)
                .foregroundStyle(Color(.teksLembut))
        } bawah: {
            Button("Selesai") { jalur.pulang() }.buttonStyle(.krem)
        }
    }
}
