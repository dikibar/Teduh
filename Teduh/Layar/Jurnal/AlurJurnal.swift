import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Menulis dengan pertanyaan yang tersimpan di iPhone. Isinya hanya di memori sampai pengguna memilih menyimpannya.
struct AlurJurnal: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.scenePhase) private var keadaanAplikasi
    let tutup: (HasilSesi?) -> Void
    let selesai: (HasilSesi) -> Void
    @State private var langkah: Langkah
    @State private var sesi: SesiJurnal
    @State private var dimulai = Date.now
    @State private var jam = PenghitungSesi(durasi: 6 * 3600, mulai: .now)

    enum Langkah { case awal, menulis, simpan, tersimpan }

    init(
        awal: Langkah = .awal, sesi: SesiJurnal = .baru, tutup: @escaping (HasilSesi?) -> Void,
        selesai: @escaping (HasilSesi) -> Void
    ) {
        _langkah = State(initialValue: awal)
        _sesi = State(initialValue: sesi)
        self.tutup = tutup
        self.selesai = selesai
    }

    var body: some View {
        Group {
            switch langkah {
            case .awal:
                AwalJurnalView(
                    tutup: { tutup(nil) }, mulai: mulai,
                    lihat: ruang.jurnal.isEmpty ? nil : { langkah = .tersimpan })
            case .menulis:
                MenulisView(sesi: $sesi, tutup: { tutup(nil) }) {
                    if sesi.kosong { tutup(nil) } else { langkah = .simpan }
                }
            case .simpan:
                SimpanJurnalView(
                    bagian: sesi.bagian, tanggal: dimulai, kembali: { langkah = .menulis },
                    simpan: {
                        ruang.simpan(Jurnal(dibuat: dimulai, bagian: sesi.bagian))
                        akhiri()
                    }, buang: akhiri)
            case .tersimpan:
                JurnalTersimpanView(tutup: { langkah = .awal }, tulis: mulai)
            }
        }
        .onChange(of: keadaanAplikasi) { _, baru in
            if baru == .active { jam.lanjut(pada: .now) } else { jam.jeda(pada: .now) }
        }
    }

    private func mulai() {
        sesi = .baru
        dimulai = .now
        jam = PenghitungSesi(durasi: 6 * 3600, mulai: dimulai)
        langkah = .menulis
    }

    private func akhiri() {
        selesai(HasilSesi(mulai: dimulai, durasi: jam.terpakai(pada: .now), status: .selesai))
    }
}

extension SesiJurnal {
    static var baru: SesiJurnal {
        SesiJurnal(pertanyaan: [
            String(localized: "Apa yang lagi kamu pikirkan?"),
            String(localized: "Bagian mana yang paling membuatmu khawatir?"),
            String(localized: "Apa satu hal kecil yang ingin kamu siapkan?"),
            String(localized: "Siapa atau apa yang bisa membantumu?"),
            String(localized: "Ada lagi yang ingin kamu tulis?"),
        ])
    }
}
