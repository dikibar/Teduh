import Foundation

/// Satu berkas JSON untuk setiap jenis data, di perangkat saja. Folder tidak ikut cadangan iCloud.
public struct BerkasTeduh: Sendable {
    private let folder: URL

    public init(folder: URL) throws {
        self.folder = folder
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var tujuan = folder
        var nilai = URLResourceValues()
        nilai.isExcludedFromBackup = true
        try tujuan.setResourceValues(nilai)
    }

    /// `nil` berarti belum pernah disimpan. Berkas yang rusak dilempar sebagai galat, supaya tidak ditimpa diam-diam.
    public func baca<Isi: Decodable>(_ jenis: Isi.Type, dari nama: String) throws -> Isi? {
        let berkas = alamat(nama)
        guard FileManager.default.fileExists(atPath: berkas.path) else { return nil }
        return try JSONDecoder().decode(jenis, from: Data(contentsOf: berkas))
    }

    public func simpan(_ isi: some Encodable, ke nama: String) throws {
        let data = try JSONEncoder().encode(isi)
        #if os(macOS)
            try data.write(to: alamat(nama), options: .atomic)
        #else
            // Terkunci sampai perangkat dibuka pertama kali, supaya sinkronisasi latar tetap bisa menulis.
            try data.write(
                to: alamat(nama), options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        #endif
    }

    public func hapus(_ nama: String) throws {
        let berkas = alamat(nama)
        guard FileManager.default.fileExists(atPath: berkas.path) else { return }
        try FileManager.default.removeItem(at: berkas)
    }

    /// Memindahkan berkas rusak ke samping, supaya isinya masih bisa diselamatkan.
    public func sisihkan(_ nama: String) throws {
        try buangSisihan(nama)
        try FileManager.default.moveItem(at: alamat(nama), to: alamat(nama + ".rusak"))
    }

    public func buangSisihan(_ nama: String) throws { try hapus(nama + ".rusak") }

    private func alamat(_ nama: String) -> URL { folder.appending(path: nama + ".json") }
}
