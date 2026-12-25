import SwiftUI
import WatchKit

/// Tampilan panjang notifikasi. Netral seperti di iPhone; tombol buka dan tutup ditambahkan sistem.
struct NotifikasiAjakan: View {
    enum Jenis { case detak, jamPilihan, bekal }
    let jenis: Jenis

    var body: some View {
        VStack(spacing: 8) {
            switch jenis {
            case .detak:
                Tokoh(karakter: .napas, lebar: 38)
                    .frame(width: 52, height: 52)
                    .background(Color(.lavender), in: .circle)
                Text("Mau jeda sebentar?").font(.headline)
            case .jamPilihan:
                Tokoh(karakter: .napas, lebar: 58)
                Text("Mau jeda sebentar?").font(.headline)
            case .bekal:
                Tokoh(karakter: .bekal, lebar: 72)
                VStack(spacing: 4) {
                    Text("Pengingat darimu").keteranganJam()
                    Text("Bekalmu sudah siap").font(.headline)
                }
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
    }
}

final class PengendaliAjakan: WKUserNotificationHostingController<NotifikasiAjakan> {
    override var body: NotifikasiAjakan { NotifikasiAjakan(jenis: .detak) }
}

final class PengendaliJam: WKUserNotificationHostingController<NotifikasiAjakan> {
    override var body: NotifikasiAjakan { NotifikasiAjakan(jenis: .jamPilihan) }
}

final class PengendaliBekal: WKUserNotificationHostingController<NotifikasiAjakan> {
    override var body: NotifikasiAjakan { NotifikasiAjakan(jenis: .bekal) }
}
