import Foundation

public enum FaseNapas: Sendable {
    case tarik
    case buang
}

/// Jam satu sesi latihan. Waktu saat dijeda tidak dihitung.
public struct PenghitungSesi: Hashable, Sendable {
    public static let durasiBawaan: TimeInterval = 60
    /// Irama sementara, menunggu tinjauan klinisi.
    public static let lamaSatuArah: TimeInterval = 4

    public let durasi: TimeInterval
    private var terkumpul: TimeInterval = 0
    private var berjalanSejak: Date?

    public init(durasi: TimeInterval = durasiBawaan, mulai: Date) {
        self.durasi = durasi
        berjalanSejak = mulai
    }

    public var dijeda: Bool { berjalanSejak == nil }

    public mutating func jeda(pada waktu: Date) {
        terkumpul = terpakai(pada: waktu)
        berjalanSejak = nil
    }

    public mutating func lanjut(pada waktu: Date) {
        guard dijeda else { return }
        berjalanSejak = waktu
    }

    /// Tidak pernah negatif atau melebihi durasi, juga bila jam perangkat berubah.
    public func terpakai(pada waktu: Date) -> TimeInterval {
        let berjalan = berjalanSejak.map { max(0, waktu.timeIntervalSince($0)) } ?? 0
        return min(durasi, terkumpul + berjalan)
    }

    public func sisa(pada waktu: Date) -> TimeInterval {
        durasi - terpakai(pada: waktu)
    }

    public func habis(pada waktu: Date) -> Bool {
        sisa(pada: waktu) <= 0
    }

    public func fase(pada waktu: Date) -> FaseNapas {
        urutanFase(pada: waktu).isMultiple(of: 2) ? .tarik : .buang
    }

    /// 0 saat napas habis dibuang, 1 saat penuh ditarik. Diam selama dijeda.
    public func pengembangan(pada waktu: Date) -> Double {
        let urutan = urutanFase(pada: waktu)
        let maju = min(1, terpakai(pada: waktu) / Self.lamaSatuArah - Double(urutan))
        let halus = maju * maju * (3 - 2 * maju)
        return urutan.isMultiple(of: 2) ? halus : 1 - halus
    }

    /// Fase terakhir ditahan sampai sesi ditutup, supaya tidak muncul arahan baru di detik ke-60.
    private func urutanFase(pada waktu: Date) -> Int {
        let terakhir = max(0, Int((durasi / Self.lamaSatuArah).rounded(.up)) - 1)
        return min(terakhir, Int(terpakai(pada: waktu) / Self.lamaSatuArah))
    }
}
