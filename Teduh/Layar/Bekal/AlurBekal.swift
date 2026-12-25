import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Rantang bekal: melihat, menambah, mengubah, dan memasang pengingatnya.
struct AlurBekal: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(LayananAjakan.self) private var layanan
    let tutup: () -> Void
    /// Hanya terpanggil dari daftar.
    let pakai: (Bekal) -> Void
    private let awal: Langkah
    @State private var rute: Rute<Langkah>
    @State private var draf: DrafBekal
    @State private var ditolak = false

    enum Langkah: Hashable {
        case daftar, kalau, tulisKalau, aku, tulisAku, siap, pengingat
    }

    enum Awal {
        case daftar
        case kalau(aku: Bekal.Tindakan? = nil)
        /// Rencananya sudah lengkap, tinggal diperiksa.
        case siap(Bekal)
    }

    init(_ awal: Awal = .daftar, tutup: @escaping () -> Void, pakai: @escaping (Bekal) -> Void = { _ in }) {
        let langkah: Langkah
        var draf = DrafBekal()
        switch awal {
        case .daftar: langkah = .daftar
        case .kalau(let aku):
            langkah = .kalau
            if let aku { draf.aku = aku }
        case .siap(let bekal):
            langkah = .siap
            draf = DrafBekal(bekal)
        }
        self.awal = langkah
        _rute = State(initialValue: Rute(langkah))
        _draf = State(initialValue: draf)
        self.tutup = tutup
        self.pakai = pakai
    }

    var body: some View {
        PanggungAlur(rute: rute) { langkah in
            switch langkah {
            case .daftar:
                DaftarBekalView(
                    tutup: tutup,
                    tambah: {
                        draf = DrafBekal()
                        rute.maju(.kalau)
                    }, pakai: pakai,
                    ubah: {
                        draf = DrafBekal($0)
                        rute.maju(.aku)
                    })
            case .kalau:
                PilihKalauView(
                    draf: $draf, kembali: { mundur(dari: .kalau, ke: .daftar) },
                    tulis: { rute.maju(.tulisKalau) }, lanjut: { rute.maju(.aku) })
            case .tulisKalau:
                TulisBekalView(draf: $draf, bagian: .kalau, kembali: { rute.mundur(.kalau) }) {
                    rute.maju(.aku)
                }
            case .aku:
                PilihAkuView(
                    draf: $draf, kembali: { rute.mundur(draf.lama ? .daftar : .kalau) },
                    tulis: { rute.maju(.tulisAku) }, lanjut: { rute.maju(.siap) })
            case .tulisAku:
                TulisBekalView(draf: $draf, bagian: .aku, kembali: { rute.mundur(.aku) }) {
                    rute.maju(.siap)
                }
            case .siap:
                BekalSiapView(
                    draf: $draf, kembali: { mundur(dari: .siap, ke: .aku) },
                    aturPengingat: { rute.maju(.pengingat) }, simpan: simpan)
            case .pengingat:
                PengingatBekalView(draf: $draf) { rute.mundur(.siap) }
            }
        }
        .alert("Pengingatnya belum bisa dikirim", isPresented: $ditolak) {
            Button("Mengerti", action: sesudahSimpan)
        } message: {
            Text("Notifikasi Teduh dimatikan di Pengaturan iPhone. Bekalmu tetap tersimpan.")
        }
    }

    private func mundur(dari langkah: Langkah, ke sebelumnya: Langkah) {
        if awal == langkah { tutup() } else { rute.mundur(sebelumnya) }
    }

    private func simpan() {
        guard let bekal = draf.bekal else { return }
        ruang.simpan(bekal)
        let pengaturan = ruang.pengaturanAjakan
        guard bekal.pengingat != nil, !(pengaturan.notifikasi && pengaturan.ingatkanBekal) else {
            return sesudahSimpan()
        }
        Task {
            if await layanan.ubahPengingatBekal(true) == .berhasil { sesudahSimpan() } else { ditolak = true }
        }
    }

    private func sesudahSimpan() {
        if awal == .daftar { rute.mundur(.daftar) } else { tutup() }
    }
}

/// Rencana yang sedang diisi. Belum tersimpan sampai pengguna menekan "Simpan bekal".
struct DrafBekal: Hashable {
    private(set) var id = UUID()
    /// Mengubah rencana yang sudah ada.
    private(set) var lama = false
    var kalau: Bekal.Pemicu? = .berdebar
    var aku: Bekal.Tindakan? = .sebutLima
    var saatPanik = true
    var diJam = true
    var pengingat: Bekal.Pengingat?

    init() {}

    init(_ bekal: Bekal) {
        id = bekal.id
        lama = true
        kalau = bekal.kalau
        aku = bekal.aku
        saatPanik = bekal.saatPanik
        diJam = bekal.diJam
        pengingat = bekal.pengingat
    }

    var bekal: Bekal? {
        guard let kalau, let aku else { return nil }
        return Bekal(id: id, kalau: kalau, aku: aku, saatPanik: saatPanik, diJam: diJam, pengingat: pengingat)
    }
}
