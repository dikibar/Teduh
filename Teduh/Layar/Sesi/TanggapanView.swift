import SwiftUI
import TeduhCore

/// Tidak pernah menghalangi: sesi sudah tercatat dan tanggapan bisa dilewati.
struct TanggapanView: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let aktivitas: Aktivitas
    var dariAjakan = false
    let kirim: (Respons, KetepatanWaktu?) -> Void
    @State private var respons: Respons?
    @State private var ketepatan: KetepatanWaktu?

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 12) {
                    if !ukuranTeks.isAccessibilitySize {
                        TokohHidup(tokoh: aktivitas.karakter, lebar: 162)
                            .background(alignment: .center) {
                                GambarGerak(lukisan: Suasana.selesai.lukisan, cara: .sekali)
                                    .frame(width: 393)
                                    .allowsHitTesting(false)
                            }
                    }
                    VStack(spacing: 4) {
                        Text("Sudah selesai").gayaJudul()
                        Text("Boleh cerita sedikit? Nggak wajib, kok.").gayaKeterangan()
                    }
                    .multilineTextAlignment(.center)
                    KartuPertanyaan(judul: "Latihannya membantu?") {
                        ForEach([Respons.membantu, .biasa, .kurangCocok, .takNyaman], id: \.self) { satu in
                            Kepingan(judul: satu.nama, terpilih: satu == respons) { respons = satu }
                        }
                    }
                    if dariAjakan {
                        KartuPertanyaan(judul: "Ajakannya datang di waktu yang pas?") {
                            Kepingan(judul: "Waktunya pas", terpilih: ketepatan == .pas) { ketepatan = .pas }
                            Kepingan(judul: "Kurang pas", terpilih: ketepatan == .kurangPas) {
                                ketepatan = .kurangPas
                            }
                        }
                    }
                    Text(
                        dariAjakan
                            ? "Jawaban pertama untuk memilih latihan, yang kedua untuk memilih waktu ajakan."
                            : "Jawabanmu dipakai untuk memilih latihan berikutnya."
                    )
                    .gayaKeterangan()
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 8) {
                Button("Simpan tanggapan") { kirim(respons ?? .dilewati, ketepatan) }
                    .buttonStyle(.pilTinta)
                    .disabled(respons == nil && ketepatan == nil)
                Button("Lewati") { kirim(.dilewati, nil) }.buttonStyle(.pilTenang)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)
        }
        .background { LatarAwan() }
        .sensoryFeedback(.selection, trigger: respons)
        .sensoryFeedback(.selection, trigger: ketepatan)
    }
}

struct KartuPertanyaan<Isi: View>: View {
    let judul: LocalizedStringKey
    @ViewBuilder let isi: Isi

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(judul)
                .font(.body.weight(.semibold))
                .foregroundStyle(Color(.teksUtama))
                .accessibilityAddTraits(.isHeader)
            SusunanAlir(jarakBaris: 8) { isi }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .kartu(radius: Ukuran.radiusKartu)
    }
}
