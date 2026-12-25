import Foundation
import Testing

@testable import TeduhCore

struct RiwayatTests {
    private let kini = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func momenGandaDigabungMemakaiRevisiTerbaru() {
        var satu = Momen(waktu: kini)
        let lama = satu
        satu.sesi = Sesi(aktivitas: .aturNapas, status: .selesai)
        satu.revisi = 2
        #expect(Riwayat.gabung([lama], dengan: [satu, lama]) == [satu])
        #expect(Riwayat.gabung([satu], dengan: [lama]) == [satu])
    }

    @Test func riwayatDipangkasTigaPuluhHari() {
        let baru = Momen(waktu: kini.addingTimeInterval(-29 * 86400))
        let lama = Momen(waktu: kini.addingTimeInterval(-31 * 86400))
        #expect(Riwayat.pangkas([baru, lama], sekarang: kini) == [baru])
    }

    @Test func hanyaLatihanYangDihitungBaruBerlatih() {
        let sesi = Momen(waktu: kini, sesi: Sesi(aktivitas: .suaraTenang, status: .selesai, durasi: 3300))
        let tanda = Momen(waktu: kini.addingTimeInterval(4000))
        #expect(Riwayat.latihanTerakhir([tanda, sesi]) == kini.addingTimeInterval(3300))
        #expect(Riwayat.latihanTerakhir([tanda]) == nil)
    }

    @Test func pesanKosongDitolak() {
        #expect(PesanDiri(teks: " \n ", dibuat: .now) == nil)
    }
}
