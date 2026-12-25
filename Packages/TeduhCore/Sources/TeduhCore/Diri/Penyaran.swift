import Foundation

/// Permintaan pengguna setelah sebuah latihan membuatnya tidak nyaman.
public enum PenguranganSaran: String, Codable, CaseIterable, Sendable {
    case jangan, sesekali
}

/// Memilih latihan dari jawaban dan tanggapan eksplisit, seluruhnya di perangkat. Angka tubuh tidak pernah dipakai.
public struct Penyaran: Sendable {
    /// Pesan dan orang tepercaya butuh isi dari pengguna, jadi tidak disarankan sendiri.
    private static let kandidat: [Aktivitas] = [
        .amatiSekitar, .aturNapas, .getaranTenang, .relaksasiOtot, .suaraTenang, .jurnal,
    ]

    private let jawaban: Jawaban
    private let nilai: [Aktivitas: Int]

    /// - Parameters:
    ///   - lebihSering: latihan yang diminta pengguna untuk lebih sering disarankan.
    ///   - dikurangi: latihan yang diminta pengguna untuk jarang atau tidak disarankan.
    public init(
        jawaban: Jawaban, momen: [Momen], lebihSering: Set<Aktivitas> = [],
        dikurangi: [Aktivitas: PenguranganSaran] = [:]
    ) {
        self.jawaban = jawaban
        var nilai = Dictionary(uniqueKeysWithValues: Self.kandidat.map { ($0, 0) })

        for satu in jawaban.pengalaman {
            switch satu {
            case .berdebar, .napasPendek: nilai[.amatiSekitar, default: 0] += 1
            case .pikiranBerputar: nilai[.jurnal, default: 0] += 1
            case .badanTegang: nilai[.relaksasiOtot, default: 0] += 2
            case .susahDijelaskan: nilai[.suaraTenang, default: 0] += 1
            }
        }
        // Yang dipilih sendiri tidak ditambah tebakan dari pengalaman, supaya pilihan pertama tetap terdepan.
        for satu in jawaban.bantuan { nilai[satu.aktivitas] = 4 }
        if let utama = jawaban.bantuanUtama { nilai[utama.aktivitas] = 6 }
        if jawaban.napas == .nyaman { nilai[.aturNapas, default: 0] += 3 }

        for (aktivitas, sesi) in Dictionary(grouping: momen.compactMap(\.sesi), by: \.aktivitas) {
            let membantu = sesi.count { $0.respons == .membantu }
            let kurang = sesi.count { $0.respons == .kurangCocok || $0.respons == .takNyaman }
            nilai[aktivitas]? += min(3, max(-3, membantu - kurang))
        }
        for satu in lebihSering { nilai[satu]? += 3 }
        if jawaban.napas == .kurang { nilai[.aturNapas] = nil }
        for (satu, cara) in dikurangi {
            switch cara {
            case .jangan: nilai[satu] = nil
            case .sesekali: nilai[satu]? -= 5
            }
        }
        self.nilai = nilai
    }

    /// Kosong sampai semua pertanyaan dijawab: jawaban sebagian tidak dipakai untuk menyarankan.
    public func urutan(di pilihan: [Aktivitas] = Aktivitas.allCases) -> [Aktivitas] {
        guard jawaban.lengkap else { return [] }
        return Self.kandidat.enumerated()
            .filter { nilai[$0.element] != nil && pilihan.contains($0.element) }
            .sorted { (nilai[$0.element] ?? 0, -$0.offset) > (nilai[$1.element] ?? 0, -$1.offset) }
            .map(\.element)
    }

    /// Latihan kedua untuk dicoba saat tenang, dengan mendahulukan yang belum pernah dijalani.
    public static func saatTenang(dari saran: [Aktivitas], momen: [Momen]) -> Aktivitas? {
        let sisa = saran.dropFirst().filter(\.bisaDiPonsel)
        let pernah = Set(momen.compactMap(\.sesi?.aktivitas))
        return sisa.first { !pernah.contains($0) } ?? sisa.first
    }
}
