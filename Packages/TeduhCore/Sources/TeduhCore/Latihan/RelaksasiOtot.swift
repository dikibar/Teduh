import Foundation

public enum BagianTubuh: Int, CaseIterable, Identifiable, Sendable {
    case tangan, bahu, wajah, perut, kaki

    public var id: Self { self }
}

public enum FaseOtot: Sendable {
    case tegang, lemas
}

/// Tegang lalu lemas, dua kali untuk setiap bagian. Lama tiap fase sementara, menunggu tinjauan klinisi.
public struct SesiOtot: Hashable, Sendable {
    public struct Titik: Hashable, Sendable {
        public let bagian: BagianTubuh
        public let fase: FaseOtot
        /// Sisa fase ini, bukan sisa sesi.
        public let sisa: TimeInterval
    }

    public static let lamaTegang: TimeInterval = 6
    public static let lamaLemas: TimeInterval = 30
    public static let ulangan = 2
    public static let lamaBagian = Double(ulangan) * (lamaTegang + lamaLemas)
    public static let durasi = Double(BagianTubuh.allCases.count) * lamaBagian

    private var jam: PenghitungSesi
    private var dilewati: TimeInterval = 0

    public init(mulai: Date) {
        jam = PenghitungSesi(durasi: Self.durasi, mulai: mulai)
    }

    public var dijeda: Bool { jam.dijeda }
    public mutating func jeda(pada waktu: Date) { jam.jeda(pada: waktu) }
    public mutating func lanjut(pada waktu: Date) { jam.lanjut(pada: waktu) }

    /// Waktu latihan yang benar-benar dijalani, tanpa bagian yang dilewati.
    public func terpakai(pada waktu: Date) -> TimeInterval {
        min(jam.terpakai(pada: waktu), Self.durasi - dilewati)
    }

    /// `nil` berarti semua bagian sudah dilalui.
    public func titik(pada waktu: Date) -> Titik? {
        let letak = letak(pada: waktu)
        guard letak < Self.durasi, let bagian = BagianTubuh(rawValue: Int(letak / Self.lamaBagian)) else {
            return nil
        }
        let dalamUlangan = letak.truncatingRemainder(dividingBy: Self.lamaTegang + Self.lamaLemas)
        return dalamUlangan < Self.lamaTegang
            ? Titik(bagian: bagian, fase: .tegang, sisa: Self.lamaTegang - dalamUlangan)
            : Titik(bagian: bagian, fase: .lemas, sisa: Self.lamaTegang + Self.lamaLemas - dalamUlangan)
    }

    public func sisa(pada waktu: Date) -> TimeInterval { max(0, Self.durasi - letak(pada: waktu)) }

    /// Langsung ke bagian berikutnya, misalnya karena ada bagian yang sakit.
    public mutating func lewatiBagian(pada waktu: Date) {
        let letak = letak(pada: waktu)
        guard letak < Self.durasi else { return }
        dilewati += Self.lamaBagian - letak.truncatingRemainder(dividingBy: Self.lamaBagian)
    }

    private func letak(pada waktu: Date) -> TimeInterval { jam.terpakai(pada: waktu) + dilewati }
}
