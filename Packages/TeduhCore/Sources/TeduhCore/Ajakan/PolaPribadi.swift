import Foundation

/// Rentang detak yang biasa tercatat saat pengguna diam. Bukan batas aman dan bukan diagnosis.
public struct PolaPribadi: Codable, Hashable, Sendable {
    public let bawah: Int
    public let atas: Int

    public init(bawah: Int, atas: Int) {
        self.bawah = bawah
        self.atas = atas
    }

    /// Asumsi uji awal, menunggu tinjauan klinisi.
    public static let hariMinimal = 7
    public static let sampelMinimal = 50

    /// Hanya sampel dengan konteks diam yang terkonfirmasi. `nil` berarti riwayat belum cukup, bukan rentang nol.
    public init?(sampel: [SampelDetak], kalender: Calendar = .teduh) {
        let diam = sampel.filter { $0.gerak == .diam }
        let hari = Set(diam.map { kalender.startOfDay(for: $0.waktu) })
        guard hari.count >= Self.hariMinimal, diam.count >= Self.sampelMinimal else { return nil }
        let urut = diam.map(\.bpm).sorted()
        func persentil(_ bagian: Double) -> Int {
            Int(urut[Int((Double(urut.count - 1) * bagian).rounded())].rounded())
        }
        self.init(bawah: persentil(0.1), atas: persentil(0.9))
    }
}
