import Foundation
import WatchConnectivity

/// Jembatan tipis ke WatchConnectivity. Aplikasi tetap berfungsi penuh bila perangkat lain tidak ada.
@MainActor
final class Penghubung: NSObject {
    private static let kunci = "isi"
    /// Keadaan terakhir dari perangkat lain.
    var saatKonteks: (Data) -> Void = { _ in }
    /// Satu catatan dari perangkat lain.
    var saatCatatan: (Data) -> Void = { _ in }
    /// Catatan sudah diterima sistem di perangkat lain.
    var saatTerkirim: (String) -> Void = { _ in }
    var saatAktif: () -> Void = {}
    /// Berubah saat perangkat lain mulai atau berhenti terjangkau.
    var saatTerjangkau: (Bool) -> Void = { _ in }

    private var sesi: WCSession? { WCSession.isSupported() ? .default : nil }

    func mulai() {
        sesi?.delegate = self
        sesi?.activate()
    }

    func kirimKonteks(_ data: Data) {
        guard let sesi, sesi.activationState == .activated else { return }
        try? sesi.updateApplicationContext([Self.kunci: data])
    }

    /// Antrean sistem tetap berjalan walau perangkat lain sedang tidak terjangkau.
    func kirimCatatan(_ data: Data, id: String) {
        guard let sesi, sesi.activationState == .activated else { return }
        let mengantre = sesi.outstandingUserInfoTransfers.contains { $0.userInfo["id"] as? String == id }
        if !mengantre { sesi.transferUserInfo([Self.kunci: data, "id": id]) }
    }
}

extension Penghubung: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        let konteks = session.receivedApplicationContext["isi"] as? Data
        let terjangkau = session.isReachable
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
        guard let data = konteks["isi"] as? Data else { return }
        Task { @MainActor in saatKonteks(data) }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard let data = userInfo["isi"] as? Data else { return }
        Task { @MainActor in saatCatatan(data) }
    }

    nonisolated func session(
        _ session: WCSession, didFinish transfer: WCSessionUserInfoTransfer, error: Error?
    ) {
        guard error == nil, let id = transfer.userInfo["id"] as? String else { return }
        Task { @MainActor in saatTerkirim(id) }
    }

    #if os(iOS)
        nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
        nonisolated func sessionDidDeactivate(_ session: WCSession) { session.activate() }
    #endif
}
