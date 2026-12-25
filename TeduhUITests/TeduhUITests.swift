import XCTest

final class TeduhUITests: XCTestCase {
    @MainActor
    func testHariIniTampilSaatKosong() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.staticTexts["Belum ada momen"].waitForExistence(timeout: 10))
    }
}
