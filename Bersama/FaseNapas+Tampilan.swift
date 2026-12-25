import Foundation
import TeduhCore

extension FaseNapas {
    var arahan: LocalizedStringResource {
        switch self {
        case .tarik: "Tarik napas pelan-pelan"
        case .buang: "Hembuskan pelan-pelan"
        }
    }

    var arahanPendek: LocalizedStringResource {
        switch self {
        case .tarik: "Tarik napas"
        case .buang: "Hembuskan"
        }
    }
}
