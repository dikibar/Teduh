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
    /// Hanya bekal yang dipilih pengguna untuk disimpan di Watch.
    public var bekal: [Bekal]?
    public var titipan: [Titipan]?

    public init(
        pesan: [PesanDiri]? = [], saran: [Aktivitas] = [], hapusSebelum: Date? = nil, ajakan: Ajakan? = nil,
        orang: [OrangTepercaya]? = nil, bekal: [Bekal]? = nil, titipan: [Titipan]? = nil
    ) {
        self.pesan = pesan
        self.saran = saran
        self.hapusSebelum = hapusSebelum
        self.ajakan = ajakan
        self.orang = orang?.map(\.tanpaPesan)
        self.bekal = bekal?.filter(\.diJam)
        self.titipan = titipan
    }

    /// Yang tidak ikut terkirim diambil dari kiriman sebelumnya.
    public func melengkapi(_ lama: KirimanKeJam) -> KirimanKeJam {
        var hasil = self
        hasil.pesan = pesan ?? lama.pesan
        hasil.orang = orang ?? lama.orang
        hasil.bekal = bekal ?? lama.bekal
        hasil.titipan = titipan ?? lama.titipan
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
    /// Titipan baru, atau titipan lama yang jamnya dipindah.
    case titipan(Titipan)
    /// Titipan yang sudah dibahas di Watch. Isinya tidak perlu ikut, hanya penandanya.
    case titipanSelesai(Titipan.ID)

    public func data() throws -> Data { try JSONEncoder().encode(self) }
    public init(data: Data) throws { self = try JSONDecoder().decode(Self.self, from: data) }
}
