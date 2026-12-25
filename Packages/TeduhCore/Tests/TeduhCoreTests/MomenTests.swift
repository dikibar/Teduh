import Foundation
import Testing

@testable import TeduhCore

@Suite struct MomenTests {
    @Test func momenBertahanSetelahDisandikan() throws {
        let asli = Momen(
            waktu: Date(timeIntervalSince1970: 1_798_000_000),
            zonaWaktu: try #require(TimeZone(identifier: "Asia/Makassar")),
            asal: .simulasi,
            sesi: Sesi(aktivitas: .amatiSekitar, status: .terputus, durasi: 12, respons: .dilewati),
            revisi: 3
        )
        let hasil = try JSONDecoder().decode(Momen.self, from: JSONEncoder().encode(asli))
        #expect(hasil == asli)
    }

    @Test func penandaSajaTidakPunyaSesi() {
        let momen = Momen(waktu: .now)
        #expect(momen.sesi == nil)
        #expect(momen.asal == .manual)
    }

    @Test func tanpaTanggapanBerbedaDariDilewati() {
        #expect(Sesi(aktivitas: .aturNapas).respons != .dilewati)
    }

    /// Nilai ini tersimpan di perangkat dan dikirim antarperangkat. Mengubahnya merusak data lama.
    @Test func nilaiTersimpanTidakBerubah() {
        #expect(
            Aktivitas.allCases.map(\.rawValue) == [
                "amatiSekitar", "aturNapas", "getaranTenang", "relaksasiOtot", "suaraTenang", "pesanDiri",
                "orangTepercaya", "jurnal",
            ])
    }
}
