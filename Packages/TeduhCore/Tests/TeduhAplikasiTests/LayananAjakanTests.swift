import Foundation
import TeduhCore
import Testing

@testable import TeduhAplikasi

@MainActor
struct LayananAjakanTests {
    private let folder = FolderUji()
    private let pembaca = PembacaTiruan()
    private let penyampai = PenyampaiTiruan()
    /// Pukul 14.00 hari ini, supaya tidak bergantung pada jam uji dijalankan.
    private let kini = Calendar.teduh.startOfDay(for: .now) + 14 * 3600

    private func siapkan() -> (RuangTeduh, LayananAjakan) {
        let ruang = RuangTeduh(laci: Laci(folder: folder.alamat), penghubung: nil)
        let layanan = LayananAjakan(
            ruang: ruang, tinjauan: TinjauanDetak(ruang: ruang, pembaca: pembaca), pembaca: pembaca,
            penyampai: penyampai)
        layanan.mulai()
        return (ruang, layanan)
    }

    /// Sepuluh hari berpola 68 sampai 80 bpm, lalu satu sampel baru.
    private func isi(_ bpm: Double = 95) {
        let lama = (1...10).flatMap { hari in
            (0..<8).map { ke in
                SampelDetak(
                    waktu: Calendar.teduh.hari(-hari, dari: kini) + Double(ke) * 300,
                    bpm: 68 + Double(ke) * 12 / 7, gerak: .diam)
            }
        }
        pembaca.isi = lama + [SampelDetak(waktu: kini - 60, bpm: bpm, gerak: .diam)]
    }

    @Test func matiSampaiEnamJawabanLengkap() async {
        defer { folder.bersihkan() }
        let (ruang, layanan) = siapkan()
        #expect(await layanan.ubahNotifikasi(true) == .belumLengkap)
        #expect(!ruang.pengaturanAjakan.notifikasi)
        ruang.simpan(.lengkap())
        #expect(await layanan.ubahNotifikasi(true) == .berhasil)
        #expect(ruang.pengaturanAjakan.notifikasi)
    }

    @Test func memantauHanyaBilaKeduaSakelarMenyala() async {
        defer { folder.bersihkan() }
        let (ruang, layanan) = siapkan()
        ruang.simpan(.lengkap())
        await layanan.ubahNotifikasi(true)
        #expect(pembaca.pemantau == nil)
        await layanan.ubahDetak(true)
        #expect(pembaca.pemantau != nil)
        ruang.simpan(.lengkap(.jangan))
        #expect(pembaca.pemantau == nil && !ruang.pengaturanAjakan.notifikasi)
    }

    @Test func izinYangGagalTidakMenyalakanApaPun() async {
        defer { folder.bersihkan() }
        let (ruang, layanan) = siapkan()
        ruang.simpan(.lengkap())
        penyampai.izin = false
        #expect(await layanan.ubahNotifikasi(true) == .ditolakSistem)
        pembaca.galat = GalatUji()
        #expect(await !layanan.ubahDetak(true))
        #expect(!ruang.pengaturanAjakan.notifikasi && !ruang.pengaturanAjakan.detak)
    }

    @Test func izinYangDicabutDicocokkan() async {
        defer { folder.bersihkan() }
        let (ruang, layanan) = siapkan()
        ruang.simpan(.lengkap())
        await layanan.ubahNotifikasi(true)
        penyampai.dimatikan = true
        await layanan.cocokkanIzin()
        #expect(!ruang.pengaturanAjakan.notifikasi)
    }

    @Test func sekaliSehariJugaSetelahRiwayatDihapus() async {
        defer { folder.bersihkan() }
        let (ruang, layanan) = siapkan()
        ruang.simpan(.lengkap())
        await layanan.ubahNotifikasi(true)
        await layanan.ubahDetak(true)
        isi()
        // Sudah tercatat saat notifikasinya dibuat, jadi tidak muncul dua kali bila aplikasi dihentikan.
        var tercatat = 0
        penyampai.saatMenyampaikan = { tercatat = ruang.ajakan.count }
        await layanan.periksa(pada: kini)
        #expect(tercatat == 1 && penyampai.terkirim.count == 1 && ruang.ajakan.first?.bpm == 95)
        await layanan.periksa(pada: kini + 60)
        ruang.hapusRiwayat(pada: kini + 120)
        await layanan.periksa(pada: kini + 180)
        #expect(penyampai.terkirim.count == 1)
    }

    @Test func notifikasiYangGagalTidakTercatat() async {
        defer { folder.bersihkan() }
        let (ruang, layanan) = siapkan()
        ruang.simpan(.lengkap())
        await layanan.ubahNotifikasi(true)
        await layanan.ubahDetak(true)
        isi()
        penyampai.galat = GalatUji()
        await layanan.periksa(pada: kini)
        #expect(ruang.ajakan.isEmpty && ruang.pengaturanAjakan.ajakanSepekan == [])
        penyampai.galat = nil
        await layanan.periksa(pada: kini + 60)
        #expect(ruang.ajakan.count == 1)
    }

    @Test func detakBiasaTidakMengajak() async {
        defer { folder.bersihkan() }
        let (ruang, layanan) = siapkan()
        ruang.simpan(.lengkap())
        await layanan.ubahNotifikasi(true)
        await layanan.ubahDetak(true)
        isi(78)
        await layanan.periksa(pada: kini)
        #expect(penyampai.terkirim.isEmpty)
        #expect(ruang.hariTanpaAjakan.map(\.alasan) == [.sepertiBiasa])
    }

    @Test func tinjauanMengikutiSakelarDanGalat() async {
        defer { folder.bersihkan() }
        let (ruang, layanan) = siapkan()
        let tinjauan = TinjauanDetak(ruang: ruang, pembaca: pembaca)
        let momen = Momen(waktu: kini)
        #expect(await tinjauan.sekitar(momen, pada: kini) == .mati)
        await layanan.ubahDetak(true)
        #expect(await tinjauan.sekitar(momen, pada: kini) == .kosong)
        #expect(await tinjauan.sepekan(pada: kini) == .kosong)
        isi()
        #expect(await tinjauan.sekitar(momen, pada: kini) == .ada([pembaca.isi.last!]))
        guard case .ada(let sepekan) = await tinjauan.sepekan(pada: kini) else {
            Issue.record("Seharusnya ada isinya")
            return
        }
        #expect(sepekan.hari.count == 7 && sepekan.pola == PolaPribadi(bawah: 68, atas: 80))
        pembaca.galat = GalatUji()
        #expect(await tinjauan.sekitar(momen, pada: kini) == .gagal)
        #expect(await tinjauan.sepekan(pada: kini) == .gagal)
    }
}
