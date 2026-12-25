import Foundation

/// Riwayat ajakan, juga hari yang sengaja tanpa ajakan.
public struct CatatanAjakan: Hashable, Sendable {
    /// Terbaru lebih dulu.
    public private(set) var ajakan: [Ajakan]
    /// Hanya alasan terakhir di setiap hari, tanpa angkanya.
    public private(set) var tanpaAjakan: [HariTanpaAjakan]

    public init(ajakan: [Ajakan] = [], tanpaAjakan: [HariTanpaAjakan] = []) {
        self.ajakan = ajakan
        self.tanpaAjakan = tanpaAjakan
    }

    public mutating func catat(_ baru: Ajakan, kalender: Calendar = .teduh) {
        ajakan.insert(baru, at: 0)
        tanpaAjakan.removeAll { kalender.isDate($0.waktu, inSameDayAs: baru.waktu) }
    }

    public mutating func batalkan(_ id: Ajakan.ID) {
        ajakan.removeAll { $0.id == id }
    }

    public mutating func lewat(_ alasan: AlasanLewat, pada kini: Date, kalender: Calendar = .teduh) {
        guard alasan != .mati, alasan != .sudahAda,
            // Hari yang sudah ada ajakannya tidak ikut ditulis "tidak ada ajakan".
            !ajakan.contains(where: { kalender.isDate($0.waktu, inSameDayAs: kini) })
        else { return }
        tanpaAjakan.removeAll { kalender.isDate($0.waktu, inSameDayAs: kini) }
        tanpaAjakan.insert(HariTanpaAjakan(waktu: kini, alasan: alasan), at: 0)
        pangkas(sekarang: kini, kalender: kalender)
    }

    public mutating func buka(_ id: Ajakan.ID) {
        ubah(id) { $0.dibuka = true }
    }

    /// Jawaban terbaru yang menang, walau kabarnya dari Watch tiba terlambat.
    public mutating func nilai(_ id: Ajakan.ID, _ ketepatan: KetepatanWaktu, pada waktu: Date) {
        ubah(id) {
            guard waktu >= $0.dinilaiPada ?? .distantPast else { return }
            $0.ketepatan = ketepatan
            $0.dinilaiPada = waktu
        }
    }

    public static let batasKurangPas = 3

    /// Penilaian terakhir sebanyak batas itu berturut-turut "kurang pas". Yang belum dinilai tidak dihitung.
    public var seringKurangPas: Bool {
        let dinilai = ajakan.filter { $0.ketepatan != nil }.prefix(Self.batasKurangPas)
        return dinilai.count == Self.batasKurangPas && dinilai.allSatisfy { $0.ketepatan == .kurangPas }
    }

    public mutating func pangkas(sekarang: Date, kalender: Calendar = .teduh) {
        let batas = Riwayat.batas(sekarang: sekarang, kalender: kalender)
        ajakan.removeAll { $0.waktu < batas }
        tanpaAjakan.removeAll { $0.waktu < batas }
    }

    private mutating func ubah(_ id: Ajakan.ID, _ ubah: (inout Ajakan) -> Void) {
        guard let letak = ajakan.firstIndex(where: { $0.id == id }) else { return }
        ubah(&ajakan[letak])
    }
}
