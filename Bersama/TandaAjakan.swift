import Foundation
import UserNotifications

/// Bentuk notifikasi ajakan yang harus sama di iPhone dan Watch.
enum TandaAjakan {
    nonisolated static let kategori = "ajakan"
    nonisolated private static let kunci = "ajakan"

    nonisolated static func isi(_ id: UUID) -> [String: String] { [kunci: id.uuidString] }

    /// `nil` bila notifikasinya hanya ditutup.
    nonisolated static func dibuka(_ respons: UNNotificationResponse) -> UUID? {
        guard respons.actionIdentifier != UNNotificationDismissActionIdentifier else { return nil }
        return (respons.notification.request.content.userInfo[kunci] as? String).flatMap(UUID.init)
    }
}
