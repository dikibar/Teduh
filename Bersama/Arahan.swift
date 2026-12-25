import Foundation

/// Satu arahan setiap kali. Arahan sentuhan menjadi alternatif bagi yang tidak mengandalkan penglihatan.
enum Arahan: CaseIterable {
    case pilihBenda
    case perhatikanBentuk
    case rasakanPermukaan

    var teks: LocalizedStringResource {
        switch self {
        case .pilihBenda: "Pilih satu benda di dekatmu."
        case .perhatikanBentuk: "Perhatikan warna atau bentuknya."
        case .rasakanPermukaan: "Sentuh satu permukaan. Rasakan teksturnya."
        }
    }

    var berikutnya: Arahan {
        switch self {
        case .pilihBenda: .perhatikanBentuk
        case .perhatikanBentuk: .rasakanPermukaan
        case .rasakanPermukaan: .pilihBenda
        }
    }
}
