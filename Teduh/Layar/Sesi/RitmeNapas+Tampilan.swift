import SwiftUI
import TeduhCore

extension RitmeNapas {
    var nama: LocalizedStringResource {
        switch self {
        case .lembut: "Lembut"
        case .pelan: "Pelan"
        case .sendiri: "Ikuti napasku sendiri"
        }
    }

    func rincian(_ buatan: RitmeBuatan?) -> LocalizedStringResource {
        guard let detik = detik(buatan) else { return "Tanpa hitungan" }
        return "Tarik \(detik.tarik) detik, hembus \(detik.hembus) detik"
    }

    var label: LocalizedStringResource {
        switch self {
        case .lembut: "Ritme lembut"
        case .pelan: "Ritme pelan"
        case .sendiri: "Ritmemu sendiri"
        }
    }
}
