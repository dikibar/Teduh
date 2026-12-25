import Foundation
import Testing

@testable import TeduhCore

struct PenyaranTests {
    private func jawaban(napas: KenyamananNapas = .kurang, bantuan: Set<Bantuan> = [.amati, .getaran])
        -> Jawaban
    {
        var hasil = Jawaban()
        hasil.situasi = [.presentasi]
        hasil.pengalaman = [.berdebar, .pikiranBerputar]
        hasil.napas = napas
        hasil.bantuan = bantuan
        hasil.waktuTenang = .malam
        hasil.ajakan = .boleh
        return hasil
    }

    private func momen(_ aktivitas: Aktivitas, _ respons: Respons?) -> Momen {
        Momen(waktu: .now, sesi: Sesi(aktivitas: aktivitas, status: .selesai, respons: respons))
    }

    @Test func contohFigmaMenyarankanAmatiSekitar() {
        #expect(Penyaran(jawaban: jawaban(), momen: []).urutan().first == .amatiSekitar)
    }

    @Test func jawabanSebagianTidakDipakai() {
        var sebagian = jawaban()
        sebagian.ajakan = nil
        #expect(sebagian.jumlahTerjawab == 5)
        #expect(sebagian.pertanyaanBerikutnya == .ajakan)
        #expect(Penyaran(jawaban: sebagian, momen: []).urutan().isEmpty)
    }

    @Test func napasTidakPernahDisarankanBilaKurangNyaman() {
        let banyak = Array(repeating: momen(.aturNapas, .membantu), count: 9)
        let penyaran = Penyaran(jawaban: jawaban(), momen: banyak, lebihSering: [.aturNapas])
        #expect(!penyaran.urutan().contains(.aturNapas))
    }

    @Test func tanggapanMenggeserSaranTetapiYangKosongTidak() {
        let kurang = Array(repeating: momen(.amatiSekitar, .kurangCocok), count: 3)
        #expect(Penyaran(jawaban: jawaban(), momen: kurang).urutan().first == .getaranTenang)
        let kosong = Array(repeating: momen(.amatiSekitar, .dilewati), count: 9)
        #expect(Penyaran(jawaban: jawaban(), momen: kosong).urutan().first == .amatiSekitar)
    }

    @Test func pilihanPertamaDidahulukan() {
        var satu = jawaban(bantuan: [])
        satu.pilih(.menulis)
        satu.pilih(.amati)
        #expect(satu.bantuanUtama == .menulis)
        #expect(Penyaran(jawaban: satu, momen: []).urutan().first == .jurnal)
        satu.pilih(.menulis)
        #expect(satu.bantuan == [.amati])
        #expect(satu.bantuanUtama == .amati)
    }

    @Test func jawabanLamaTanpaUrutanTetapTerbaca() throws {
        let lama = #"{"situasi":[],"pengalaman":[],"bantuan":["suara","getaran"]}"#
        let satu = try JSONDecoder().decode(Jawaban.self, from: Data(lama.utf8))
        #expect(satu.bantuanUtama == .getaran)
    }

    @Test func latihanYangTidakNyamanBisaDikurangi() {
        var satu = jawaban(bantuan: [])
        satu.pilih(.amati)
        satu.pilih(.suara)
        #expect(Penyaran(jawaban: satu, momen: []).urutan().first == .amatiSekitar)
        #expect(
            Penyaran(jawaban: satu, momen: [], dikurangi: [.amatiSekitar: .sesekali]).urutan().first
                == .suaraTenang)
        #expect(
            !Penyaran(jawaban: satu, momen: [], dikurangi: [.amatiSekitar: .jangan]).urutan().contains(
                .amatiSekitar))
    }

    @Test func dibatasiPilihanPerangkat() {
        let urutan = Penyaran(jawaban: jawaban(bantuan: [.menulis]), momen: []).urutan(di: Aktivitas.diWatch)
        #expect(!urutan.contains(.jurnal) && !urutan.contains(.relaksasiOtot))
    }

    @Test func waktuTenangMelewatiTengahMalam() {
        #expect(WaktuTenang.malam.berlaku(padaJam: 23) && WaktuTenang.malam.berlaku(padaJam: 4))
        #expect(!WaktuTenang.malam.berlaku(padaJam: 5) && !WaktuTenang.malam.berlaku(padaJam: 20))
        #expect(!WaktuTenang.tidakAda.berlaku(padaJam: 12))
    }
}
