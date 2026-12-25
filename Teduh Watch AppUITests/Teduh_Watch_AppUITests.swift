import XCTest

final class TeduhWatchUITests: XCTestCase {
    /// R1: dari menu, aktivitas terbuka dengan satu ketukan.
    @MainActor
    func testAktivitasTerbukaDenganSatuKetukan() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["Amati sekitar"].waitForExistence(timeout: 20))
        app.buttons["Atur napas"].tap()
        XCTAssertTrue(app.staticTexts["Ikuti senyamannya saja."].waitForExistence(timeout: 10))
    }

    /// R2: sesi bisa diakhiri kapan saja, dan tanggapan bisa dilewati.
    @MainActor
    func testSesiBisaDiakhiriDanDilewati() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["Amati sekitar"].waitForExistence(timeout: 20))
        app.buttons["Amati sekitar"].tap()
        XCTAssertTrue(app.buttons["Selesai"].waitForExistence(timeout: 10))
        app.buttons["Selesai"].tap()
        let lewati = app.buttons["Lewati"]
        XCTAssertTrue(lewati.waitForExistence(timeout: 10))
        if !lewati.isHittable { app.swipeUp() }
        lewati.tap()
        XCTAssertTrue(app.buttons["Atur napas"].waitForExistence(timeout: 10))
    }
}
