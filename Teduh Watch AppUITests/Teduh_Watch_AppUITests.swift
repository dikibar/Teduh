import XCTest

final class TeduhWatchUITests: XCTestCase {
    @MainActor
    private func buka(_ layar: String? = nil) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-dataBaru", "1"]
        if let layar { app.launchArguments += ["-layar", layar] }
        app.launch()
        return app
    }

    @MainActor
    private func tombol(_ app: XCUIApplication, _ awal: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", awal)).firstMatch
    }

    @MainActor
    private func ketuk(_ satu: XCUIElement, di app: XCUIApplication) {
        for _ in 0..<5 where !satu.isHittable { app.swipeUp() }
        satu.tap()
    }

    /// R1: dari menu, latihan terbuka dengan satu ketukan, tanpa iPhone dan tanpa personalisasi.
    @MainActor
    func testLatihanTerbukaDenganSatuKetukan() {
        let app = buka()
        XCTAssertTrue(tombol(app, "Amati sekitar").waitForExistence(timeout: 20))
        ketuk(tombol(app, "Latihan napas"), di: app)
        XCTAssertTrue(app.staticTexts["Tarik napas"].waitForExistence(timeout: 10))
    }

    /// R2: sesi bisa diakhiri kapan saja, dan tanggapan bisa dilewati.
    @MainActor
    func testSesiBisaDiakhiriDanDilewati() {
        let app = buka("getaranTenang")
        XCTAssertTrue(app.buttons["Berhenti"].waitForExistence(timeout: 20))
        Thread.sleep(forTimeInterval: 5)
        ketuk(app.buttons["Berhenti"], di: app)
        XCTAssertTrue(app.staticTexts["Latihannya membantu?"].waitForExistence(timeout: 10))
        ketuk(app.buttons["Lewati"], di: app)
    }

    @MainActor
    func testSaranDanPilihanLain() {
        let app = buka("menu")
        XCTAssertTrue(app.buttons["Mulai"].waitForExistence(timeout: 20))
        ketuk(app.buttons["Pilih yang lain"], di: app)
        XCTAssertTrue(tombol(app, "Getaran tenang").waitForExistence(timeout: 10))
        // Yang sudah disarankan tidak diulang.
        XCTAssertFalse(tombol(app, "Amati sekitar").exists)
    }

    /// R3
    @MainActor
    func testMomenBisaDitandaiDanDiurungkan() {
        let app = buka()
        XCTAssertTrue(tombol(app, "Amati sekitar").waitForExistence(timeout: 20))
        ketuk(app.buttons["Tandai momen"], di: app)
        XCTAssertTrue(
            app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Ditandai pukul'")).firstMatch
                .waitForExistence(timeout: 10))
        ketuk(app.buttons["Urungkan"], di: app)
        XCTAssertTrue(app.buttons["Tandai momen"].waitForExistence(timeout: 10))
    }

    /// Penerima dan tindakannya terlihat sebelum Telepon atau Pesan dibuka, dan lokasi selalu mulai dari pin.
    @MainActor
    func testOrangTepercayaTanyaDuluSebelumMembukaTelepon() {
        let app = buka("orangTepercaya")
        XCTAssertTrue(tombol(app, "Rani").waitForExistence(timeout: 20))
        tombol(app, "Rani").tap()
        XCTAssertTrue(app.buttons["Telepon"].waitForExistence(timeout: 10))
        app.buttons["Telepon"].tap()
        XCTAssertTrue(app.staticTexts["Telepon Rani?"].waitForExistence(timeout: 10))
        ketuk(app.buttons["Batal"], di: app)
        XCTAssertTrue(app.buttons["Bagikan lokasi"].waitForExistence(timeout: 10))
        ketuk(app.buttons["Bagikan lokasi"], di: app)
        XCTAssertTrue(tombol(app, "Pin sekali kirim").waitForExistence(timeout: 10))
        XCTAssertTrue(tombol(app, "Pin sekali kirim").isSelected)
    }
}
