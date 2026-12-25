import XCTest

final class BerandaUITests: XCTestCase {
    /// Karakter tetangga memindahkan adegan tanpa mengubah pengaturan.
    @MainActor
    func testKarakterTetanggaMembukaTempatnya() {
        let app = buka("beranda")
        XCTAssertTrue(app.buttons["Ke kolam"].waitForExistence(timeout: 10))
        app.buttons["Ke kolam"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Mulai di Watch"].waitForExistence(timeout: 5))
        app.buttons["Ke pohon"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Mulai"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testTempatDanTemaBisaDipilih() {
        let app = buka("beranda")
        XCTAssertTrue(app.buttons["Atur beranda"].waitForExistence(timeout: 10))
        app.buttons["Atur beranda"].tap()
        let teras = app.tombol(berawalan: "Teras")
        XCTAssertTrue(teras.waitForExistence(timeout: 5))
        teras.tap()
        XCTAssertTrue(teras.isSelected)
        app.buttons["Pagi"].tap()
        app.buttons["Simpan"].tap()
        XCTAssertTrue(app.buttons["Putar"].waitForExistence(timeout: 5))
        app.buttons["Ombak"].tap()
        app.tunggu("Ombak pelan")
    }

    @MainActor
    func testTitipanYangSiapBisaDitunda() {
        let app = buka("berandaTitipan")
        app.tunggu("Waktunya buka titipan", 10)
        app.buttons["Besok saja"].tap()
        XCTAssertTrue(app.buttons["Pilih yang lain"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Besok saja"].exists)
    }
}
