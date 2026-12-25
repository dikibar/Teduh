import Foundation
import TeduhAplikasi
import WatchConnectivity

/// Jembatan tipis ke WatchConnectivity.
@MainActor
final class PenghubungWatch: NSObject, PenghubungPerangkat {
    private enum Kunci {
        nonisolated static let isi = "isi"
        nonisolated static let tanda = "id"
        nonisolated static let akuan = "akuan"
    }

    var saatKonteks: (Data) -> Void = { _ in }
    var saatCatatan: (Data, String) -> Void = { _, _ in }
    var saatDiakui: (String) -> Void = { _ in }
    var saatAktif: () -> Void = {}
    var saatTerjangkau: (Bool) -> Void = { _ in }
    var saatTerpasang: (Bool) -> Void = { _ in }

    private var sesi: WCSession? { WCSession.isSupported() ? .default : nil }
    private var sesiAktif: WCSession? { sesi.flatMap { $0.activationState == .activated ? $0 : nil } }

    func mulai() {
        sesi?.delegate = self
        sesi?.activate()
    }

    func kirimKonteks(_ data: Data) {
        // Gagal bila Watch belum dipasangkan. Keadaan terakhir dikirim lagi saat koneksi aktif.
        try? sesiAktif?.updateApplicationContext([Kunci.isi: data])
    }

    func kirimCatatan(_ data: Data, tanda: String) {
        antrekan([Kunci.isi: data, Kunci.tanda: tanda], kunci: Kunci.tanda, tanda: tanda)
    }

    func akui(_ tanda: String) {
        antrekan([Kunci.akuan: tanda], kunci: Kunci.akuan, tanda: tanda)
    }

    /// Antrean sistem tetap berjalan walau perangkat lain sedang tidak terjangkau.
    private func antrekan(_ isi: [String: Any], kunci: String, tanda: String) {
        guard let sesiAktif else { return }
        let mengantre = sesiAktif.outstandingUserInfoTransfers.contains {
            $0.userInfo[kunci] as? String == tanda
        }
        if !mengantre { sesiAktif.transferUserInfo(isi) }
    }
}

extension PenghubungWatch: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        let konteks = session.receivedApplicationContext[Kunci.isi] as? Data
        let terjangkau = session.isReachable
        #if os(iOS)
            sessionWatchStateDidChange(session)
        #endif
        Task { @MainActor in
            if let konteks { saatKonteks(konteks) }
            if activationState == .activated {
                saatAktif()
                saatTerjangkau(terjangkau)
            }
        }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let terjangkau = session.isReachable
        Task { @MainActor in saatTerjangkau(terjangkau) }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext konteks: [String: Any]) {
        guard let data = konteks[Kunci.isi] as? Data else { return }
        Task { @MainActor in saatKonteks(data) }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        if let tanda = userInfo[Kunci.akuan] as? String {
            Task { @MainActor in saatDiakui(tanda) }
        } else if let data = userInfo[Kunci.isi] as? Data, let tanda = userInfo[Kunci.tanda] as? String {
            Task { @MainActor in saatCatatan(data, tanda) }
        }
    }

    #if os(iOS)
        nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
            let terpasang = session.isPaired && session.isWatchAppInstalled
            Task { @MainActor in saatTerpasang(terpasang) }
        }

        nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
        nonisolated func sessionDidDeactivate(_ session: WCSession) { session.activate() }
    #endif
}
