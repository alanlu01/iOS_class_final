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

extension WalkTests {
  @MainActor func testDrift() {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launchArguments = ["-owner", UUID().uuidString, "-testOffline"]
    app.launch()
    XCTAssertTrue(app.buttons["city0"].waitForExistence(timeout: 15))
    app.buttons["city0"].tap()
    app.buttons["drift"].tap()
    let generate = app.buttons["generate"]
    XCTAssertTrue(generate.waitForExistence(timeout: 5))
    if !generate.isHittable { app.swipeUp() }
    generate.tap()
    XCTAssertTrue(app.buttons["reveal"].waitForExistence(timeout: 6))
    app.buttons["reveal"].tap()
    let stop = app.staticTexts["stop"]
    XCTAssertTrue(stop.waitForExistence(timeout: 8))
    let first = stop.label
    let next = app.buttons["next"]
    if !next.isHittable { app.swipeUp() }
    next.tap()
    let before = stop.label
    XCTAssertNotEqual(first, before)
    app.buttons["reroute"].tap()
    let after = stop.label
    XCTAssertNotEqual(after, before)
    XCTAssertNotEqual(after, first)
    app.buttons["close"].tap()
    app.terminate()
    app.launch()
    XCTAssertTrue(app.buttons["resumeDrift"].waitForExistence(timeout: 15))
    app.buttons["resumeDrift"].tap()
    XCTAssertTrue(stop.waitForExistence(timeout: 6))
    XCTAssertEqual(stop.label, after)
    for _ in 0..<2 {
      if !next.isHittable { app.swipeUp() }
      next.tap()
    }
    XCTAssertTrue(app.buttons["export"].waitForExistence(timeout: 6))
    XCTAssertTrue(app.staticTexts["01   " + first].exists)
    XCTAssertTrue(app.staticTexts["02   " + after].exists)
  }
}

extension WalkTests {
  @MainActor func testAutomaticPlanner() {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launchArguments = ["-owner", UUID().uuidString]
    app.launch()
    XCTAssertTrue(app.buttons["city0"].waitForExistence(timeout: 15))
    app.buttons["city0"].tap()
    capture("Home")
    app.buttons["drift"].tap()
    let generate = app.buttons["generate"]
    XCTAssertTrue(generate.waitForExistence(timeout: 5))
    capture("Preferences")
    if !generate.isHittable { app.swipeUp() }
    generate.tap()
    XCTAssertTrue(app.buttons["reveal"].waitForExistence(timeout: 65))
    XCTAssertFalse(app.staticTexts["stop"].exists)
    capture("Plan")
    app.buttons["reveal"].tap()
    XCTAssertTrue(app.buttons["reroute"].waitForExistence(timeout: 8))
    capture("FirstStop")
  }

  @MainActor private func capture(_ name: String) {
    let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }
}
