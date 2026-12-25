import SwiftUI
import TeduhCore

struct LokasiLangsungView: View {
    let orang: OrangTepercaya
    let kembali: () -> Void
    let lanjut: () -> Void

    var body: some View {
        LayarSesi(judul: "Bagikan lokasi", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 12) {
                GambarPeta(gambar: .petaLangsung)
                Text("\(orang.nama) bisa mengikuti lokasimu selama 1 jam")
                    .gayaJudul()
                    .padding(.horizontal, 8)
                VStack(spacing: 14) {
                    baris("Penerima", Text(orang.nama))
                    baris("Jenis", Text("Lokasi langsung"))
                    baris("Durasi", Text("1 jam"))
                }
                .padding(20)
                .kartu(radius: Ukuran.radiusKartu)
                VStack(alignment: .leading, spacing: 10) {
                    BarisInfo(
                        gambar: .ikonMessage,
                        teks: Text("Di aplikasi Pesan, cek lagi penerimanya dan pilih durasi 1 jam."))
                    BarisInfo(
                        gambar: .ikonStop,
                        teks: Text(
                            "Mau berhenti lebih awal? Buka percakapan \(orang.nama) di Pesan, lalu hentikan berbagi lokasi."
                        ))
                    BarisInfo(
                        gambar: .ikonPin, teks: Text("Lain kali, Teduh tetap mulai dari pin sekali kirim."))
                }
                .padding(.horizontal, 8)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Spacer(minLength: 0)
        } bawah: {
            Button(action: lanjut) { LabelPil(judul: "Lanjut ke Pesan", gambar: .ikonMessage) }
                .buttonStyle(.pilTinta)
            Button("Pakai pin sekali kirim", action: kembali).buttonStyle(.pilGaris)
        }
    }

    private func baris(_ judul: LocalizedStringKey, _ nilai: Text) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(judul).gayaKeterangan()
            Spacer(minLength: 0)
            nilai
                .font(.callout.weight(.semibold))
                .foregroundStyle(Color(.teksUtama))
                .multilineTextAlignment(.trailing)
        }
        .accessibilityElement(children: .combine)
    }
}
