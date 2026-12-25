import SwiftUI
import TeduhAplikasi
import TeduhCore

struct JedaAjakanView: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.dismiss) private var tutup
    @State private var lama = LamaJeda.tigaHari

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Jeda ajakan")
                            .gayaJudul()
                        Text("Kamu tetap bisa berlatih kapan saja.")
                            .gayaKeterangan()
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
                    ForEach(LamaJeda.allCases) { satu in
                        BarisPilihan(judul: satu.nama, terpilih: satu == lama) { lama = satu }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 32)
            }
            .scrollBounceBehavior(.basedOnSize)
            Button {
                ruang.jedaAjakan(lama)
                tutup()
            } label: {
                Text(lama.tombol)
            }
            .buttonStyle(.pilTinta)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color(.latarTeduh))
        .presentationDetents([.height(560), .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(36)
    }
}
