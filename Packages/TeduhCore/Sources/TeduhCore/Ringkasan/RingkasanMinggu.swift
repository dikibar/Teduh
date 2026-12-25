import Foundation

/// Hitungan tujuh hari (R8). Tidak menilai dan tidak memuat angka tubuh.
public struct RingkasanMinggu: Hashable, Sendable {
    public struct Hari: Hashable, Identifiable, Sendable {
        public let tanggal: Date
        public let belumTiba: Bool
        public fileprivate(set) var aturNapas = 0
        public fileprivate(set) var amatiSekitar = 0
        public fileprivate(set) var ditandaiSaja = 0

        public var id: Date { tanggal }
        public var jumlah: Int { aturNapas + amatiSekitar + ditandaiSaja }
    }

    public struct PerAktivitas: Hashable, Identifiable, Sendable {
        public let aktivitas: Aktivitas
        public fileprivate(set) var sesi = 0
        /// Hanya tanggapan eksplisit. Yang kosong dan dilewati tidak ikut.
        public fileprivate(set) var tanggapan = 0
        public fileprivate(set) var membantu = 0
        public fileprivate(set) var dilewati = 0

        public var id: Aktivitas { aktivitas }
    }

    public private(set) var hari: [Hari]
    public private(set) var aktivitas: [PerAktivitas]
    public private(set) var jumlahSesi = 0
    public private(set) var totalDurasi: TimeInterval = 0

    /// - Parameter asal: Data simulasi dan data nyata tidak pernah dihitung bersama.
    public init(
        momen: [Momen],
        mingguDari acuan: Date,
        sekarang: Date,
        asal: AsalMomen = .manual,
        kalender: Calendar = .teduh
    ) {
        let awal =
            kalender.dateInterval(of: .weekOfYear, for: acuan)?.start ?? kalender.startOfDay(for: acuan)
        hari = (0..<7).compactMap { kalender.date(byAdding: .day, value: $0, to: awal) }
            .map { Hari(tanggal: $0, belumTiba: $0 > sekarang) }
        aktivitas = Aktivitas.allCases.map { PerAktivitas(aktivitas: $0) }

        let tanggalHari = hari.map { kalender.tanggal($0.tanggal) }

        for satu in momen where satu.asal == asal {
            guard let indeks = tanggalHari.firstIndex(of: kalender.tanggal(satu)) else { continue }

            guard let sesi = satu.sesi else {
                hari[indeks].ditandaiSaja += 1
                continue
            }
            switch sesi.aktivitas {
            case .aturNapas: hari[indeks].aturNapas += 1
            case .amatiSekitar: hari[indeks].amatiSekitar += 1
            }
            jumlahSesi += 1
            totalDurasi += sesi.durasi
            catat(sesi)
        }
    }

    private mutating func catat(_ sesi: Sesi) {
        guard let indeks = aktivitas.firstIndex(where: { $0.aktivitas == sesi.aktivitas }) else { return }
        aktivitas[indeks].sesi += 1
        switch sesi.respons {
        case .membantu:
            aktivitas[indeks].tanggapan += 1
            aktivitas[indeks].membantu += 1
        case .kurangCocok:
            aktivitas[indeks].tanggapan += 1
        case .dilewati:
            aktivitas[indeks].dilewati += 1
        case nil:
            break
        }
    }
}

extension Calendar {
    /// Minggu dimulai hari Senin.
    public static var teduh: Calendar {
        var kalender = Calendar(identifier: .gregorian)
        kalender.locale = .current
        kalender.timeZone = .current
        kalender.firstWeekday = 2
        return kalender
    }

    public func tanggal(_ waktu: Date) -> DateComponents {
        dateComponents([.year, .month, .day], from: waktu)
    }

    /// Tanggal momen menurut zona saat kejadian, bukan zona perangkat sekarang.
    public func tanggal(_ momen: Momen) -> DateComponents {
        var kalenderAsal = self
        kalenderAsal.timeZone = momen.zonaWaktu
        return kalenderAsal.tanggal(momen.waktu)
    }

    /// Banyaknya minggu ke belakang yang masih memuat riwayat 30 hari.
    public func mingguRiwayat(sekarang: Date) -> Int {
        guard let ini = dateInterval(of: .weekOfYear, for: sekarang)?.start,
            let batas = date(byAdding: .day, value: -30, to: sekarang),
            let awal = dateInterval(of: .weekOfYear, for: batas)?.start
        else { return 4 }
        return dateComponents([.weekOfYear], from: awal, to: ini).weekOfYear ?? 4
    }
}
