import Foundation
import TeduhCore
import Testing

@testable import TeduhAplikasi

@MainActor
struct RuangTeduhTests {
    private let folder = FolderUji()
    private let penghubung = PenghubungTiruan()

    private func ruang() -> RuangTeduh {
        RuangTeduh(laci: Laci(folder: folder.alamat), penghubung: penghubung)
    }

    private func latihan(_ waktu: Date = .now - 600) -> Momen {
        Momen(waktu: waktu, sesi: Sesi(aktivitas: .aturNapas, status: .selesai, durasi: 60))
    }

    @Test func momenDariWatchDiakuiSetelahTersimpan() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        let satu = latihan()
        try penghubung.terima(.momen(satu), "a")
        #expect(penghubung.diakui == ["a"] && ruang.momen == [satu])
        #expect(try folder.baca([Momen].self, "momen") == [satu])
        try penghubung.terima(.momen(satu), "a")
        #expect(penghubung.diakui == ["a", "a"] && ruang.momen == [satu])
    }

    /// Berkas yang gagal ditulis di memori saja tidak boleh membuat Watch membuang salinannya.
    @Test func momenYangGagalTersimpanTidakDiakui() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        try FileManager.default.createDirectory(
            at: folder.berkas("momen").appending(path: "isi"), withIntermediateDirectories: true)
        try penghubung.terima(.momen(latihan()), "a")
        #expect(penghubung.diakui.isEmpty && ruang.gagalMenyimpan)
    }

    @Test func berkasTerkunciTidakMenerimaDanTidakMengakui() throws {
        defer { folder.bersihkan() }
        let lama = latihan(.now - 7200)
        try folder.tulis([lama], "momen")
        try folder.tulis(PengaturanAjakan(), "pengaturanAjakan")
        try folder.kunci("momen")
        try folder.kunci("pengaturanAjakan")
        let ruang = ruang()
        let baru = latihan()
        try penghubung.terima(.momen(baru), "a")
        try penghubung.terima(.jeda(.satuMinggu, sejak: .now), "b")
        #expect(penghubung.diakui.isEmpty)
        try folder.buka("momen")
        try folder.buka("pengaturanAjakan")
        ruang.segarkan()
        #expect(ruang.momen == [lama] && penghubung.diakui.isEmpty)
        try penghubung.terima(.momen(baru), "a")
        try penghubung.terima(.jeda(.satuMinggu, sejak: .now), "b")
        #expect(penghubung.diakui == ["a", "b"])
        #expect(ruang.momen.count == 2 && ruang.pengaturanAjakan.dijeda(pada: .now))
    }

    @Test func momenSetempatBertahanSaatBerkasTerbukaLagi() throws {
        defer { folder.bersihkan() }
        try folder.tulis([latihan(.now - 7200)], "momen")
        try folder.kunci("momen")
        let ruang = ruang()
        _ = ruang.catat(.jurnal, mulai: .now - 60, durasi: 60, status: .selesai)
        try folder.buka("momen")
        ruang.segarkan()
        #expect(ruang.momen.count == 2)
        #expect(try folder.baca([Momen].self, "momen").count == 2)
    }

    @Test func yangTidakAkanBerubahLagiTetapDiakui() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        let lama = latihan()
        ruang.jedaAjakan(.tigaHari)
        ruang.hapusRiwayat()
        try penghubung.terima(.momen(lama), "dihapus")
        try penghubung.terima(.ajakan(id: UUID(), ketepatan: .pas, pada: .now), "tidakAda")
        try penghubung.terima(.jeda(.satuMinggu, sejak: .now - 3600), "basi")
        #expect(penghubung.diakui == ["dihapus", "tidakAda", "basi"])
        #expect(ruang.momen.isEmpty)
    }

    @Test func titipanDariWatchDisimpanLaluDihapusSesudahDibahas() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        let satu = try #require(Titipan(isi: "Lupa bahan", dibuat: .now, buka: .now))
        try penghubung.terima(.titipan(satu), "a")
        #expect(ruang.titipan == [satu])
        try penghubung.terima(.titipanSelesai(satu.id), "b")
        #expect(ruang.titipan.isEmpty && penghubung.diakui == ["a", "b"])
    }

    @Test func kirimanTidakDikenalTidakDiakui() {
        defer { folder.bersihkan() }
        let ruang = ruang()
        penghubung.saatCatatan(Data("{}".utf8), "a")
        #expect(penghubung.diakui.isEmpty && ruang.momen.isEmpty)
    }

    @Test func riwayatTerhapusTidakKembali() throws {
        defer { folder.bersihkan() }
        try folder.tulis(Date.now, "hapusSebelum")
        try folder.kunci("hapusSebelum")
        let ruang = ruang()
        penghubung.saatAktif()
        #expect(penghubung.konteks.isEmpty)
        try penghubung.terima(.momen(latihan()), "a")
        #expect(ruang.momen.isEmpty && penghubung.diakui.isEmpty)
        try folder.buka("hapusSebelum")
        ruang.segarkan()
        try penghubung.terima(.momen(latihan()), "a")
        #expect(ruang.momen.isEmpty && penghubung.diakui == ["a"])
        #expect(penghubung.konteks.last?.hapusSebelum != nil)
    }

    @Test func hapusRiwayatMenyisakanBatasAjakanSaja() throws {
        defer { folder.bersihkan() }
        try FileManager.default.createDirectory(at: folder.alamat, withIntermediateDirectories: true)
        try Data("rusak".utf8).write(to: folder.berkas("ajakan"))
        let ruang = ruang()
        #expect(FileManager.default.fileExists(atPath: folder.berkas("ajakan.rusak").path))
        _ = ruang.catat(.aturNapas, mulai: .now - 600, durasi: 60, status: .selesai)
        ruang.catat(Ajakan(waktu: .now, waktuUkur: .now, bpm: 92, pola: nil, aktivitas: .jurnal))
        ruang.hapusRiwayat()
        ruang.hapusRiwayat()
        #expect(ruang.momen.isEmpty && ruang.ajakan.isEmpty)
        #expect(ruang.pengaturanAjakan.ajakanSepekan?.count == 1)
        #expect(ruang.pengaturanAjakan.latihanTerakhir != nil)
        #expect(!FileManager.default.fileExists(atPath: folder.berkas("ajakan.rusak").path))
        #expect(try !String(contentsOf: folder.berkas("pengaturanAjakan"), encoding: .utf8).contains("bpm"))
    }

    @Test func semuaBertahanSetelahDibukaLagi() throws {
        defer { folder.bersihkan() }
        let pertama = ruang()
        pertama.simpan(.lengkap())
        pertama.tandaiDisambut()
        var napas = PengaturanNapas()
        napas.menit = 5
        pertama.simpan(napas)
        var rani = try #require(OrangTepercaya(nama: "Rani", nomor: "0555 0101"))
        rani.hubungan = "  "
        pertama.simpan(rani)
        let kedua = ruang()
        #expect(kedua.jawaban.lengkap && kedua.sudahDisambut && kedua.pengaturanNapas.menit == 5)
        #expect(kedua.orang.map(\.hubungan) == [""])
        #expect(kedua.saran.first == .amatiSekitar)
    }

    @Test func yangPribadiTidakDikirimKeWatch() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        ruang.catat(Ajakan(waktu: .now, waktuUkur: .now, bpm: 92, pola: nil, aktivitas: .jurnal))
        ruang.simpan(try #require(OrangTepercaya(nama: "Rani", nomor: "0555 0101", pesan: "Halo")))
        #expect(penghubung.konteks.last?.ajakan == nil)
        #expect(penghubung.konteks.last?.orang?.map(\.pesan) == [""])
        ruang.aturDetak(true)
        #expect(penghubung.konteks.last?.ajakan?.bpm == 92)
    }
}
