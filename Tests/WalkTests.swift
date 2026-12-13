import XCTest

final class WalkTests: XCTestCase {
  @MainActor func testWalk() throws {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launchArguments = ["-owner", UUID().uuidString]
    app.launch()
    XCTAssertTrue(app.buttons["city0"].waitForExistence(timeout: 15))
    for i in [1, 2, 3, 4, 0] {
      app.buttons["city\(i)"].tap()
      XCTAssertTrue(app.staticTexts[["TAIPEI", "KAOHSIUNG", "TOKYO", "OSAKA", "NAGOYA"][i]].exists)
    }
    app.buttons["begin"].tap()
    XCTAssertTrue(app.staticTexts["stop"].waitForExistence(timeout: 8))
    let note = app.descendants(matching: .any)["note"]
    note.tap()
    note.typeText("Blue")
    app.buttons["close"].tap()
    app.terminate()
    app.launch()
    XCTAssertTrue(app.buttons["begin"].waitForExistence(timeout: 10))
    app.buttons["begin"].tap()
    XCTAssertTrue(app.buttons["next"].waitForExistence(timeout: 6))
    for _ in 0..<3 { app.buttons["next"].tap() }
    XCTAssertTrue(app.buttons["export"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.staticTexts["Blue"].exists)
    app.buttons["export"].tap()
    XCTAssertTrue(app.descendants(matching: .any)["shareZip"].waitForExistence(timeout: 5))
    app.buttons["close"].tap()
    app.tabBars.buttons.element(boundBy: 3).tap()
    app.buttons["langja"].tap()
    XCTAssertTrue(app.staticTexts["設定"].exists)
    app.buttons["langen"].tap()
    app.tabBars.buttons.element(boundBy: 0).tap()
    XCTAssertTrue(app.staticTexts["From cloth stalls to the river"].exists)
    app.tabBars.buttons.element(boundBy: 3).tap()
    app.buttons["langzh-Hant"].tap()
  }
}
