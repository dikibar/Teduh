import SwiftUI
import TeduhCore

struct BantuanJamView: View {
    let orang: OrangTepercaya?
    let kembali: () -> Void
    let darurat: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                NavigationLink(value: Tujuan.healing119) {
                    BarisJam(judul: Text(verbatim: "Healing119"), keterangan: Text("119 ext. 8, 24 jam")) {
                        LencanaJam(warna: .lavender) { IkonLencana(gambar: .ikonPhone) }
                    }
                }
                if let orang {
                    NavigationLink(value: Tujuan.hubungi(orang)) {
                        BarisJam(judul: Text(verbatim: orang.nama), keterangan: Text("Telepon atau pesan")) {
                            LencanaJam(warna: .mint) { IkonLencana(gambar: .ikonHeart) }
                        }
                    }
                }
                Button(action: darurat) {
                    BarisJam(judul: Text("Darurat, 119"), keterangan: Text("Ambulans")) {
                        LencanaJam(warna: .mawar) { IkonLencana(gambar: .ikonMedic) }
                    }
                }
            }
            .buttonStyle(.barisJam)
        }
        .judulJam("Bantuan", kembali: kembali)
    }
}
