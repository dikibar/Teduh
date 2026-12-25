import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Yang dicatat dari satu latihan. Sesi yang diakhiri lebih awal tidak pernah dianggap selesai (R2).
struct HasilSesi {
    let mulai: Date
    let durasi: TimeInterval
    let status: StatusSesi

    var layakDicatat: Bool { Sesi.layakDicatat(durasi) }
}

/// Satu latihan dari awal sampai tanggapan.
struct AlurLatihan: View {
    @Environment(RuangTeduh.self) private var ruang
    let aktivitas: Aktivitas
    /// Terisi bila latihan dimulai dari ajakan.
    var ajakan: Ajakan.ID?
    /// Suara yang sudah dipilih di Beranda, langsung diputar.
    var suara: Suara?
    let tutup: () -> Void
    let pilihLain: () -> Void
    @State private var tercatat: Momen.ID?
    /// Latihan lain yang dipilih sambil menunggu balasan.
    @State private var pengganti: Aktivitas?

    private var kini: Aktivitas { pengganti ?? aktivitas }

    var body: some View {
        if let tercatat {
            TanggapanView(aktivitas: kini, dariAjakan: ajakan != nil) { respons, ketepatan in
                ruang.tanggapi(tercatat, respons)
                if let ajakan, let ketepatan { ruang.nilaiWaktu(ajakan, ketepatan) }
                tutup()
            }
        } else {
            switch kini {
            case .amatiSekitar: SesiSekitarView(tutup: tinggalkan, selesai: selesai)
            case .aturNapas: AlurNapas(tutup: tinggalkan, selesai: selesai)
            case .relaksasiOtot: SesiOtotView(tutup: tinggalkan, selesai: selesai)
            case .suaraTenang: SuaraView(awal: suara, tutup: tinggalkan, selesai: selesai)
            case .pesanDiri: PesanDiriView(tutup: tutup)
            case .getaranTenang: GetaranDiWatchView(tutup: tutup, pilihLain: pilihLain)
            case .orangTepercaya: AlurOrang(tutup: tutup) { pengganti = $0 }
            case .jurnal: AlurJurnal(tutup: tinggalkan, selesai: selesai)
            }
        }
    }

    private func selesai(_ hasil: HasilSesi) {
        guard hasil.layakDicatat else { return tutup() }
        tercatat = ruang.catat(
            kini, mulai: hasil.mulai, durasi: hasil.durasi, status: hasil.status)
    }

    /// Ditutup lewat tombol kembali: dicatat tanpa menanyakan apa pun.
    private func tinggalkan(_ hasil: HasilSesi?) {
        if let hasil, hasil.layakDicatat {
            _ = ruang.catat(kini, mulai: hasil.mulai, durasi: hasil.durasi, status: hasil.status)
        }
        tutup()
    }
}

extension View {
    /// Layar tidak terkunci selagi arahan berjalan. Sesi dijeda bila aplikasi ditinggalkan, dan pengguna melanjutkannya sendiri.
    func menjagaSesi(berjalan: Bool, jeda: @escaping () -> Void) -> some View {
        modifier(PenjagaSesi(berjalan: berjalan, jeda: jeda))
    }
}

private struct PenjagaSesi: ViewModifier {
    @Environment(\.scenePhase) private var keadaanAplikasi
    let berjalan: Bool
    let jeda: () -> Void

    func body(content: Content) -> some View {
        content
            .onChange(of: berjalan, initial: true) { _, berjalan in
                UIApplication.shared.isIdleTimerDisabled = berjalan
            }
            .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
            .onChange(of: keadaanAplikasi) { _, baru in
                if baru == .background, berjalan { jeda() }
            }
    }
}
