import Foundation
import TeduhCore

extension Indra {
    var namaPendek: LocalizedStringResource {
        switch self {
        case .lihat: "Lihat"
        case .sentuh: "Sentuh"
        case .dengar: "Dengar"
        case .cium: "Cium"
        case .kecap: "Rasa"
        }
    }

    var arahan: LocalizedStringResource {
        switch self {
        case .lihat: "Cari 5 hal yang bisa kamu lihat"
        case .sentuh: "Cari 4 hal yang bisa kamu sentuh"
        case .dengar: "Cari 3 hal yang bisa kamu dengar"
        case .cium: "Cari 2 hal yang bisa kamu cium"
        case .kecap: "Cari 1 hal yang bisa kamu kecap"
        }
    }

    var rincian: LocalizedStringResource {
        switch self {
        case .lihat: "Perhatikan warna atau bentuknya. Ketuk lingkaran tiap kali ketemu."
        case .sentuh: "Rasakan pelan-pelan, satu per satu. Ketuk lingkaran tiap kali ketemu."
        case .dengar: "Yang dekat atau yang jauh, dua-duanya boleh."
        case .cium: "Kalau tidak ada, ingat aroma yang kamu suka."
        case .kecap: "Seteguk air juga boleh, atau ingat rasa yang kamu suka."
        }
    }

    /// Tombol menuju langkah berikutnya.
    var lanjut: LocalizedStringResource {
        switch self {
        case .lihat: "Lanjut menyentuh"
        case .sentuh: "Lanjut mendengarkan"
        case .dengar: "Lanjut mencium aroma"
        case .cium: "Lanjut mengecap"
        case .kecap: "Selesai"
        }
    }
}
