import Foundation
import Testing

@testable import TeduhCore

struct PenghitungSesiTests {
    private let mulai = Date(timeIntervalSince1970: 1_800_000_000)
    private func detik(_ n: TimeInterval) -> Date { mulai.addingTimeInterval(n) }

    @Test func waktuSaatDijedaTidakDihitung() {
        var jam = PenghitungSesi(mulai: mulai)
        jam.jeda(pada: detik(10))
        #expect(jam.dijeda)
        #expect(jam.sisa(pada: detik(500)) == 50)
        jam.lanjut(pada: detik(500))
        #expect(jam.sisa(pada: detik(505)) == 45)
    }

    @Test func jedaDanLanjutBerulangTidakMengubahSisa() {
        var jam = PenghitungSesi(mulai: mulai)
        jam.lanjut(pada: detik(30))
        #expect(jam.sisa(pada: detik(30)) == 30)
        jam.jeda(pada: detik(30))
        jam.jeda(pada: detik(40))
        #expect(jam.sisa(pada: detik(40)) == 30)
    }

    @Test func sisaTidakKeluarBatas() {
        let jam = PenghitungSesi(mulai: mulai)
        #expect(jam.sisa(pada: detik(-20)) == 60)
        #expect(!jam.habis(pada: detik(59.9)))
        #expect(jam.habis(pada: detik(60)))
        #expect(jam.sisa(pada: detik(90)) == 0)
    }

    @Test func faseBergantiSetiapEmpatDetik() {
        let jam = PenghitungSesi(mulai: mulai)
        #expect(jam.fase(pada: mulai) == .tarik)
        #expect(jam.fase(pada: detik(4)) == .buang)
        #expect(jam.fase(pada: detik(8)) == .tarik)
    }

    @Test func tidakAdaFaseBaruSaatWaktuHabis() {
        let jam = PenghitungSesi(mulai: mulai)
        #expect(jam.fase(pada: detik(60)) == jam.fase(pada: detik(59.9)))
        #expect(jam.pengembangan(pada: detik(60)) == 1)
    }

    @Test func pengembanganMengikutiNapasDanDiamSaatDijeda() {
        var jam = PenghitungSesi(mulai: mulai)
        #expect(jam.pengembangan(pada: mulai) == 0)
        #expect(jam.pengembangan(pada: detik(2)) == 0.5)
        #expect(jam.pengembangan(pada: detik(4)) == 1)
        #expect(jam.pengembangan(pada: detik(6)) == 0.5)
        jam.jeda(pada: detik(6))
        #expect(jam.pengembangan(pada: detik(100)) == 0.5)
    }
}
