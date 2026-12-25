import Foundation

/// Menunggu sesi berakhir, sama di iPhone dan Watch.
@MainActor
enum WaktuSesi {
    /// Memendekkan sesi untuk uji dengan `-durasiSesi 5`.
    static func durasi(_ bawaan: TimeInterval) -> TimeInterval {
        #if DEBUG
            let uji = UserDefaults.standard.double(forKey: "durasiSesi")
            if uji > 0 { return uji }
        #endif
        return bawaan
    }

    /// Menghitung ulang setiap bangun, karena sistem bisa membangunkan lebih awal atau lebih lambat.
    /// - Returns: `false` bila dibatalkan sebelum habis.
    static func sampaiHabis(_ sisa: () -> TimeInterval) async -> Bool {
        while sisa() > 0 {
            do {
                // Tanpa toleransi kecil, sistem boleh menunda beberapa detik.
                try await Task.sleep(for: .seconds(sisa()), tolerance: .milliseconds(100))
            } catch {
                return false
            }
        }
        return true
    }
}
