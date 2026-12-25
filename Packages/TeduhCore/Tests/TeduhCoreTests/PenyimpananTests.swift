import Foundation
import Testing

@testable import TeduhCore

struct BerkasTeduhTests {
    private func berkas() throws -> (BerkasTeduh, URL) {
        let folder = FileManager.default.temporaryDirectory.appending(path: "teduh-\(UUID())")
        return (try BerkasTeduh(folder: folder), folder)
    }

    @Test func simpanBacaHapus() throws {
        let (berkas, folder) = try berkas()
        defer { try? FileManager.default.removeItem(at: folder) }
        #expect(try berkas.baca([PesanDiri].self, dari: "pesan") == nil)
        let pesan = try #require(PesanDiri(teks: "  Pelan saja. ", dibuat: .now))
        #expect(pesan.teks == "Pelan saja.")
        try berkas.simpan([pesan], ke: "pesan")
        #expect(try berkas.baca([PesanDiri].self, dari: "pesan") == [pesan])
        try berkas.hapus("pesan")
        try berkas.hapus("pesan")
        #expect(try berkas.baca([PesanDiri].self, dari: "pesan") == nil)
        #expect(try folder.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup == true)
    }

    @Test func berkasRusakTidakDianggapKosong() throws {
        let (berkas, folder) = try berkas()
        defer { try? FileManager.default.removeItem(at: folder) }
        try Data("bukan json".utf8).write(to: folder.appending(path: "pesan.json"))
        #expect(throws: (any Error).self) { try berkas.baca([PesanDiri].self, dari: "pesan") }
    }

    @Test func pesanKosongDitolak() {
        #expect(PesanDiri(teks: " \n ", dibuat: .now) == nil)
    }
}

struct RiwayatTests {
    private let kini = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func momenGandaDigabungMemakaiRevisiTerbaru() {
        var satu = Momen(waktu: kini)
        let lama = satu
        satu.sesi = Sesi(aktivitas: .aturNapas, status: .selesai)
        satu.revisi = 2
        #expect(Riwayat.gabung([lama], dengan: [satu, lama]) == [satu])
        #expect(Riwayat.gabung([satu], dengan: [lama]) == [satu])
    }

    @Test func riwayatDipangkasTigaPuluhHari() {
        let baru = Momen(waktu: kini.addingTimeInterval(-29 * 86400))
        let lama = Momen(waktu: kini.addingTimeInterval(-31 * 86400))
        #expect(Riwayat.pangkas([baru, lama], sekarang: kini) == [baru])
    }
}
