import SwiftUI

@main
struct TeduhApp: App {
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
    @State private var ruang = RuangTeduh.utama()
    @State private var koneksi = Koneksi()

    var body: some View {
        LayarUtama()
            .environment(ruang)
            .environment(koneksi)
    }
}
