import SwiftUI
import TeduhAplikasi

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
    @State private var musik = MusikPengguna()

    var body: some View {
        LayarUtama()
            .environment(Inti.bersama.ruang)
            .environment(Inti.bersama.layanan)
            .environment(Inti.bersama.tinjauan)
            .environment(koneksi)
            .environment(musik)
            .onChange(of: keadaanAplikasi) { _, baru in
                guard baru == .active else { return }
                Inti.bersama.ruang.segarkan()
                Task { await Inti.bersama.layanan.cocokkanIzin() }
            }
    }
}

private final class Peluncur: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        #if DEBUG
            guard UserDefaults.standard.string(forKey: "layar") == nil else { return true }
        #endif
        Inti.bersama.mulai()
        return true
    }
}
