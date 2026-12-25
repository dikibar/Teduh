import TeduhAplikasi
import TeduhCore
import UserNotifications

/// Notifikasi lokal untuk ajakan dan pengingat. Isinya selalu netral, karena layar terkunci bisa dilihat orang lain.
final class PenyampaiNotifikasi: NSObject, PenyampaiAjakan {
    private let pusat = UNUserNotificationCenter.current()
    private static let awalanJadwal = "pengingat-"
    private var saatDibuka: (TandaNotifikasi) -> Void = { _ in }
    private var penjadwalan: Task<Void, Never>?

    /// Harus dipanggil sebelum peluncuran selesai, supaya notifikasi yang membuka aplikasi tidak hilang.
    func mulai(saatDibuka: @escaping (TandaNotifikasi) -> Void) {
        self.saatDibuka = saatDibuka
        pusat.delegate = self
        pusat.setNotificationCategories([
            kategori(TandaNotifikasi.kategoriAjakan, tombol: "Buka"),
            kategori(TandaNotifikasi.kategoriJam, tombol: "Mulai"),
            kategori(TandaNotifikasi.kategoriBekal, tombol: "Lihat bekal"),
        ])
    }

    private func kategori(_ nama: String, tombol: LocalizedStringResource) -> UNNotificationCategory {
        UNNotificationCategory(
            identifier: nama,
            actions: [
                UNNotificationAction(
                    identifier: "buka", title: String(localized: tombol), options: .foreground)
            ], intentIdentifiers: [])
    }

    func mintaIzin() async -> Bool {
        // Galat di sini sama artinya dengan belum diizinkan.
        (try? await pusat.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func ditolak() async -> Bool {
        await pusat.notificationSettings().authorizationStatus == .denied
    }

    func sampaikan(_ id: Ajakan.ID) async throws {
        let isi = konten("Mau jeda sebentar?", tanda: .ajakan(id))
        try await pusat.add(UNNotificationRequest(identifier: id.uuidString, content: isi, trigger: nil))
    }

    func jadwalkan(_ semua: [Pengingat]) {
        let sebelumnya = penjadwalan
        // Berurutan, supaya jadwal lama tidak menimpa jadwal yang lebih baru.
        penjadwalan = Task { [pusat] in
            await sebelumnya?.value
            let lama = await pusat.pendingNotificationRequests().map(\.identifier)
            pusat.removePendingNotificationRequests(
                withIdentifiers: lama.filter { $0.hasPrefix(Self.awalanJadwal) })
            for satu in semua {
                let waktu = Calendar.teduh.dateComponents(
                    [.year, .month, .day, .hour, .minute], from: satu.waktu)
                let permintaan = UNNotificationRequest(
                    identifier: Self.awalanJadwal + "\(satu.waktu.timeIntervalSince1970)",
                    content: konten(satu),
                    trigger: UNCalendarNotificationTrigger(dateMatching: waktu, repeats: false))
                // Yang gagal dijadwalkan lagi saat aplikasi dibuka.
                try? await pusat.add(permintaan)
            }
        }
    }

    private func konten(_ satu: Pengingat) -> UNNotificationContent {
        switch satu.asal {
        case .jamPilihan:
            konten("Mau jeda sebentar?", keterangan: "Jam yang kamu pilih", tanda: .pengingat(satu.asal))
        case .bekal:
            konten("Bekalmu sudah siap", keterangan: "Pengingat darimu", tanda: .pengingat(satu.asal))
        }
    }

    private func konten(
        _ judul: LocalizedStringResource, keterangan: LocalizedStringResource? = nil, tanda: TandaNotifikasi
    ) -> UNNotificationContent {
        let isi = UNMutableNotificationContent()
        isi.title = String(localized: judul)
        if let keterangan { isi.body = String(localized: keterangan) }
        isi.categoryIdentifier = tanda.kategori
        isi.userInfo = tanda.isi
        return isi
    }
}

extension PenyampaiNotifikasi: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
        withCompletionHandler selesai: @escaping () -> Void
    ) {
        let tanda = TandaNotifikasi.dibuka(response)
        nonisolated(unsafe) let selesai = selesai
        // UIKit meminta konfirmasinya di thread utama.
        Task { @MainActor in
            if let tanda { saatDibuka(tanda) }
            selesai()
        }
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions { [.banner, .list] }
}
