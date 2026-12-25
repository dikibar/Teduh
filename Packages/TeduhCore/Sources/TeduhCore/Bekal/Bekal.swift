import Foundation

/// Rencana "kalau … aku …" yang disiapkan saat tenang.
public struct Bekal: Codable, Hashable, Identifiable, Sendable {
    public static let panjangMaksimum = 80

    public enum Pemicu: Codable, Hashable, Sendable {
        case berdebar, presentasi, pikiranBerputar, susahTidur, panik
        case sendiri(String)

        public static let pilihan: [Pemicu] = [.berdebar, .presentasi, .pikiranBerputar, .susahTidur]
    }

    public enum Tindakan: Codable, Hashable, Sendable {
        case sebutLima, minumAir, lihatBenda, rasakanLantai
        case kirimPesan(nama: String)
        case sendiri(String)

        /// Latihan yang sama artinya, supaya bekal bisa langsung dimulai.
        public var aktivitas: Aktivitas? {
            switch self {
            case .sebutLima: .amatiSekitar
            case .kirimPesan: .orangTepercaya
            case .minumAir, .lihatBenda, .rasakanLantai, .sendiri: nil
            }
        }
    }

    public struct Pengingat: Codable, Hashable, Sendable {
        public enum Mendahului: Int, Codable, CaseIterable, Identifiable, Sendable {
            case pasJamnya = 0
            case limaBelasMenit = 15
            case satuJam = 60
            public var id: Self { self }
        }

        public var acara: Date
        public var mendahului: Mendahului

        public init(acara: Date, mendahului: Mendahului = .limaBelasMenit) {
            self.acara = acara
            self.mendahului = mendahului
        }

        public var waktu: Date { acara.addingTimeInterval(-Double(mendahului.rawValue) * 60) }
    }

    public let id: UUID
    public var kalau: Pemicu
    public var aku: Tindakan
    public var saatPanik: Bool
    public var diJam: Bool
    public var pengingat: Pengingat?

    public init(
        id: UUID = UUID(), kalau: Pemicu, aku: Tindakan, saatPanik: Bool = true, diJam: Bool = true,
        pengingat: Pengingat? = nil
    ) {
        self.id = id
        self.kalau = kalau
        self.aku = aku
        self.saatPanik = saatPanik
        self.diJam = diJam
        self.pengingat = pengingat
    }

    /// Acaranya dalam dua jam ke depan, atau baru mulai seperempat jam lalu.
    public func sebentarLagi(pada kini: Date) -> Bool {
        guard let acara = pengingat?.acara else { return false }
        return (-15 * 60...2 * 3600).contains(acara.timeIntervalSince(kini))
    }

    /// Tulisan sendiri dirapikan. `nil` bila kosong.
    public static func rapikan(_ teks: String) -> String? {
        var rapi = teks.trimmingCharacters(in: .whitespacesAndNewlines)
        while let akhir = rapi.last, ".,".contains(akhir) { rapi.removeLast() }
        guard !rapi.isEmpty else { return nil }
        return String(rapi.prefix(panjangMaksimum))
    }

    /// Rencana yang isinya menahan atau melarang perasaan sulit dilakukan saat cemas.
    /// Hanya memicu saran di layar; pengguna tetap boleh memakainya.
    public static func menahanPerasaan(_ teks: String) -> Bool {
        let kata = teks.lowercased().split { !$0.isLetter }.map(String.init)
        let kalimat = " " + kata.joined(separator: " ") + " "
        let larangan = [
            "nggak boleh", "ngga boleh", "gak boleh", "ga boleh", "tidak boleh", "jangan", "harus tenang",
            "harus kuat", "harus bisa tenang", "berhenti cemas", "berhenti khawatir", "berhenti takut",
            "tahan", "menahan", "lupakan", "melupakan",
        ]
        return larangan.contains { kalimat.contains(" \($0) ") }
    }
}

extension [Bekal] {
    /// Bekal berpengingat yang acaranya paling dekat dan belum lewat.
    public func acaraTerdekat(pada kini: Date = .now) -> Bekal? {
        compactMap { satu in satu.pengingat.map { (bekal: satu, acara: $0.acara) } }
            .filter { $0.acara > kini }
            .min { $0.acara < $1.acara }?.bekal
    }
}
