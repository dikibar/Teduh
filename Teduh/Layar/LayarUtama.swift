import SwiftUI
import TeduhAplikasi
import TeduhCore

struct LayarUtama: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.scenePhase) private var keadaanAplikasi
    /// Diperbarui saat hari berganti atau aplikasi dibuka lagi, supaya "hari ini" tidak tertinggal.
    @State private var sekarang = Date.now
    @State private var tab: TabUtama
    @State private var penutup: Penutup?

    /// Hanya satu layar penuh yang terbuka pada satu waktu.
    enum Penutup: Identifiable, Equatable {
        case latihan(Aktivitas, ajakan: Ajakan.ID?)
        case personalisasi(AlurPersonalisasi.Langkah)
        case ajakan(Ajakan)
        case jurnalTersimpan

        var id: String {
            switch self {
            case .latihan(let satu, _): satu.rawValue
            case .personalisasi: "personalisasi"
            case .ajakan(let satu): satu.id.uuidString
            case .jurnalTersimpan: "jurnalTersimpan"
            }
        }
    }

    init(tabAwal: TabUtama = .beranda, penutup: Penutup? = nil) {
        _penutup = State(initialValue: penutup)
        _tab = State(initialValue: tabAwal)
    }

    var body: some View {
        // Bilah menempati ruangnya sendiri. Di iOS 18, safeAreaInset tidak sampai ke isi NavigationStack,
        // jadi tombol di bawah halaman tertutup bilah.
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                Tab(value: TabUtama.beranda) {
                    BerandaView(
                        sekarang: sekarang, mulai: latih, pilihLain: { tab = .latihan },
                        lanjutkanPertanyaan: lanjutkanPertanyaan
                    )
                    .toolbarVisibility(.hidden, for: .tabBar)
                }
                Tab(value: TabUtama.latihan) {
                    LatihanView(mulai: latih)
                        .toolbarVisibility(.hidden, for: .tabBar)
                }
                Tab(value: TabUtama.tinjauan) {
                    TinjauanView(sekarang: sekarang)
                        .toolbarVisibility(.hidden, for: .tabBar)
                }
                Tab(value: TabUtama.profil) {
                    ProfilView(
                        lanjutkanPertanyaan: lanjutkanPertanyaan, bukaJurnal: { penutup = .jurnalTersimpan }
                    )
                    .toolbarVisibility(.hidden, for: .tabBar)
                }
            }
            BilahTab(terpilih: $tab)
        }
        .background(Color(.latarTeduh))
        .onChange(of: keadaanAplikasi) { _, baru in
            if baru == .active { sekarang = .now }
        }
        .task {
            for await _ in NotificationCenter.default.notifications(named: .NSCalendarDayChanged).map({ _ in
                ()
            }) {
                sekarang = .now
            }
        }
        .fullScreenCover(item: $penutup, onDismiss: bukaAjakan) { satu in
            switch satu {
            case .latihan(let aktivitas, let ajakan):
                AlurLatihan(
                    aktivitas: aktivitas, ajakan: ajakan, tutup: { penutup = nil }, pilihLain: pilihLain)
            case .personalisasi(let awal):
                AlurPersonalisasi(awal: awal, tutup: { penutup = nil }, mulai: latih, pilihLain: pilihLain)
                    .interactiveDismissDisabled()
            case .jurnalTersimpan:
                JurnalTersimpanView(tutup: { penutup = nil }, tulis: { latih(.jurnal) })
            case .ajakan(let ajakan):
                KenapaDiajakView(
                    ajakan: ajakan, tutup: { penutup = nil },
                    mulai: { penutup = .latihan($0, ajakan: ajakan.id) }, pilihLain: pilihLain)
            }
        }
        .onAppear {
            if !ruang.sudahDisambut, penutup == nil { penutup = .personalisasi(.sambutan) }
            bukaAjakan()
        }
        .onChange(of: ruang.ajakanTerbuka) { bukaAjakan() }
    }

    private func latih(_ aktivitas: Aktivitas) { penutup = .latihan(aktivitas, ajakan: nil) }

    private func pilihLain() {
        penutup = nil
        tab = .latihan
    }

    private func lanjutkanPertanyaan() {
        penutup = .personalisasi(.tanya(ruang.jawaban.pertanyaanBerikutnya ?? .situasi))
    }

    /// Latihan yang sedang berjalan tidak disela; penjelasannya menunggu sampai layar itu ditutup.
    private func bukaAjakan() {
        guard let ajakan = ruang.ajakanTerbuka else { return }
        if case .latihan = penutup { return }
        ruang.tutupAjakan()
        penutup = .ajakan(ajakan)
    }
}
