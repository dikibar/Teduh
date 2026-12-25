import Foundation
import TeduhCore
import Testing

@testable import TeduhAplikasi

@MainActor
struct RuangJamTests {
    private let folder = FolderUji()
    private let penghubung = PenghubungTiruan()

    private func ruang() -> RuangJam {
        RuangJam(laci: Laci(folder: folder.alamat), penghubung: penghubung)
    }

    private func catat(_ ruang: RuangJam) -> Momen.ID {
        ruang.catat(.aturNapas, mulai: .now - 60, durasi: 60, status: .selesai)
    }

    @Test func dikirimUlangSampaiDiakui() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        _ = catat(ruang)
        let tanda = try #require(penghubung.catatan.last?.tanda)
        penghubung.bersihkan()
        penghubung.saatTerjangkau(true)
        #expect(penghubung.catatan.map(\.tanda) == [tanda])
        penghubung.saatDiakui(tanda)
        penghubung.bersihkan()
        ruang.segarkan()
        #expect(penghubung.catatan.isEmpty && ruang.momen.count == 1)
    }

    @Test func tanggapanMenyusulTidakIkutTerhapus() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        let id = catat(ruang)
        let lama = try #require(penghubung.catatan.last?.tanda)
        ruang.tanggapi(id, .membantu)
        penghubung.saatDiakui(lama)
        penghubung.bersihkan()
        ruang.segarkan()
        guard case .momen(let satu) = try #require(penghubung.catatan.last?.isi) else { return }
        #expect(satu.sesi?.respons == .membantu && penghubung.catatan.last?.tanda != lama)
    }

    @Test func yangDiurungkanTidakPernahDikirim() {
        defer { folder.bersihkan() }
        let ruang = ruang()
        let id = ruang.tandai(pada: .now)
        #expect(penghubung.catatan.isEmpty)
        ruang.urungkan(id)
        ruang.selesaiMenandai()
        #expect(penghubung.catatan.isEmpty && ruang.momen.isEmpty)
        _ = ruang.tandai(pada: .now)
        ruang.selesaiMenandai()
        #expect(penghubung.catatan.count == 1)
    }

    @Test func antreanBertahanDanAntreanRusakDikirimUlang() throws {
        defer { folder.bersihkan() }
        _ = catat(ruang())
        penghubung.bersihkan()
        penghubung.saatDiakui = { _ in }
        ruang().segarkan()
        #expect(penghubung.catatan.count == 1)
        try Data("rusak".utf8).write(to: folder.berkas("antrean"))
        penghubung.bersihkan()
        ruang().segarkan()
        #expect(penghubung.catatan.count == 1)
    }

    @Test func momenTetapTersimpanSaatBerkasTerkunci() throws {
        defer { folder.bersihkan() }
        try folder.tulis([Momen(waktu: .now - 7200)], "momen")
        try folder.kunci("momen")
        let ruang = ruang()
        _ = catat(ruang)
        try folder.buka("momen")
        ruang.segarkan()
        #expect(ruang.momen.count == 2)
        #expect(try folder.baca([Momen].self, "momen").count == 2)
    }

    @Test func antreanIkutTerpangkasSetelahTigaPuluhHari() throws {
        defer { folder.bersihkan() }
        let lama = Momen(waktu: Calendar.teduh.hari(-31, dari: .now))
        try folder.tulis([lama], "momen")
        try folder.tulis([lama.id], "antrean")
        let ruang = ruang()
        ruang.segarkan()
        #expect(penghubung.catatan.isEmpty && ruang.momen.isEmpty)
        #expect(try folder.baca([UUID].self, "antrean").isEmpty)
    }

    @Test func penghapusanDiPonselMembersihkanJam() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        _ = catat(ruang)
        penghubung.saatKonteks(try KirimanKeJam(hapusSebelum: .now).data())
        penghubung.bersihkan()
        penghubung.saatKonteks(try KirimanKeJam(hapusSebelum: nil).data())
        ruang.segarkan()
        #expect(ruang.momen.isEmpty && penghubung.catatan.isEmpty)
    }

    @Test func penjelasanAjakanMenyusul() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        let ajakan = Ajakan(waktu: .now, waktuUkur: .now, bpm: 92, pola: nil, aktivitas: .aturNapas)
        ruang.bukaAjakan(ajakan.id)
        #expect(ruang.ajakanDibuka == .menunggu(ajakan.id))
        penghubung.saatKonteks(try KirimanKeJam(ajakan: ajakan).data())
        #expect(ruang.ajakanDibuka == .ada(ajakan))
        ruang.tutupAjakan()
        penghubung.saatKonteks(try KirimanKeJam(ajakan: ajakan).data())
        #expect(ruang.ajakanDibuka == nil)
    }

    @Test func kabarAjakanDanJedaMenungguPengakuan() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        let id = UUID()
        ruang.nilaiWaktu(id, .pas, pada: .now - 1)
        ruang.nilaiWaktu(id, .kurangPas, pada: .now)
        ruang.jedaAjakan(.sampaiBesok)
        penghubung.bersihkan()
        ruang.segarkan()
        let tanda = penghubung.catatan.map(\.tanda)
        #expect(Set(tanda).count == 3)
        tanda.forEach(penghubung.saatDiakui)
        penghubung.bersihkan()
        ruang.segarkan()
        #expect(penghubung.catatan.isEmpty)
    }

    /// R1: menitip, memindah, dan menyelesaikan langsung berlaku, lalu dikabarkan ke iPhone.
    @Test func titipanLangsungBerlakuTanpaPonsel() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        #expect(ruang.titip("  ", buka: .now) == nil && penghubung.catatan.isEmpty)
        let satu = try #require(ruang.titip("Lupa bahan", buka: .now - 60))
        #expect(ruang.titipan == [satu])
        let besok = ruang.pindahkanKeBesok(satu)
        #expect(ruang.titipan == [besok] && besok.buka > .now)
        #expect(self.ruang().titipan == [besok])
        ruang.selesaikan(besok)
        #expect(ruang.titipan.isEmpty)
        penghubung.bersihkan()
        ruang.segarkan()
        #expect(penghubung.catatan.map(\.isi) == [.titipanSelesai(satu.id)])
    }

    /// Keadaan lama dari iPhone tidak menimpa titipan yang kabarnya belum sampai.
    @Test func titipanBertahanSampaiPonselTahu() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        let lama = try #require(Titipan(isi: "Lama", dibuat: .now, buka: .now))
        penghubung.saatKonteks(try KirimanKeJam(titipan: [lama]).data())
        let baru = try #require(ruang.titip("Baru", buka: .now))
        ruang.selesaikan(lama)
        penghubung.saatKonteks(try KirimanKeJam(titipan: [lama]).data())
        #expect(ruang.titipan == [baru])
        penghubung.catatan.map(\.tanda).forEach(penghubung.saatDiakui)
        penghubung.saatKonteks(try KirimanKeJam(titipan: []).data())
        #expect(ruang.titipan.isEmpty)
    }

    @Test func pengingatMembukaBekalYangAdaDiJam() throws {
        defer { folder.bersihkan() }
        let ruang = ruang()
        let bekal = Bekal(kalau: .berdebar, aku: .sebutLima)
        penghubung.saatKonteks(try KirimanKeJam(bekal: [bekal]).data())
        ruang.buka(.bekal(bekal.id))
        #expect(ruang.ajakanDibuka == .bekal(bekal))
        ruang.buka(.bekal(UUID()))
        #expect(ruang.ajakanDibuka == nil)
        ruang.buka(.jamPilihan)
        #expect(ruang.ajakanDibuka == .jamPilihan)
    }
}
