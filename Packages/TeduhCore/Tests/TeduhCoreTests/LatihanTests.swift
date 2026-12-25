import Foundation
import Testing

@testable import TeduhCore

struct SesiSekitarTests {
    @Test func berjalanDariLimaSampaiSatu() {
        var sesi = SesiSekitar()
        var urutan: [Int] = []
        while !sesi.selesai {
            urutan.append(sesi.indra.jumlah)
            sesi.lanjut()
        }
        #expect(urutan == [5, 4, 3, 2, 1])
        #expect(sesi.dijalani == 5)
    }

    @Test func temuanBisaDibatalkanDanKembaliKosongDiLangkahBaru() {
        var sesi = SesiSekitar()
        sesi.ketuk(3)
        #expect(sesi.temuan == 3)
        sesi.ketuk(3)
        #expect(sesi.temuan == 2)
        sesi.ketuk(9)
        #expect(sesi.temuan == 2)
        sesi.lanjut()
        #expect(sesi.temuan == 0)
    }

    @Test func melewatiTidakDihitungDijalani() {
        var sesi = SesiSekitar()
        sesi.lewati()
        sesi.lanjut()
        #expect(sesi.dijalani == 1)
        #expect(sesi.indra == .dengar)
    }
}

struct SesiOtotTests {
    private let mulai = Date(timeIntervalSince1970: 1_800_000_000)
    private func detik(_ n: TimeInterval) -> Date { mulai.addingTimeInterval(n) }

    @Test func enamMenitLimaBagian() {
        let sesi = SesiOtot(mulai: mulai)
        #expect(SesiOtot.durasi == 360)
        #expect(sesi.titik(pada: mulai) == .init(bagian: .tangan, fase: .tegang, sisa: 6))
        #expect(sesi.titik(pada: detik(6))?.fase == .lemas)
        #expect(sesi.titik(pada: detik(36))?.fase == .tegang)
        #expect(sesi.titik(pada: detik(72))?.bagian == .bahu)
        #expect(sesi.titik(pada: detik(359))?.bagian == .kaki)
        #expect(sesi.titik(pada: detik(360)) == nil)
    }

    @Test func melewatiBagianTidakMenambahWaktuLatihan() {
        var sesi = SesiOtot(mulai: mulai)
        sesi.lewatiBagian(pada: detik(10))
        #expect(sesi.titik(pada: detik(10)) == .init(bagian: .bahu, fase: .tegang, sisa: 6))
        #expect(sesi.terpakai(pada: detik(10)) == 10)
        for _ in 0..<4 { sesi.lewatiBagian(pada: detik(10)) }
        #expect(sesi.titik(pada: detik(10)) == nil)
        #expect(sesi.sisa(pada: detik(10)) == 0)
        #expect(sesi.terpakai(pada: detik(900)) == 10)
    }

    @Test func dijedaTidakBerpindahFase() {
        var sesi = SesiOtot(mulai: mulai)
        sesi.jeda(pada: detik(2))
        #expect(sesi.titik(pada: detik(500))?.sisa == 4)
    }
}
