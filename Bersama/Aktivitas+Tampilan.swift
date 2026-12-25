import SwiftUI
import TeduhCore

extension Aktivitas {
    var nama: LocalizedStringResource {
        switch self {
        case .amatiSekitar: "Amati sekitar"
        case .aturNapas: "Latihan napas"
        case .getaranTenang: "Getaran tenang"
        case .relaksasiOtot: "Relaksasi otot"
        case .suaraTenang: "Suara tenang"
        case .pesanDiri: "Pesan untuk diri"
        case .orangTepercaya: "Orang tepercaya"
        case .jurnal: "Jurnal terpandu"
        }
    }

    var tokoh: ImageResource {
        switch self {
        case .amatiSekitar: .tokohSekitar
        case .aturNapas: .tokohNapas
        case .getaranTenang: .tokohGetaran
        case .relaksasiOtot: .tokohOtot
        case .suaraTenang: .tokohSuara
        case .pesanDiri: .tokohPesan
        case .orangTepercaya: .tokohOrang
        case .jurnal: .tokohJurnal
        }
    }
}
