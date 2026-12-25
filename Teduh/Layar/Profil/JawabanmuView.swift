import SwiftUI
import TeduhAplikasi
import TeduhCore

struct JawabanmuView: View {
    @Environment(RuangTeduh.self) private var ruang

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Saran Teduh mengikuti jawabanmu")
                        .gayaJudul()
                    Text("Ketuk untuk mengubah, sarannya akan ikut.")
                        .gayaKeterangan()
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 6)
                ForEach(Jawaban.Pertanyaan.allCases) { satu in
                    NavigationLink(value: TujuanProfil.pertanyaan(satu)) {
                        BarisLencana(
                            gambar: satu.ikon, judul: Text(satu.namaPendek),
                            keterangan: ruang.jawaban.ringkas(satu).map { Text(verbatim: $0) }
                                ?? Text("Belum dijawab")
                        ) { Panah() }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color(.latarTeduh))
        .navigationTitle("Jawabanmu")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
    }
}
