import Foundation

/// Pilihan terakhir untuk Latihan napas di iPhone.
public struct PengaturanNapas: Codable, Hashable, Sendable {
    public static let pilihanMenit = [1, 3, 5]

    public var ritme = RitmeNapas.lembut
    public var menit = 3

    public init() {}

    public var durasi: TimeInterval { Double(menit) * 60 }
}
