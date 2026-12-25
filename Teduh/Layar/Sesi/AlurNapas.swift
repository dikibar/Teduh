import SwiftUI
import TeduhAplikasi
import TeduhCore

struct AlurNapas: View {
    let tutup: (HasilSesi?) -> Void
    let selesai: (HasilSesi) -> Void
    @Environment(RuangTeduh.self) private var ruang
    @State private var jam: PenghitungSesi?

    var body: some View {
        if let jam {
            SesiNapasView(jam: jam, tutup: tutup, selesai: selesai)
        } else {
            PilihRitmeView(
                pilihan: pilihan, tutup: { tutup(nil) },
                mulai: {
                    let pilihan = ruang.pengaturanNapas
                    jam = PenghitungSesi(
                        durasi: WaktuSesi.durasi(pilihan.durasi), ritme: pilihan.ritme, mulai: .now)
                })
        }
    }

    private var pilihan: Binding<PengaturanNapas> {
        Binding {
            ruang.pengaturanNapas
        } set: {
            ruang.simpan($0)
        }
    }
}
