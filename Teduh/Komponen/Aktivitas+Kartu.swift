import SwiftUI
import TeduhAplikasi
import TeduhCore

extension Aktivitas {
    var kartuBergambar: ImageResource {
        switch self {
        case .amatiSekitar: .kartuSekitar
        case .aturNapas: .kartuNapas
        case .getaranTenang: .kartuGetaran
        case .relaksasiOtot: .kartuOtot
        case .suaraTenang: .kartuSuara
        case .pesanDiri: .kartuPesan
        case .orangTepercaya: .kartuOrang
        case .jurnal: .kartuJurnal
        }
    }

    var langit: Color {
        switch self {
        case .amatiSekitar: Color(.langitSekitar)
        case .aturNapas: Color(.langitNapas)
        case .getaranTenang: Color(.langitGetaran)
        case .relaksasiOtot: Color(.langitOtot)
        case .suaraTenang: Color(.langitSuara)
        case .pesanDiri: Color(.langitPesan)
        case .orangTepercaya: Color(.langitOrang)
        case .jurnal: Color(.langitJurnal)
        }
    }

    var ikon: ImageResource {
        switch self {
        case .amatiSekitar: .ikonEye
        case .aturNapas: .ikonWind
        case .getaranTenang: .ikonVibrate
        case .relaksasiOtot: .ikonSun
        case .suaraTenang: .ikonHeadphones
        case .pesanDiri: .ikonNote
        case .orangTepercaya: .ikonUsers
        case .jurnal: .ikonBook
        }
    }

    var gayaLencana: Lencana.Gaya {
        switch self {
        case .amatiSekitar: .mint
        case .aturNapas, .getaranTenang, .orangTepercaya, .jurnal: .lavender
        case .relaksasiOtot: .aprikot
        case .suaraTenang: .mawar
        case .pesanDiri: .mentega
        }
    }
}

/// Karakter di atas langitnya. Gambar tetap seukuran aslinya di dasar; hanya langitnya yang mengikuti ruang.
struct GambarAktivitas: View {
    let aktivitas: Aktivitas
    /// Pada kartu besar, langit memenuhi seluruh lebar dan tidak memudar ke kanan.
    var langitPenuh = false

    var body: some View {
        LinearGradient(
            stops: [
                .init(color: aktivitas.langit, location: 0),
                .init(color: aktivitas.langit.opacity(langitPenuh ? 1 : 0.9), location: 0.6),
                .init(color: aktivitas.langit.opacity(langitPenuh ? 1 : 0), location: 1),
            ],
            startPoint: .leading, endPoint: .trailing
        )
        .overlay(alignment: langitPenuh ? .bottom : .bottomLeading) {
            Image(aktivitas.kartuBergambar)
                .resizable()
                .aspectRatio(contentMode: langitPenuh ? .fill : .fit)
        }
        .clipped()
        .accessibilityHidden(true)
    }
}
