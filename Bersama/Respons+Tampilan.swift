import Foundation
import TeduhCore

extension Respons {
    var nama: LocalizedStringResource {
        switch self {
        case .membantu: "Membantu"
        case .kurangCocok: "Kurang cocok"
        case .dilewati: "Dilewati"
        }
    }
}
