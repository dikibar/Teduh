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

    /// Ketepatan waktu ditanyakan terpisah sesudah tanggapan latihan.
    @MainActor
    func testLatihanDariAjakanMenanyakanWaktunya() {
        let app = buka("kenapa")
        XCTAssertTrue(app.buttons["Mulai Amati sekitar"].waitForExistence(timeout: 20))
        XCTAssertTrue(app.staticTexts["Biasanya saat diam 68–80 bpm"].exists)
        ketuk(app.buttons["Mulai Amati sekitar"], di: app)
        for _ in 0..<4 {
            XCTAssertTrue(app.buttons["Berikutnya"].waitForExistence(timeout: 10))
            ketuk(app.buttons["Berikutnya"], di: app)
        }
        Thread.sleep(forTimeInterval: 2)
        ketuk(app.buttons["Selesai"], di: app)
        XCTAssertTrue(app.staticTexts["Latihannya membantu?"].waitForExistence(timeout: 10))
        ketuk(app.buttons["Membantu"], di: app)
        XCTAssertTrue(app.staticTexts["Ajakannya tadi pas?"].waitForExistence(timeout: 10))
    }

    @MainActor
    func testAjakanBisaDijedaDariWatch() {
        let app = buka("kenapa")
        XCTAssertTrue(app.buttons["Pilih yang lain"].waitForExistence(timeout: 20))
        ketuk(app.buttons["Jeda ajakan"], di: app)
        XCTAssertTrue(app.staticTexts["Mau jeda berapa lama?"].waitForExistence(timeout: 10))
        ketuk(app.buttons["3 hari"], di: app)
        XCTAssertTrue(app.buttons["Jeda ajakan"].waitForExistence(timeout: 10))
    }

    /// Jurnal hanya ada di iPhone. Ajakannya di Watch tetap harus membuka latihan yang bisa dimulai.
    @MainActor
    func testAjakanJurnalMenawarkanLatihanYangAdaDiWatch() {
        let app = buka("kenapaJurnal")
        XCTAssertTrue(app.buttons["Mulai Amati sekitar"].waitForExistence(timeout: 20))
        ketuk(app.buttons["Mulai Amati sekitar"], di: app)
        XCTAssertTrue(app.buttons["Berikutnya"].waitForExistence(timeout: 10))
    }

    /// R1: penjelasan yang belum tiba dari iPhone tidak menghalangi latihan.
    @MainActor
    func testAjakanTanpaPenjelasanTetapBisaDimulai() {
        let app = buka("kenapaMenunggu")
        XCTAssertTrue(app.staticTexts["Penjelasannya belum sampai dari iPhone"].waitForExistence(timeout: 20))
        ketuk(app.buttons["Mulai Amati sekitar"], di: app)
        XCTAssertTrue(app.buttons["Berikutnya"].waitForExistence(timeout: 10))
    }

    /// Bantuan terjangkau dari layar pertama, dan gejala tubuh diperiksa sebelum 119 dihubungi.
    @MainActor
    func testPanikMenemaniDanMembukaBantuan() {
        let app = buka("pilih")
        ketuk(tombol(app, "Aku lagi panik"), di: app)
        XCTAssertTrue(app.staticTexts["Aku temani, ya"].waitForExistence(timeout: 20))
        ketuk(app.buttons["Cari bantuan"], di: app)
        XCTAssertTrue(tombol(app, "Healing119").waitForExistence(timeout: 10))
        ketuk(tombol(app, "Darurat, 119"), di: app)
        XCTAssertTrue(app.buttons["Telepon 119"].waitForExistence(timeout: 10))
        ketuk(app.buttons["Nggak ada"], di: app)
        XCTAssertTrue(app.staticTexts["Lihat satu benda di dekatmu"].waitForExistence(timeout: 10))
        ketuk(app.buttons["Lanjut"], di: app)
        XCTAssertTrue(app.buttons["Berhenti"].waitForExistence(timeout: 10))
        ketuk(app.buttons["Berhenti"], di: app)
        XCTAssertTrue(app.staticTexts["Gimana rasanya?"].waitForExistence(timeout: 10))
    }

    @MainActor
    func testUcapanDititipLaluPulang() {
        let app = buka("titipHasil")
        XCTAssertTrue(app.staticTexts["Takut lupa bahan presentasi"].waitForExistence(timeout: 20))
        ketuk(tombol(app, "Titip ke"), di: app)
        XCTAssertTrue(app.staticTexts["Sudah dititip"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["Selesai"].exists)
    }

    /// Titipan yang waktunya tiba dibaca satu-satu dan hilang sesudah dibahas.
    @MainActor
    func testTitipanDibukaDanDiselesaikanDiJam() {
        let app = buka("titipSiap")
        XCTAssertTrue(tombol(app, "Aku lagi panik").waitForExistence(timeout: 20))
        ketuk(tombol(app, "Titip khawatir"), di: app)
        XCTAssertTrue(app.staticTexts["Waktunya buka titipan"].waitForExistence(timeout: 20))
        ketuk(app.buttons["Buka"], di: app)
        XCTAssertTrue(app.staticTexts["Takut lupa bahan presentasi"].waitForExistence(timeout: 10))
        ketuk(app.buttons["Sudah nggak kepikiran"], di: app)
        XCTAssertTrue(
            app.staticTexts["Takut lupa bahan presentasi"].waitForNonExistence(timeout: 10))
    }

    @MainActor
    func testBekalMembukaLatihannya() {
        let app = buka("bekal")
        XCTAssertTrue(tombol(app, "Kalau jantung mulai berdebar").waitForExistence(timeout: 20))
        tombol(app, "Kalau jantung mulai berdebar").tap()
        XCTAssertTrue(app.staticTexts["sebut lima benda di sekitar"].waitForExistence(timeout: 10))
        ketuk(app.buttons["Coba sekarang"], di: app)
        XCTAssertTrue(app.buttons["Berikutnya"].waitForExistence(timeout: 10))
    }
}
