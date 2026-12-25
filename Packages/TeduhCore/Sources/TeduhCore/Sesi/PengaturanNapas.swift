import Foundation

/// Detik tarik dan hembus yang dicari pengguna sendiri. Batasnya sementara, menunggu tinjauan klinisi.
public struct RitmeBuatan: Codable, Hashable, Sendable {
    public static let batasTarik = 2...6
    public static let batasHembus = 2...8

    public private(set) var tarik = 3
    public private(set) var hembus = 4

    public init() {}

    public mutating func ubahTarik(_ selisih: Int) { tarik = Self.jepit(tarik + selisih, Self.batasTarik) }
    public mutating func ubahHembus(_ selisih: Int) {
        hembus = Self.jepit(hembus + selisih, Self.batasHembus)
    }

    private static func jepit(_ nilai: Int, _ batas: ClosedRange<Int>) -> Int {
        min(max(nilai, batas.lowerBound), batas.upperBound)
    }
}

/// Pilihan terakhir untuk Latihan napas di iPhone.
public struct PengaturanNapas: Codable, Hashable, Sendable {
    public static let pilihanMenit = [1, 3, 5]

    public var ritme = RitmeNapas.lembut
    public var menit = 3
    /// Hanya dipakai bersama `RitmeNapas.sendiri`. `nil` berarti tanpa hitungan.
    public var buatan: RitmeBuatan?

    public init() {}

    public var durasi: TimeInterval { Double(menit) * 60 }
}
