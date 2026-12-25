import SwiftUI
import TeduhAplikasi
import TeduhCore

struct UbahJawabanView: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.dismiss) private var tutup
    let pertanyaan: Jawaban.Pertanyaan
    /// Baru berlaku setelah disimpan, jadi jawaban lama tidak hilang di tengah jalan.
    @State private var jawaban = Jawaban()

    var body: some View {
        LembarPertanyaan(pertanyaan: pertanyaan, jawaban: $jawaban, diProfil: true) {
            Button("Simpan") {
                ruang.simpan(jawaban)
                tutup()
            }
            .buttonStyle(.pilTinta)
            .disabled(!jawaban.terjawab(pertanyaan))
        }
        .onAppear { jawaban = ruang.jawaban }
        .navigationTitle(Text(pertanyaan.namaPendek))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
    }
}
