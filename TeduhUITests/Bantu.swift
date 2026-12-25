import XCTest

extension XCTestCase {
    /// Tanpa `layar`, aplikasi dibuka biasa dengan penyimpanan kosong.
    @MainActor
    func buka(_ layar: String? = nil, durasi: Int? = nil) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-dataBaru", "1"]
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

    @MainActor
    func tunggu(_ teks: String, _ detik: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line)
    {
        XCTAssertTrue(
            staticTexts.matching(NSPredicate(format: "label CONTAINS %@", teks)).firstMatch
                .waitForExistence(timeout: detik), "Tidak ada teks: \(teks)", file: file, line: line)
    }
}
