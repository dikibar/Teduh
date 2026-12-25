import SwiftUI

@main
struct TeduhApp: App {
    @UIApplicationDelegateAdaptor(Peluncur.self) private var peluncur

    var body: some Scene {
        WindowGroup {
            #if DEBUG
                if UserDefaults.standard.string(forKey: "layar") == "galeri" {
                    GaleriDesain()
                } else if let layar = LayarContoh.dariArgumen {
                    LayarContohView(layar: layar)
                } else {
                    AkarTeduh()
                }
            #else
                AkarTeduh()
            #endif
        }
    }
}

private struct AkarTeduh: View {
    @Environment(\.scenePhase) private var keadaanAplikasi
    @State private var koneksi = Koneksi()

    var body: some View {
        LayarUtama()
            .environment(Inti.bersama.ruang)
            .environment(Inti.bersama.layanan)
            .environment(koneksi)
            .onChange(of: keadaanAplikasi) { _, baru in
                guard baru == .active else { return }
                Inti.bersama.ruang.segarkan()
                Task { await Inti.bersama.layanan.cocokkanIzin() }
            }
    }
}

/// Satu untuk seluruh umur aplikasi, juga saat sistem membangunkannya tanpa layar.
@MainActor
struct Inti {
    static let bersama = Inti()
    let ruang: RuangTeduh
    let layanan: LayananAjakan

    private init() {
        ruang = .utama()
        layanan = LayananAjakan(ruang: ruang)
    }
}

private final class Peluncur: NSObject, UIApplicationDelegate {
    /// Pengamat HealthKit dan penerima notifikasi harus terpasang sebelum peluncuran selesai.
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        #if DEBUG
            guard UserDefaults.standard.string(forKey: "layar") == nil else { return true }
        #endif
        Inti.bersama.layanan.mulai()
        #if DEBUG
            if UserDefaults.standard.bool(forKey: "kirimAjakan") {
                Task { await Inti.bersama.layanan.kirimContoh() }
            }
        #endif
        return true
    }
}
