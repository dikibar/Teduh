import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Membaca jurnal lama, lalu menghapusnya atau meneruskannya ke bekal dan titipan.
struct AlurJurnalTersimpan: View {
    @Environment(RuangTeduh.self) private var ruang
    let tutup: () -> Void
    let tulis: () -> Void
    let mulai: (Aktivitas) -> Void
    @State private var rute: Rute<Langkah>

    enum Langkah: Hashable {
        case daftar
        case baca(Jurnal)
        case bekal(Jurnal)
        case titip(Jurnal)
    }

    init(
        awal: Langkah = .daftar, tutup: @escaping () -> Void, tulis: @escaping () -> Void,
        mulai: @escaping (Aktivitas) -> Void
    ) {
        _rute = State(initialValue: Rute(awal))
        self.tutup = tutup
        self.tulis = tulis
        self.mulai = mulai
    }

    var body: some View {
        PanggungAlur(rute: rute) { langkah in
            switch langkah {
            case .daftar:
                JurnalTersimpanView(
                    jurnal: ruang.jurnal, tutup: tutup, tulis: tulis, baca: { rute.maju(.baca($0)) })
            case .baca(let jurnal):
                BacaJurnalView(
                    jurnal: jurnal, kembali: { rute.mundur(.daftar) },
                    jadikanBekal: { rute.maju(.bekal(jurnal)) }, titip: { rute.maju(.titip(jurnal)) },
                    hapus: {
                        ruang.hapus(jurnal)
                        rute.mundur(.daftar)
                    })
            case .bekal(let jurnal):
                AlurBekal(.kalau(), tutup: { rute.mundur(.baca(jurnal)) })
            case .titip(let jurnal):
                AlurTitip(
                    .tulis(jurnal.bagian.first?.jawaban ?? ""), titipan: ruang.titipan,
                    tutup: { rute.mundur(.baca(jurnal)) }, mulai: mulai)
            }
        }
    }
}
