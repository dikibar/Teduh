import Foundation
import TeduhCore
import Testing

@testable import TeduhAplikasi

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

    @MainActor
    @Test func berkasRusakDisisihkanDanCatatanBaruTersimpan() throws {
        let (berkas, folder) = try berkas()
        defer { try? FileManager.default.removeItem(at: folder) }
        try Data("bukan json".utf8).write(to: folder.appending(path: "pesan.json"))
        let laci = Laci(folder: folder)
        #expect(laci.baca([PesanDiri].self, dari: "pesan") == nil)
        #expect(laci.adaBerkasRusak && !laci.gagalMenyimpan && !laci.terbaca("pesan"))
        #expect(
            try String(contentsOf: folder.appending(path: "pesan.rusak.json"), encoding: .utf8)
                == "bukan json")
        #expect(laci.simpan([PesanDiri](), ke: "pesan") && laci.terbaca("pesan"))
        #expect(try berkas.baca([PesanDiri].self, dari: "pesan") == [])
    }

    /// Misalnya perangkat belum dibuka sejak dinyalakan.
    @MainActor
    @Test func berkasYangTidakTerbacaTidakDitimpa() throws {
        let (_, folder) = try berkas()
        let alamat = folder.appending(path: "pesan.json")
        try Data("[]".utf8).write(to: alamat)
        try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: alamat.path)
        defer { try? FileManager.default.removeItem(at: folder) }
        let laci = Laci(folder: folder)
        #expect(laci.baca([PesanDiri].self, dari: "pesan") == nil)
        #expect(!laci.simpan([1, 2], ke: "pesan") && laci.gagalMenyimpan)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: alamat.path)
        #expect(try String(contentsOf: alamat, encoding: .utf8) == "[]")
        #expect(laci.cobaLagi() && !laci.gagalMenyimpan)
        #expect(laci.baca([PesanDiri].self, dari: "pesan") == [])
    }

    /// Peringatan tidak boleh hilang hanya karena berkas lain berhasil disimpan.
    @MainActor
    @Test func yangGagalTersimpanDicobaLagi() throws {
        let (berkas, folder) = try berkas()
        defer { try? FileManager.default.removeItem(at: folder) }
        // Folder dengan nama yang sama membuat penulisan berkas gagal.
        let halangan = folder.appending(path: "jurnal.json")
        try FileManager.default.createDirectory(
            at: halangan.appending(path: "isi"), withIntermediateDirectories: true)
        let laci = Laci(folder: folder)
        #expect(!laci.simpan([1], ke: "jurnal"))
        #expect(laci.simpan([2], ke: "lain") && laci.gagalMenyimpan)
        try FileManager.default.removeItem(at: halangan)
        #expect(!laci.cobaLagi() && !laci.gagalMenyimpan)
        #expect(try berkas.baca([Int].self, dari: "jurnal") == [1])
    }
}
