import Foundation
import Testing

@testable import TeduhCore

struct AturanTests {
    private let kini = Date(timeIntervalSince1970: 1_800_000_000)

    private func membantu(_ aktivitas: Aktivitas, _ kali: Int) -> [Momen] {
        (0..<kali).map { _ in
            Momen(waktu: kini, sesi: Sesi(aktivitas: aktivitas, status: .selesai, respons: .membantu))
        }
    }

    @Test func latihanDihitungMulaiLimaDetik() {
        #expect(!Sesi.layakDicatat(4.9) && Sesi.layakDicatat(5))
    }

    /// Di New York, 8 Maret 2026 hanya 23 jam.
    @Test func hariTidakSelaluDuaPuluhEmpatJam() throws {
        var kalender = Calendar.teduh
        kalender.timeZone = try #require(TimeZone(identifier: "America/New_York"))
        let awal = try #require(kalender.date(from: DateComponents(year: 2026, month: 3, day: 8)))
        #expect(kalender.hari(1, dari: awal).timeIntervalSince(awal) == 23 * 3600)
        let hari = kalender.tujuhHari(sampai: kalender.hari(2, dari: awal))
        #expect(hari.count == 7 && hari.allSatisfy { $0 == kalender.startOfDay(for: $0) })
    }

    @Test func belumTahuBerdiriSendiri() {
        var jawaban = Jawaban()
        jawaban.pilih(.kerjaan)
        jawaban.pilih(.belumTahu)
        #expect(jawaban.situasi == [.belumTahu])
        jawaban.pilih(.berita)
        #expect(jawaban.situasi == [.berita])
        jawaban.pilih(.berita)
        #expect(jawaban.situasi.isEmpty)
    }

    @Test func isianOrangDirapikan() throws {
        var rani = try #require(OrangTepercaya(nama: "Rani", nomor: "+62 555 0101"))
        rani.hubungan = "  "
        rani.pesan = " Halo \n"
        #expect(rani.dirapikan?.hubungan == "" && rani.dirapikan?.pesan == "Halo")
        #expect(rani.dirapikan?.id == rani.id)
        rani.nama = " "
        #expect(rani.dirapikan == nil)
    }

    @Test func tawaranKembaliSetelahTigaTanggapanBaru() {
        #expect(Tawaran(momen: membantu(.jurnal, 3), lebihSering: [], ditolak: [:])?.kali == 3)
        #expect(Tawaran(momen: membantu(.jurnal, 3), lebihSering: [.jurnal], ditolak: [:]) == nil)
        #expect(Tawaran(momen: membantu(.jurnal, 5), lebihSering: [], ditolak: [.jurnal: 3]) == nil)
        #expect(Tawaran(momen: membantu(.jurnal, 6), lebihSering: [], ditolak: [.jurnal: 3])?.kali == 6)
    }

    @Test func saatTenangMendahulukanYangBelumDicoba() {
        let saran: [Aktivitas] = [.amatiSekitar, .getaranTenang, .jurnal, .suaraTenang]
        #expect(Penyaran.saatTenang(dari: saran, momen: []) == .jurnal)
        #expect(Penyaran.saatTenang(dari: saran, momen: membantu(.jurnal, 1)) == .suaraTenang)
        #expect(Penyaran.saatTenang(dari: [.amatiSekitar, .getaranTenang], momen: []) == nil)
    }

    @Test func rentangHariHanyaDariSampelDiam() {
        let sampel = [(60, KonteksGerak.diam), (72, .diam), (130, .bergerak), (50, .tidakDiketahui)]
            .map { SampelDetak(waktu: kini, bpm: Double($0.0), gerak: $0.1) }
        let hari = RentangHari.dari(sampel)
        #expect(hari.map(\.bawah) == [60] && hari.map(\.atas) == [72])
        #expect(RentangHari.dari([SampelDetak(waktu: kini, bpm: 90)]).isEmpty)
    }
}
