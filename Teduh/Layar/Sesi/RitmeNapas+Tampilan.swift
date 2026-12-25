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

    var rincian: LocalizedStringResource {
        self == .sendiri ? "Tanpa hitungan" : "Tarik \(Int(tarik)) detik, hembus \(Int(hembus)) detik"
    }

    var label: LocalizedStringResource {
        switch self {
        case .lembut: "Ritme lembut"
        case .pelan: "Ritme pelan"
        case .sendiri: "Ritmemu sendiri"
        }
    }
}
