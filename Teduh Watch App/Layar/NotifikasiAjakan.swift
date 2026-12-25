import SwiftUI
import TeduhCore
import UserNotifications
import WatchKit

/// Tampilan panjang notifikasi. Netral seperti di iPhone; tombol Buka dan Tutup ditambahkan sistem.
final class PengendaliAjakan: WKUserNotificationHostingController<NotifikasiAjakan> {
    override var body: NotifikasiAjakan { NotifikasiAjakan() }
}

struct NotifikasiAjakan: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(.tokohNapas)
                .resizable()
                .scaledToFit()
                .frame(width: 38)
                .frame(width: 52, height: 52)
                .background(Color(.lavender), in: .circle)
                .accessibilityHidden(true)
            Text("Mau jeda sebentar?").font(.headline).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
    }
}
