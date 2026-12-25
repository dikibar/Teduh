import Foundation
import TeduhCore

/// Detak dari Apple Watch, dibaca saja. Sampel yang dikembalikan selalu pengukuran asli (R4).
@MainActor
public protocol PembacaDetak: AnyObject {
    var tersedia: Bool { get }
    func mintaIzin() async throws
    func sampel(dalam rentang: DateInterval) async throws -> [SampelDetak]
    func terbaru() async throws -> SampelDetak?
    /// Closure dipanggil setiap ada sampel baru, juga saat aplikasi dibangunkan di latar.
    /// Sistem baru diberi tahu setelah closure itu selesai.
    func pantau(_ saatAdaSampel: @escaping @MainActor () async -> Void)
    func berhentiMemantau()
}

/// Menampilkan ajakan tanpa angka dan tanpa alasan, karena layar terkunci bisa dilihat orang lain.
@MainActor
public protocol PenyampaiAjakan: AnyObject {
    func mintaIzin() async -> Bool
    /// Pengguna mematikannya di Pengaturan iPhone.
    func ditolak() async -> Bool
    func sampaikan(_ id: Ajakan.ID) async throws
    /// Menggantikan semua jadwal sebelumnya.
    func jadwalkan(_ semua: [Pengingat])
}

/// Hubungan iPhone dan Watch. Aplikasi tetap berfungsi penuh bila perangkat lain tidak ada.
@MainActor
public protocol PenghubungPerangkat: AnyObject {
    /// Keadaan terakhir dari perangkat lain.
    var saatKonteks: (Data) -> Void { get set }
    /// Satu catatan beserta tandanya.
    var saatCatatan: (_ isi: Data, _ tanda: String) -> Void { get set }
    /// Perangkat lain sudah menyimpan catatan dengan tanda ini.
    var saatDiakui: (_ tanda: String) -> Void { get set }
    var saatAktif: () -> Void { get set }
    var saatTerjangkau: (Bool) -> Void { get set }
    /// Hanya di iPhone: Watch berpasangan dan Teduh terpasang di sana.
    var saatTerpasang: (Bool) -> Void { get set }

    func mulai()
    /// Hanya keadaan terakhir yang sampai.
    func kirimKonteks(_ data: Data)
    /// Diantrekan sistem. Tanda yang masih mengantre tidak dikirim dua kali.
    func kirimCatatan(_ data: Data, tanda: String)
    func akui(_ tanda: String)
}
