import SwiftUI
import TeduhCore

/// Dibuka dari notifikasi di jam yang dipilih pengguna sendiri.
struct JedaSebentarView: View {
    let aktivitas: Aktivitas
    let jam: JamPilihan?
    let waktu: WaktuAdegan
    let tutup: () -> Void
    let mulai: (Aktivitas) -> Void
    let pilihLain: () -> Void

    var body: some View {
        LayarAdegan(tutup: tutup) {
            PanggungAdegan(adegan: .tempat(.pohon, waktu)) {
                ZStack(alignment: .topLeading) {
                    Color.clear
                    BayanganTokoh(
                        warna: Color(.bayangRumput).opacity(waktu == .malam ? 0.6 : 0.4),
                        ukuran: CGSize(width: 158, height: 18), kabur: 8
                    )
                    .offset(x: 118, y: 470)
                    TokohHidup(tokoh: aktivitas.karakter, lebar: 210).offset(x: 92, y: 290)
                }
                .accessibilityHidden(true)
            }
        } bawah: {
            KartuAdegan(judul: Text("Mau jeda sebentar?"), keterangan: jam.map { Text($0.asal) }) {
                Button {
                    mulai(aktivitas)
                } label: {
                    LabelPil(judul: "Mulai \(String(localized: aktivitas.nama))", gambar: .ikonPlay)
                }
                .buttonStyle(.pilTinta)
                Button("Pilih yang lain", action: pilihLain).buttonStyle(.pilGaris)
            }
            Button(action: tutup) { Text("Nggak sekarang").foregroundStyle(Color(.diAtasLavender)) }
                .buttonStyle(.pilTerang)
        }
        .preference(key: AtasGelap.self, value: true)
    }
}
