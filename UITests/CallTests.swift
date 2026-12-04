import XCTest

final class CallTests: XCTestCase {
    func testCallSongEncoreAndHangUp() {
        let app = XCUIApplication()
        app.launchArguments = ["--tap-walkthrough"]
        app.launch()
        app.buttons["Call Santa"].tap()
        XCTAssertTrue(app.staticTexts["Pip the elf"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["Santa"].waitForExistence(timeout: 25))
        for number in 1...3 {
            XCTAssertTrue(app.staticTexts["Santa · \(number) of 3"].waitForExistence(timeout: 35))
            app.buttons["answer-1"].tap()
        }
        XCTAssertTrue(app.staticTexts["O Christmas Tree"].waitForExistence(timeout: 20))
        let yes = app.buttons["answer-0"]
        XCTAssertTrue(yes.waitForExistence(timeout: 60))
        yes.tap()
        XCTAssertTrue(app.staticTexts["Santa · 1 of 3"].waitForExistence(timeout: 15))
        app.buttons["Hang up"].tap()
        XCTAssertTrue(app.buttons["Call Santa"].exists)
    }
}
