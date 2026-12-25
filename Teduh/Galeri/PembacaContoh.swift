#if DEBUG
    import Foundation
    import TeduhAplikasi
    import TeduhCore

    /// Detak contoh untuk galeri. Tidak pernah menyentuh Apple Health.
    final class PembacaContoh: PembacaDetak {
        let tersedia = true

        func mintaIzin() async throws {}
        func terbaru() async throws -> SampelDetak? { nil }
        func pantau(_ saatAdaSampel: @escaping @MainActor () async -> Void) {}
        func berhentiMemantau() {}

        /// Tujuh hari terakhir mengikuti rancangan Figma, sebelumnya cukup untuk membentuk pola 68 sampai 80.
        func sampel(dalam rentang: DateInterval) async throws -> [SampelDetak] {
            let hariIni = Calendar.teduh.startOfDay(for: .now)
            let sepekan = Contoh.rentang.flatMap { hari in
                [hari.bawah, hari.atas].map { ($0, hari.tanggal + 12 * 3600) }
            }
            let sebelumnya = (8...20).flatMap { hari in
                (0..<9).map { ke in
                    (68 + Double(ke) * 1.5, Calendar.teduh.hari(-hari, dari: hariIni) + Double(ke) * 600)
                }
            }
            return (sebelumnya + sepekan).map { SampelDetak(waktu: $0.1, bpm: $0.0, gerak: .diam) }
                .filter { rentang.contains($0.waktu) }
        }
    }

    /// Notifikasi tidak dikirim dari galeri.
    final class PenyampaiContoh: PenyampaiAjakan {
        func mintaIzin() async -> Bool { true }
        func ditolak() async -> Bool { false }
        func sampaikan(_ id: Ajakan.ID) async throws {}
        func jadwalkan(_ semua: [Pengingat]) {}
    }
#endif
