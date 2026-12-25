import SwiftUI
import TeduhAplikasi
import TeduhCore
import WatchKit

struct DaftarOrangJam: View {
    @Environment(RuangJam.self) private var ruang

    private let warna: [LencanaJam<Text>.Warna] = [.lavender, .aprikot, .mint]

    var body: some View {
        if ruang.orang.isEmpty {
            LayarJam(judul: "Hubungi") {
                Tokoh(karakter: .orang, lebar: 62)
                Text("Tambahkan orang tepercaya di iPhone. Setelah itu, namanya muncul di sini.")
                    .font(.footnote.weight(.medium))
            } bawah: {
            }
        } else {
            ScrollView {
                VStack(spacing: 6) {
                    ForEach(Array(ruang.orang.enumerated()), id: \.element.id) { nomor, satu in
                        NavigationLink(value: Tujuan.hubungi(satu)) {
                            BarisJam(
                                judul: Text(verbatim: satu.nama),
                                keterangan: satu.hubungan.isEmpty ? nil : Text(verbatim: satu.hubungan)
                            ) {
                                LencanaJam(warna: warna[nomor % warna.count]) {
                                    Text(verbatim: satu.inisial).font(.system(size: 16, weight: .semibold))
                                }
                            }
                        }
                        .buttonStyle(.barisJam)
                    }
                }
            }
            .judulJam("Hubungi")
        }
    }
}
