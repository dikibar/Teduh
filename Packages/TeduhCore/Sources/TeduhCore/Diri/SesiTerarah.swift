import Foundation

/// Jurnal tiga langkah: khawatirnya, mana yang bisa dikerjakan, lalu satu hal kecil. Hanya di memori.
public struct SesiTerarah: Hashable, Sendable {
    public struct Kalimat: Hashable, Identifiable, Sendable {
        public let id: Int
        public let isi: String
        public fileprivate(set) var bisaDikerjakan: Bool
    }

    public static let panjangMaksimum = 1000

    public private(set) var tulisan = ""
    public private(set) var kalimat: [Kalimat] = []
    public var langkah: LangkahKecil?

    public init() {}

    public var kosong: Bool { kalimat.isEmpty }
    public var bisaDikerjakan: [Kalimat] { kalimat.filter(\.bisaDikerjakan) }
    public var diLuarKendali: [Kalimat] { kalimat.filter { !$0.bisaDikerjakan } }

    /// Yang belum punya jalan keluar, untuk dititipkan. Muat di satu titipan.
    public var sisa: String {
        let kalimat = diLuarKendali.isEmpty ? bisaDikerjakan : diLuarKendali
        return String(kalimat.map(\.isi).joined(separator: ". ").prefix(Titipan.panjangMaksimum))
    }

    /// Kalimat yang isinya tidak berubah tetap di tempat yang sudah dipilih pengguna.
    public mutating func tulis(_ teks: String) {
        let lama = Dictionary(kalimat.map { ($0.isi, $0.bisaDikerjakan) }) { satu, _ in satu }
        tulisan = teks.trimmingCharacters(in: .whitespacesAndNewlines)
        kalimat = Self.pecah(tulisan).enumerated().map { nomor, isi in
            Kalimat(id: nomor, isi: isi, bisaDikerjakan: lama[isi] ?? true)
        }
    }

    public mutating func pindahkan(_ id: Kalimat.ID) {
        guard let letak = kalimat.firstIndex(where: { $0.id == id }) else { return }
        kalimat[letak].bisaDikerjakan.toggle()
    }

    static func pecah(_ teks: String) -> [String] {
        teks.replacingOccurrences(of: ", dan ", with: "\n")
            .components(separatedBy: CharacterSet(charactersIn: ".!?\n"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { $0.prefix(1).uppercased() + $0.dropFirst() }
    }
}
