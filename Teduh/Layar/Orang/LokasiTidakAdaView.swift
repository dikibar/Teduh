import SwiftUI
import TeduhCore

struct LokasiTidakAdaView: View {
    let tutup: () -> Void
    let lanjut: () -> Void

    var body: some View {
        LayarSesi(silang: true, warna: Color(.mentega), tutup: tutup) {
        } isi: {
            PanggungTokoh(tokoh: .tokohOrang, lebar: 192).padding(.vertical, 20)
            VStack(spacing: 14) {
                JudulTengah(
                    judul: Text("Lokasimu belum bisa dibagikan"),
                    keterangan: Text(
                        "iPhone ini sedang tidak terhubung. Pesanmu tetap bisa dikirim tanpa lokasi."))
                VStack(alignment: .leading, spacing: 12) {
                    BarisInfo(
                        gambar: .ikonOffline,
                        teks: Text("Saat koneksi kembali, Teduh tidak mengirim apa pun sendiri."))
                    BarisInfo(
                        gambar: .ikonLock, teks: Text("Lokasi baru terkirim kalau kamu yang memulai lagi."))
                }
                .padding(20)
                .kartu(radius: Ukuran.radiusKartu)
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 12)
        } bawah: {
            Button("Lanjut tanpa lokasi", action: lanjut).buttonStyle(.pilTinta)
            Button("Batal", action: tutup).buttonStyle(.pilGaris)
        }
    }
}
