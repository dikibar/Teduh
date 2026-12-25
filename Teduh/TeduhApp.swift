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
                    LayarUtama(momen: [], sinkronTerakhir: nil, tidur: nil)
                }
            #else
                LayarUtama(momen: [], sinkronTerakhir: nil, tidur: nil)
            #endif
        }
    }
}
