import Foundation

public enum KetepatanWaktu: String, Codable, Sendable {
    case pas, kurangPas
}

/// Satu ajakan yang sudah dikirim, beserta angka yang menjadi alasannya.
public struct Ajakan: Codable, Hashable, Identifiable, Sendable {
    /// Setelah selama ini, angkanya mungkin sudah tidak menggambarkan keadaan sekarang.
    public static let umurSegar: TimeInterval = 15 * 60

    public let id: UUID
    public let waktu: Date
    public let waktuUkur: Date
    public let bpm: Int
    public let pola: PolaPribadi?
    public let aktivitas: Aktivitas
    public var dibuka: Bool
    /// Terpisah dari manfaat latihan. `nil` berarti belum dijawab.
    public var ketepatan: KetepatanWaktu?
    public var dinilaiPada: Date?

    public init(
        id: UUID = UUID(), waktu: Date, waktuUkur: Date, bpm: Int, pola: PolaPribadi?, aktivitas: Aktivitas,
        dibuka: Bool = false, ketepatan: KetepatanWaktu? = nil
    ) {
        self.id = id
        self.waktu = waktu
        self.waktuUkur = waktuUkur
        self.bpm = bpm
        self.pola = pola
        self.aktivitas = aktivitas
        self.dibuka = dibuka
        self.ketepatan = ketepatan
    }

    public func terdahulu(pada kini: Date) -> Bool { kini.timeIntervalSince(waktuUkur) > Self.umurSegar }
}

public enum LamaJeda: String, Codable, CaseIterable, Identifiable, Sendable {
    case sampaiBesok, tigaHari, satuMinggu, sampaiDinyalakan
    public var id: Self { self }

    /// `nil` berarti tanpa batas waktu.
    public func berakhir(dari kini: Date, kalender: Calendar = .teduh) -> Date? {
        let hari =
            switch self {
            case .sampaiBesok: 1
            case .tigaHari: 3
            case .satuMinggu: 7
            case .sampaiDinyalakan: 0
            }
        guard hari > 0 else { return nil }
        return kalender.date(byAdding: .day, value: hari, to: kalender.startOfDay(for: kini))
    }
}

/// Semua mati sampai pengguna menyalakannya sendiri.
public struct PengaturanAjakan: Codable, Hashable, Sendable {
    public enum Jeda: Codable, Hashable, Sendable {
        case sampai(Date)
        case tanpaBatas
    }

    public var notifikasi = false
    public var detak = false
    public private(set) var jeda: Jeda?
    /// Pilihan jeda terbaru yang menang, dari iPhone maupun Watch, walau kabarnya tiba terlambat.
    public private(set) var jedaDiubah: Date?
    /// Waktu ajakan dan latihan terakhir, tanpa angka. Bertahan saat riwayat dihapus, supaya batas ajakan tetap berlaku.
    public private(set) var ajakanSepekan: [Date]?
    public private(set) var latihanTerakhir: Date?
    public var jamPilihan: JamPilihan?
    private var bekalMengingatkan: Bool?
    private var dariDetak: Bool?
    /// Jadwal terakhir yang diserahkan ke sistem. Yang waktunya lewat dihitung sebagai ajakan hari itu.
    public private(set) var terjadwal: [Date]?

    public init() {}

    /// Menyala sejak awal, karena waktunya sudah dipilih pengguna di bekalnya.
    public var ingatkanBekal: Bool {
        get { bekalMengingatkan ?? true }
        set { bekalMengingatkan = newValue }
    }

    /// Terpisah dari `detak`: pengguna bisa melihat polanya tanpa mau diajak karenanya.
    public var ajakDariDetak: Bool {
        get { dariDetak ?? false }
        set { dariDetak = newValue }
    }

    public mutating func jadwalkan(_ baru: [Date], pada kini: Date, kalender: Calendar = .teduh) {
        ingat(ajakan: (terjadwal ?? []).filter { $0 <= kini }, pada: kini, kalender: kalender)
        terjadwal = baru
    }

    public func dijeda(pada kini: Date) -> Bool {
        switch jeda {
        case nil: false
        case .sampai(let batas): kini < batas
        case .tanpaBatas: true
        }
    }

    public mutating func jeda(_ lama: LamaJeda, dari kini: Date, kalender: Calendar = .teduh) {
        guard kini >= jedaDiubah ?? .distantPast else { return }
        jeda = lama.berakhir(dari: kini, kalender: kalender).map { .sampai($0) } ?? .tanpaBatas
        jedaDiubah = kini
    }

    public mutating func akhiriJeda(pada kini: Date) {
        jeda = nil
        jedaDiubah = kini
    }

    public mutating func ingat(ajakan: [Date], pada kini: Date, kalender: Calendar = .teduh) {
        let batas = kalender.hari(-7, dari: kini)
        ajakanSepekan = Set((ajakanSepekan ?? []) + ajakan).filter { $0 > batas }.sorted()
    }

    public mutating func lupakan(ajakan: Date) {
        ajakanSepekan?.removeAll { $0 == ajakan }
    }

    /// Latihan yang sudah tidak memengaruhi ajakan tidak ikut disimpan.
    public mutating func ingat(latihan: Date?, pada kini: Date) {
        let terakhir = [latihanTerakhir, latihan].compactMap { $0 }.max()
        latihanTerakhir = terakhir.flatMap {
            kini.timeIntervalSince($0) < PenimbangAjakan.jedaSetelahLatihan ? $0 : nil
        }
    }
}

/// Alasan hari itu tidak ada ajakan, untuk ditunjukkan di riwayat.
public enum AlasanLewat: String, Codable, Sendable {
    case mati, dijeda, waktuTenang, sudahAda, hariTanpaAjakan, baruBerlatih
    case datanyaTerlambat, sedangBergerak, gerakTidakJelas, polaBelumCukup, sepertiBiasa
    case jamKurangPas
}

public struct HariTanpaAjakan: Codable, Hashable, Sendable {
    public let waktu: Date
    public let alasan: AlasanLewat

    public init(waktu: Date, alasan: AlasanLewat) {
        self.waktu = waktu
        self.alasan = alasan
    }
}
