import Foundation

/// Orang yang bisa dihubungi pengguna. Menyimpannya bukan izin untuk mengirim apa pun.
public struct OrangTepercaya: Codable, Hashable, Identifiable, Sendable {
    public let id: UUID
    public var nama: String
    public var hubungan: String
    /// Hanya angka, dengan tanda tambah di depan bila ada.
    public let nomor: String
    public var pesan: String

    /// Mengembalikan `nil` bila nama atau nomornya kosong.
    public init?(id: UUID = UUID(), nama: String, hubungan: String = "", nomor: String, pesan: String = "") {
        let nama = nama.trimmingCharacters(in: .whitespacesAndNewlines)
        let nomor = Self.rapikan(nomor: nomor)
        guard !nama.isEmpty, nomor.contains(where: \.isNumber) else { return nil }
        self.id = id
        self.nama = nama
        self.hubungan = hubungan.trimmingCharacters(in: .whitespacesAndNewlines)
        self.nomor = nomor
        self.pesan = pesan.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public var inisial: String { nama.first.map { String($0).uppercased() } ?? "" }

    /// Isian yang diubah langsung dirapikan dengan aturan yang sama seperti saat dibuat.
    public var dirapikan: OrangTepercaya? {
        OrangTepercaya(id: id, nama: nama, hubungan: hubungan, nomor: nomor, pesan: pesan)
    }

    public var tanpaPesan: OrangTepercaya {
        var salinan = self
        salinan.pesan = ""
        return salinan
    }

    public var alamatTelepon: URL? { URL(string: "tel:\(nomor)") }

    /// Membuka percakapan di Pesan. Isinya draf; pengguna sendiri yang menekan Kirim.
    public func alamatPesan(isi: String = "") -> URL? {
        guard !isi.isEmpty else { return URL(string: "sms:\(nomor)") }
        var aman = CharacterSet.alphanumerics
        aman.insert(charactersIn: "-._~")
        guard let teks = isi.addingPercentEncoding(withAllowedCharacters: aman) else { return nil }
        return URL(string: "sms:\(nomor)&body=\(teks)")
    }

    static func rapikan(nomor: String) -> String {
        let angka = nomor.compactMap { $0.wholeNumberValue.map(String.init) }.joined()
        return nomor.trimmingCharacters(in: .whitespaces).hasPrefix("+") ? "+" + angka : angka
    }
}
