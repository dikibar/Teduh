import XCTest

extension XCTestCase {
    /// Tanpa `layar`, aplikasi dibuka biasa dengan penyimpanan kosong.
    @MainActor
    func buka(_ layar: String? = nil, durasi: Int? = nil, sambutan: Bool = false) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-dataBaru", "1", "-lewatiSambutan", sambutan ? "0" : "1"]
        if let layar { app.launchArguments += ["-layar", layar] }
        if let durasi { app.launchArguments += ["-durasiSesi", String(durasi)] }
        app.launch()
        return app
    }
}

extension XCUIApplication {
    /// Ikon dan teks di dalam tombol ikut terhitung oleh XCTest, jadi ambil elemen terluar.
    @MainActor
    func tombol(berawalan awal: String) -> XCUIElement {
        buttons.matching(NSPredicate(format: "label BEGINSWITH %@", awal)).firstMatch
    }

    /// Layar di belakang layar penuh masih terbaca XCTest, jadi pilih yang benar-benar bisa diketuk.
    @MainActor
    func ketukYangTerlihat(_ judul: String, file: StaticString = #filePath, line: UInt = #line) {
        ketuk(buttons.matching(identifier: judul), judul, file: file, line: line)
    }

    @MainActor
    func ketukYangTerlihat(berawalan awal: String, file: StaticString = #filePath, line: UInt = #line) {
        ketuk(
            buttons.matching(NSPredicate(format: "label BEGINSWITH %@", awal)), awal, file: file, line: line)
    }

    @MainActor
    private func ketuk(_ calon: XCUIElementQuery, _ judul: String, file: StaticString, line: UInt) {
        // Layar baru mungkin masih bergeser, jadi tunggu sampai letak tombolnya tetap.
        let batas = Date.now + 5
        var terlihat: XCUIElement?
        var letak: CGRect?
        while Date.now < batas {
            terlihat = calon.allElementsBoundByIndex.first { $0.isHittable }
            let baru = terlihat?.frame
            if baru != nil, baru == letak { break }
            letak = baru
        }
        XCTAssertNotNil(terlihat, "Tidak ada tombol yang bisa diketuk: \(judul)", file: file, line: line)
        terlihat?.tap()
    }

    /// Kolom isian yang memanjang ke bawah terbaca berbeda di iOS 18 dan sesudahnya.
    @MainActor
    var kolomTulis: XCUIElement { textViews.firstMatch.exists ? textViews.firstMatch : textFields.firstMatch }

    @MainActor
    func tunggu(_ teks: String, _ detik: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line)
    {
        XCTAssertTrue(
            staticTexts.matching(NSPredicate(format: "label CONTAINS %@", teks)).firstMatch
                .waitForExistence(timeout: detik), "Tidak ada teks: \(teks)", file: file, line: line)
    }
}
