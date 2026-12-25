import SwiftUI
import TeduhCore

extension Situasi {
    var nama: LocalizedStringResource {
        switch self {
        case .presentasi: "Presentasi"
        case .kerjaan: "Kerjaan menumpuk"
        case .keramaian: "Keramaian"
        case .perjalanan: "Perjalanan"
        case .orangBaru: "Bertemu orang baru"
        case .sebelumTidur: "Sebelum tidur"
        case .berita: "Membaca berita"
        case .obrolan: "Obrolan berat"
        case .belumTahu: "Aku belum tahu"
        }
    }
}

extension Pengalaman {
    var nama: LocalizedStringResource {
        switch self {
        case .berdebar: "Jantung berdebar"
        case .pikiranBerputar: "Pikiran berputar-putar"
        case .badanTegang: "Badan terasa tegang"
        case .napasPendek: "Napas terasa pendek"
        case .susahDijelaskan: "Susah dijelaskan"
        }
    }
}

extension KenyamananNapas {
    var nama: LocalizedStringResource {
        switch self {
        case .nyaman: "Nyaman"
        case .kadang: "Kadang nyaman, kadang nggak"
        case .kurang: "Kurang nyaman"
        }
    }
}

extension Bantuan {
    var nama: LocalizedStringResource {
        switch self {
        case .amati: "Amati sekitar"
        case .getaran: "Getaran"
        case .suara: "Suara"
        case .menulis: "Menulis"
        }
    }

    var keterangan: LocalizedStringResource {
        switch self {
        case .amati: "Lihat, sentuh, dengar"
        case .getaran: "Di Apple Watch"
        case .suara: "Hujan, ombak, daun"
        case .menulis: "Ditemani pertanyaan"
        }
    }
}

extension WaktuTenang {
    var nama: LocalizedStringResource {
        switch self {
        case .pagi: "Pagi"
        case .jamKerja: "Jam kerja"
        case .malam: "Malam"
        case .tidakAda: "Nggak ada, kapan saja boleh"
        }
    }

    var keterangan: LocalizedStringResource? {
        switch self {
        case .pagi: "05.00 sampai 09.00"
        case .jamKerja: "09.00 sampai 17.00"
        case .malam: "21.00 sampai 05.00"
        case .tidakAda: nil
        }
    }
}

extension KesediaanAjakan {
    var nama: LocalizedStringResource {
        switch self {
        case .boleh: "Boleh"
        case .jarang: "Boleh, tapi jarang"
        case .jangan: "Jangan dulu"
        }
    }

    var keterangan: LocalizedStringResource {
        switch self {
        case .boleh: "Paling banyak sekali sehari."
        case .jarang: "Lebih sering ada hari tanpa ajakan."
        case .jangan: "Kamu buka latihan sendiri saat perlu."
        }
    }
}

extension Jawaban.Pertanyaan {
    var judul: LocalizedStringResource {
        switch self {
        case .situasi: "Biasanya, apa yang bikin kamu cemas?"
        case .pengalaman: "Kalau lagi cemas, apa yang kamu rasakan?"
        case .napas: "Nyaman nggak kalau fokus ke napas?"
        case .bantuan: "Kamu suka latihan yang seperti apa?"
        case .waktuTenang: "Kapan kamu nggak mau diganggu?"
        case .ajakan: "Teduh boleh sesekali mengajakmu berlatih?"
        }
    }

    var keterangan: LocalizedStringResource {
        switch self {
        case .situasi, .pengalaman, .bantuan: "Boleh pilih lebih dari satu."
        case .napas: "Ada yang malah jadi nggak nyaman, dan itu wajar."
        case .waktuTenang: "Di jam ini, Teduh nggak akan mengajakmu."
        case .ajakan: "Lewat notifikasi singkat saja."
        }
    }

    func catatan(ajakan: KesediaanAjakan?, diProfil: Bool) -> LocalizedStringResource {
        switch self {
        case .situasi: "Dari sini, Teduh bisa menyiapkan contoh yang dekat dengan keseharianmu."
        case .pengalaman: "Teduh memakai ini untuk memilih latihan. Ini bukan diagnosis, ya."
        case .napas: "Kalau kurang nyaman, kita mulai dari latihan lain, misalnya Amati sekitar."
        case .bantuan: "Pilihan pertamamu jadi suasana beranda. Latihan lain tetap ada."
        case .waktuTenang: "Kamu tetap bisa berlatih kapan saja, termasuk di waktu tenang."
        case .ajakan:
            if ajakan == .jangan {
                "Teduh tidak akan mengajakmu. Kamu bisa mengubahnya kapan saja di Profil."
            } else if diProfil {
                "Notifikasinya sendiri bisa kamu nyalakan atau matikan di Profil."
            } else {
                "Notifikasinya belum menyala. Setelah ini, Teduh minta izin dulu."
            }
        }
    }

    var tokoh: ImageResource {
        switch self {
        case .situasi: .tokohOrang
        case .pengalaman: .tokohOtot
        case .napas: .tokohNapas
        case .bantuan: .tokohPesan
        case .waktuTenang: .tokohGetaran
        case .ajakan: .tokohSuara
        }
    }

    var namaPendek: LocalizedStringResource {
        switch self {
        case .situasi: "Situasi"
        case .pengalaman: "Pengalaman"
        case .napas: "Napas"
        case .bantuan: "Bantuan"
        case .waktuTenang: "Waktu tenang"
        case .ajakan: "Ajakan"
        }
    }

    var ikon: ImageResource {
        switch self {
        case .situasi: .ikonInfo
        case .pengalaman: .ikonHeart
        case .napas: .ikonLeaf
        case .bantuan: .ikonCheck
        case .waktuTenang: .ikonMoon
        case .ajakan: .ikonBell
        }
    }
}

extension Jawaban {
    /// Isi jawaban dalam satu kalimat, untuk Profil.
    func ringkas(_ pertanyaan: Pertanyaan) -> String? {
        switch pertanyaan {
        case .situasi: daftar(Situasi.allCases.filter(situasi.contains).map(\.nama))
        case .pengalaman: daftar(Pengalaman.allCases.filter(pengalaman.contains).map(\.nama))
        case .napas: napas.map { String(localized: $0.nama) }
        case .bantuan: daftar(Bantuan.allCases.filter(bantuan.contains).map(\.nama))
        case .waktuTenang:
            waktuTenang.map { satu in
                daftar([satu.nama, satu.keterangan].compactMap { $0 }) ?? ""
            }
        case .ajakan: ajakan.map { String(localized: $0.nama) }
        }
    }

    private func daftar(_ isi: [LocalizedStringResource]) -> String? {
        guard let pertama = isi.first else { return nil }
        // Hanya kata pertama yang berhuruf besar.
        return ([String(localized: pertama)] + isi.dropFirst().map { String(localized: $0).lowercased() })
            .joined(separator: ", ")
    }
}
