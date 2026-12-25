import SwiftUI
import TeduhAplikasi
import TeduhCore

struct SetelahPesanView: View {
    @Environment(RuangTeduh.self) private var ruang
    let orang: OrangTepercaya
    let aktivitas: Aktivitas
    let buka: () -> Void
    let tutup: () -> Void
    let mulai: (Aktivitas) -> Void

    var body: some View {
        LayarSesi(silang: true, warna: Color(.lavender), tutup: tutup) {
        } isi: {
            PanggungTokoh(tokoh: .tokohOrang, lebar: 192).padding(.vertical, 16)
            VStack(alignment: .leading, spacing: 14) {
                JudulTengah(
                    judul: Text("Cek pesanmu untuk \(orang.nama)"),
                    keterangan: Text(
                        "Teduh cuma membukakan aplikasi Pesan, jadi tidak tahu pesan atau lokasimu sudah terkirim atau belum."
                    ))
                JudulBagian(judul: "Sambil menunggu, mau coba ini?").padding(.top, 6)
                Button {
                    mulai(aktivitas)
                } label: {
                    BarisBergambar(aktivitas: aktivitas, keterangan: aktivitas.keterangan(ruang))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 12)
        } bawah: {
            Button(action: buka) { LabelPil(judul: "Buka Pesan lagi", gambar: .ikonMessage) }
                .buttonStyle(.pilTinta)
            Button("Selesai", action: tutup).buttonStyle(.pilGaris)
        }
    }
}
