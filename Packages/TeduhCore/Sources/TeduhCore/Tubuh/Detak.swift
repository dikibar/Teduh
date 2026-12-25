import Foundation

/// Konteks gerak dari Apple Watch. Tanpa keterangan berarti tidak diketahui, bukan diam.
public enum KonteksGerak: Hashable, Sendable {
    case diam, bergerak, tidakDiketahui
}

/// Satu pengukuran yang benar-benar tercatat. Jangan pernah dibuat dari interpolasi (R4).
public struct SampelDetak: Hashable, Sendable {
    public let waktu: Date
    public let bpm: Double
    public let gerak: KonteksGerak

    public init(waktu: Date, bpm: Double, gerak: KonteksGerak = .tidakDiketahui) {
        self.waktu = waktu
        self.bpm = bpm
        self.gerak = gerak
    }
}

/// Batas antara Teduh dan HealthKit, supaya tinjauan bisa diuji tanpa perangkat.
public protocol PembacaDetak: Sendable {
    func sampel(dalam rentang: DateInterval) async throws -> [SampelDetak]
}

public enum JendelaTinjauan {
    public static let jarak: TimeInterval = 10 * 60
    /// Sampel dalam jarak ini dianggap terukur tepat di penanda.
    public static let dekat: TimeInterval = 30

    /// Sepuluh menit sebelum sampai sepuluh menit sesudah penanda, tidak melewati `sekarang`.
    /// Mengembalikan `nil` bila seluruh jendela berada di masa depan.
    public static func rentang(untuk penanda: Date, sekarang: Date) -> DateInterval? {
        let awal = penanda.addingTimeInterval(-jarak)
        let akhir = min(penanda.addingTimeInterval(jarak), sekarang)
        guard akhir >= awal else { return nil }
        return DateInterval(start: awal, end: akhir)
    }
}
