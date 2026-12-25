import Foundation
import TeduhCore

extension Bekal.Pemicu {
    /// Judul pilihan, dan judul rencana di daftar.
    var nama: String {
        switch self {
        case .berdebar: String(localized: "Jantung mulai berdebar")
        case .presentasi: String(localized: "Mau presentasi")
        case .pikiranBerputar: String(localized: "Pikiran berputar-putar")
        case .susahTidur: String(localized: "Susah tidur")
        case .panik: String(localized: "Mulai panik lagi")
        case .sendiri(let isi): isi.hurufAwal(besar: true)
        }
    }

    /// Setelah kata "Kalau", tanpa tanda baca.
    var ringkas: String { nama.hurufAwal(besar: false) }
    var sambungan: String { ringkas + "," }
}

extension Bekal.Tindakan {
    var nama: String {
        switch self {
        case .sebutLima: String(localized: "Sebut lima benda di sekitar")
        case .minumAir: String(localized: "Minum air, lalu duduk")
        case .lihatBenda: String(localized: "Lihat satu benda di dekatku")
        case .rasakanLantai: String(localized: "Tempelkan telapak kaki ke lantai")
        case .kirimPesan(let nama): String(localized: "Kirim pesan ke \(nama)")
        case .sendiri(let isi): isi.hurufAwal(besar: true)
        }
    }

    /// Setelah kata "aku", tanpa tanda baca.
    var ringkas: String { nama.hurufAwal(besar: false) }
    var sambungan: String { ringkas + "." }
}

extension String {
    fileprivate func hurufAwal(besar: Bool) -> String {
        guard let awal = first else { return self }
        return (besar ? awal.uppercased() : awal.lowercased()) + dropFirst()
    }
}
