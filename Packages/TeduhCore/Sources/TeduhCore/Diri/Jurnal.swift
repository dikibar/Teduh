import Foundation

public struct Jurnal: Codable, Hashable, Identifiable, Sendable {
    public struct Bagian: Codable, Hashable, Sendable {
        /// Disimpan sebagai teks, supaya jurnal lama tetap utuh bila daftar pertanyaan berubah.
        public let pertanyaan: String
        public let jawaban: String

        public init(pertanyaan: String, jawaban: String) {
            self.pertanyaan = pertanyaan
            self.jawaban = jawaban
        }
    }

    public let id: UUID
    public let dibuat: Date
    public let bagian: [Bagian]

    public init(id: UUID = UUID(), dibuat: Date, bagian: [Bagian]) {
        self.id = id
        self.dibuat = dibuat
        self.bagian = bagian
    }
}

/// Tulisan yang sedang berjalan. Hanya di memori sampai pengguna memilih menyimpannya.
public struct SesiJurnal: Hashable, Sendable {
    private let pertanyaan: [String]
    private var nomor = 0
    public private(set) var bagian: [Jurnal.Bagian] = []

    public init(pertanyaan: [String]) {
        self.pertanyaan = pertanyaan
    }

    /// `nil` setelah pertanyaan terakhir.
    public var kini: String? { pertanyaan.indices.contains(nomor) ? pertanyaan[nomor] : nil }
    public var pertama: Bool { nomor == 0 }
    public var kosong: Bool { bagian.isEmpty }

    /// Jawaban kosong tidak dihitung dan pertanyaannya tetap terbuka.
    public mutating func jawab(_ teks: String) {
        let rapi = teks.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rapi.isEmpty else { return }
        guard let kini else {
            // Kembali menulis setelah pertanyaan habis: disambung ke jawaban terakhir, bukan dibuang.
            guard let akhir = bagian.popLast() else { return }
            bagian.append(
                Jurnal.Bagian(pertanyaan: akhir.pertanyaan, jawaban: akhir.jawaban + "\n\n" + rapi))
            return
        }
        bagian.append(Jurnal.Bagian(pertanyaan: kini, jawaban: rapi))
        nomor += 1
    }

    public mutating func lewati() {
        if kini != nil { nomor += 1 }
    }
}
