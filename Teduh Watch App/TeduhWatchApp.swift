import SwiftUI
import TeduhCore

@main
struct TeduhWatchApp: App {
    var body: some Scene {
        WindowGroup {
            #if DEBUG
                // Membuka satu layar langsung untuk pemeriksaan: `-layar umpanBalik`.
                switch UserDefaults.standard.string(forKey: "layar") {
                case "napas": NavigationStack { SesiView(aktivitasAwal: .aturNapas) }
                case "amati": NavigationStack { SesiView(aktivitasAwal: .amatiSekitar) }
                case "umpanBalik": NavigationStack { UmpanBalikView { _ in } }
                case "penanda": NavigationStack { PenandaView(waktu: .now) }
                default: MenuView()
                }
            #else
                MenuView()
            #endif
        }
    }
}
