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
        let terlihat = buttons.matching(identifier: judul).allElementsBoundByIndex.first { $0.isHittable }
        XCTAssertNotNil(terlihat, "Tidak ada tombol yang bisa diketuk: \(judul)", file: file, line: line)
        terlihat?.tap()
    }

    @MainActor
    func tunggu(_ teks: String, _ detik: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line)
    {
        XCTAssertTrue(
            staticTexts.matching(NSPredicate(format: "label CONTAINS %@", teks)).firstMatch
                .waitForExistence(timeout: detik), "Tidak ada teks: \(teks)", file: file, line: line)
    }
}
