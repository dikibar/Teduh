import Foundation

/// Tawaran agar satu latihan lebih sering disarankan, karena pengguna berulang kali menandainya membantu.
public struct Tawaran: Hashable, Sendable {
    /// Setelah ditolak, baru ditawarkan lagi sesudah tanggapan membantu sebanyak ini.
    public static let jedaSetelahDitolak = 3

    public let aktivitas: Aktivitas
    public let kali: Int

    /// - Parameter ditolak: banyaknya tanggapan membantu saat tawaran terakhir ditolak.
    public init?(momen: [Momen], lebihSering: Set<Aktivitas>, ditolak: [Aktivitas: Int]) {
        let menunggu = ditolak.filter { satu, saat in
            momen.count { $0.sesi?.aktivitas == satu && $0.sesi?.respons == .membantu }
                < saat + Self.jedaSetelahDitolak
        }
        guard let satu = Riwayat.palingMembantu(momen, selain: lebihSering.union(menunggu.keys))
        else { return nil }
        aktivitas = satu.aktivitas
        kali = satu.kali
    }
}
