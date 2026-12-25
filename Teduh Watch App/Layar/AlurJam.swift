import SwiftUI
import TeduhAplikasi
import TeduhCore
import WatchKit

/// Satu latihan sampai tanggapan. Sesi sudah tercatat sebelum tanggapan ditanyakan.
struct AlurJam: View {
    @Environment(RuangJam.self) private var ruang
    @Environment(\.dismiss) private var tutup
    @Environment(JalurJam.self) private var jalur
    let aktivitas: Aktivitas
    /// Terisi bila latihan dimulai dari ajakan.
    var ajakan: Ajakan.ID?
    @State private var sudahDitanggapi = false
    @State private var mulai = Date.now
    @State private var jam = PenghitungSesi(durasi: 3600, mulai: .now)
    @State private var tercatat: Momen.ID?
    @State private var sesiPanjang = SesiPanjang()
    @State private var pemutar = PemutarSuara()

    var body: some View {
        Group {
            if sudahDitanggapi, let ajakan {
                WaktuAjakanView { ketepatan in
                    if let ketepatan { ruang.nilaiWaktu(ajakan, ketepatan) }
                    jalur.pulang()
                }
            } else if let tercatat {
                TanggapanJam { respons in
                    ruang.tanggapi(tercatat, respons)
                    if ajakan == nil {
                        jalur.pulang()
                    } else {
                        withAnimation(.geser) { sudahDitanggapi = true }
                    }
                }
            } else {
                switch aktivitas {
                case .aturNapas: NapasJam { selesai(.selesai) }
                case .amatiSekitar: SekitarJam { selesai($0) }
                case .getaranTenang: GetaranJam { selesai($0) }
                case .suaraTenang: SuaraJam(pemutar: pemutar) { selesai(.selesai) }
                case .pesanDiri: PesanJam()
                case .orangTepercaya: DaftarOrangJam()
                case .relaksasiOtot, .jurnal: EmptyView()
                }
            }
        }
        .onAppear {
            if perluSesiPanjang { sesiPanjang.mulai() }
        }
        .onDisappear {
            sesiPanjang.berhenti()
            // Keluar lewat tombol kembali: dicatat berhenti lebih awal (R2).
            if tercatat == nil, dicatat, Sesi.layakDicatat(terpakai) {
                _ = ruang.catat(
                    aktivitas, mulai: mulai, durasi: terpakai,
                    status: aktivitas == .suaraTenang ? .selesai : .terputus)
            }
        }
    }

    /// Membaca pesan atau membuka daftar orang bukan latihan yang dihitung.
    private var dicatat: Bool { aktivitas != .pesanDiri && aktivitas != .orangTepercaya }
    private var perluSesiPanjang: Bool { aktivitas == .aturNapas || aktivitas == .getaranTenang }
    /// Suara yang dijeda tidak dihitung.
    private var terpakai: TimeInterval {
        aktivitas == .suaraTenang ? pemutar.terpakai : jam.terpakai(pada: .now)
    }

    private func selesai(_ status: StatusSesi) {
        guard tercatat == nil else { return }
        sesiPanjang.berhenti()
        guard Sesi.layakDicatat(terpakai) else { return tutup() }
        withAnimation(.geser) {
            tercatat = ruang.catat(aktivitas, mulai: mulai, durasi: terpakai, status: status)
        }
    }
}
