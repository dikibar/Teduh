import XCTest

final class AlurUtamaUITests: XCTestCase {
    @MainActor
    func testBilahTabMembukaSetiapLayar() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()

        // Label ikon dan teks di dalam tombol ikut terhitung oleh XCTest, jadi ambil tombol terluar.
        let latihan = app.buttons["Latihan"].firstMatch
        XCTAssertTrue(latihan.waitForExistence(timeout: 10))
        latihan.tap()
        XCTAssertTrue(app.staticTexts["Pilih yang terasa cocok sekarang."].waitForExistence(timeout: 5))
        XCTAssertTrue(latihan.isSelected)

        app.buttons["Mingguan"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Momen per hari"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Minggu berikutnya"].isEnabled)

        app.buttons["Pengaturan"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Hapus semua riwayat"].waitForExistence(timeout: 5))
    }

    /// R2: sesi bisa dijeda, diganti, dan diakhiri. Tanggapan bisa dilewati.
    @MainActor
    func testSesiBisaDijedaDigantiDanDiakhiri() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-layar", "sesiNapas"]
        app.launch()

        let jeda = app.buttons["Jeda"]
        XCTAssertTrue(jeda.waitForExistence(timeout: 10))
        jeda.tap()
        XCTAssertTrue(app.staticTexts["Latihan dijeda"].waitForExistence(timeout: 5))
        app.buttons["Lanjut"].tap()
        XCTAssertTrue(jeda.waitForExistence(timeout: 5))

        app.buttons["Ganti"].tap()
        XCTAssertTrue(app.buttons["Arahan lain"].waitForExistence(timeout: 5))
        XCTAssertFalse(jeda.exists)

        app.buttons["Selesai"].tap()
        XCTAssertTrue(app.buttons["Lewati"].waitForExistence(timeout: 5))
    }

    /// Hitung mundur tidak boleh wajib terlihat.
    @MainActor
    func testSisaWaktuBisaDisembunyikan() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-layar", "sesiNapas"]
        app.launch()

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
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-layar", "sesiNapas", "-durasiSesi", "5"]
        app.launch()
        XCTAssertTrue(app.buttons["Jeda"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["Bagaimana tadi?"].waitForExistence(timeout: 8))
    }

    /// R2: sesi yang terputus tidak dianggap selesai.
    @MainActor
    func testSesiDijedaSaatAplikasiDitinggalkan() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-layar", "sesiNapas", "-durasiSesi", "12"]
        app.launch()
        XCTAssertTrue(app.buttons["Jeda"].waitForExistence(timeout: 10))
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackground, timeout: 10))
        Thread.sleep(forTimeInterval: 13)
        app.activate()
        XCTAssertTrue(app.buttons["Lanjut"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Bagaimana tadi?"].exists)
    }

    @MainActor
    func testLatihanDibukaDanDitutupDariHariIni() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        let baris = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Amati sekitar'")).firstMatch
        XCTAssertTrue(baris.waitForExistence(timeout: 10))
        baris.tap()
        XCTAssertTrue(app.buttons["Arahan lain"].waitForExistence(timeout: 5))
        app.buttons["Tutup latihan"].tap()
        XCTAssertTrue(app.staticTexts["Belum ada momen"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testMomenSebelumnyaBisaDibuka() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-layar", "hariIni"]
        app.launch()
        let riwayat = app.buttons["Lihat momen sebelumnya"]
        XCTAssertTrue(app.staticTexts["Momenmu"].waitForExistence(timeout: 10))
        for _ in 0..<3 where !riwayat.isHittable { app.swipeUp() }
        riwayat.tap()
        XCTAssertTrue(app.navigationBars["Riwayat"].waitForExistence(timeout: 5))
    }

    /// R8. Pengecualian tanggapan kosong dan dilewati diuji di TeduhCore.
    @MainActor
    func testRingkasanMingguanMenyebutTanggapan() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-layar", "mingguan"]
        app.launch()
        let baris = app.buttons.matching(NSPredicate(format: "label CONTAINS 'tanggapan membantu'"))
            .firstMatch
        XCTAssertTrue(baris.waitForExistence(timeout: 10))
    }
}
