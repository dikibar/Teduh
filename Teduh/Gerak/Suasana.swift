import SwiftUI

/// Gerak halus di latar adegan. Nilai mentahnya nama di `Suasana.json`.
enum Suasana: String, CaseIterable {
    case daun, kunang, hujan, riak, uap, serbuk
    /// Kelopak yang jatuh satu kali saat latihan selesai.
    case selesai
    /// Kertas yang masuk ke stoples, satu kali.
    case kertas

    private static let semua = BerkasGerak.baca("Suasana")

    var lukisan: LukisanGerak {
        guard let lukisan = Self.semua[rawValue] else {
            preconditionFailure("Suasana.json tidak memuat \(rawValue)")
        }
        return lukisan
    }
}
