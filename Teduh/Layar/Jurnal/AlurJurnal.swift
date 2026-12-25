import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Menulis, terarah atau bebas. Isinya hanya di memori sampai pengguna memilih menyimpannya.
struct AlurJurnal: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.scenePhase) private var keadaanAplikasi
    let tutup: () -> Void
    let catat: (HasilSesi) -> Void
    let mulai: (Aktivitas) -> Void
    @State private var rute: Rute<Langkah>
    @State private var sesi: SesiJurnal
    @State private var terarah: SesiTerarah
    @State private var dimulai = Date.now
    @State private var jam = PenghitungSesi(durasi: 6 * 3600, mulai: .now)

    enum Langkah: Hashable {
        case pilih
        case khawatir, pilah, kecil, hasil
        case awal, menulis, simpan
        case bekal, titip
        case tersimpan(kembali: Kembali)
    }

    enum Kembali: Hashable { case pilih, awal, keluar }

    init(
        awal: Langkah = .pilih, sesi: SesiJurnal = .baru, terarah: SesiTerarah = SesiTerarah(),
        tutup: @escaping () -> Void, catat: @escaping (HasilSesi) -> Void,
        mulai: @escaping (Aktivitas) -> Void
    ) {
        _rute = State(initialValue: Rute(awal))
        _sesi = State(initialValue: sesi)
        _terarah = State(initialValue: terarah)
        self.tutup = tutup
        self.catat = catat
        self.mulai = mulai
    }

    var body: some View {
        PanggungAlur(rute: rute) { langkah in layar(langkah) }
            .onChange(of: keadaanAplikasi) { _, baru in
                if baru == .active { jam.lanjut(pada: .now) } else { jam.jeda(pada: .now) }
            }
    }

    @ViewBuilder private func layar(_ langkah: Langkah) -> some View {
        switch langkah {
        case .pilih:
            PilihCaraMenulisView(
                tutup: tutup, terarah: mulaiTerarah, bebas: { rute.maju(.awal) },
                tersimpan: { rute.maju(.tersimpan(kembali: .pilih)) })
        case .khawatir:
            TulisKhawatirView(
                sesi: $terarah, tutup: { rute.mundur(.pilih) },
                lanjut: { rute.maju(terarah.kosong ? .kecil : .pilah) }, selesai: lihatHasil)
        case .pilah:
            PilahKhawatirView(
                sesi: $terarah, kembali: { rute.mundur(.khawatir) }, lanjut: { rute.maju(.kecil) },
                selesai: lihatHasil)
        case .kecil:
            LangkahKecilJurnalView(
                sesi: $terarah, kembali: { rute.mundur(terarah.kosong ? .khawatir : .pilah) },
                selesai: lihatHasil)
        case .hasil:
            HasilJurnalView(
                sesi: terarah, tanggal: dimulai, kembali: { rute.mundur(.kecil) },
                jadikanBekal: { rute.maju(.bekal) },
                titip: terarah.sisa.isEmpty ? nil : { rute.maju(.titip) },
                simpan: { simpan(terarah.bagian) }, buang: akhiri)
        case .bekal:
            AlurBekal(
                .kalau(aku: terarah.langkah.map { .sendiri($0.isi) }), tutup: { rute.mundur(.hasil) })
        case .titip:
            AlurTitip(
                .tulis(terarah.sisa), titipan: ruang.titipan, tutup: { rute.mundur(.hasil) }, mulai: mulai)
        case .awal:
            AwalJurnalView(
                tutup: { rute.mundur(.pilih) }, mulai: mulaiBebas,
                lihat: ruang.jurnal.isEmpty ? nil : { rute.maju(.tersimpan(kembali: .awal)) })
        case .menulis:
            MenulisView(
                sesi: $sesi, tutup: { rute.mundur(.awal) },
                selesai: { if sesi.kosong { tutup() } else { rute.maju(.simpan) } })
        case .simpan:
            SimpanJurnalView(
                bagian: sesi.bagian, tanggal: dimulai, kembali: { rute.mundur(.menulis) },
                simpan: { simpan(sesi.bagian) }, buang: akhiri)
        case .tersimpan(let kembali):
            AlurJurnalTersimpan(
                tutup: {
                    switch kembali {
                    case .pilih: rute.mundur(.pilih)
                    case .awal: rute.mundur(.awal)
                    case .keluar: tutup()
                    }
                }, tulis: { rute.mundur(.pilih) }, mulai: mulai)
        }
    }

    private func mulaiTerarah() {
        terarah = SesiTerarah()
        mulaiJam()
        rute.maju(.khawatir)
    }

    private func mulaiBebas() {
        sesi = .baru
        mulaiJam()
        rute.maju(.menulis)
    }

    private func mulaiJam() {
        dimulai = .now
        jam = PenghitungSesi(durasi: 6 * 3600, mulai: dimulai)
    }

    /// Tanpa tulisan apa pun tidak ada hasil yang bisa ditunjukkan.
    private func lihatHasil() {
        if terarah.bagian.isEmpty { tutup() } else { rute.maju(.hasil) }
    }

    private func simpan(_ bagian: [Jurnal.Bagian]) {
        ruang.simpan(Jurnal(dibuat: dimulai, bagian: bagian))
        catatSesi()
        rute.maju(.tersimpan(kembali: .keluar))
    }

    private func akhiri() {
        catatSesi()
        tutup()
    }

    private func catatSesi() {
        catat(HasilSesi(mulai: dimulai, durasi: jam.terpakai(pada: .now), status: .selesai))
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

extension View {
    /// Tulisan yang belum disimpan tidak boleh hilang karena satu ketukan.
    func konfirmasiKeluarJurnal(_ tampil: Binding<Bool>, keluar: @escaping () -> Void) -> some View {
        confirmationDialog("Keluar tanpa menyimpan?", isPresented: tampil, titleVisibility: .visible) {
            Button("Keluar", role: .destructive, action: keluar)
            Button("Lanjut menulis", role: .cancel) {}
        } message: {
            Text("Tulisan di sesi ini akan hilang.")
        }
    }
}
