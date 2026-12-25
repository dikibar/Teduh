import SwiftUI
import TeduhCore

/// Satu hal kecil dan waktunya. Dipakai jurnal terarah dan titip khawatir.
struct IsianLangkahKecil: View {
    /// Yang sedang dibahas, atau `nil` bila belum ditulis.
    let soal: String?
    @Binding var isi: String
    @Binding var kapan: LangkahKecil.Kapan

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Satu hal kecil apa yang bisa dimulai?")
                    .gayaJudul()
                    .frame(maxWidth: 290, alignment: .leading)
                if let soal {
                    Text("Buat “\(soal)”.").font(.body).foregroundStyle(Color(.teksKedua)).lineLimit(3)
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 6)
            KolomTulis(
                judul: "Satu hal kecil apa yang bisa dimulai?", contoh: "Tulis tiga poin utama di kartu",
                teks: $isi, batas: Bekal.panjangMaksimum, baris: 2...4, tinggi: 82)
            JudulBagian(judul: "Kapan?").padding(.top, 12)
            SusunanAlir {
                ForEach(LangkahKecil.Kapan.allCases) { satu in
                    Kepingan(judul: satu.nama, terpilih: satu == kapan) { kapan = satu }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: kapan)
    }
}
