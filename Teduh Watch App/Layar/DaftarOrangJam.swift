import SwiftUI
import TeduhAplikasi
import TeduhCore
import WatchKit

struct DaftarOrangJam: View {
    @Environment(RuangJam.self) private var ruang

    var body: some View {
        if ruang.orang.isEmpty {
            LayarJam(judul: "Hubungi") {
                Tokoh(gambar: .tokohOrang, tinggi: 50)
                Text("Tambahkan orang tepercaya di iPhone. Setelah itu, namanya muncul di sini.")
                    .font(.footnote.weight(.medium))
            } bawah: {
            }
        } else {
            ScrollView {
                VStack(spacing: 6) {
                    ForEach(Array(ruang.orang.enumerated()), id: \.element.id) { nomor, satu in
                        NavigationLink(value: Tujuan.hubungi(satu)) { BarisOrang(orang: satu, nomor: nomor) }
                            .buttonStyle(.plain)
                    }
                }
            }
            .judulJam("Hubungi")
        }
    }
}

private struct BarisOrang: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let orang: OrangTepercaya
    let nomor: Int

    private var warna: (latar: Color, depan: Color) {
        switch nomor % 3 {
        case 0: (Color(.lavender), Color(.diAtasLavender))
        case 1: (Color(.avatarAprikot), Color(.diAtasAprikot))
        default: (Color(.avatarMint), Color(.diAtasMint))
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            if !ukuranTeks.isAccessibilitySize {
                Text(orang.inisial)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(warna.depan)
                    .frame(width: 34, height: 34)
                    .background(warna.latar, in: .circle)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(orang.nama).font(.body.weight(.medium)).foregroundStyle(Color(.krem))
                if !orang.hubungan.isEmpty {
                    Text(orang.hubungan).font(.footnote).foregroundStyle(Color(.teksLembut))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .frame(minHeight: 52)
        .background(Color(.timbul), in: .rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}
