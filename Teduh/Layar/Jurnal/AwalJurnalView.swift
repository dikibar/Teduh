import SwiftUI
import TeduhCore

struct AwalJurnalView: View {
    let tutup: () -> Void
    let mulai: () -> Void
    let lihat: (() -> Void)?

    var body: some View {
        LayarSesi(judul: "Jurnal terpandu", warna: Color(.langitJurnal), tutup: tutup) {
        } isi: {
            PanggungTokoh(tokoh: .tokohJurnal, lebar: 192).padding(.vertical, 16)
            VStack(spacing: 14) {
                JudulTengah(
                    judul: Text("Kita mulai dari\nsatu pertanyaan"),
                    keterangan: Text("Boleh dilewati, boleh berhenti kapan saja."))
                VStack(alignment: .leading, spacing: 12) {
                    BarisInfo(
                        gambar: .ikonEye,
                        teks: Text("Pertanyaannya sudah ada di iPhone. Tidak ada AI yang membaca tulisanmu."))
                    BarisInfo(
                        gambar: .ikonInfo,
                        teks: Text(
                            "Selama menulis, belum ada yang tersimpan. Kalau aplikasi tertutup, tulisanmu bisa hilang."
                        ))
                    BarisInfo(
                        gambar: .ikonLock,
                        teks: Text("Di akhir nanti, kamu yang memilih mau disimpan di iPhone atau tidak."))
                }
                .padding(20)
                .kartu(radius: Ukuran.radiusKartu)
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 12)
        } bawah: {
            Button("Mulai menulis", action: mulai).buttonStyle(.pilTinta)
            if let lihat { Button("Lihat jurnal tersimpan", action: lihat).buttonStyle(.pilGaris) }
        }
    }
}
