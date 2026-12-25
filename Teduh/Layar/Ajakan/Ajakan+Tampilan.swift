import SwiftUI
import TeduhCore

extension JamPilihan.Hari {
    var nama: LocalizedStringResource {
        switch self {
        case .senin: "Senin"
        case .selasa: "Selasa"
        case .rabu: "Rabu"
        case .kamis: "Kamis"
        case .jumat: "Jumat"
        case .sabtu: "Sabtu"
        case .minggu: "Minggu"
        }
    }

    var singkat: String { String(String(localized: nama).prefix(3)) }
    var huruf: String { String(String(localized: nama).prefix(1)) }
}

extension JamPilihan {
    var pukul: String {
        // Jam 0–23 dan menit 0–59 selalu ada di hari ini.
        let waktu = Calendar.teduh.date(bySettingHour: jam, minute: menit, second: 0, of: .now) ?? .now
        return waktu.jam(di: Calendar.teduh.timeZone)
    }

    var ringkas: String {
        guard !hari.isEmpty else { return String(localized: "Belum ada hari yang dipilih") }
        if setiapHari { return String(localized: "Setiap hari, \(pukul)") }
        let nama = kelompokHari.map { satu in
            // Dua hari berurutan lebih jelas disebut satu-satu.
            satu.count > 2
                ? "\(satu[0].singkat)–\(satu[satu.count - 1].singkat)"
                : satu.map(\.singkat).joined(separator: ", ")
        }
        return "\(nama.joined(separator: ", ")), \(pukul)"
    }

    /// Kalimat di layar yang dibuka dari notifikasinya.
    var asal: String {
        if setiapHari { return String(localized: "Kamu minta diajak jam \(pukul) setiap hari.") }
        if hari == Hari.hariKerja {
            return String(localized: "Kamu minta diajak jam \(pukul) di hari kerja.")
        }
        return String(localized: "Kamu minta diajak jam \(pukul).")
    }
}

extension PengaturanAjakan {
    /// Ringkasan di Profil. Yang disebut hanya yang benar-benar akan mengajak.
    func ringkas(adaAcara: Bool) -> String {
        guard notifikasi else { return String(localized: "Belum ada yang mengajakmu") }
        if let jamPilihan, jamPilihan.menyala {
            return String(localized: "Jam \(jamPilihan.pukul), maksimal sekali sehari")
        }
        if ingatkanBekal, adaAcara { return String(localized: "Sebelum acara di bekal") }
        if ajakDariDetak { return String(localized: "Dari detak jantung, maksimal sekali sehari") }
        return String(localized: "Belum ada yang mengajakmu")
    }
}
