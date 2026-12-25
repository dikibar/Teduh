import Foundation

/// Hari dan jam yang dipilih pengguna sendiri untuk diajak.
public struct JamPilihan: Codable, Hashable, Sendable {
    /// Senin lebih dulu.
    public enum Hari: Int, Codable, CaseIterable, Identifiable, Sendable {
        case senin = 2
        case selasa, rabu, kamis, jumat, sabtu
        case minggu = 1

        public var id: Self { self }
        public static let allCases: [Hari] = [.senin, .selasa, .rabu, .kamis, .jumat, .sabtu, .minggu]
        public static let hariKerja: Set<Hari> = [.senin, .selasa, .rabu, .kamis, .jumat]
    }

    public static let pilihanMenit = Array(stride(from: 0, to: 60, by: 5))

    public var menyala: Bool
    public var hari: Set<Hari>
    public var jam: Int
    public var menit: Int

    public init(menyala: Bool = false, hari: Set<Hari> = Hari.hariKerja, jam: Int = 15, menit: Int = 30) {
        self.menyala = menyala
        self.hari = hari
        self.jam = jam
        self.menit = menit
    }

    public var setiapHari: Bool { hari.count == Hari.allCases.count }

    /// Hari yang berurutan menjadi satu kelompok, dimulai dari Senin.
    public var kelompokHari: [[Hari]] {
        Hari.allCases.split { !hari.contains($0) }.map(Array.init)
    }

    /// Jamnya jatuh di waktu tenang, jadi tidak akan pernah mengajak.
    public func terhalang(_ tenang: WaktuTenang?) -> Bool { tenang?.berlaku(padaJam: jam) == true }

    /// Usulan pertama setelah pengguna mengizinkan notifikasi. Selalu di luar waktu tenangnya.
    public static func awal(_ jawaban: Jawaban) -> JamPilihan {
        let jam = jawaban.waktuTenang == .jamKerja ? 17 : 15
        let hari: Set<Hari> = jawaban.ajakan == .jarang ? [.senin, .kamis] : Hari.hariKerja
        return JamPilihan(menyala: true, hari: hari, jam: jam, menit: 30)
    }
}

/// Satu notifikasi yang dijadwalkan lebih dulu, tanpa membaca data tubuh.
public struct Pengingat: Codable, Hashable, Sendable {
    public enum Asal: Codable, Hashable, Sendable {
        case jamPilihan
        case bekal(Bekal.ID)
    }

    public let waktu: Date
    public let asal: Asal

    public init(waktu: Date, asal: Asal) {
        self.waktu = waktu
        self.asal = asal
    }

    /// Dijadwalkan sejauh ini, supaya tetap berjalan walau aplikasi lama tidak dibuka.
    public static let hariKeDepan = 30

    /// Paling banyak satu setiap hari. Bekal yang waktunya dipilih untuk satu acara didahulukan.
    public static func rencana(
        pengaturan: PengaturanAjakan, waktuTenang: WaktuTenang?, bekal: [Bekal], dari kini: Date,
        kalender: Calendar = .teduh
    ) -> [Pengingat] {
        guard pengaturan.notifikasi else { return [] }
        let hariIni = kalender.startOfDay(for: kini)
        let sudahAda = Set((pengaturan.ajakanSepekan ?? []).map(kalender.startOfDay))
        func boleh(_ waktu: Date) -> Bool {
            waktu > kini && !pengaturan.dijeda(pada: waktu)
                && waktuTenang?.berlaku(padaJam: kalender.component(.hour, from: waktu)) != true
                && !sudahAda.contains(kalender.startOfDay(for: waktu))
        }
        let dariBekal =
            pengaturan.ingatkanBekal
            ? bekal.compactMap { satu in
                satu.pengingat.map { Pengingat(waktu: $0.waktu, asal: .bekal(satu.id)) }
            }.sorted { $0.waktu < $1.waktu } : []
        var dariJam: [Pengingat] = []
        if let pilihan = pengaturan.jamPilihan, pilihan.menyala {
            dariJam = (0..<hariKeDepan).compactMap { selisih in
                let hari = kalender.hari(selisih, dari: hariIni)
                guard let nama = JamPilihan.Hari(rawValue: kalender.component(.weekday, from: hari)),
                    pilihan.hari.contains(nama)
                else { return nil }
                return kalender.date(
                    bySettingHour: pilihan.jam, minute: pilihan.menit, second: 0, of: hari
                ).map { Pengingat(waktu: $0, asal: .jamPilihan) }
            }
        }
        var terpakai: Set<Date> = []
        return (dariBekal + dariJam)
            .filter { boleh($0.waktu) && terpakai.insert(kalender.startOfDay(for: $0.waktu)).inserted }
            .sorted { $0.waktu < $1.waktu }
    }
}
