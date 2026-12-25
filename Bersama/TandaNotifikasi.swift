import Foundation
import TeduhCore
import UserNotifications

/// Bentuk notifikasi Teduh yang harus sama di iPhone dan Watch.
enum TandaNotifikasi: Equatable {
    case ajakan(UUID)
    case pengingat(Pengingat.Asal)

    nonisolated static let kategoriAjakan = "ajakan"
    nonisolated static let kategoriJam = "jamPilihan"
    nonisolated static let kategoriBekal = "bekal"
    nonisolated private static let kunciAjakan = "ajakan"
    nonisolated private static let kunciBekal = "bekal"

    nonisolated var kategori: String {
        switch self {
        case .ajakan: Self.kategoriAjakan
        case .pengingat(.jamPilihan): Self.kategoriJam
        case .pengingat(.bekal): Self.kategoriBekal
        }
    }

    nonisolated var isi: [String: String] {
        switch self {
        case .ajakan(let id): [Self.kunciAjakan: id.uuidString]
        case .pengingat(.jamPilihan): [:]
        case .pengingat(.bekal(let id)): [Self.kunciBekal: id.uuidString]
        }
    }

    /// `nil` bila notifikasinya hanya ditutup.
    nonisolated static func dibuka(_ respons: UNNotificationResponse) -> TandaNotifikasi? {
        guard respons.actionIdentifier != UNNotificationDismissActionIdentifier else { return nil }
        let konten = respons.notification.request.content
        func id(_ kunci: String) -> UUID? { (konten.userInfo[kunci] as? String).flatMap(UUID.init) }
        switch konten.categoryIdentifier {
        case kategoriAjakan: return id(kunciAjakan).map { .ajakan($0) }
        case kategoriJam: return .pengingat(.jamPilihan)
        case kategoriBekal: return id(kunciBekal).map { .pengingat(.bekal($0)) }
        default: return nil
        }
    }
}
