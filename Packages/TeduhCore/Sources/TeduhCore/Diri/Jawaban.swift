import Foundation

public enum Situasi: String, Codable, CaseIterable, Identifiable, Sendable {
    case presentasi, kerjaan, keramaian, perjalanan, orangBaru, sebelumTidur, berita, obrolan, belumTahu
    public var id: Self { self }
}

public enum Pengalaman: String, Codable, CaseIterable, Identifiable, Sendable {
    case berdebar, pikiranBerputar, badanTegang, napasPendek, susahDijelaskan
    public var id: Self { self }
}

public enum KenyamananNapas: String, Codable, CaseIterable, Identifiable, Sendable {
    case nyaman, kadang, kurang
    public var id: Self { self }
}

public enum Bantuan: String, Codable, CaseIterable, Identifiable, Sendable {
    case amati, getaran, suara, menulis
    public var id: Self { self }

    public var aktivitas: Aktivitas {
        switch self {
        case .amati: .amatiSekitar
        case .getaran: .getaranTenang
        case .suara: .suaraTenang
        case .menulis: .jurnal
        }
    }
}

public enum WaktuTenang: String, Codable, CaseIterable, Identifiable, Sendable {
    case pagi, jamKerja, malam, tidakAda
    public var id: Self { self }

    /// Jam mulai dan berakhir. `malam` melewati tengah malam.
    public var jam: (mulai: Int, akhir: Int)? {
        switch self {
        case .pagi: (5, 9)
        case .jamKerja: (9, 17)
        case .malam: (21, 5)
        case .tidakAda: nil
        }
    }

    public func berlaku(padaJam satu: Int) -> Bool {
        guard let (mulai, akhir) = jam else { return false }
        return mulai < akhir ? (mulai..<akhir).contains(satu) : satu >= mulai || satu < akhir
    }
}

public enum KesediaanAjakan: String, Codable, CaseIterable, Identifiable, Sendable {
    case boleh, jarang, jangan
    public var id: Self { self }
}

/// Enam pertanyaan preferensi. Bukan penilaian kesehatan, dan bukan izin membaca data atau mengirim notifikasi.
public struct Jawaban: Codable, Hashable, Sendable {
    public enum Pertanyaan: Int, CaseIterable, Identifiable, Sendable {
        case situasi, pengalaman, napas, bantuan, waktuTenang, ajakan
        public var id: Self { self }
        public var nomor: Int { rawValue + 1 }
        public var berikutnya: Self? { Self(rawValue: rawValue + 1) }
        public var sebelumnya: Self? { Self(rawValue: rawValue - 1) }
    }

    public var situasi: Set<Situasi> = []
    public var pengalaman: Set<Pengalaman> = []
    public var napas: KenyamananNapas?
    public var bantuan: Set<Bantuan> = []
    /// Urutan memilih. Opsional karena jawaban lama tidak menyimpannya.
    private var urutanBantuan: [Bantuan]?
    public var waktuTenang: WaktuTenang?
    public var ajakan: KesediaanAjakan?

    public init() {}

    public func terjawab(_ pertanyaan: Pertanyaan) -> Bool {
        switch pertanyaan {
        case .situasi: !situasi.isEmpty
        case .pengalaman: !pengalaman.isEmpty
        case .napas: napas != nil
        case .bantuan: !bantuan.isEmpty
        case .waktuTenang: waktuTenang != nil
        case .ajakan: ajakan != nil
        }
    }

    /// "Aku belum tahu" tidak bisa dipilih bersama jawaban lain. Memilih lagi berarti membatalkan.
    public mutating func pilih(_ satu: Situasi) {
        if satu == .belumTahu {
            situasi = situasi == [.belumTahu] ? [] : [.belumTahu]
        } else {
            situasi.remove(.belumTahu)
            situasi.formSymmetricDifference([satu])
        }
    }

    /// Yang dipilih pertama menjadi suasana Beranda. Memilih lagi berarti membatalkan.
    public mutating func pilih(_ satu: Bantuan) {
        var urutan = (urutanBantuan ?? []).filter { $0 != satu }
        if bantuan.remove(satu) == nil {
            bantuan.insert(satu)
            urutan.append(satu)
        }
        urutanBantuan = urutan
    }

    public var bantuanUtama: Bantuan? {
        urutanBantuan?.first(where: bantuan.contains) ?? Bantuan.allCases.first(where: bantuan.contains)
    }

    public var jumlahTerjawab: Int { Pertanyaan.allCases.count(where: terjawab) }
    public var pertanyaanBerikutnya: Pertanyaan? { Pertanyaan.allCases.first { !terjawab($0) } }
    public var lengkap: Bool { pertanyaanBerikutnya == nil }
}
