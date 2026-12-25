import SwiftUI
import TeduhAplikasi
import TeduhCore

struct DaftarBekalJam: View {
    @Environment(RuangJam.self) private var ruang

    private let warna: [(latar: Color, depan: Color)] = [
        (Color(.avatarAprikot), Color(.diAtasAprikot)), (Color(.toska), Color(.diAtasToska)),
        (Color(.mawar), Color(.diAtasMawar)),
    ]

    var body: some View {
        if ruang.bekal.isEmpty {
            LayarJam(judul: "Bekal") {
                Tokoh(karakter: .bekal, lebar: 72)
                Text("Susun bekal di iPhone, lalu nyalakan Simpan di Watch.").font(.footnote.weight(.medium))
            } bawah: {
            }
        } else {
            ScrollView {
                VStack(spacing: 6) {
                    // Gagang rantang di atas susunnya.
                    Capsule().fill(Color(.gagang)).frame(width: 72, height: 10).accessibilityHidden(true)
                    ForEach(Array(ruang.bekal.enumerated()), id: \.element.id) { nomor, satu in
                        NavigationLink(value: Tujuan.bekal(satu)) { susun(satu, warna[nomor % warna.count]) }
                            .buttonStyle(.barisJam)
                    }
                }
            }
            .judulJam("Bekal")
        }
    }

    private func susun(_ satu: Bekal, _ warna: (latar: Color, depan: Color)) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Kalau \(satu.kalau.ringkas)").font(.footnote.weight(.medium)).foregroundStyle(warna.depan)
            Text(satu.aku.nama).font(.body.weight(.semibold)).foregroundStyle(Color(.tintaJam))
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, minHeight: 37, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(warna.latar, in: .rect(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}
