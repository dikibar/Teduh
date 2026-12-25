import SwiftUI
import TeduhAplikasi
import UserNotifications
import WatchKit

@main
struct TeduhWatchApp: App {
    @WKApplicationDelegateAdaptor(PeluncurJam.self) private var peluncur

    var body: some Scene {
        WindowGroup {
            #if DEBUG
                if let layar = UserDefaults.standard.string(forKey: "layar") {
                    LayarContoh(layar: layar)
                } else {
                    AkarJam()
                }
            #else
                AkarJam()
            #endif
        }
        WKNotificationScene(controller: PengendaliAjakan.self, category: TandaNotifikasi.kategoriAjakan)
    }
}

private struct AkarJam: View {
    @Environment(\.scenePhase) private var keadaanAplikasi

    var body: some View {
        MenuView()
            .environment(IntiJam.ruang)
            .onChange(of: keadaanAplikasi) { _, baru in
                if baru == .active { IntiJam.ruang.segarkan() }
            }
    }
}

final class PeluncurJam: NSObject, WKApplicationDelegate, UNUserNotificationCenterDelegate {
    /// Penerima notifikasi harus terpasang sebelum peluncuran selesai.
    func applicationDidFinishLaunching() { UNUserNotificationCenter.current().delegate = self }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
        withCompletionHandler selesai: @escaping () -> Void
    ) {
        let tanda = TandaNotifikasi.dibuka(response)
        nonisolated(unsafe) let selesai = selesai
        Task { @MainActor in
            if case .ajakan(let id) = tanda { IntiJam.ruang.bukaAjakan(id) }
            selesai()
        }
    }
}
