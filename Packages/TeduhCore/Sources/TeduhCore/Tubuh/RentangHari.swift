import Foundation

/// Detak terendah dan tertinggi saat diam dalam satu hari.
public struct RentangHari: Identifiable, Hashable, Sendable {
    public let tanggal: Date
    public let bawah: Double
    public let atas: Double
    public var id: Date { tanggal }

    public init(tanggal: Date, bawah: Double, atas: Double) {
        self.tanggal = tanggal
        self.bawah = bawah
        self.atas = atas
    }

    /// Hanya sampel saat diam; hari tanpa sampel tidak diperkirakan.
    public static func dari(_ sampel: [SampelDetak], kalender: Calendar = .teduh) -> [RentangHari] {
        Dictionary(grouping: sampel.filter { $0.gerak == .diam }) { kalender.startOfDay(for: $0.waktu) }
            .compactMap { hari, isi in
                guard let bawah = isi.map(\.bpm).min(), let atas = isi.map(\.bpm).max() else { return nil }
                return RentangHari(tanggal: hari, bawah: bawah, atas: atas)
            }
            .sorted { $0.tanggal < $1.tanggal }
    }
}
