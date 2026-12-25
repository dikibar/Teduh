import SwiftUI
import TeduhCore

/// Setelah sebuah latihan terasa tidak nyaman, pengguna memutuskan apakah latihan itu masih disarankan.
struct JarangSarankanView: View {
    let aktivitas: Aktivitas
    let tutup: () -> Void
    /// `nil` berarti tetap disarankan.
    let simpan: (PenguranganSaran?) -> Void
    @State private var pilihan: PenguranganSaran? = .jangan

    var body: some View {
        LayarSesi(
            silang: true, warna: aktivitas.langit, tinggiWarna: 420, bawahTergulir: true, tutup: tutup
        ) {
        } isi: {
            PanggungTokoh(tokoh: aktivitas.karakter, lebar: 192, ringkas: true)
            VStack(spacing: 10) {
                JudulTengah(
                    judul: Text("\(String(localized: aktivitas.nama)) mau disarankan lagi?"),
                    keterangan: Text("Kamu tetap bisa membukanya sendiri."))
                BarisPilihan(
                    judul: "Jangan sarankan dulu",
                    keterangan: pilihan == .jangan ? "Teduh mulai dari latihan lain" : nil,
                    terpilih: pilihan == .jangan
                ) { withAnimation(.pilih) { pilihan = .jangan } }
                BarisPilihan(judul: "Sesekali saja", terpilih: pilihan == .sesekali) {
                    withAnimation(.pilih) { pilihan = .sesekali }
                }
                BarisPilihan(judul: "Tetap sarankan", terpilih: pilihan == nil) {
                    withAnimation(.pilih) { pilihan = nil }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            Spacer(minLength: 12)
        } bawah: {
            Button("Simpan") { simpan(pilihan) }.buttonStyle(.pilTinta)
        }
        .sensoryFeedback(.selection, trigger: pilihan)
    }
}
