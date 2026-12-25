import Foundation

/// Satu khawatir yang disimpan sampai jam yang dipilih pengguna. Begitu selesai dibahas, isinya dihapus.
public struct Titipan: Codable, Hashable, Identifiable, Sendable {
    public static let panjangMaksimum = 200
    public static let pilihanMenit = [10, 15, 20]
    public static let menitAwal = 15

    public enum Keadaan: Sendable {
        case menunggu, siap
        /// Waktunya lewat tanpa dibuka. Isinya tetap ada sampai pengguna memilih.
        case terlewat
    }

    /// Yang dilakukan bila pikirannya muncul sebelum waktunya.
    public enum SaatMuncul: Codable, Hashable, Sendable {
        case bilangNanti, halKecil, sebutLima
        case sendiri(String)
    }

    public let id: UUID
    public let isi: String
    public let dibuat: Date
    public private(set) var buka: Date
    public let menit: Int
    public let saatMuncul: SaatMuncul?

    /// Mengembalikan `nil` bila isinya kosong.
    public init?(
        id: UUID = UUID(), isi: String, dibuat: Date, buka: Date, menit: Int = Self.menitAwal,
        saatMuncul: SaatMuncul? = nil
    ) {
        let rapi = isi.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rapi.isEmpty else { return nil }
        self.id = id
        self.isi = String(rapi.prefix(Self.panjangMaksimum))
        self.dibuat = dibuat
        self.buka = buka
        self.menit = menit
        self.saatMuncul = saatMuncul
    }

    public func keadaan(pada kini: Date) -> Keadaan {
        if kini < buka { return .menunggu }
        return kini < buka.addingTimeInterval(Double(menit) * 60) ? .siap : .terlewat
    }

    /// Jam yang sama, di hari sesudah hari ini.
    public func dipindahKeBesok(pada kini: Date, kalender: Calendar = .teduh) -> Titipan {
        let besok = kalender.hari(1, dari: kalender.startOfDay(for: kini))
        let jam = kalender.dateComponents([.hour, .minute], from: buka)
        var hasil = self
        hasil.buka =
            kalender.date(bySettingHour: jam.hour ?? 9, minute: jam.minute ?? 0, second: 0, of: besok)
            ?? besok
        return hasil
    }
}

/// Jam buka yang ditawarkan lebih dulu.
public enum WaktuBuka: CaseIterable, Sendable {
    case nantiSore, besokPagi

    /// `nil` bila sudah terlalu dekat atau lewat.
    public func tanggal(dari kini: Date, kalender: Calendar = .teduh) -> Date? {
        switch self {
        case .nantiSore:
            let sore = kalender.date(bySettingHour: 17, minute: 0, second: 0, of: kini)
            return sore.flatMap { $0.timeIntervalSince(kini) >= 30 * 60 ? $0 : nil }
        case .besokPagi:
            // Lewat tengah malam, "besok pagi" berarti pagi yang sebentar lagi datang.
            let dini = kalender.component(.hour, from: kini) < 4
            let hari = dini ? kini : kalender.hari(1, dari: kini)
            return kalender.date(bySettingHour: 9, minute: 0, second: 0, of: hari)
        }
    }
}

extension WaktuBuka {
    /// Usulan pertama yang masih bisa dipilih. "Besok pagi" selalu tersedia.
    public static func terdekat(dari kini: Date, kalender: Calendar = .teduh) -> Date {
        allCases.lazy.compactMap { $0.tanggal(dari: kini, kalender: kalender) }.first
            ?? kalender.hari(1, dari: kini)
    }
}

extension [Titipan] {
    /// Yang waktunya sudah tiba, termasuk yang terlewat. Yang paling lama menunggu lebih dulu.
    public func bisaDibuka(pada kini: Date) -> [Titipan] {
        filter { $0.keadaan(pada: kini) != .menunggu }.sorted { $0.buka < $1.buka }
    }

    public func menunggu(pada kini: Date) -> [Titipan] {
        filter { $0.keadaan(pada: kini) == .menunggu }.sorted { $0.buka < $1.buka }
    }
}

/// Satu langkah yang bisa dikerjakan, beserta waktunya. Tidak menjadi pengingat.
public struct LangkahKecil: Hashable, Sendable {
    public enum Kapan: CaseIterable, Identifiable, Sendable {
        case sekarang, malamIni, besokPagi
        public var id: Self { self }
    }

    public let isi: String
    public let kapan: Kapan

    /// Mengembalikan `nil` bila isinya kosong.
    public init?(isi: String, kapan: Kapan) {
        let rapi = isi.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rapi.isEmpty else { return nil }
        self.isi = rapi
        self.kapan = kapan
    }
}

/// Stoples yang sedang dibuka. Hanya di memori; pemilik data yang menghapus atau memindahkan isinya.
public struct SesiStoples: Hashable, Sendable {
    public enum Hasil: Hashable, Sendable {
        case sudahNggak, dibiarkan, dititipLagi
        case langkah(LangkahKecil)
    }

    public let titipan: [Titipan]
    public let jamBuka: Date
    public let batas: Date
    public private(set) var hasil: [Titipan.ID: Hasil] = [:]

    /// Yang terlewat pun mendapat waktu penuh sejak dibuka.
    /// Mengembalikan `nil` bila belum ada yang boleh dibuka.
    public init?(_ semua: [Titipan], pada kini: Date) {
        let siap = semua.bisaDibuka(pada: kini)
        guard let pertama = siap.first else { return nil }
        titipan = siap
        jamBuka = pertama.buka
        batas = kini.addingTimeInterval(Double(siap.map(\.menit).max() ?? Titipan.menitAwal) * 60)
    }

    public var kini: Titipan? { titipan.first { hasil[$0.id] == nil } }
    public var tersisa: [Titipan] { titipan.filter { hasil[$0.id] == nil } }
    public var langkah: LangkahKecil? {
        titipan.lazy.compactMap {
            if case .langkah(let satu) = hasil[$0.id] { satu } else { nil }
        }.last
    }

    public mutating func tandai(_ id: Titipan.ID, _ satu: Hasil) { hasil[id] = satu }

    /// Dibulatkan ke atas, supaya tidak tertulis nol selagi masih ada waktu.
    public func sisaMenit(pada kini: Date) -> Int {
        max(0, Int((batas.timeIntervalSince(kini) / 60).rounded(.up)))
    }
}
