import Foundation
import Observation

/// Membaca dan menyimpan berkas tanpa pernah menimpa data yang gagal dibaca.
@Observable
@MainActor
public final class Laci {
    /// Isi lama tidak bisa dibaca. Salinannya disisihkan, dan catatan baru tetap tersimpan.
    public private(set) var adaBerkasRusak = false
    public private(set) var gagalMenyimpan: Bool

    /// Berkas yang ada tetapi belum bisa dibuka, misalnya saat perangkat masih terkunci.
    @ObservationIgnored private var terkunci: Set<String> = []
    @ObservationIgnored private let berkas: BerkasTeduh?

    public init(folder: URL) {
        berkas = try? BerkasTeduh(folder: folder)
        gagalMenyimpan = berkas == nil
    }

    public func baca<Isi: Decodable>(_ jenis: Isi.Type, dari nama: String) -> Isi? {
        do {
            return try berkas?.baca(jenis, dari: nama)
        } catch is DecodingError {
            adaBerkasRusak = true
            do { try berkas?.sisihkan(nama) } catch { terkunci.insert(nama) }
        } catch {
            terkunci.insert(nama)
            gagalMenyimpan = true
        }
        return nil
    }

    @discardableResult
    public func simpan(_ isi: some Encodable, ke nama: String) -> Bool {
        guard let berkas, !terkunci.contains(nama) else { return false }
        do {
            try berkas.simpan(isi, ke: nama)
            gagalMenyimpan = !terkunci.isEmpty
            return true
        } catch {
            gagalMenyimpan = true
            return false
        }
    }
}
