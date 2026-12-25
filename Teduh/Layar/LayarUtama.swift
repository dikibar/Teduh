import SwiftUI
import TeduhCore

struct LayarUtama: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.scenePhase) private var keadaanAplikasi
    /// Diperbarui saat hari berganti atau aplikasi dibuka lagi, supaya "hari ini" tidak tertinggal.
    @State private var sekarang = Date.now
    @State private var tab: TabUtama
    @State private var sesi: Aktivitas?

    init(tabAwal: TabUtama = .beranda) {
        _tab = State(initialValue: tabAwal)
    }

    var body: some View {
        TabView(selection: $tab) {
            Tab(value: TabUtama.beranda) {
                BerandaView(
                    sekarang: sekarang, mulai: { sesi = $0 }, pilihLain: { tab = .latihan },
                    lanjutkanPertanyaan: {}
                )
                .denganBilahTab($tab)
            }
            Tab(value: TabUtama.latihan) {
                LatihanView { sesi = $0 }
                    .denganBilahTab($tab)
            }
            Tab(value: TabUtama.tinjauan) {
                MingguView(momen: ruang.momen, sekarang: sekarang, asal: ruang.asal) { sesi = $0 }
                    .denganBilahTab($tab)
            }
            Tab(value: TabUtama.profil) {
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
        .fullScreenCover(item: $sesi) { satu in
            AlurLatihan(aktivitas: satu) {
                sesi = nil
            } pilihLain: {
                sesi = nil
                tab = .latihan
            }
        }
    }
}

extension View {
    fileprivate func denganBilahTab(_ tab: Binding<TabUtama>) -> some View {
        toolbarVisibility(.hidden, for: .tabBar)
            .safeAreaInset(edge: .bottom, spacing: 0) { BilahTab(terpilih: tab) }
    }
}
