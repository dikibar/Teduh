import SwiftUI
import TeduhCore

struct BacaJurnalView: View {
    let jurnal: Jurnal
    let kembali: () -> Void
    let jadikanBekal: () -> Void
    let titip: () -> Void
    let hapus: () -> Void
    @State private var menghapus = false

    private var tanggal: String { jurnal.dibuat.formatted(.dateTime.day().month(.wide)) }

    var body: some View {
        LayarSesi(judul: "\(tanggal)", warna: Color(.langitJurnal), tinggiWarna: 420, tutup: kembali) {
            TombolBulat(judul: "Hapus jurnal", gambar: Image(.ikonTrash)) { menghapus = true }
        } isi: {
            VStack(spacing: 14) {
                PanggungTokoh(tokoh: .jurnal, lebar: 144, ringkas: true).frame(height: 132)
                HalamanJurnal {
                    ForEach(Array(jurnal.bagian.enumerated()), id: \.offset) { nomor, satu in
                        VStack(alignment: .leading, spacing: 6) {
                            if nomor > 0 { Text(satu.pertanyaan).gayaKeterangan() }
                            Text(satu.jawaban)
                                .font(nomor == 0 ? .body.weight(.semibold) : .body)
                                .foregroundStyle(Color(.teksUtama))
                                .textSelection(.enabled)
                        }
                    }
                }
                LanjutanJurnal(judulTitip: "Titip ke nanti", jadikanBekal: jadikanBekal, titip: titip)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
            Spacer(minLength: 0)
        } bawah: {
        }
        .lembar($menghapus) {
            LembarHapusJurnal(tanggal: tanggal, batal: { menghapus = false }) {
                menghapus = false
                hapus()
            }
        }
    }
}

struct LembarHapusJurnal: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let tanggal: String
    let batal: () -> Void
    let hapus: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            if !ukuranTeks.isAccessibilitySize {
                Image(.tokohJurnal).resizable().scaledToFit().frame(height: 88).accessibilityHidden(true)
            }
            JudulTengah(
                judul: Text("Hapus jurnal \(tanggal)?"),
                keterangan: Text("Jurnal ini hilang dari iPhone dan tidak bisa dikembalikan.")
            )
            .padding(.vertical, 8)
            Button("Hapus jurnal", action: hapus).buttonStyle(.pilBahaya)
            Button("Batal", action: batal).buttonStyle(.pilGaris)
        }
    }
}
