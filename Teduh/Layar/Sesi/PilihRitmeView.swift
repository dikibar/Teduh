import SwiftUI
import TeduhCore

struct PilihRitmeView: View {
    @Binding var pilihan: PengaturanNapas
    let tutup: () -> Void
    let mulai: () -> Void
    let ritmeSendiri: () -> Void

    var body: some View {
        LayarSesi(judul: "Latihan napas", warna: Color(.langitNapas), tutup: tutup) {
        } isi: {
            PanggungTokoh(tokoh: .napas, lebar: 162).padding(.top, -8)
            VStack(alignment: .leading, spacing: 9) {
                Text("Mau ritme yang mana?")
                    .gayaJudul()
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                ForEach(RitmeNapas.allCases) { satu in
                    BarisPilihan(
                        judul: satu.nama, keterangan: satu.rincian(pilihan.buatan),
                        terpilih: satu == pilihan.ritme
                    ) {
                        pilihan.ritme = satu
                        if satu == .sendiri { ritmeSendiri() }
                    }
                }
                SusunanAlir {
                    ForEach(PengaturanNapas.pilihanMenit, id: \.self) { satu in
                        Kepingan(judul: "\(satu) menit", terpilih: satu == pilihan.menit) {
                            pilihan.menit = satu
                        }
                    }
                }
                .padding(.top, 6)
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 12)
        } bawah: {
            Text("Kalau nggak nyaman, berhenti kapan saja boleh.")
                .gayaKeterangan()
                .multilineTextAlignment(.center)
            Button("Mulai latihan", action: mulai).buttonStyle(.pilTinta)
        }
        .sensoryFeedback(.selection, trigger: pilihan)
    }
}
