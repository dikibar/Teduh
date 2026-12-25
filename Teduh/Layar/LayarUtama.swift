import SwiftUI
import TeduhCore

struct LayarUtama: View {
    let momen: [Momen]
    let sinkronTerakhir: Date?
    let tidur: RingkasanNapasTidur?
    var asal = AsalMomen.manual

    @Environment(\.scenePhase) private var keadaanAplikasi
    /// Diperbarui saat hari berganti atau aplikasi dibuka lagi, supaya "hari ini" tidak tertinggal.
    @State private var sekarang = Date.now
    @State private var tab: TabUtama
    @State private var sesi: Aktivitas?

    init(
        momen: [Momen], sinkronTerakhir: Date?, tidur: RingkasanNapasTidur?, asal: AsalMomen = .manual,
        tabAwal: TabUtama = .hariIni
    ) {
        // Disaring sekali di sini: data simulasi tidak pernah tampil bersama data nyata.
        self.momen = momen.filter { $0.asal == asal }
        self.sinkronTerakhir = sinkronTerakhir
        self.tidur = tidur
        self.asal = asal
        _tab = State(initialValue: tabAwal)
    }

    var body: some View {
        TabView(selection: $tab) {
            Tab(value: TabUtama.hariIni) {
                HariIniView(
                    momen: momen, sekarang: sekarang, sinkronTerakhir: sinkronTerakhir, tidur: tidur
                ) { sesi = $0 }
                .denganBilahTab($tab)
            }
            Tab(value: TabUtama.latihan) {
                LatihanView { sesi = $0 }
                    .denganBilahTab($tab)
            }
            Tab(value: TabUtama.mingguan) {
                MingguView(momen: momen, sekarang: sekarang, asal: asal) { sesi = $0 }
                    .denganBilahTab($tab)
            }
            Tab(value: TabUtama.pengaturan) {
                PengaturanView()
                    .denganBilahTab($tab)
            }
        }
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
        .fullScreenCover(item: $sesi) { SesiLatihanView(aktivitasAwal: $0) }
    }
}

extension View {
    fileprivate func denganBilahTab(_ tab: Binding<TabUtama>) -> some View {
        toolbarVisibility(.hidden, for: .tabBar)
            .safeAreaInset(edge: .bottom, spacing: 0) { BilahTab(terpilih: tab) }
    }
}
