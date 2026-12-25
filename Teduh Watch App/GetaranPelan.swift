import WatchKit

/// Getaran berjarak tetap dan pelan; tidak perlu diikuti dengan napas.
@MainActor
enum GetaranPelan {
    /// - Returns: `true` bila waktunya habis, `false` bila layarnya ditutup lebih dulu.
    static func jalankan(sampai habis: () -> Bool) async -> Bool {
        while !Task.isCancelled, !habis() {
            WKInterfaceDevice.current().play(.click)
            // Pembatalan sudah diperiksa di syarat pengulangan.
            try? await Task.sleep(for: .seconds(1.6))
        }
        return !Task.isCancelled
    }
}
