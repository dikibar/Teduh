import Foundation

/// Urutan mengikuti layar "Semua latihan".
public enum Aktivitas: String, Codable, CaseIterable, Identifiable, Sendable {
    case amatiSekitar
    case aturNapas
    case getaranTenang
    case relaksasiOtot
    case suaraTenang
    case pesanDiri
    case orangTepercaya
    case jurnal

    public var id: Self { self }

    /// Relaksasi otot dan jurnal dipandu di iPhone saja.
    public static let diWatch: [Aktivitas] = [
        .amatiSekitar, .aturNapas, .getaranTenang, .suaraTenang, .pesanDiri, .orangTepercaya,
    ]

    /// Getaran hanya terasa di Watch. Di iPhone, latihannya berupa petunjuk membuka jam.
    public var bisaDiPonsel: Bool { self != .getaranTenang }
}

public enum StatusSesi: String, Codable, Sendable {
    case berjalan
    case selesai
    /// Dihentikan pengguna atau sistem. Tidak pernah dihitung sebagai selesai (R2).
    case terputus
}

public enum Respons: String, Codable, Sendable {
    case membantu
    case biasa
    case kurangCocok
    /// Latihannya malah membuat tidak nyaman. Pengguna lalu ditanya apakah masih mau disarankan.
    case takNyaman
    case dilewati
}

/// Data simulasi harus selalu bisa dipisahkan dari data nyata.
public enum AsalMomen: String, Codable, Sendable {
    case manual
    case simulasi
}

public struct Sesi: Codable, Hashable, Sendable {
    /// Membuka lalu langsung menutup layar belum dihitung sebagai latihan.
    public static let durasiMinimal: TimeInterval = 5
    public static func layakDicatat(_ durasi: TimeInterval) -> Bool { durasi >= durasiMinimal }

    public var aktivitas: Aktivitas
    public var status: StatusSesi
    public var durasi: TimeInterval
    /// `nil` berarti belum ada tanggapan, berbeda dari `.dilewati`.
    public var respons: Respons?

    public init(
        aktivitas: Aktivitas,
        status: StatusSesi = .berjalan,
        durasi: TimeInterval = 0,
        respons: Respons? = nil
    ) {
        self.aktivitas = aktivitas
        self.status = status
        self.durasi = durasi
        self.respons = respons
    }
}

/// Satu momen yang ditandai pengguna. Tidak memuat angka tubuh.
public struct Momen: Codable, Hashable, Identifiable, Sendable {
    public let id: UUID
    /// Waktu kejadian, bukan waktu sinkronisasi atau waktu sampel sensor.
    public let waktu: Date
    /// Zona saat kejadian, supaya jam asli tetap tampil setelah pengguna berpindah zona.
    public let zonaWaktu: TimeZone
    public let asal: AsalMomen
    /// `nil` berarti hanya ditandai, tanpa latihan.
    public var sesi: Sesi?
    public var revisi: Int

    public init(
        id: UUID = UUID(),
        waktu: Date,
        zonaWaktu: TimeZone = .current,
        asal: AsalMomen = .manual,
        sesi: Sesi? = nil,
        revisi: Int = 1
    ) {
        self.id = id
        self.waktu = waktu
        self.zonaWaktu = zonaWaktu
        self.asal = asal
        self.sesi = sesi
        self.revisi = revisi
    }
}
