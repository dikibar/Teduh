import Foundation
import Testing

@testable import TeduhCore

struct RingkasanMingguTests {
    private let jakarta = TimeZone(identifier: "Asia/Jakarta")!
    private var kalender: Calendar {
        var k = Calendar.teduh
        k.timeZone = jakarta
        return k
    }

    /// Senin 21 Desember 2026 adalah awal minggu.
    private func waktu(_ hari: Int, _ jam: Int = 12, zona: TimeZone? = nil) -> Date {
        var k = kalender
        k.timeZone = zona ?? jakarta
        return k.date(from: DateComponents(year: 2026, month: 12, day: hari, hour: jam))!
    }

    private func momen(_ hari: Int, _ aktivitas: Aktivitas? = nil, _ respons: Respons? = nil) -> Momen {
        Momen(
            waktu: waktu(hari), zonaWaktu: jakarta,
            sesi: aktivitas.map { Sesi(aktivitas: $0, status: .selesai, durasi: 60, respons: respons) })
    }

    private func ringkasan(_ momen: [Momen], asal: AsalMomen = .manual) -> RingkasanMinggu {
        RingkasanMinggu(
            momen: momen, mingguDari: waktu(25), sekarang: waktu(25), asal: asal, kalender: kalender)
    }

    @Test func mingguDimulaiSeninDanMenandaiHariYangBelumTiba() {
        let hasil = ringkasan([])
        #expect(hasil.hari.count == 7)
        #expect(hasil.hari.first?.tanggal == waktu(21, 0))
        #expect(hasil.hari.map(\.belumTiba) == [false, false, false, false, false, true, true])
    }

    @Test func menghitungPerHariDanMengabaikanMingguLain() {
        let hasil = ringkasan([
            momen(20), momen(21, .aturNapas), momen(21), momen(27, .amatiSekitar), momen(28),
        ])
        #expect(hasil.hari.map(\.jumlah) == [2, 0, 0, 0, 0, 0, 1])
        #expect(hasil.hari[0].aturNapas == 1)
        #expect(hasil.hari[0].ditandaiSaja == 1)
        #expect(hasil.jumlahSesi == 2)
        #expect(hasil.totalDurasi == 120)
    }

    @Test func tanggapanKosongDanDilewatiTidakMasukPenyebut() {
        let hasil = ringkasan([
            momen(21, .amatiSekitar, .membantu), momen(22, .amatiSekitar, .membantu),
            momen(23, .amatiSekitar, .kurangCocok), momen(24, .amatiSekitar, .dilewati),
            momen(25, .amatiSekitar),
        ])
        let sekitar = hasil.aktivitas.first { $0.aktivitas == .amatiSekitar }
        #expect(sekitar?.sesi == 5)
        #expect(sekitar?.membantu == 2)
        #expect(sekitar?.tanggapan == 3)
        #expect(sekitar?.dilewati == 1)
    }

    @Test func simulasiTidakDicampurDenganDataNyata() {
        let simulasi = Momen(waktu: waktu(22), zonaWaktu: jakarta, asal: .simulasi)
        #expect(ringkasan([simulasi, momen(22)]).hari[1].jumlah == 1)
        #expect(ringkasan([simulasi]).hari[1].jumlah == 0)
        #expect(
            ringkasan([simulasi, momen(23)], asal: .simulasi).hari.map(\.jumlah) == [0, 1, 0, 0, 0, 0, 0])
    }

    @Test func hariMengikutiZonaSaatKejadian() {
        // Rabu pukul 23 di Honolulu sudah Kamis di Jakarta.
        let honolulu = TimeZone(identifier: "Pacific/Honolulu")!
        let hasil = ringkasan([Momen(waktu: waktu(23, 23, zona: honolulu), zonaWaktu: honolulu)])
        #expect(hasil.hari.map(\.jumlah) == [0, 0, 1, 0, 0, 0, 0])
    }

    @Test func pemilihMingguMencakupTigaPuluhHari() {
        #expect(kalender.mingguRiwayat(sekarang: waktu(21)) == 5)
        #expect(kalender.mingguRiwayat(sekarang: waktu(25)) == 4)
    }
}
