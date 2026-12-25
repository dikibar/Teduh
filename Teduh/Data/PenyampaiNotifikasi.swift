import TeduhAplikasi
import TeduhCore
import UserNotifications

/// Notifikasi lokal untuk ajakan. Isinya selalu netral.
final class PenyampaiNotifikasi: NSObject, PenyampaiAjakan {
    private let pusat = UNUserNotificationCenter.current()
    private var saatDibuka: (Ajakan.ID) -> Void = { _ in }

    /// Harus dipanggil sebelum peluncuran selesai, supaya notifikasi yang membuka aplikasi tidak hilang.
    func mulai(saatDibuka: @escaping (Ajakan.ID) -> Void) {
        self.saatDibuka = saatDibuka
        pusat.delegate = self
        pusat.setNotificationCategories([
            UNNotificationCategory(
                identifier: TandaAjakan.kategori,
                actions: [
                    UNNotificationAction(
                        identifier: "buka", title: String(localized: "Buka"), options: .foreground)
                ], intentIdentifiers: [])
        ])
    }

    func mintaIzin() async -> Bool {
        // Galat di sini sama artinya dengan belum diizinkan.
        (try? await pusat.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func ditolak() async -> Bool {
        await pusat.notificationSettings().authorizationStatus == .denied
    }

    func sampaikan(_ id: Ajakan.ID) async throws {
        let isi = UNMutableNotificationContent()
        isi.title = String(localized: "Mau jeda sebentar?")
        isi.categoryIdentifier = TandaAjakan.kategori
        isi.userInfo = TandaAjakan.isi(id)
        try await pusat.add(UNNotificationRequest(identifier: id.uuidString, content: isi, trigger: nil))
    }
}

extension PenyampaiNotifikasi: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
        withCompletionHandler selesai: @escaping () -> Void
    ) {
        let id = TandaAjakan.dibuka(response)
        nonisolated(unsafe) let selesai = selesai
        // UIKit meminta konfirmasinya di thread utama.
        Task { @MainActor in
            if let id { saatDibuka(id) }
            selesai()
        }
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions { [.banner, .list] }
}
