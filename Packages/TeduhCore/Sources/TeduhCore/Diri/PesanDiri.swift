import Foundation

/// Pesan yang ditulis pengguna untuk dirinya sendiri.
public struct PesanDiri: Codable, Hashable, Identifiable, Sendable {
    public static let panjangMaksimum = 160

    public let id: UUID
    public var teks: String
    public let dibuat: Date

    /// Mengembalikan `nil` bila teks kosong setelah dirapikan.
    public init?(id: UUID = UUID(), teks: String, dibuat: Date) {
        guard let rapi = Self.rapikan(teks) else { return nil }
        self.id = id
        self.teks = rapi
        self.dibuat = dibuat
    }

    public static func rapikan(_ teks: String) -> String? {
        let rapi = teks.trimmingCharacters(in: .whitespacesAndNewlines)
        return rapi.isEmpty ? nil : String(rapi.prefix(panjangMaksimum))
    }
}
