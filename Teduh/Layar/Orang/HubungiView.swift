import SwiftUI
import TeduhCore

struct HubungiView: View {
    let orang: OrangTepercaya
    @State var cara: AlurOrang.Cara
    @Binding var pesan: String
    let kembali: () -> Void
    let lokasi: () -> Void
    let kirim: () -> Void
    let telepon: () -> Void

    var body: some View {
        LayarSesi(judul: "Hubungi \(orang.nama)", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(spacing: 16) {
                KepalaOrang(orang: orang)
                HStack(spacing: 8) {
                    Kepingan(judul: "Kirim pesan", terpilih: cara == .pesan) { cara = .pesan }
                    Kepingan(judul: "Telepon", terpilih: cara == .telepon) { cara = .telepon }
                }
                if cara == .pesan {
                    KolomPesan(judul: "Pesan", teks: $pesan)
                    Button(action: lokasi) {
                        BarisLencana(
                            gambar: .ikonPin, judul: Text("Lokasi tidak disertakan"),
                            keterangan: Text("Tambahkan kalau kamu mau.")
                        ) { Panah() }
                    }
                    .buttonStyle(.tekan)
                    BarisInfo(
                        gambar: .ikonShield, teks: Text("Detak jantung dan jurnalmu tidak ikut terkirim."))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            Spacer(minLength: 0)
        } bawah: {
            Text(
                cara == .pesan
                    ? "Pesannya belum terkirim sampai kamu menekan Kirim di aplikasi Pesan."
                    : "Aplikasi Telepon akan terbuka."
            )
            .gayaKeterangan()
            .multilineTextAlignment(.center)
            if cara == .pesan {
                Button(action: kirim) { LabelPil(judul: "Lanjut ke Pesan", gambar: .ikonMessage) }
                    .buttonStyle(.pilTinta)
            } else {
                Button(action: telepon) { LabelPil(judul: "Telepon \(orang.nama)", gambar: .ikonPhone) }
                    .buttonStyle(.pilTinta)
            }
        }
    }
}
