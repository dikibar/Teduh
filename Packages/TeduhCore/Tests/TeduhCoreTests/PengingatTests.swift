import Foundation
import Testing

@testable import TeduhCore

struct PengingatTests {
    private let kalender = Calendar.teduh
    /// Kamis, 22 Oktober 2026, pukul 08.00.
    private var kini: Date { waktu(8) }

    private func waktu(_ jam: Int, _ menit: Int = 0, hari: Int = 0) -> Date {
        let dasar = kalender.date(from: DateComponents(year: 2026, month: 10, day: 22)) ?? .now
        return kalender.date(
            bySettingHour: jam, minute: menit, second: 0, of: kalender.hari(hari, dari: dasar)) ?? dasar
    }

    private func pengaturan(jam: JamPilihan? = JamPilihan(menyala: true)) -> PengaturanAjakan {
        var hasil = PengaturanAjakan()
        hasil.notifikasi = true
        hasil.jamPilihan = jam
        return hasil
    }

    private func rencana(
        _ pengaturan: PengaturanAjakan, tenang: WaktuTenang? = nil, bekal: [Bekal] = []
    ) -> [Pengingat] {
        Pengingat.rencana(
            pengaturan: pengaturan, waktuTenang: tenang, bekal: bekal, dari: kini, kalender: kalender)
    }

    @Test func hanyaHariYangDipilih() {
        let hasil = rencana(pengaturan())
        #expect(
            hasil.prefix(3).map(\.waktu) == [waktu(15, 30), waktu(15, 30, hari: 1), waktu(15, 30, hari: 4)])
        #expect(hasil.count == 22)
        #expect(rencana(pengaturan(jam: JamPilihan(menyala: false))).isEmpty)
    }

    @Test func bekalMenggantikanJamPilihanDiHariYangSama() {
        let satu = Bekal(kalau: .presentasi, aku: .minumAir, pengingat: .init(acara: waktu(10, hari: 1)))
        let hasil = rencana(pengaturan(), bekal: [satu])
        #expect(hasil[1] == Pengingat(waktu: waktu(9, 45, hari: 1), asal: .bekal(satu.id)))
        #expect(Set(hasil.map { kalender.startOfDay(for: $0.waktu) }).count == hasil.count)
        var tanpaBekal = pengaturan()
        tanpaBekal.ingatkanBekal = false
        #expect(rencana(tanpaBekal, bekal: [satu])[1].asal == .jamPilihan)
    }

    @Test func waktuTenangJedaDanJatahHariIniDihormati() {
        #expect(rencana(pengaturan(), tenang: .jamKerja).isEmpty)
        var satu = pengaturan()
        satu.jeda(.tigaHari, dari: kini)
        #expect(rencana(satu).first?.waktu == waktu(15, 30, hari: 4))
        var sudah = pengaturan()
        sudah.ingat(ajakan: [waktu(7)], pada: kini)
        #expect(rencana(sudah).first?.waktu == waktu(15, 30, hari: 1))
        var tanpaIzin = pengaturan()
        tanpaIzin.notifikasi = false
        #expect(rencana(tanpaIzin).isEmpty)
    }

    /// Jadwal yang sudah berbunyi tetap memakai jatah hari itu walau pengaturannya lalu diubah.
    @Test func jadwalYangLewatDiingat() {
        var satu = pengaturan()
        satu.jadwalkan([waktu(7), waktu(15)], pada: waktu(6))
        satu.jadwalkan([], pada: kini)
        #expect(satu.ajakanSepekan == [waktu(7)])
        #expect(satu.terjadwal == [])
    }

    @Test func hariBerurutanDikelompokkan() {
        #expect(JamPilihan().kelompokHari == [[.senin, .selasa, .rabu, .kamis, .jumat]])
        let terpisah = JamPilihan(hari: [.minggu, .senin, .rabu, .kamis])
        #expect(terpisah.kelompokHari == [[.senin], [.rabu, .kamis], [.minggu]])
        #expect(!terpisah.setiapHari && JamPilihan(hari: Set(JamPilihan.Hari.allCases)).setiapHari)
        #expect(JamPilihan(hari: []).kelompokHari.isEmpty)
    }

    @Test func jamDiWaktuTenangTerhalang() {
        #expect(JamPilihan(jam: 22).terhalang(.malam))
        #expect(!JamPilihan(jam: 15).terhalang(.malam))
        #expect(!JamPilihan(jam: 22).terhalang(nil))
    }

    @Test func acaraTerdekatMelewatiYangSudahLalu() {
        let lalu = Bekal(kalau: .presentasi, aku: .minumAir, pengingat: .init(acara: waktu(7)))
        let nanti = Bekal(kalau: .presentasi, aku: .minumAir, pengingat: .init(acara: waktu(9, hari: 2)))
        let dekat = Bekal(kalau: .berdebar, aku: .minumAir, pengingat: .init(acara: waktu(12)))
        #expect([lalu, nanti, dekat].acaraTerdekat(pada: kini) == dekat)
        #expect([lalu, Bekal(kalau: .panik, aku: .minumAir)].acaraTerdekat(pada: kini) == nil)
    }

    @Test func usulanAwalDiLuarWaktuTenang() {
        var jawaban = Jawaban()
        jawaban.ajakan = .jarang
        jawaban.waktuTenang = .jamKerja
        let satu = JamPilihan.awal(jawaban)
        #expect(satu.hari == [.senin, .kamis] && satu.jam == 17)
    }
}
