import Foundation
import TeduhCore

extension Aktivitas {
    var nama: LocalizedStringResource {
        switch self {
        case .aturNapas: "Atur napas"
        case .amatiSekitar: "Amati sekitar"
        }
    }

    var ikon: String {
        switch self {
        case .aturNapas: "wind"
        case .amatiSekitar: "viewfinder"
        }
    }
}
