import WatchKit

/// Menjaga latihan tetap berjalan saat pergelangan turun (R2). Bila sistem menolak, latihan tetap jalan selama layar menyala.
@MainActor
final class SesiPanjang: NSObject, WKExtendedRuntimeSessionDelegate {
    private var sesi: WKExtendedRuntimeSession?

    func mulai() {
        guard sesi == nil else { return }
        let baru = WKExtendedRuntimeSession()
        baru.delegate = self
        baru.start()
        sesi = baru
    }

    func berhenti() {
        if sesi?.state == .running { sesi?.invalidate() }
        sesi = nil
    }

    nonisolated func extendedRuntimeSessionDidStart(_ session: WKExtendedRuntimeSession) {}
    nonisolated func extendedRuntimeSessionWillExpire(_ session: WKExtendedRuntimeSession) {}
    nonisolated func extendedRuntimeSession(
        _ session: WKExtendedRuntimeSession,
        didInvalidateWith reason: WKExtendedRuntimeSessionInvalidationReason, error: Error?
    ) {}
}
