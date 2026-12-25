import Foundation

/// Yang dikirim iPhone ke Apple Watch. Hanya keadaan terakhir yang berlaku.
/// Jawaban personalisasi, jurnal, dan angka tubuh tidak pernah ikut.
public struct KirimanKeJam: Codable, Hashable, Sendable {
    public var pesan: [PesanDiri]
    /// Kosong selama pertanyaan belum selesai dijawab.
    public var saran: [Aktivitas]
    /// Riwayat sebelum waktu ini sudah dihapus pengguna di iPhone.
    public var hapusSebelum: Date?

    public init(pesan: [PesanDiri] = [], saran: [Aktivitas] = [], hapusSebelum: Date? = nil) {
        self.pesan = pesan
        self.saran = saran
        self.hapusSebelum = hapusSebelum
    }

    public func data() throws -> Data { try JSONEncoder().encode(self) }
    public init(data: Data) throws { self = try JSONDecoder().decode(Self.self, from: data) }
}
