import Foundation
import Observation

/// Membaca dan menyimpan berkas tanpa pernah menimpa data yang gagal dibaca.
@Observable
@MainActor
public final class Laci {
    /// Isi lama tidak bisa dibaca. Salinannya disisihkan, dan catatan baru tetap tersimpan.
    public private(set) var adaBerkasRusak = false
    public var gagalMenyimpan: Bool { berkas == nil || !tertunda.isEmpty || !terkunci.isEmpty }

    /// Berkas yang ada tetapi belum bisa dibuka, misalnya saat perangkat masih terkunci.
    private var terkunci: Set<String> = []
    /// Isi terbaru yang gagal ditulis, dicoba lagi sampai berhasil.
    private var tertunda: [String: @MainActor () throws -> Void] = [:]
    /// Isinya di memori bukan isi yang sebenarnya, jadi jangan dikirim ke perangkat lain.
    @ObservationIgnored private var tidakTerbaca: Set<String> = []
    @ObservationIgnored private let berkas: BerkasTeduh?

    public init(folder: URL) {
        berkas = try? BerkasTeduh(folder: folder)
    }

    public func baca<Isi: Decodable>(_ jenis: Isi.Type, dari nama: String) -> Isi? {
        do {
            return try berkas?.baca(jenis, dari: nama)
        } catch is DecodingError {
            tidakTerbaca.insert(nama)
            adaBerkasRusak = true
            do { try berkas?.sisihkan(nama) } catch { terkunci.insert(nama) }
        } catch {
            tidakTerbaca.insert(nama)
            terkunci.insert(nama)
        }
        return nil
    }

    @discardableResult
    public func simpan(_ isi: some Encodable, ke nama: String) -> Bool {
        guard let berkas, !terkunci.contains(nama) else { return false }
        do {
            try berkas.simpan(isi, ke: nama)
            tertunda[nama] = nil
            tidakTerbaca.remove(nama)
            return true
        } catch {
            tertunda[nama] = { try berkas.simpan(isi, ke: nama) }
            return false
        }
    }

    public func terbaca(_ nama: String) -> Bool { !tidakTerbaca.contains(nama) }

    /// Dipanggil saat aplikasi dibuka lagi.
    /// - Returns: `true` bila ada berkas yang tadinya terkunci dan sekarang perlu dibaca ulang.
    public func cobaLagi() -> Bool {
        for (nama, tulis) in tertunda where (try? tulis()) != nil {
            tertunda[nama] = nil
            tidakTerbaca.remove(nama)
        }
        guard !terkunci.isEmpty else { return false }
        tidakTerbaca.subtract(terkunci)
        terkunci = []
        return true
    }
}
