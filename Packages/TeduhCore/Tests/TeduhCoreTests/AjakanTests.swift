import Foundation
import Testing

@testable import TeduhCore

struct AjakanTests {
    private var kalender: Calendar {
        var k = Calendar.teduh
        k.timeZone = TimeZone(identifier: "Asia/Jakarta")!
        return k
    }

    private func waktu(_ hari: Int, _ jam: Int = 14, _ menit: Int = 8) -> Date {
        kalender.date(from: DateComponents(year: 2026, month: 12, day: hari, hour: jam, minute: menit))!
    }

    private func penimbang(
        kesediaan: KesediaanAjakan = .boleh, ajakan: [Ajakan] = [],
        pola: PolaPribadi? = PolaPribadi(bawah: 68, atas: 80)
    ) -> PenimbangAjakan {
        var pengaturan = PengaturanAjakan()
        pengaturan.notifikasi = true
        pengaturan.detak = true
        return PenimbangAjakan(
            pengaturan: pengaturan, kesediaan: kesediaan, waktuTenang: .malam, pola: pola, ajakan: ajakan,
            latihanTerakhir: nil, kalender: kalender)
    }

    private func sampel(_ bpm: Double = 92, _ gerak: KonteksGerak = .diam, umur: TimeInterval = 120)
        -> SampelDetak
    {
        SampelDetak(waktu: waktu(24).addingTimeInterval(-umur), bpm: bpm, gerak: gerak)
    }

    private func ajakan(_ hari: Int, _ jam: Int = 10, _ ketepatan: KetepatanWaktu? = nil) -> Ajakan {
        Ajakan(
            waktu: waktu(hari, jam), waktuUkur: waktu(hari, jam), bpm: 92, pola: nil,
            aktivitas: .amatiSekitar,
            ketepatan: ketepatan)
    }

    @Test func contohFigmaMengajak() {
        #expect(
            penimbang().timbang(sampel(), pada: waktu(24))
                == .ajak(bpm: 92, waktuUkur: waktu(24, 14, 6), pola: PolaPribadi(bawah: 68, atas: 80)))
    }

    @Test func semuaMatiSampaiDinyalakan() {
        var mati = penimbang()
        mati.pengaturan = PengaturanAjakan()
        #expect(mati.timbang(sampel(), pada: waktu(24)) == .lewati(.mati))
        #expect(penimbang(kesediaan: .jangan).timbang(sampel(), pada: waktu(24)) == .lewati(.mati))
    }

    @Test func dataRaguTidakMenjadiAlasan() {
        let p = penimbang()
        #expect(p.timbang(sampel(umur: 16 * 60), pada: waktu(24)) == .lewati(.datanyaTerlambat))
        #expect(p.timbang(sampel(92, .bergerak), pada: waktu(24)) == .lewati(.sedangBergerak))
        #expect(p.timbang(sampel(92, .tidakDiketahui), pada: waktu(24)) == .lewati(.gerakTidakJelas))
        #expect(p.timbang(sampel(82), pada: waktu(24)) == .lewati(.sepertiBiasa))
        #expect(penimbang(pola: nil).timbang(sampel(), pada: waktu(24)) == .lewati(.polaBelumCukup))
    }

    @Test func palingBanyakSekaliSehariDanAdaHariKosong() {
        #expect(penimbang(ajakan: [ajakan(24)]).timbang(sampel(), pada: waktu(24)) == .lewati(.sudahAda))
        let empat = [ajakan(18), ajakan(20), ajakan(22), ajakan(23)]
        #expect(penimbang(ajakan: empat).timbang(sampel(), pada: waktu(24)) == .lewati(.hariTanpaAjakan))
        #expect(
            penimbang(kesediaan: .jarang, ajakan: [ajakan(22)]).timbang(sampel(), pada: waktu(24))
                == .lewati(.hariTanpaAjakan))
    }

    @Test func kurangPasMenambahJarakDanMenghindariJamItu() {
        #expect(
            penimbang(ajakan: [ajakan(23, 9, .kurangPas)]).timbang(sampel(), pada: waktu(24))
                == .lewati(.hariTanpaAjakan))
        #expect(
            penimbang(ajakan: [ajakan(20, 14, .kurangPas)]).timbang(sampel(), pada: waktu(24))
                == .lewati(.jamKurangPas))
    }

    @Test func waktuTenangDanJedaDihormati() {
        var p = penimbang()
        #expect(p.timbang(sampel(), pada: waktu(24, 22)) == .lewati(.waktuTenang))
        p.pengaturan.jeda(.tigaHari, dari: waktu(22), kalender: kalender)
        #expect(p.timbang(sampel(), pada: waktu(24)) == .lewati(.dijeda))
        #expect(!p.pengaturan.dijeda(pada: waktu(25, 0, 0)))
        p.pengaturan.jeda(.sampaiDinyalakan, dari: waktu(1), kalender: kalender)
        #expect(p.pengaturan.dijeda(pada: waktu(24)))
    }

    @Test func polaHanyaDariSampelDiamYangCukup() {
        let diam = (0..<70).map {
            SampelDetak(waktu: waktu(1 + $0 / 10, 9, $0 % 10), bpm: Double(65 + $0 % 10 * 2), gerak: .diam)
        }
        let lari = (0..<70).map { SampelDetak(waktu: waktu(1 + $0 / 10, 17), bpm: 150, gerak: .bergerak) }
        #expect(PolaPribadi(sampel: diam + lari, kalender: kalender) == PolaPribadi(bawah: 67, atas: 81))
        #expect(PolaPribadi(sampel: Array(diam.prefix(60)), kalender: kalender) == nil)
        #expect(PolaPribadi(sampel: lari, kalender: kalender) == nil)
    }

    @Test func kirimanDariJamUtuh() throws {
        let semua: [KirimanKePonsel] = [
            .momen(Momen(waktu: waktu(24))), .ajakan(id: UUID(), ketepatan: .pas),
            .jeda(.tigaHari, sejak: waktu(24)),
        ]
        #expect(try semua.map { try KirimanKePonsel(data: $0.data()) } == semua)
    }

    @Test func menghapusRiwayatTidakMembukaAjakanKedua() {
        var p = penimbang()
        p.pengaturan.ajakanTerakhir = waktu(24, 10)
        #expect(p.timbang(sampel(), pada: waktu(24)) == .lewati(.sudahAda))
        p.pengaturan.ajakanTerakhir = waktu(20)
        p.pengaturan.latihanTerakhir = waktu(24, 13, 30)
        #expect(p.timbang(sampel(), pada: waktu(24)) == .lewati(.baruBerlatih))
    }

    @Test func jamKurangPasMelewatiTengahMalam() {
        var p = penimbang(ajakan: [ajakan(20, 23, .kurangPas)])
        p.waktuTenang = nil
        #expect(p.timbang(sampel(), pada: waktu(24, 0)) == .lewati(.jamKurangPas))
    }

    @Test func jedaTerbaruYangMenangWalauKabarnyaTerlambat() {
        var satu = PengaturanAjakan()
        satu.jeda(.sampaiDinyalakan, dari: waktu(24, 10), kalender: kalender)
        satu.jeda(.sampaiBesok, dari: waktu(24, 9), kalender: kalender)
        #expect(satu.jeda == .tanpaBatas)
        satu.akhiriJeda(pada: waktu(24, 11))
        satu.jeda(.satuMinggu, dari: waktu(24, 10, 30), kalender: kalender)
        #expect(satu.jeda == nil)
    }

    @Test func pengaturanLamaTetapTerbaca() throws {
        let lama = Data(#"{"notifikasi":true,"detak":true}"#.utf8)
        let satu = try JSONDecoder().decode(PengaturanAjakan.self, from: lama)
        #expect(satu.notifikasi && satu.jedaDiubah == nil && satu.ajakanTerakhir == nil)
    }
}
