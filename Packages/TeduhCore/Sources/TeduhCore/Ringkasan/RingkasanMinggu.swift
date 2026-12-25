import Foundation

/// Hitungan tujuh hari (R8). Tidak menilai dan tidak memuat angka tubuh.
public struct RingkasanMinggu: Hashable, Sendable {
    /// Tanggapan yang dilewati tidak dianggap sebagai jawaban (R8).
    public enum Nilai: CaseIterable, Identifiable, Sendable {
        case membantu, biasa, kurang, belumDinilai
        public var id: Self { self }

        init(_ respons: Respons?) {
            switch respons {
            case .membantu: self = .membantu
            case .biasa: self = .biasa
            case .kurangCocok: self = .kurang
            case .dilewati, nil: self = .belumDinilai
            }
        }
    }

    public struct Hari: Hashable, Identifiable, Sendable {
        public let tanggal: Date
        public let belumTiba: Bool
        public fileprivate(set) var durasi: [Nilai: TimeInterval] = [:]

        public var id: Date { tanggal }
        public var total: TimeInterval { durasi.values.reduce(0, +) }
    }

    public private(set) var hari: [Hari]
    /// Yang dijalani sampai akhir. Yang berhenti lebih awal hanya menambah waktu (R2).
    public private(set) var latihanSelesai = 0
    public var totalDurasi: TimeInterval { hari.map(\.total).reduce(0, +) }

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
        let tanggalHari = hari.map { kalender.tanggal($0.tanggal) }

        for satu in momen where satu.asal == asal {
            guard let sesi = satu.sesi,
                let indeks = tanggalHari.firstIndex(of: kalender.tanggal(satu))
            else { continue }
            hari[indeks].durasi[Nilai(sesi.respons), default: 0] += sesi.durasi
            if sesi.status == .selesai { latihanSelesai += 1 }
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
