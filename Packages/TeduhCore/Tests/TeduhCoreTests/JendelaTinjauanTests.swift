import Foundation
import Testing

@testable import TeduhCore

@Suite struct JendelaTinjauanTests {
    let penanda = Date(timeIntervalSince1970: 1_798_000_000)

    @Test func lengkapBilaMomenSudahLama() throws {
        let rentang = try #require(
            JendelaTinjauan.rentang(untuk: penanda, sekarang: penanda.addingTimeInterval(3600)))
        #expect(rentang.start == penanda.addingTimeInterval(-600))
        #expect(rentang.end == penanda.addingTimeInterval(600))
    }

    @Test func berhentiDiWaktuSekarang() throws {
        let sekarang = penanda.addingTimeInterval(120)
        let rentang = try #require(JendelaTinjauan.rentang(untuk: penanda, sekarang: sekarang))
        #expect(rentang.end == sekarang)
    }

    @Test func kosongBilaPenandaDiMasaDepan() {
        let sekarang = penanda.addingTimeInterval(-3600)
        #expect(JendelaTinjauan.rentang(untuk: penanda, sekarang: sekarang) == nil)
    }
}
