import SwiftUI
import TeduhCore

/// Karakter Teduh. Nilai mentahnya nama di `Tokoh.json`.
enum Karakter: String, CaseIterable {
    case sekitar, napas, otot, suara, pesan, orang, jurnal, getaran, titip, bekal
    /// Karakter napas di dalam mangkuk, untuk sambutan dan sesi napas.
    case teman

    private static let semua = BerkasGerak.baca("Tokoh")

    var lukisan: LukisanGerak {
        guard let lukisan = Self.semua[rawValue] else {
            preconditionFailure("Tokoh.json tidak memuat \(rawValue)")
        }
        return lukisan
    }
}

extension Aktivitas {
    var karakter: Karakter {
        switch self {
        case .amatiSekitar: .sekitar
        case .aturNapas: .napas
        case .getaranTenang: .getaran
        case .relaksasiOtot: .otot
        case .suaraTenang: .suara
        case .pesanDiri: .pesan
        case .orangTepercaya: .orang
        case .jurnal: .jurnal
        }
    }
}

/// Karakter yang bernapas, berkedip, atau bergerak pelan sesuai tugasnya.
struct TokohHidup: View {
    let tokoh: Karakter
    var cara: GambarGerak.Cara = .hidup
    /// Lebar kotak karakter, sama dengan lebarnya di Figma.
    let lebar: CGFloat

    /// Telinga, tangan, dan gelombang bisa keluar kotak sampai sejauh ini.
    private static let tepi: CGFloat = 16

    var body: some View {
        let lukisan = tokoh.lukisan
        let skala = lebar / lukisan.ukuran.width
        GambarGerak(lukisan: lukisan, cara: cara, tepi: Self.tepi)
            .padding(-Self.tepi * skala)
            .frame(width: lebar, height: lukisan.ukuran.height * skala)
    }
}
