import Foundation
import TeduhCore

extension Respons {
    var nama: LocalizedStringResource {
        switch self {
        case .membantu: "Membantu"
        case .biasa: "Biasa"
        case .kurangCocok: "Kurang"
        case .takNyaman: "Malah nggak nyaman"
        case .dilewati: "Dilewati"
        }
    }
}
