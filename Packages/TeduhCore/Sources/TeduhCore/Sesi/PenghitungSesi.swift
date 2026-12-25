import Foundation

public enum FaseNapas: Sendable {
    case tarik
    case buang
}

/// Ritme sementara dari Figma, menunggu tinjauan klinisi. Tidak ada tahap menahan napas.
public enum RitmeNapas: String, Codable, CaseIterable, Identifiable, Sendable {
    case lembut
    case pelan
    /// Tanpa hitungan: pengguna mengikuti napasnya sendiri.
    case sendiri

    public var id: Self { self }

    public var tarik: TimeInterval {
        switch self {
        case .lembut: 3
        case .pelan, .sendiri: 4
        }
    }

    public var hembus: TimeInterval {
        switch self {
        case .lembut: 4
        case .pelan, .sendiri: 6
        }
    }
}

/// Jam satu sesi latihan. Waktu saat dijeda tidak dihitung.
public struct PenghitungSesi: Hashable, Sendable {
    public static let durasiBawaan: TimeInterval = 180

    public private(set) var durasi: TimeInterval
    public let ritme: RitmeNapas
    private var terkumpul: TimeInterval = 0
    private var berjalanSejak: Date?

    /// Dengan hitungan, durasi dibulatkan ke putaran utuh supaya sesi selalu berakhir setelah hembusan.
    public init(durasi: TimeInterval = durasiBawaan, ritme: RitmeNapas = .sendiri, mulai: Date) {
        let putaran = ritme.tarik + ritme.hembus
        self.durasi = ritme == .sendiri ? durasi : max(1, (durasi / putaran).rounded()) * putaran
        self.ritme = ritme
        berjalanSejak = mulai
    }

    public var dijeda: Bool { berjalanSejak == nil }

    /// Sesi berakhir setelah `sisa` lagi. Waktu yang sudah dijalani tetap tercatat.
    public mutating func ubah(sisa: TimeInterval, pada waktu: Date) {
        durasi = terpakai(pada: waktu) + max(0, sisa)
    }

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
        posisi(pada: waktu).fase
    }

    /// 0 saat napas habis dibuang, 1 saat penuh ditarik. Diam selama dijeda.
    public func pengembangan(pada waktu: Date) -> Double {
        let (fase, maju) = posisi(pada: waktu)
        let halus = maju * maju * (3 - 2 * maju)
        return fase == .tarik ? halus : 1 - halus
    }

    private func posisi(pada waktu: Date) -> (fase: FaseNapas, maju: Double) {
        // Di detik terakhir hembusan ditahan, supaya tidak muncul arahan tarik napas yang baru.
        if habis(pada: waktu) { return (.buang, 1) }
        let letak = terpakai(pada: waktu).truncatingRemainder(dividingBy: ritme.tarik + ritme.hembus)
        return letak < ritme.tarik
            ? (.tarik, letak / ritme.tarik) : (.buang, (letak - ritme.tarik) / ritme.hembus)
    }
}
