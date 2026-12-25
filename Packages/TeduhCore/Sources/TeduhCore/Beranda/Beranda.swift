import Foundation

/// Tempat di Beranda. Setiap tempat menawarkan satu latihan.
public enum TempatBeranda: String, Codable, CaseIterable, Identifiable, Sendable {
    case pohon, kolam, teras, meja

    public var id: Self { self }

    public init?(aktivitas: Aktivitas) {
        guard let satu = Self.allCases.first(where: { $0.aktivitas == aktivitas }) else { return nil }
        self = satu
    }

    public var aktivitas: Aktivitas {
        switch self {
        case .pohon: .amatiSekitar
        case .kolam: .getaranTenang
        case .teras: .suaraTenang
        case .meja: .jurnal
        }
    }

    /// Tempat yang bisa disinggahi langsung dari sini.
    public var tetangga: TempatBeranda {
        switch self {
        case .pohon: .kolam
        case .kolam: .pohon
        case .teras: .meja
        case .meja: .teras
        }
    }
}

/// Cahaya adegan, mengikuti jam atau tema pilihan pengguna.
public enum WaktuAdegan: String, CaseIterable, Sendable {
    case pagi, siang, sore, malam

    public init(jam: Int) {
        switch jam {
        case 4..<11: self = .pagi
        case 11..<15: self = .siang
        case 15..<18: self = .sore
        default: self = .malam
        }
    }
}

public enum Salam: Sendable {
    case pagi, siang, sore, malam
    /// Lewat jam 22, pengguna yang masih membuka Teduh tidak disapa seperti biasa.
    case larut

    public init(jam: Int) {
        switch jam {
        case 4..<11: self = .pagi
        case 11..<15: self = .siang
        case 15..<18: self = .sore
        case 18..<22: self = .malam
        default: self = .larut
        }
    }
}

public struct PengaturanBeranda: Codable, Hashable, Sendable {
    public enum Tema: String, Codable, CaseIterable, Identifiable, Sendable {
        case ikutJam, pagi, siang, malam
        public var id: Self { self }
    }

    /// `nil` berarti mengikuti saran dari jawaban dan tanggapan.
    public var tempat: TempatBeranda?
    public var tema = Tema.ikutJam

    public init() {}

    public func waktu(padaJam jam: Int) -> WaktuAdegan {
        switch tema {
        case .ikutJam: WaktuAdegan(jam: jam)
        case .pagi: .pagi
        case .siang: .siang
        case .malam: .malam
        }
    }

    /// - Parameter saran: urutan dari `Penyaran`. Latihan tanpa tempat dilewati.
    public func tempat(saran: [Aktivitas]) -> TempatBeranda {
        tempat ?? saran.lazy.compactMap(TempatBeranda.init(aktivitas:)).first ?? .pohon
    }
}
