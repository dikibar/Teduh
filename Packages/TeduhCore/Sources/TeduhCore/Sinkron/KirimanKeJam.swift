import Foundation

/// Yang dikirim iPhone ke Apple Watch. Hanya keadaan terakhir yang berlaku.
/// Jawaban personalisasi dan jurnal tidak pernah ikut. Angka tubuh hanya ikut bersama ajakan yang memakainya.
public struct KirimanKeJam: Codable, Hashable, Sendable {
    public var pesan: [PesanDiri]
    /// Kosong selama pertanyaan belum selesai dijawab.
    public var saran: [Aktivitas]
    /// Riwayat sebelum waktu ini sudah dihapus pengguna di iPhone.
    public var hapusSebelum: Date?
    /// Ajakan terakhir, supaya Watch bisa menjelaskan alasannya tanpa iPhone.
    public var ajakan: Ajakan?

    public init(
        pesan: [PesanDiri] = [], saran: [Aktivitas] = [], hapusSebelum: Date? = nil, ajakan: Ajakan? = nil
    ) {
        self.pesan = pesan
        self.saran = saran
        self.hapusSebelum = hapusSebelum
        self.ajakan = ajakan
    }

    public func data() throws -> Data { try JSONEncoder().encode(self) }
    public init(data: Data) throws { self = try JSONDecoder().decode(Self.self, from: data) }
}

/// Satu kabar dari Apple Watch. Diantrekan sistem sampai iPhone terjangkau.
public enum KirimanKePonsel: Codable, Hashable, Sendable {
    case momen(Momen)
    /// Dikirim saat ajakan dibuka, lalu sekali lagi bila ketepatan waktunya dijawab.
    case ajakan(id: UUID, ketepatan: KetepatanWaktu?)
    case jeda(LamaJeda, sejak: Date)

    public func data() throws -> Data { try JSONEncoder().encode(self) }
    public init(data: Data) throws { self = try JSONDecoder().decode(Self.self, from: data) }
}
