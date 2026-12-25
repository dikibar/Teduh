import XCTest

/// R6: saat tertutup, angka tubuh tidak ada di pohon aksesibilitas, jadi VoiceOver pun tidak membacanya.
final class AngkaTertutupUITests: XCTestCase {
    @MainActor
    func testAngkaDetakHanyaAdaSetelahDibuka() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-layar", "detailTertutup"]
        app.launch()

        let buka = app.buttons["Lihat data tubuh"]
        XCTAssertTrue(buka.waitForExistence(timeout: 10))
        XCTAssertEqual(elemenAngka(app).count, 0)

        buka.tap()
        XCTAssertTrue(elemenAngka(app).firstMatch.waitForExistence(timeout: 5))

        let tutup = app.buttons["Sembunyikan angka"]
        for _ in 0..<4 where !tutup.isHittable { app.swipeUp() }
        tutup.tap()
        XCTAssertTrue(buka.waitForExistence(timeout: 5))
        XCTAssertEqual(elemenAngka(app).count, 0)
    }

    @MainActor
    private func elemenAngka(_ app: XCUIApplication) -> XCUIElementQuery {
        app.descendants(matching: .any).matching(
            NSPredicate(
                format: "label CONTAINS 'bpm' OR label CONTAINS '84' OR value CONTAINS '84'"
            ))
    }
}
