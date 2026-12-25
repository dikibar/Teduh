import SwiftUI
import TeduhCore
import WatchKit

struct BelumTerhubungView: View {
    var body: some View {
        LayarJam(judul: "Hubungi") {
            Image(.ikonOffline)
                .resizable()
                .frame(width: 26, height: 26)
                .foregroundStyle(Color(.lila))
                .accessibilityHidden(true)
            Text("Belum terhubung").font(.headline)
            Text("Pesan dan telepon butuh koneksi.").font(.footnote).foregroundStyle(Color(.teksLembut))
        } bawah: {
            NavigationLink("Amati sekitar dulu", value: Tujuan.latihan(.amatiSekitar)).buttonStyle(.krem)
        }
    }
}
