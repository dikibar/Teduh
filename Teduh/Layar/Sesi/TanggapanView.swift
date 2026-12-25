import SwiftUI
import TeduhCore

/// Tidak pernah menghalangi: sesi sudah tercatat dan tanggapan bisa dilewati.
struct TanggapanView: View {
    let aktivitas: Aktivitas
    let kirim: (Respons) -> Void
    @State private var respons: Respons?

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 12) {
                    Image(aktivitas.tokoh)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 149)
                        .accessibilityHidden(true)
                    VStack(spacing: 4) {
                        Text("Sudah selesai")
                            .font(.title.bold())
                            .foregroundStyle(Color(.teksUtama))
                            .accessibilityAddTraits(.isHeader)
                        Text("Boleh cerita sedikit? Nggak wajib, kok.")
                            .font(.subheadline)
                            .foregroundStyle(Color(.teksKedua))
                    }
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 8)
                    KartuPertanyaan(judul: "Latihannya membantu?") {
                        ForEach([Respons.membantu, .biasa, .kurangCocok], id: \.self) { satu in
                            Kepingan(judul: satu.nama, terpilih: satu == respons) { respons = satu }
                        }
                    }
                    Text("Jawabanmu dipakai untuk memilih latihan berikutnya.")
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }
            VStack(spacing: 4) {
                Button("Simpan tanggapan") { kirim(respons ?? .dilewati) }
                    .buttonStyle(.pilTinta)
                    .disabled(respons == nil)
                    .opacity(respons == nil ? 0.4 : 1)
                Button("Lewati") { kirim(.dilewati) }.buttonStyle(.pilTenang)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)
        }
        .background { LatarAwan() }
    }
}

struct KartuPertanyaan<Isi: View>: View {
    let judul: LocalizedStringKey
    @ViewBuilder let isi: Isi

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(judul)
                .font(.callout.weight(.semibold))
                .foregroundStyle(Color(.teksUtama))
                .accessibilityAddTraits(.isHeader)
            SusunanAlir { isi }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .kartu(radius: 24)
    }
}
