import SwiftUI

struct PilihCaraMenulisView: View {
    let tutup: () -> Void
    let terarah: () -> Void
    let bebas: () -> Void
    let tersimpan: () -> Void

    var body: some View {
        LayarSesi(judul: "Jurnal", warna: Color(.langitJurnal), tinggiWarna: 420, tutup: tutup) {
            TombolBulat(judul: "Jurnal tersimpan", gambar: Image(.ikonBook), aksi: tersimpan)
        } isi: {
            PanggungTokoh(tokoh: .jurnal, lebar: 192, ringkas: true)
            VStack(spacing: 12) {
                Text("Mau menulis kayak gimana?")
                    .gayaJudul()
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 230)
                    .padding(.vertical, 6)
                PilihanBesar(
                    gambar: .ikonArrowRight, judul: "Dipandu tiga langkah",
                    keterangan: "Dari khawatir ke satu hal kecil", warna: Color(.lavender),
                    warnaKeterangan: Color(.diAtasLavender), aksi: terarah)
                PilihanBesar(
                    gambar: .ikonPencil, judul: "Tulis bebas", keterangan: "Pertanyaannya boleh dilewati",
                    aksi: bebas)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            Spacer(minLength: 12)
        } bawah: {
            BarisInfo(
                gambar: .ikonLock, teks: Text("Tersimpan hanya kalau kamu memilih menyimpannya.")
            )
            .padding(.horizontal, 8)
        }
    }
}
