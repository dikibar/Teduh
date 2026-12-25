import SwiftUI
import TeduhAplikasi
import TeduhCore
import WatchKit

struct PesanJam: View {
    @Environment(RuangJam.self) private var ruang
    @State private var nomor = 0

    var body: some View {
        let pesan = ruang.pesan
        LayarJam(judul: "Pesan") {
            Tokoh(karakter: .pesan, lebar: 40)
            if pesan.isEmpty {
                Text("Tulis pesan untuk dirimu di iPhone. Setelah itu, pesannya muncul di sini.")
                    .font(.body.weight(.medium))
            } else {
                Text(pesan[nomor % pesan.count].teks)
                    .font(.headline)
                    .contentTransition(.opacity)
            }
        } bawah: {
            if pesan.count > 1 {
                Button("Pesan lain") { withAnimation(.geser) { nomor += 1 } }.buttonStyle(.gelap)
            }
        }
    }
}
