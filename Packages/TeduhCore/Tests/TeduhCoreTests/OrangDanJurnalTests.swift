import Foundation
import Testing

@testable import TeduhCore

struct OrangTepercayaTests {
    @Test func nomorDirapikanUntukTautan() throws {
        let rani = try #require(OrangTepercaya(nama: " Rani ", nomor: "+62 812-3456 (789)"))
        #expect(rani.nama == "Rani")
        #expect(rani.alamatTelepon?.absoluteString == "tel:+628123456789")
        #expect(rani.alamatPesan()?.absoluteString == "sms:+628123456789")
    }

    @Test func namaAtauNomorKosongDitolak() {
        #expect(OrangTepercaya(nama: "  ", nomor: "0812") == nil)
        #expect(OrangTepercaya(nama: "Rani", nomor: "abc") == nil)
    }

    /// Tanda `&` dan `?` di dalam pesan tidak boleh memotong atau mengubah tautan.
    @Test func isiPesanTidakMengubahTujuan() throws {
        let rani = try #require(OrangTepercaya(nama: "Rani", nomor: "0812"))
        let alamat = try #require(rani.alamatPesan(isi: "Bisa telepon? A&body=B"))
        #expect(alamat.absoluteString == "sms:0812&body=Bisa%20telepon%3F%20A%26body%3DB")
    }

    @Test func pesanTidakIkutKeWatch() throws {
        let rani = try #require(OrangTepercaya(nama: "Rani", nomor: "0812", pesan: "Rahasia"))
        let data = try KirimanKeJam(orang: [rani]).data()
        #expect(try KirimanKeJam(data: data).orang == [rani.tanpaPesan])
        #expect(!String(decoding: data, as: UTF8.self).contains("Rahasia"))
    }

    /// Kiriman yang tersimpan sebelum ada orang tepercaya tetap terbaca.
    @Test func kirimanLamaTetapTerbaca() throws {
        let lama = Data(#"{"pesan":[],"saran":["amatiSekitar"]}"#.utf8)
        #expect(try KirimanKeJam(data: lama).orang == nil)
    }
}

struct SesiJurnalTests {
    @Test func dilewatiTidakMasukCatatan() {
        var sesi = SesiJurnal(pertanyaan: ["Satu", "Dua", "Tiga"])
        sesi.jawab("  jawaban ")
        sesi.lewati()
        #expect(sesi.kini == "Tiga")
        sesi.jawab("   ")
        #expect(sesi.kini == "Tiga")
        sesi.jawab("akhir")
        #expect(sesi.kini == nil)
        #expect(sesi.bagian.map(\.pertanyaan) == ["Satu", "Tiga"])
        #expect(sesi.bagian.first?.jawaban == "jawaban")
    }

    @Test func semuaDilewatiTetapKosong() {
        var sesi = SesiJurnal(pertanyaan: ["Satu"])
        sesi.lewati()
        sesi.lewati()
        #expect(sesi.kosong && sesi.kini == nil)
    }

    @Test func tulisanSetelahPertanyaanHabisTidakHilang() {
        var sesi = SesiJurnal(pertanyaan: ["Satu?"])
        sesi.jawab("Awal")
        sesi.jawab("Tambahan")
        #expect(sesi.bagian == [Jurnal.Bagian(pertanyaan: "Satu?", jawaban: "Awal\n\nTambahan")])
    }
}
