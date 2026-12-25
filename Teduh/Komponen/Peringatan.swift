import SwiftUI

extension View {
    /// Dipakai di setiap tempat yang menyalakan data detak.
    func peringatanDetakGagal(_ tampil: Binding<Bool>, sesudah: @escaping () -> Void = {}) -> some View {
        alert("Data detak belum bisa dinyalakan", isPresented: tampil) {
            Button("Mengerti", action: sesudah)
        } message: {
            Text("Apple Health belum bisa dibuka. Kamu bisa mencobanya lagi nanti di Profil.")
        }
    }

    /// Izin yang ditolak hanya bisa diubah pengguna di Pengaturan iPhone.
    func peringatanNotifikasiMati(_ tampil: Binding<Bool>) -> some View {
        modifier(PeringatanNotifikasiMati(tampil: tampil))
    }
}

private struct PeringatanNotifikasiMati: ViewModifier {
    @Environment(\.openURL) private var bukaAlamat
    @Binding var tampil: Bool

    func body(content: Content) -> some View {
        content.alert("Notifikasi dimatikan di iPhone", isPresented: $tampil) {
            Button("Buka Pengaturan") {
                if let alamat = URL(string: UIApplication.openNotificationSettingsURLString) {
                    bukaAlamat(alamat)
                }
            }
            Button("Nanti saja", role: .cancel) {}
        } message: {
            Text("Nyalakan notifikasi Teduh di Pengaturan, lalu coba lagi.")
        }
    }
}
