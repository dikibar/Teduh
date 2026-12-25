import SwiftUI
import TeduhCore
import WatchKit

/// Jenisnya dipilih lagi di Pesan. Selalu mulai dari pin.
struct LokasiJam: View {
    let orang: OrangTepercaya
    @State private var satuJam = false
    @State private var pesanDibuka = false

    var body: some View {
        if pesanDibuka {
            CekPesanView(orang: orang)
        } else {
            ScrollView {
                VStack(spacing: 6) {
                    Text("Kirim ke \(orang.nama)").font(.footnote).foregroundStyle(Color(.teksLembut))
                    pilihan("Pin sekali kirim", "Titik tidak bergerak", terpilih: !satuJam) {
                        withAnimation(.pilih) { satuJam = false }
                    }
                    pilihan("Langsung 1 jam", "Hanya untuk kali ini", terpilih: satuJam) {
                        withAnimation(.pilih) { satuJam = true }
                    }
                    Button("Lanjut ke Pesan") {
                        if let alamat = orang.alamatPesan() {
                            WKApplication.shared().openSystemURL(alamat)
                            pesanDibuka = true
                        }
                    }
                    .buttonStyle(.krem)
                    .padding(.top, 4)
                    Text(
                        satuJam
                            ? "Di Pesan, cek penerimanya lalu pilih 1 jam."
                            : "Di Pesan, cek penerimanya lalu pilih pin."
                    )
                    .font(.footnote)
                    .foregroundStyle(Color(.teksLembut))
                    .multilineTextAlignment(.center)
                }
            }
            .judulJam("Lokasi")
        }
    }

    private func pilihan(
        _ judul: LocalizedStringKey, _ keterangan: LocalizedStringKey, terpilih: Bool,
        aksi: @escaping () -> Void
    ) -> some View {
        Button(action: aksi) {
            VStack(alignment: .leading, spacing: 0) {
                Text(judul)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(terpilih ? Color(.diAtasLavender) : Color(.krem))
                Text(keterangan)
                    .font(.footnote)
                    .foregroundStyle(terpilih ? Color(.diAtasLavender) : Color(.teksLembut))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .frame(minHeight: 52)
            .background(terpilih ? Color(.lavender) : Color(.timbul), in: .rect(cornerRadius: 18))
        }
        .buttonStyle(.barisJam)
        .accessibilityAddTraits(terpilih ? .isSelected : [])
    }
}
