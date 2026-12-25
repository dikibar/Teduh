import Foundation

extension Calendar {
    /// Minggu dimulai hari Senin.
    public static var teduh: Calendar {
        var kalender = Calendar(identifier: .gregorian)
        kalender.locale = .current
        kalender.timeZone = .current
        kalender.firstWeekday = 2
        return kalender
    }

    /// Bukan kelipatan jumlah detik yang tetap, karena satu hari bisa 23 atau 25 jam.
    public func hari(_ selisih: Int, dari waktu: Date) -> Date {
        date(byAdding: .day, value: selisih, to: waktu) ?? waktu
    }

    /// Awal tujuh hari terakhir, berurutan dan berakhir hari ini.
    public func tujuhHari(sampai kini: Date) -> [Date] {
        let hariIni = startOfDay(for: kini)
        return (-6...0).map { hari($0, dari: hariIni) }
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
            let awal = dateInterval(
                of: .weekOfYear, for: Riwayat.batas(sekarang: sekarang, kalender: self))?.start
        else { return 4 }
        return dateComponents([.weekOfYear], from: awal, to: ini).weekOfYear ?? 4
    }
}
