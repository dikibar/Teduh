import SwiftUI
import TeduhAplikasi
import TeduhCore

struct AlurNapas: View {
    @Environment(RuangTeduh.self) private var ruang
    let tutup: (HasilSesi?) -> Void
    let selesai: (HasilSesi) -> Void
    /// Berhenti karena tidak nyaman, lalu menuju tempat lain.
    let berhenti: (HasilSesi, SesudahBerhenti) -> Void
    @State private var rute: Rute<Langkah>

    enum Langkah: Hashable {
        case pilih, ritmeSendiri
        case sesi(PenghitungSesi)
    }

    init(
        awal: Langkah = .pilih, tutup: @escaping (HasilSesi?) -> Void,
        selesai: @escaping (HasilSesi) -> Void, berhenti: @escaping (HasilSesi, SesudahBerhenti) -> Void
    ) {
        _rute = State(initialValue: Rute(awal))
        self.tutup = tutup
        self.selesai = selesai
        self.berhenti = berhenti
    }

    var body: some View {
        PanggungAlur(rute: rute) { langkah in
            switch langkah {
            case .pilih:
                PilihRitmeView(
                    pilihan: pilihan, tutup: { tutup(nil) }, mulai: mulai,
                    ritmeSendiri: { rute.maju(.ritmeSendiri) })
            case .ritmeSendiri:
                RitmeSendiriView(
                    awal: ruang.pengaturanNapas.buatan ?? RitmeBuatan(), kembali: { rute.mundur(.pilih) }
                ) { buatan in
                    var baru = ruang.pengaturanNapas
                    baru.buatan = buatan
                    ruang.simpan(baru)
                    mulai()
                }
            case .sesi(let jam):
                SesiNapasView(jam: jam, tutup: tutup, selesai: selesai, berhenti: berhenti)
            }
        }
    }

    private func mulai() {
        let pilihan = ruang.pengaturanNapas
        rute.maju(
            .sesi(
                PenghitungSesi(
                    durasi: WaktuSesi.durasi(pilihan.durasi), ritme: pilihan.ritme, buatan: pilihan.buatan,
                    mulai: .now)))
    }

    private var pilihan: Binding<PengaturanNapas> {
        Binding {
            ruang.pengaturanNapas
        } set: {
            ruang.simpan($0)
        }
    }
}
