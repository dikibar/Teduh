import Foundation

/// Riwayat bergulir 30 hari. Aturan penggabungan sama untuk iPhone dan Watch.
public enum Riwayat {
    public static let lama = 30

    /// Momen yang sama tidak pernah tercatat dua kali; revisi terbaru yang dipakai.
    public static func gabung(_ lama: [Momen], dengan baru: [Momen]) -> [Momen] {
        var hasil = Dictionary(lama.map { ($0.id, $0) }) { $0.revisi >= $1.revisi ? $0 : $1 }
        for satu in baru where satu.revisi > (hasil[satu.id]?.revisi ?? 0) { hasil[satu.id] = satu }
        return hasil.values.sorted { $0.waktu > $1.waktu }
    }

    public static func pangkas(_ momen: [Momen], sekarang: Date, kalender: Calendar = .teduh) -> [Momen] {
        guard let batas = kalender.date(byAdding: .day, value: -lama, to: sekarang) else { return momen }
        return momen.filter { $0.waktu >= batas }
    }
}
