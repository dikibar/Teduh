import Foundation
import Testing

@testable import TeduhCore

private func jam(_ jam: Int, _ menit: Int = 0, hari: Int = 0) -> Date {
    let kalender = Calendar.teduh
    let dasar = kalender.date(from: DateComponents(year: 2026, month: 10, day: 22)) ?? .now
    return kalender.date(
        bySettingHour: jam, minute: menit, second: 0, of: kalender.hari(hari, dari: dasar)) ?? dasar
}

private func titipan(_ isi: String = "Takut lupa", buka: Date) throws -> Titipan {
    try #require(Titipan(isi: isi, dibuat: jam(9), buka: buka))
}

struct TitipanTests {
    @Test func isiKosongDitolakDanDirapikan() throws {
        #expect(Titipan(isi: "  \n", dibuat: jam(9), buka: jam(17)) == nil)
        #expect(try titipan(" Belum balas ", buka: jam(17)).isi == "Belum balas")
    }

    @Test func keadaanMengikutiJendelaBuka() throws {
        let satu = try titipan(buka: jam(17))
        #expect(satu.keadaan(pada: jam(16, 59)) == .menunggu)
        #expect(satu.keadaan(pada: jam(17)) == .siap)
        #expect(satu.keadaan(pada: jam(17, 14)) == .siap)
        #expect(satu.keadaan(pada: jam(17, 15)) == .terlewat)
    }

    @Test func pindahKeBesokMemakaiJamYangSama() throws {
        let satu = try titipan(buka: jam(17, hari: -3))
        #expect(satu.dipindahKeBesok(pada: jam(17, 40)).buka == jam(17, hari: 1))
    }

    @Test func jamBukaYangDitawarkan() {
        #expect(WaktuBuka.nantiSore.tanggal(dari: jam(9)) == jam(17))
        #expect(WaktuBuka.nantiSore.tanggal(dari: jam(16, 45)) == nil)
        #expect(WaktuBuka.besokPagi.tanggal(dari: jam(23)) == jam(9, hari: 1))
        #expect(WaktuBuka.besokPagi.tanggal(dari: jam(1)) == jam(9))
        #expect(WaktuBuka.terdekat(dari: jam(9)) == jam(17))
        #expect(WaktuBuka.terdekat(dari: jam(20)) == jam(9, hari: 1))
    }

    @Test func stoplesHanyaMembukaYangSudahWaktunya() throws {
        #expect(SesiStoples([try titipan(buka: jam(18))], pada: jam(17)) == nil)
        let lama = try titipan("Lama", buka: jam(17, hari: -1))
        let kini = try titipan("Kini", buka: jam(17))
        var sesi = try #require(
            SesiStoples([kini, lama, try titipan(buka: jam(18))], pada: jam(17, 1)))
        #expect(sesi.titipan == [lama, kini])
        #expect(sesi.sisaMenit(pada: jam(17, 2)) == 14)
        #expect(sesi.sisaMenit(pada: jam(18)) == 0)
        sesi.tandai(lama.id, .sudahNggak)
        #expect(sesi.kini == kini)
        let langkah = try #require(LangkahKecil(isi: "Tulis tiga poin", kapan: .malamIni))
        sesi.tandai(kini.id, .langkah(langkah))
        #expect(sesi.kini == nil)
        #expect(sesi.langkah == langkah)
    }
}

struct BekalTests {
    @Test(arguments: [
        ("Aku nggak boleh cemas", true), ("Jangan panik!", true), ("harus tenang", true),
        ("Tahan napas", true), ("Minum air, lalu duduk", false), ("Pertahankan posisi", false),
        ("Tempelkan kaki", false),
    ])
    func rencanaMenahanPerasaanDikenali(teks: String, hasil: Bool) {
        #expect(Bekal.menahanPerasaan(teks) == hasil)
    }

    @Test func tulisanDirapikanUntukMenyambungKalimat() {
        #expect(Bekal.rapikan(" baca kartu poinku dulu. ") == "baca kartu poinku dulu")
        #expect(Bekal.rapikan(" . ") == nil)
    }

    @Test func pengingatMendahuluiAcara() {
        #expect(Bekal.Pengingat(acara: jam(10)).waktu == jam(9, 45))
        let satu = Bekal(kalau: .presentasi, aku: .minumAir, pengingat: .init(acara: jam(10)))
        #expect(satu.sebentarLagi(pada: jam(8)))
        #expect(!satu.sebentarLagi(pada: jam(7, 59)))
        #expect(satu.sebentarLagi(pada: jam(10, 15)))
        #expect(!satu.sebentarLagi(pada: jam(10, 16)))
        #expect(!Bekal(kalau: .presentasi, aku: .minumAir).sebentarLagi(pada: jam(10)))
    }
}

struct IsiBerandaTests {
    private func isi(
        singgah: TempatBeranda? = nil, titipan: [Titipan] = [], bekal: [Bekal] = [], lengkap: Bool = true,
        pada kini: Date
    ) -> IsiBeranda {
        IsiBeranda(
            singgah: singgah, titipan: titipan, bekal: bekal, jawabanLengkap: lengkap, tempat: .pohon,
            pada: kini)
    }

    @Test func urutanKepentingan() throws {
        let khawatir = try titipan(buka: jam(17))
        let bekal = Bekal(kalau: .presentasi, aku: .minumAir, pengingat: .init(acara: jam(18)))
        #expect(isi(titipan: [khawatir], bekal: [bekal], pada: jam(17)) == .bukaTitipan([khawatir]))
        #expect(isi(titipan: [khawatir], bekal: [bekal], lengkap: false, pada: jam(16)) == .bekal(bekal))
        #expect(isi(titipan: [khawatir], lengkap: false, pada: jam(9)) == .pertanyaan)
        #expect(isi(titipan: [khawatir], pada: jam(9)) == .tempat(.pohon))
        #expect(isi(singgah: .kolam, titipan: [khawatir], pada: jam(17)) == .tempat(.kolam))
    }

    @Test func larutMalamMengingatkanTitipanYangMenunggu() throws {
        let khawatir = try titipan(buka: jam(9, hari: 1))
        #expect(isi(titipan: [khawatir], pada: jam(23)) == .titipLagi(khawatir))
        #expect(isi(titipan: [khawatir], pada: jam(20)) == .tempat(.pohon))
        #expect(isi(pada: jam(23)) == .tempat(.pohon))
    }
}

struct SesiTemaniTests {
    @Test func bekalUntukPanikDitawarkanTerakhir() {
        let biasa = Bekal(kalau: .susahTidur, aku: .minumAir, saatPanik: false)
        let panik = Bekal(kalau: .berdebar, aku: .sebutLima)
        var sesi = SesiTemani(bekal: [biasa, panik])
        #expect(sesi.kini == .lihat)
        sesi.lanjut()
        #expect(sesi.kini == .lantai)
        sesi.ganti()
        #expect(sesi.kini == .bekal(panik))
        sesi.ganti()
        #expect(sesi.kini == nil)
        #expect(sesi.dicoba == [.lihat])
        #expect(sesi.jadiBekal?.aku == .lihatBenda)
    }

    @Test func bekalPilihanLangsungDibukaLaluBisaMengulang() {
        let bekal = Bekal(kalau: .susahTidur, aku: .sendiri("taruh HP"), saatPanik: false)
        var sesi = SesiTemani(mulaiDari: bekal)
        #expect(sesi.kini == .bekal(bekal))
        sesi.lanjut()
        #expect(sesi.kini == nil)
        #expect(sesi.jadiBekal == nil)
        sesi.ulangi()
        #expect(sesi.kini == .lihat)
    }

    @Test func nomorBantuanSelaluPunyaAlamat() {
        #expect(NomorBantuan.darurat.alamat?.absoluteString == "tel:119")
        #expect(NomorBantuan.healing119.alamat?.absoluteString == "tel:119,8")
    }

    @Test func masihSamaMengulangDariAwal() {
        var sesi = SesiTemani(bekal: [])
        sesi.cukup()
        #expect(sesi.kini == nil)
        sesi.ulangi()
        #expect(sesi.kini == .lihat)
    }
}

struct SesiTerarahTests {
    @Test func tulisanDipecahPerKalimat() {
        var sesi = SesiTerarah()
        sesi.tulis("Besok presentasi. Takut lupa urutan bahasannya, dan takut orang-orang bosan.")
        #expect(
            sesi.kalimat.map(\.isi) == [
                "Besok presentasi", "Takut lupa urutan bahasannya", "Takut orang-orang bosan",
            ])
        sesi.pindahkan(2)
        #expect(sesi.diLuarKendali.map(\.isi) == ["Takut orang-orang bosan"])
        sesi.tulis("Takut orang-orang bosan. Kurang tidur.")
        #expect(sesi.diLuarKendali.map(\.isi) == ["Takut orang-orang bosan"])
        #expect(sesi.bisaDikerjakan.map(\.isi) == ["Kurang tidur"])
        sesi.tulis("  ")
        #expect(sesi.kosong)
    }

    @Test func sisaAdalahYangDiLuarKendaliDanMuatDiSatuTitipan() {
        var sesi = SesiTerarah()
        #expect(sesi.sisa.isEmpty)
        sesi.tulis("Takut lupa. Takut bosan. Hujan.")
        #expect(sesi.sisa == "Takut lupa. Takut bosan. Hujan")
        sesi.pindahkan(1)
        sesi.pindahkan(2)
        #expect(sesi.sisa == "Takut bosan. Hujan")
        sesi.tulis(String(repeating: "a", count: Titipan.panjangMaksimum + 50))
        #expect(sesi.sisa.count == Titipan.panjangMaksimum)
    }
}
