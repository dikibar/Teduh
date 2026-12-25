import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Kapan Teduh boleh mengajak. Jam dan bekal baru berlaku setelah "Simpan"; ajakan dari detak punya tombolnya sendiri.
struct AlurAjakan: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(LayananAjakan.self) private var layanan
    let tutup: () -> Void
    let lanjutkanPertanyaan: () -> Void
    private let semula: Draf
    @State private var rute: Rute<Langkah>
    @State private var draf: Draf
    @State private var menunggu = false
    @State private var ditolak = false
    @State private var detakGagal = false

    enum Langkah: Hashable {
        case atur, jam, tentangDetak
        case bekal(Bekal?)
    }

    struct Draf: Equatable {
        var jam: JamPilihan
        var bekal: Bool

        /// Tanpa izin notifikasi tidak ada yang mengajak, jadi keduanya tampil mati.
        init(_ pengaturan: PengaturanAjakan) {
            jam = pengaturan.jamPilihan ?? JamPilihan()
            jam.menyala = jam.menyala && pengaturan.notifikasi
            bekal = pengaturan.ingatkanBekal && pengaturan.notifikasi
        }
    }

    init(
        awal: Langkah = .atur, pengaturan: PengaturanAjakan, tutup: @escaping () -> Void,
        lanjutkanPertanyaan: @escaping () -> Void
    ) {
        semula = Draf(pengaturan)
        _draf = State(initialValue: Draf(pengaturan))
        _rute = State(initialValue: Rute(awal))
        self.tutup = tutup
        self.lanjutkanPertanyaan = lanjutkanPertanyaan
    }

    var body: some View {
        PanggungAlur(rute: rute) { langkah in
            switch langkah {
            case .atur:
                AturAjakanView(
                    draf: $draf, detak: detak, acara: acara, tenang: ruang.jawaban.waktuTenang,
                    kembali: tutup, ubahJam: { rute.maju(.jam) }, bukaBekal: { rute.maju(.bekal(acara)) },
                    tentangDetak: { rute.maju(.tentangDetak) }, simpan: simpan
                )
                .disabled(menunggu)
            case .jam:
                JamAjakanView(
                    awal: draf.jam, tenang: ruang.jawaban.waktuTenang, kembali: { rute.mundur(.atur) },
                    pakai: {
                        draf.jam = $0
                        rute.mundur(.atur)
                    })
            case .tentangDetak:
                TentangDetakView(
                    menyala: ajakDariDetak, lengkap: ruang.jawaban.lengkap,
                    kembali: { rute.mundur(.atur) }, nyalakan: nyalakanDetak, matikan: matikanDetak
                )
                .disabled(menunggu)
            case .bekal(let satu):
                AlurBekal(satu.map { .siap($0) } ?? .daftar, tutup: { rute.mundur(.atur) })
            }
        }
        .peringatanNotifikasiMati($ditolak)
        .peringatanDetakGagal($detakGagal)
    }

    private var acara: Bekal? { ruang.bekal.acaraTerdekat() }

    private var ajakDariDetak: Bool {
        ruang.pengaturanAjakan.ajakDariDetak && ruang.pengaturanAjakan.notifikasi
    }

    /// Menyalakannya selalu lewat penjelasan dulu.
    private var detak: Binding<Bool> {
        Binding {
            ajakDariDetak
        } set: { baru in
            if baru { rute.maju(.tentangDetak) } else { jalankan { await layanan.ubahAjakanDetak(false) } }
        }
    }

    private func nyalakanDetak() {
        guard ruang.jawaban.lengkap else { return lanjutkanPertanyaan() }
        jalankan {
            await layanan.ubahAjakanDetak(true)
        } berhasil: {
            rute.mundur(.atur)
        }
    }

    private func matikanDetak() {
        jalankan {
            await layanan.ubahAjakanDetak(false)
        } berhasil: {
            rute.mundur(.atur)
        }
    }

    private func simpan() {
        jalankan {
            if draf.jam != semula.jam {
                let hasil = await layanan.ubah(draf.jam)
                guard hasil == .berhasil else { return hasil }
            }
            return draf.bekal == semula.bekal ? .berhasil : await layanan.ubahPengingatBekal(draf.bekal)
        } berhasil: {
            tutup()
        }
    }

    private func jalankan(
        _ kerja: @escaping () async -> LayananAjakan.HasilIzin, berhasil: @escaping () -> Void = {}
    ) {
        menunggu = true
        Task {
            let hasil = await kerja()
            menunggu = false
            switch hasil {
            case .berhasil: berhasil()
            case .ditolakSistem: ditolak = true
            case .detakTidakTersedia: detakGagal = true
            case .belumLengkap: lanjutkanPertanyaan()
            }
        }
    }
}
