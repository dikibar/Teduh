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
    /// Terisi bila latihan dimulai dari ajakan.
    var ajakan: Ajakan.ID?
    /// Suara yang sudah dipilih di Beranda, langsung diputar.
    var suara: Suara?
    let tutup: () -> Void
    let pilihLain: () -> Void
    let panik: () -> Void
    @State private var rute: Rute<Langkah>

    enum Langkah: Hashable {
        case latihan(Aktivitas)
        case tanggapan(Momen.ID, Aktivitas)
        case jarangSarankan(Aktivitas)
    }

    init(
        _ awal: Langkah, ajakan: Ajakan.ID? = nil, suara: Suara? = nil, tutup: @escaping () -> Void,
        pilihLain: @escaping () -> Void, panik: @escaping () -> Void
    ) {
        _rute = State(initialValue: Rute(awal))
        self.ajakan = ajakan
        self.suara = suara
        self.tutup = tutup
        self.pilihLain = pilihLain
        self.panik = panik
    }

    var body: some View {
        PanggungAlur(rute: rute) { langkah in
            switch langkah {
            case .latihan(let aktivitas): latihan(aktivitas)
            case .tanggapan(let id, let aktivitas):
                TanggapanView(aktivitas: aktivitas, dariAjakan: ajakan != nil) { respons, ketepatan in
                    ruang.tanggapi(id, respons)
                    if let ajakan, let ketepatan { ruang.nilaiWaktu(ajakan, ketepatan) }
                    if respons == .takNyaman { rute.maju(.jarangSarankan(aktivitas)) } else { tutup() }
                }
            case .jarangSarankan(let aktivitas):
                JarangSarankanView(aktivitas: aktivitas, tutup: tutup) { cara in
                    ruang.kurangiSaran(aktivitas, cara)
                    tutup()
                }
            }
        }
    }

    @ViewBuilder private func latihan(_ aktivitas: Aktivitas) -> some View {
        let tinggalkan = { (hasil: HasilSesi?) in
            // Ditutup lewat tombol kembali: dicatat tanpa menanyakan apa pun.
            if let hasil { _ = catat(aktivitas, hasil) }
            tutup()
        }
        let selesai = { (hasil: HasilSesi) in
            if let id = catat(aktivitas, hasil) { rute.maju(.tanggapan(id, aktivitas)) } else { tutup() }
        }
        switch aktivitas {
        case .amatiSekitar: SesiSekitarView(tutup: tinggalkan, selesai: selesai)
        case .aturNapas:
            AlurNapas(tutup: tinggalkan, selesai: selesai) { hasil, tujuan in
                if let id = catat(aktivitas, hasil) { ruang.tanggapi(id, .takNyaman) }
                switch tujuan {
                case .amatiSekitar: rute.maju(.latihan(.amatiSekitar))
                case .dudukSaja: rute.maju(.jarangSarankan(aktivitas))
                case .panik: panik()
                }
            }
        case .relaksasiOtot: SesiOtotView(tutup: tinggalkan, selesai: selesai)
        case .suaraTenang: SuaraView(awal: suara, tutup: tinggalkan, selesai: selesai)
        case .pesanDiri: PesanDiriView(tutup: tutup)
        case .getaranTenang: GetaranDiWatchView(tutup: tutup, pilihLain: pilihLain)
        case .orangTepercaya: AlurOrang(tutup: tutup) { rute.maju(.latihan($0)) }
        case .jurnal:
            AlurJurnal(
                tutup: tutup, catat: { _ = catat(aktivitas, $0) }, mulai: { rute.maju(.latihan($0)) })
        }
    }

    private func catat(_ aktivitas: Aktivitas, _ hasil: HasilSesi) -> Momen.ID? {
        guard hasil.layakDicatat else { return nil }
        return ruang.catat(aktivitas, mulai: hasil.mulai, durasi: hasil.durasi, status: hasil.status)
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
