import Foundation
import Testing

@testable import TeduhCore

struct PenghitungSesiTests {
    private let mulai = Date(timeIntervalSince1970: 1_800_000_000)
    private func detik(_ n: TimeInterval) -> Date { mulai.addingTimeInterval(n) }

    @Test func waktuSaatDijedaTidakDihitung() {
        var jam = PenghitungSesi(durasi: 60, mulai: mulai)
        jam.jeda(pada: detik(10))
        #expect(jam.dijeda)
        #expect(jam.sisa(pada: detik(500)) == 50)
        jam.lanjut(pada: detik(500))
        #expect(jam.sisa(pada: detik(505)) == 45)
    }

    @Test func jedaDanLanjutBerulangTidakMengubahSisa() {
        var jam = PenghitungSesi(durasi: 60, mulai: mulai)
        jam.lanjut(pada: detik(30))
        #expect(jam.sisa(pada: detik(30)) == 30)
        jam.jeda(pada: detik(30))
        jam.jeda(pada: detik(40))
        #expect(jam.sisa(pada: detik(40)) == 30)
    }

    @Test func sisaTidakKeluarBatas() {
        let jam = PenghitungSesi(durasi: 60, mulai: mulai)
        #expect(jam.sisa(pada: detik(-20)) == 60)
        #expect(!jam.habis(pada: detik(59.9)))
        #expect(jam.habis(pada: detik(60)))
        #expect(jam.sisa(pada: detik(90)) == 0)
    }

    @Test func durasiDibulatkanKePutaranUtuh() {
        #expect(PenghitungSesi(durasi: 180, ritme: .lembut, mulai: mulai).durasi == 182)
        #expect(PenghitungSesi(durasi: 180, ritme: .pelan, mulai: mulai).durasi == 180)
        #expect(PenghitungSesi(durasi: 1, ritme: .lembut, mulai: mulai).durasi == 7)
        #expect(PenghitungSesi(durasi: 60, ritme: .sendiri, mulai: mulai).durasi == 60)
    }

    @Test func faseMengikutiRitme() {
        let jam = PenghitungSesi(durasi: 60, ritme: .lembut, mulai: mulai)
        #expect(jam.fase(pada: mulai) == .tarik)
        #expect(jam.fase(pada: detik(3)) == .buang)
        #expect(jam.fase(pada: detik(7)) == .tarik)
    }

    @Test(arguments: [RitmeNapas.lembut, .pelan], [60.0, 180, 300])
    func sesiBerakhirSetelahHembusan(ritme: RitmeNapas, durasi: TimeInterval) {
        let jam = PenghitungSesi(durasi: durasi, ritme: ritme, mulai: mulai)
        #expect(jam.fase(pada: detik(jam.durasi - 0.1)) == .buang)
        #expect(jam.fase(pada: detik(jam.durasi)) == .buang)
        #expect(jam.pengembangan(pada: detik(jam.durasi)) == 0)
    }

    @Test func ritmeBuatanMenentukanFaseDanTetapDalamBatas() {
        var buatan = RitmeBuatan()
        for _ in 0..<10 { buatan.ubahHembus(1) }
        #expect(buatan.hembus == RitmeBuatan.batasHembus.upperBound)
        buatan.ubahTarik(-1)
        buatan.ubahTarik(-1)
        #expect(buatan.tarik == RitmeBuatan.batasTarik.lowerBound)
        let jam = PenghitungSesi(durasi: 60, ritme: .sendiri, buatan: buatan, mulai: mulai)
        #expect(jam.berhitung && jam.durasi == 60)
        #expect(jam.fase(pada: detik(1)) == .tarik)
        #expect(jam.fase(pada: detik(2)) == .buang)
        #expect(jam.fase(pada: detik(10)) == .tarik)
    }

    @Test func ritmeBuatanTidakMengubahRitmeLain() {
        let jam = PenghitungSesi(durasi: 60, ritme: .lembut, buatan: RitmeBuatan(), mulai: mulai)
        #expect(jam.fase(pada: detik(3)) == .buang)
        #expect(!PenghitungSesi(durasi: 60, mulai: mulai).berhitung)
    }

    @Test func pengembanganMengikutiNapasDanDiamSaatDijeda() {
        var jam = PenghitungSesi(durasi: 60, ritme: .pelan, mulai: mulai)
        #expect(jam.pengembangan(pada: mulai) == 0)
        #expect(jam.pengembangan(pada: detik(2)) == 0.5)
        #expect(jam.pengembangan(pada: detik(4)) == 1)
        #expect(jam.pengembangan(pada: detik(7)) == 0.5)
        jam.jeda(pada: detik(7))
        #expect(jam.pengembangan(pada: detik(100)) == 0.5)
    }

    @Test func mengubahSisaTidakMenghapusWaktuYangSudahDijalani() {
        let mulai = Date(timeIntervalSince1970: 0)
        var sesi = PenghitungSesi(durasi: 900, mulai: mulai)
        let kini = mulai.addingTimeInterval(100)
        sesi.ubah(sisa: 300, pada: kini)
        #expect(sesi.terpakai(pada: kini) == 100)
        #expect(sesi.sisa(pada: kini) == 300)
        #expect(sesi.habis(pada: kini.addingTimeInterval(300)))
    }
}
