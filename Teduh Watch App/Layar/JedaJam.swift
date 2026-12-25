import SwiftUI
import TeduhAplikasi
import TeduhCore

struct JedaJam: View {
    @Environment(RuangJam.self) private var ruang
    @Environment(JalurJam.self) private var jalur

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                Text("Mau jeda berapa lama?")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 4)
                pilihan("Sampai besok", .sampaiBesok)
                pilihan("3 hari", .tigaHari)
                pilihan("1 minggu", .satuMinggu)
            }
        }
        .judulJam("Jeda ajakan")
    }

    private func pilihan(_ judul: LocalizedStringKey, _ lama: LamaJeda) -> some View {
        Button(judul) {
            ruang.jedaAjakan(lama)
            jalur.pulang()
        }
        .buttonStyle(.gelap)
    }
}
