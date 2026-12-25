import Foundation

/// Urutan "Aku lagi panik". Satu hal kecil setiap kali, tanpa hitungan dan tanpa batas waktu.
public struct SesiTemani: Hashable, Sendable {
    public enum Cara: Hashable, Sendable {
        case lihat, lantai
        case bekal(Bekal)
    }

    private let urutan: [Cara]
    private var nomor = 0
    /// Terakhir dicoba ada di belakang.
    public private(set) var dicoba: [Cara] = []

    public init(bekal: [Bekal]) {
        urutan = [.lihat, .lantai] + bekal.filter(\.saatPanik).prefix(1).map(Cara.bekal)
    }

    /// Langsung ke bekal yang dipilih pengguna.
    public init(mulaiDari bekal: Bekal) {
        urutan = [.lihat, .lantai, .bekal(bekal)]
        nomor = urutan.count - 1
    }

    /// `nil` berarti waktunya menanyakan rasanya sekarang.
    public var kini: Cara? { urutan.indices.contains(nomor) ? urutan[nomor] : nil }

    public mutating func lanjut() {
        if let kini { dicoba.append(kini) }
        nomor += 1
    }

    /// Cara yang diganti tidak dihitung pernah dicoba.
    public mutating func ganti() { nomor += 1 }

    public mutating func cukup() {
        if let kini { dicoba.append(kini) }
        nomor = urutan.count
    }

    public mutating func ulangi() { nomor = 0 }

    /// Cara terakhir yang bisa dijadikan bekal baru. Yang asalnya dari bekal tidak ditawarkan lagi.
    public var jadiBekal: Bekal? {
        switch dicoba.last {
        case .lihat: Bekal(kalau: .panik, aku: .lihatBenda)
        case .lantai: Bekal(kalau: .panik, aku: .rasakanLantai)
        case .bekal, nil: nil
        }
    }
}
