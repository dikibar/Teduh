import SwiftUI
import TeduhCore

struct PilihLokasiView: View {
    let orang: OrangTepercaya
    let kembali: () -> Void
    let pin: () -> Void
    let langsung: () -> Void
    let tanpa: () -> Void
    /// Selalu kembali ke pin setiap kali layar ini dibuka.
    @State private var satuJam = false

    var body: some View {
        LayarSesi(judul: "Bagikan lokasi", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 11) {
                GambarPeta(gambar: .peta)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Kirim lokasimu ke \(orang.nama)?")
                        .gayaJudul()
                    Text("Teduh selalu tanya dulu setiap kali.")
                        .gayaKeterangan()
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                BarisPilihan(
                    judul: "Pin sekali kirim",
                    keterangan:
                        "\(orang.nama) melihat posisimu saat dikirim saja. Titiknya tidak ikut bergerak.",
                    terpilih: !satuJam
                ) { satuJam = false }
                BarisPilihan(
                    judul: "Lokasi langsung selama 1 jam",
                    keterangan: "Hanya kali ini. Bisa berhenti kapan saja.", terpilih: satuJam
                ) { satuJam = true }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Spacer(minLength: 0)
        } bawah: {
            if !satuJam {
                Text("Di aplikasi Pesan, cek lagi penerimanya dan pilih pin.")
                    .gayaKeterangan()
                    .multilineTextAlignment(.center)
            }
            Button(action: satuJam ? langsung : pin) {
                LabelPil(
                    judul: satuJam ? "Lanjut" : "Lanjut ke Pesan", gambar: satuJam ? .ikonPin : .ikonMessage)
            }
            .buttonStyle(.pilTinta)
            Button("Kirim pesan tanpa lokasi", action: tanpa).buttonStyle(.pilTenang)
        }
    }
}
