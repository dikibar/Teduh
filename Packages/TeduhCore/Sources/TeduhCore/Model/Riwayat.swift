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
        let batas = batas(sekarang: sekarang, kalender: kalender)
        return momen.filter { $0.waktu >= batas }
    }

    /// Yang lebih lama dari ini tidak disimpan lagi.
    public static func batas(sekarang: Date, kalender: Calendar = .teduh) -> Date {
        kalender.hari(-lama, dari: sekarang)
    }

    /// Saat latihan terakhir berakhir. Momen yang hanya ditandai bukan latihan.
    public static func latihanTerakhir(_ momen: [Momen]) -> Date? {
        momen.compactMap { satu in satu.sesi.map { satu.waktu.addingTimeInterval($0.durasi) } }.max()
    }

    /// Latihan yang paling sering dinilai membantu, bila sudah cukup sering untuk ditawarkan.
    public static func palingMembantu(_ momen: [Momen], selain: Set<Aktivitas> = []) -> (
        aktivitas: Aktivitas, kali: Int
    )? {
        let kali = Dictionary(
            grouping: momen.compactMap(\.sesi).filter { $0.respons == .membantu }, by: \.aktivitas
        )
        .mapValues(\.count)
        return Aktivitas.allCases
            .compactMap { satu in kali[satu].map { (aktivitas: satu, kali: $0) } }
            .filter { $0.kali >= 3 && !selain.contains($0.aktivitas) }
            .max { $0.kali < $1.kali }
    }
}
