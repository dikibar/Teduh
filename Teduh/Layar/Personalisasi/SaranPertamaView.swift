import SwiftUI
import TeduhCore

struct SaranPertamaView: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let aktivitas: Aktivitas
    let napasKurangNyaman: Bool
    let mulai: () -> Void
    let pilihLain: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !ukuranTeks.isAccessibilitySize {
                        GambarAktivitas(aktivitas: aktivitas, langitPenuh: true)
                            .aspectRatio(353 / 264, contentMode: .fit)
                            .clipShape(.rect(cornerRadius: Ukuran.radiusBesar))
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Kita mulai dari \(String(localized: aktivitas.nama))")
                            .gayaJudul()
                        alasan
                            .gayaKeterangan()
                    }
                    .padding(.horizontal, 8)
                    HStack(spacing: 16) {
                        Image(.ikonSliders)
                            .resizable()
                            .frame(width: 22, height: 22)
                            .foregroundStyle(Color(.diAtasLavender))
                            .accessibilityHidden(true)
                        Text("Saran ini dari 6 jawabanmu. Kalau berubah pikiran, ubah saja di Profil.")
                            .gayaKeterangan()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(18)
                    .kartu()
                }
                .padding(20)
            }
            VStack(spacing: 10) {
                Button("Mulai \(String(localized: aktivitas.nama))", action: mulai).buttonStyle(.pilTinta)
                Button("Pilih yang lain", action: pilihLain).buttonStyle(.pilGaris)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background(Color(.latarTeduh))
    }

    private var alasan: Text {
        switch aktivitas {
        case .amatiSekitar:
            napasKurangNyaman
                ? Text(
                    "Kamu bilang fokus ke napas kurang nyaman. Di sini, kamu cukup melihat, menyentuh, dan mendengar."
                )
                : Text("Kamu cukup melihat, menyentuh, dan mendengar yang ada di sekitarmu.")
        case .aturNapas: Text("Kamu bilang nyaman fokus ke napas. Ritmenya bisa kamu pilih sendiri.")
        case .getaranTenang:
            Text("Kamu suka getaran. Buka Teduh di Apple Watch dan rasakan di pergelangan tangan.")
        case .relaksasiOtot: Text("Tegangkan sebentar, lalu lemaskan, satu bagian tubuh setiap kali.")
        case .suaraTenang: Text("Pilih suara yang kamu suka, lalu dengarkan selama yang kamu mau.")
        case .jurnal: Text("Kamu suka menulis. Teduh menemani dengan pertanyaan pendek.")
        case .pesanDiri, .orangTepercaya: Text("Dipilih dari jawabanmu.")
        }
    }
}
