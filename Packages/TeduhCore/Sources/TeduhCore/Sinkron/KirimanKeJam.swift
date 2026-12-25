import Foundation

/// Yang dikirim iPhone ke Apple Watch. Hanya keadaan terakhir yang berlaku.
/// Jawaban personalisasi dan jurnal tidak pernah ikut. Angka tubuh hanya ikut bersama ajakan yang memakainya.
public struct KirimanKeJam: Codable, Hashable, Sendable {
    /// `nil` berarti berkasnya sedang tidak terbaca di iPhone; Watch memakai salinan lamanya.
    public var pesan: [PesanDiri]?
    /// Kosong selama pertanyaan belum selesai dijawab.
    public var saran: [Aktivitas]
    /// Riwayat sebelum waktu ini sudah dihapus pengguna di iPhone.
    public var hapusSebelum: Date?
    /// Ajakan terakhir, supaya Watch bisa menjelaskan alasannya tanpa iPhone.
    public var ajakan: Ajakan?
    /// Nama dan nomor saja; pesannya tetap di iPhone karena Pesan di Watch belum tentu menerima isian.
    public var orang: [OrangTepercaya]?

    public init(
        pesan: [PesanDiri]? = [], saran: [Aktivitas] = [], hapusSebelum: Date? = nil, ajakan: Ajakan? = nil,
        orang: [OrangTepercaya]? = nil
    ) {
        self.pesan = pesan
        self.saran = saran
        self.hapusSebelum = hapusSebelum
        self.ajakan = ajakan
        self.orang = orang?.map(\.tanpaPesan)
    }

    /// Yang tidak ikut terkirim diambil dari kiriman sebelumnya.
    public func melengkapi(_ lama: KirimanKeJam) -> KirimanKeJam {
        var hasil = self
        hasil.pesan = pesan ?? lama.pesan
        hasil.orang = orang ?? lama.orang
        // Riwayat yang sudah dihapus tidak boleh kembali.
        hasil.hapusSebelum = [hapusSebelum, lama.hapusSebelum].compactMap { $0 }.max()
        return hasil
    }

    public func data() throws -> Data { try JSONEncoder().encode(self) }
    public init(data: Data) throws { self = try JSONDecoder().decode(Self.self, from: data) }
}

/// Satu kabar dari Apple Watch. Diantrekan sistem sampai iPhone terjangkau.
public enum KirimanKePonsel: Codable, Hashable, Sendable {
    case momen(Momen)
    /// Dikirim saat ajakan dibuka, lalu sekali lagi bila ketepatan waktunya dijawab.
    case ajakan(id: UUID, ketepatan: KetepatanWaktu?, pada: Date)
    case jeda(LamaJeda, sejak: Date)

    public func data() throws -> Data { try JSONEncoder().encode(self) }
    public init(data: Data) throws { self = try JSONDecoder().decode(Self.self, from: data) }
}
