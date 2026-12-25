import XCTest

final class AlurUtamaUITests: XCTestCase {
    @MainActor
    func testBilahTabMembukaSetiapLayar() {
        let app = buka()
        let latihan = app.buttons["Latihan"].firstMatch
        XCTAssertTrue(latihan.waitForExistence(timeout: 10))
        latihan.tap()
        app.tunggu("Pilih yang paling pas buatmu sekarang.")
        XCTAssertTrue(latihan.isSelected)
        app.buttons["Tinjauan"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Minggu berikutnya"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Minggu berikutnya"].isEnabled)
        app.buttons["Profil"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Hapus semua riwayat"].waitForExistence(timeout: 5))
    }

    /// Latihan bisa dipilih sendiri tanpa menjawab pertanyaan apa pun.
    @MainActor
    func testLatihanTerbukaTanpaPersonalisasi() {
        let app = buka()
        let kartu = app.tombol(berawalan: "Amati sekitar")
        XCTAssertTrue(kartu.waitForExistence(timeout: 10))
        kartu.tap()
        app.tunggu("Cari 5 hal yang bisa kamu lihat")
        app.buttons["Kembali"].tap()
        XCTAssertTrue(kartu.waitForExistence(timeout: 5))
    }

    @MainActor
    func testSaranUtamaBisaDigantiKeLatihanLain() {
        let app = buka("beranda")
        XCTAssertTrue(app.buttons["Mulai Amati sekitar"].waitForExistence(timeout: 10))
        app.buttons["Pilih yang lain"].tap()
        app.tunggu("Pilih yang paling pas buatmu sekarang.")
    }

    @MainActor
    func testLangkahAmatiSekitarSampaiTanggapan() {
        let app = buka("sesiSekitar")
        XCTAssertTrue(app.buttons["Temuan 2 dari 5"].waitForExistence(timeout: 10))
        app.buttons["Temuan 2 dari 5"].tap()
        XCTAssertTrue(app.buttons["Temuan 1 dari 5"].isSelected)
        // Latihan yang lebih pendek dari lima detik tidak dicatat.
        Thread.sleep(forTimeInterval: 3)
        app.buttons["Lanjut menyentuh"].tap()
        app.buttons["Lewati langkah ini"].tap()
        app.buttons["Lanjut mencium aroma"].tap()
        app.buttons["Lanjut mengecap"].tap()
        app.buttons["Selesai"].tap()
        app.tunggu("Latihannya membantu?")
        XCTAssertFalse(app.buttons["Simpan tanggapan"].isEnabled)
        app.buttons["Membantu"].tap()
        XCTAssertTrue(app.buttons["Simpan tanggapan"].isEnabled)
    }

    /// R2: sesi bisa dijeda dan diakhiri. Tanggapan bisa dilewati.
    @MainActor
    func testSesiNapasBisaDijedaDanDiakhiri() {
        let app = buka("pilihRitme")
        XCTAssertTrue(app.buttons["Mulai latihan"].waitForExistence(timeout: 10))
        app.tombol(berawalan: "Pelan").tap()
        app.buttons["Mulai latihan"].tap()
        app.tunggu("Ritme pelan")
        app.buttons["Jeda"].tap()
        app.tunggu("Latihan dijeda")
        app.buttons["Lanjut"].tap()
        XCTAssertTrue(app.buttons["Jeda"].waitForExistence(timeout: 5))
        Thread.sleep(forTimeInterval: 5)
        app.buttons["Akhiri"].tap()
        XCTAssertTrue(app.buttons["Lewati"].waitForExistence(timeout: 5))
    }

    /// Hitung mundur tidak boleh wajib terlihat.
    @MainActor
    func testSisaWaktuBisaDisembunyikan() {
        let app = buka("sesiNapas")
        let waktu = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Sisa waktu'")).firstMatch
        let tampilkan = app.buttons["Tampilkan waktu"]
        XCTAssertTrue(app.buttons["Jeda"].waitForExistence(timeout: 10))
        if tampilkan.exists { tampilkan.tap() }
        XCTAssertTrue(waktu.waitForExistence(timeout: 5))
        app.buttons["Sembunyikan waktu"].tap()
        XCTAssertTrue(tampilkan.waitForExistence(timeout: 5))
        XCTAssertFalse(waktu.exists)
        tampilkan.tap()
    }

    @MainActor
    func testSesiBerakhirSendiri() {
        let app = buka("pilihRitme", durasi: 7)
        XCTAssertTrue(app.buttons["Mulai latihan"].waitForExistence(timeout: 10))
        app.buttons["Mulai latihan"].tap()
        app.tunggu("Latihannya membantu?", 14)
    }

    /// R2: sesi yang terputus tidak dianggap selesai.
    @MainActor
    func testSesiDijedaSaatAplikasiDitinggalkan() {
        let app = buka("pilihRitme", durasi: 10)
        XCTAssertTrue(app.buttons["Mulai latihan"].waitForExistence(timeout: 10))
        app.buttons["Mulai latihan"].tap()
        XCTAssertTrue(app.buttons["Jeda"].waitForExistence(timeout: 5))
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackground, timeout: 10))
        Thread.sleep(forTimeInterval: 11)
        app.activate()
        XCTAssertTrue(app.buttons["Lanjut"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Latihannya membantu?"].exists)
    }

    @MainActor
    func testPesanBisaDitulisDanDihapus() {
        let app = buka("pesanKosong")
        app.tunggu("Tulis hal yang ingin kamu dengar", 10)
        app.buttons["Pelan-pelan saja, satu hal dulu."].tap()
        XCTAssertTrue(app.buttons["Simpan"].waitForExistence(timeout: 5))
        app.buttons["Simpan"].tap()
        app.tunggu("Dari kamu")
        app.buttons["Ubah pesan ini"].tap()
        XCTAssertTrue(app.buttons["Hapus pesan"].waitForExistence(timeout: 5))
        app.buttons["Hapus pesan"].tap()
        app.buttons["Hapus"].firstMatch.tap()
        app.tunggu("Tulis hal yang ingin kamu dengar")
    }

    @MainActor
    func testSuaraBisaDigantiDanDijeda() {
        let app = buka("suara")
        app.tunggu("Berhenti sendiri setelah", 10)
        app.tombol(berawalan: "Ombak pelan").tap()
        XCTAssertTrue(app.tombol(berawalan: "Hujan di atap").waitForExistence(timeout: 5))
        app.buttons["Jeda"].tap()
        app.tunggu("Dijeda")
        XCTAssertTrue(app.buttons["Putar"].exists)
    }
}
