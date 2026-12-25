import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Dari daftar orang sampai aplikasi Pesan atau Telepon. Teduh tidak pernah mengirim sendiri dan tidak membaca lokasi.
struct AlurOrang: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(Koneksi.self) private var koneksi
    @Environment(\.openURL) private var bukaAlamat
    @State private var rute: Rute<Langkah>
    @State private var isiPesan: String
    @State private var draf: OrangTepercaya?
    @State private var gagal = false
    let tutup: () -> Void
    let mulai: (Aktivitas) -> Void

    enum Cara { case pesan, telepon }

    enum Langkah: Hashable {
        case daftar
        case atur(OrangTepercaya, baru: Bool)
        case hubungi(OrangTepercaya, Cara)
        case lokasi(OrangTepercaya)
        case lokasiLangsung(OrangTepercaya)
        case tanpaLokasi(OrangTepercaya)
        case sesudah(OrangTepercaya)
    }

    init(awal: Langkah = .daftar, tutup: @escaping () -> Void, mulai: @escaping (Aktivitas) -> Void) {
        _rute = State(initialValue: Rute(awal))
        _isiPesan = State(
            initialValue: { if case .hubungi(let orang, _) = awal { orang.pesan } else { "" } }())
        self.tutup = tutup
        self.mulai = mulai
    }

    var body: some View {
        PanggungAlur(rute: rute) { langkah in layar(langkah) }
            .sheet(item: $draf) { orang in
                DrafPesan(nomor: orang.nomor, isi: isiPesan) { lanjut in
                    draf = nil
                    if lanjut { rute.maju(.sesudah(orang)) }
                }
                .ignoresSafeArea()
            }
            .alert("Aplikasinya tidak bisa dibuka", isPresented: $gagal) {
                Button("Tutup", role: .cancel) {}
            } message: {
                Text("Di iPhone ini Pesan atau Telepon belum bisa dipakai. Latihan lain tetap ada, kok.")
            }
    }

    @ViewBuilder private func layar(_ langkah: Langkah) -> some View {
        switch langkah {
        case .daftar:
            DaftarOrangView(
                tutup: tutup, atur: { rute.maju(.atur($0, baru: $1)) },
                hubungi: { orang, cara in
                    isiPesan = orang.pesan
                    rute.maju(.hubungi(orang, cara))
                })
        case .atur(let orang, let baru):
            AturOrangView(orang: orang, baru: baru, kembali: { rute.mundur(.daftar) })
        case .hubungi(let orang, let cara):
            HubungiView(
                orang: orang, cara: cara, pesan: $isiPesan, kembali: { rute.mundur(.daftar) },
                lokasi: { rute.maju(.lokasi(orang)) }, kirim: { tulis(kepada: orang) },
                telepon: { buka(orang.alamatTelepon) })
        case .lokasi(let orang):
            PilihLokasiView(
                orang: orang, kembali: { rute.mundur(.hubungi(orang, .pesan)) },
                pin: { bukaPesanBerlokasi(orang) }, langsung: { rute.maju(.lokasiLangsung(orang)) },
                tanpa: { tulis(kepada: orang) })
        case .lokasiLangsung(let orang):
            LokasiLangsungView(
                orang: orang, kembali: { rute.mundur(.lokasi(orang)) }, lanjut: { bukaPesanBerlokasi(orang) })
        case .tanpaLokasi(let orang):
            LokasiTidakAdaView(
                tutup: { rute.mundur(.hubungi(orang, .pesan)) }, lanjut: { tulis(kepada: orang) })
        case .sesudah(let orang):
            SetelahPesanView(
                orang: orang, aktivitas: ruang.saran.first(where: \.bisaDiPonsel) ?? .amatiSekitar,
                buka: { buka(orang.alamatPesan()) }, tutup: tutup, mulai: mulai)
        }
    }

    private func tulis(kepada orang: OrangTepercaya) {
        if DrafPesan.tersedia {
            draf = orang
        } else {
            buka(orang.alamatPesan(isi: isiPesan)) { rute.maju(.sesudah(orang)) }
        }
    }

    /// Pin atau satu jam dipilih sendiri di Pesan, karena sistem tidak mengizinkan aplikasi lain memilihkannya.
    private func bukaPesanBerlokasi(_ orang: OrangTepercaya) {
        guard koneksi.tersambung else {
            rute.maju(.tanpaLokasi(orang))
            return
        }
        buka(orang.alamatPesan(isi: isiPesan)) { rute.maju(.sesudah(orang)) }
    }

    private func buka(_ alamat: URL?, berhasil: @escaping () -> Void = {}) {
        guard let alamat else {
            gagal = true
            return
        }
        bukaAlamat(alamat) { diterima in
            if diterima { berhasil() } else { gagal = true }
        }
    }
}
