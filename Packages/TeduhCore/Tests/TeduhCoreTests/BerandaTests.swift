import Testing

@testable import TeduhCore

struct BerandaTests {
    @Test(arguments: [
        (3, WaktuAdegan.malam, Salam.larut), (4, .pagi, .pagi), (11, .siang, .siang), (15, .sore, .sore),
        (18, .malam, .malam), (21, .malam, .malam), (22, .malam, .larut),
    ])
    func adeganDanSalamMengikutiJam(jam: Int, adegan: WaktuAdegan, salam: Salam) {
        #expect(WaktuAdegan(jam: jam) == adegan)
        #expect(Salam(jam: jam) == salam)
    }

    @Test func temaMengalahkanJam() {
        var satu = PengaturanBeranda()
        #expect(satu.waktu(padaJam: 9) == .pagi)
        satu.tema = .malam
        #expect(satu.waktu(padaJam: 9) == .malam)
    }

    /// Relaksasi otot dan napas tidak punya tempat, jadi saran berikutnya yang dipakai.
    @Test func tempatMengikutiSaranSampaiDipilihSendiri() {
        var satu = PengaturanBeranda()
        #expect(satu.tempat(saran: []) == .pohon)
        #expect(satu.tempat(saran: [.relaksasiOtot, .suaraTenang]) == .teras)
        satu.tempat = .meja
        #expect(satu.tempat(saran: [.suaraTenang]) == .meja)
    }

    @Test func setiapTempatBisaKembaliDariTetangganya() {
        for satu in TempatBeranda.allCases {
            #expect(satu.tetangga.tetangga == satu)
            #expect(TempatBeranda(aktivitas: satu.aktivitas) == satu)
        }
    }
}
