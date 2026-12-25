import SwiftUI
import TeduhCore

extension Salam {
    var nama: LocalizedStringResource {
        switch self {
        case .pagi: "Selamat pagi"
        case .siang: "Selamat siang"
        case .sore: "Selamat sore"
        case .malam: "Selamat malam"
        case .larut: "Masih bangun?"
        }
    }
}

extension PengaturanBeranda.Tema {
    var nama: LocalizedStringResource {
        switch self {
        case .ikutJam: "Ikut jam"
        case .pagi: "Pagi"
        case .siang: "Siang"
        case .malam: "Malam"
        }
    }
}

extension TempatBeranda {
    var nama: LocalizedStringResource {
        switch self {
        case .pohon: "Di bawah pohon"
        case .kolam: "Tepi kolam"
        case .teras: "Teras"
        case .meja: "Meja"
        }
    }

    var kegiatan: LocalizedStringResource {
        switch self {
        case .pohon: "Amati sekitar"
        case .kolam: "Getaran"
        case .teras: "Suara"
        case .meja: "Menulis"
        }
    }

    var ajakanPindah: LocalizedStringResource {
        switch self {
        case .pohon: "Ke pohon"
        case .kolam: "Ke kolam"
        case .teras: "Ke teras"
        case .meja: "Ke meja"
        }
    }

    /// Kalimat yang menyebut presentasi atau kerjaan hanya dipakai bila pengguna sendiri memilih situasi itu.
    func kalimat(_ waktu: WaktuAdegan, situasi: Set<Situasi>) -> LocalizedStringResource {
        switch (self, waktu) {
        case (.pohon, .pagi):
            situasi.contains(.presentasi)
                ? "Kalau ada presentasi, mampir sini dulu." : "Mampir sini dulu, ya."
        case (.pohon, .siang), (.pohon, .sore):
            situasi.contains(.kerjaan)
                ? "Kerjaan menumpuk? Istirahatkan mata." : "Istirahatkan mata sebentar."
        case (.pohon, .malam): "Nggak apa-apa. Teduh temani, ya."
        case (.kolam, .pagi): "Di sini, kamu cukup merasakan."
        case (.kolam, .siang), (.kolam, .sore): "Lagi rapat? Getarannya senyap, kok."
        case (.kolam, .malam): "Pejamkan mata, rasakan pelan-pelan."
        case (.teras, .pagi): "Hujannya pelan. Duduk sini dulu."
        case (.teras, .siang), (.teras, .sore):
            situasi.contains(.kerjaan) ? "Kerjaan menumpuk? Dengar daun dulu." : "Dengar daun dulu."
        case (.teras, .malam): "Biar hujan yang menemani."
        case (.meja, .pagi): "Mejamu sudah siap."
        case (.meja, .siang), (.meja, .sore): "Isi kepala boleh ditaruh di sini."
        case (.meja, .malam): "Pikiran berputar-putar? Tulis saja."
        }
    }
}
