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
            momen(20, .aturNapas), momen(21, .aturNapas), momen(21), momen(27, .amatiSekitar),
            momen(28, .jurnal),
        ])
        #expect(hasil.hari.map(\.total) == [60, 0, 0, 0, 0, 0, 60])
        #expect(hasil.latihanSelesai == 2)
        #expect(hasil.totalDurasi == 120)
    }

    @Test func tanggapanDilewatiTidakDianggapJawaban() {
        let hasil = ringkasan([
            momen(21, .amatiSekitar, .membantu), momen(21, .aturNapas, .biasa),
            momen(21, .jurnal, .kurangCocok),
            momen(21, .suaraTenang, .dilewati), momen(21, .suaraTenang),
        ])
        #expect(hasil.hari[0].durasi == [.membantu: 60, .biasa: 60, .kurang: 60, .belumDinilai: 120])
    }

    @Test func sesiTerputusTidakDihitungSelesai() {
        let terputus = Momen(
            waktu: waktu(22), zonaWaktu: jakarta,
            sesi: Sesi(aktivitas: .aturNapas, status: .terputus, durasi: 20))
        #expect(ringkasan([terputus]).latihanSelesai == 0)
        #expect(ringkasan([terputus]).totalDurasi == 20)
    }

    @Test func simulasiTidakDicampurDenganDataNyata() {
        let simulasi = Momen(
            waktu: waktu(22), zonaWaktu: jakarta, asal: .simulasi,
            sesi: Sesi(aktivitas: .aturNapas, durasi: 60))
        #expect(ringkasan([simulasi, momen(22, .jurnal)]).totalDurasi == 60)
        #expect(ringkasan([simulasi]).totalDurasi == 0)
        #expect(ringkasan([simulasi, momen(23, .jurnal)], asal: .simulasi).totalDurasi == 60)
    }

    @Test func palingMembantuButuhTigaTanggapan() {
        let dua = [
            momen(21, .jurnal, .membantu), momen(22, .jurnal, .membantu), momen(23, .jurnal, .dilewati),
        ]
        #expect(Riwayat.palingMembantu(dua) == nil)
        let tiga = dua + [momen(24, .jurnal, .membantu)]
        #expect(Riwayat.palingMembantu(tiga)?.kali == 3)
        #expect(Riwayat.palingMembantu(tiga, selain: [.jurnal]) == nil)
    }

    @Test func hariMengikutiZonaSaatKejadian() {
        // Rabu pukul 23 di Honolulu sudah Kamis di Jakarta.
        let honolulu = TimeZone(identifier: "Pacific/Honolulu")!
        let hasil = ringkasan([
            Momen(
                waktu: waktu(23, 23, zona: honolulu), zonaWaktu: honolulu,
                sesi: Sesi(aktivitas: .aturNapas, durasi: 60))
        ])
        #expect(hasil.hari.map(\.total) == [0, 0, 60, 0, 0, 0, 0])
    }

    @Test func pemilihMingguMencakupTigaPuluhHari() {
        #expect(kalender.mingguRiwayat(sekarang: waktu(21)) == 5)
        #expect(kalender.mingguRiwayat(sekarang: waktu(25)) == 4)
    }
}
