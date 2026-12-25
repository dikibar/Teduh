import SwiftUI
import TeduhCore

struct SimpanJurnalView: View {
    let bagian: [Jurnal.Bagian]
    let tanggal: Date
    let kembali: () -> Void
    let simpan: () -> Void
    let buang: () -> Void

    var body: some View {
        LayarSesi(judul: "Jurnal terpandu", tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Tulisannya mau disimpan?")
                        .gayaJudul()
                    Text("Pilihan ini untuk tulisan yang ini saja.")
                        .gayaKeterangan()
                }
                .padding(.horizontal, 8)
                VStack(alignment: .leading, spacing: 12) {
                    Text(tanggal, format: .hariTanggal)
                        .gayaKeterangan()
                    ForEach(Array(bagian.enumerated()), id: \.offset) { _, satu in
                        Text(satu.jawaban).font(.callout).foregroundStyle(Color(.teksUtama))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .kartu(radius: Ukuran.radiusKartu)
                VStack(alignment: .leading, spacing: 12) {
                    BarisInfo(
                        gambar: .ikonBook,
                        teks: Text("Kalau disimpan, hanya kamu yang bisa membacanya di Jurnal tersimpan."))
                    BarisInfo(gambar: .ikonX, teks: Text("Kalau tidak, tulisanmu langsung dibuang."))
                    BarisInfo(
                        gambar: .ikonEye,
                        teks: Text("Apa pun pilihanmu, tulisan ini tidak dipakai untuk memilih latihan."))
                }
                .padding(.horizontal, 8)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Spacer(minLength: 0)
        } bawah: {
            Button("Simpan di iPhone", action: simpan).buttonStyle(.pilTinta)
            Button("Selesai tanpa menyimpan", action: buang).buttonStyle(.pilGaris)
        }
    }
}
