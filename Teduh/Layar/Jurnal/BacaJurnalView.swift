import SwiftUI
import TeduhCore

struct BacaJurnalView: View {
    let jurnal: Jurnal
    let kembali: () -> Void
    let hapus: () -> Void
    @State private var menghapus = false

    private var tanggal: String { jurnal.dibuat.formatted(.dateTime.day().month(.wide)) }

    var body: some View {
        LayarSesi(judul: "\(tanggal)", tutup: kembali) {
            TombolBulat(judul: "Hapus jurnal", gambar: Image(.ikonTrash)) { menghapus = true }
        } isi: {
            VStack(alignment: .leading, spacing: 20) {
                ForEach(Array(jurnal.bagian.enumerated()), id: \.offset) { _, satu in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(satu.pertanyaan).gayaKeterangan()
                        Text(satu.jawaban).font(.callout).foregroundStyle(Color(.teksUtama)).textSelection(
                            .enabled)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)
            .padding(.vertical, 24)
            Spacer(minLength: 0)
        } bawah: {
        }
        .sheet(isPresented: $menghapus) { HapusJurnalView(tanggal: tanggal, hapus: hapus) }
    }
}
