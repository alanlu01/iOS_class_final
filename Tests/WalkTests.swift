import XCTest

final class WalkTests: XCTestCase {
  @MainActor func testGuestLoginEntry() {
    let app = XCUIApplication()
    app.launchArguments = ["-owner", UUID().uuidString]
    app.launch()
    XCTAssertTrue(app.buttons["city0"].waitForExistence(timeout: 20))
    app.tabBars.buttons.element(boundBy: 3).tap()
    XCTAssertTrue(app.textFields["email"].waitForExistence(timeout: 6))
  }

  @MainActor func testEmailAccount() async throws {
    let url = URL(string: "http://127.0.0.1:9099/")!
    guard let (_, response) = try? await URLSession.shared.data(from: url),
      (response as? HTTPURLResponse)?.statusCode == 200
    else {
      throw XCTSkip("Start Firebase Auth Emulator on port 9099 for this test")
    }
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launchArguments = ["-authEmulator", "-language", "繁體中文"]
    let email = "walk" + UUID().uuidString.prefix(8).lowercased() + "@example.com"
    let password = "walk12345"
    func selectTab(_ index: Int) {
      let tab = app.tabBars.buttons.element(boundBy: index)
      XCTAssertTrue(tab.wait(for: \.isHittable, toEqual: true, timeout: 12))
      tab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
      if !tab.isSelected { tab.tap() }
      XCTAssertTrue(tab.isSelected)
    }
    func settings() {
      XCTAssertTrue(app.buttons["city0"].waitForExistence(timeout: 25))
      selectTab(3)
    }
    func enter(_ address: String) {
      let field = app.textFields["email"]
      field.tap()
      field.typeText(address)
      let secure = app.secureTextFields["password"]
      secure.tap()
      secure.typeText(password + "\n")
      XCTAssertTrue(app.buttons["logout"].waitForExistence(timeout: 12))
      // Relaunch before visiting the journal to check the persisted session
      // without saving test credentials in the system password manager.
      app.terminate()
      app.launch()
      XCTAssertTrue(app.buttons["city0"].waitForExistence(timeout: 25))
    }
    app.launch()
    settings()
    if app.buttons["logout"].exists { app.buttons["logout"].tap() }
    app.buttons["註冊"].tap()
    enter(email)
    XCTAssertTrue(app.buttons["begin"].waitForExistence(timeout: 25))
    if !app.buttons["begin"].isHittable { app.swipeUp() }
    app.buttons["begin"].tap()
    XCTAssertTrue(app.buttons["close"].waitForExistence(timeout: 10))
    app.buttons["close"].tap()
    app.terminate()
    app.launch()
    settings()
    XCTAssertTrue(app.buttons["logout"].waitForExistence(timeout: 8))
    app.buttons["logout"].tap()
    XCTAssertTrue(app.textFields["email"].waitForExistence(timeout: 5))
    app.buttons["註冊"].tap()
    enter("second" + email)
    selectTab(2)
    XCTAssertTrue(app.staticTexts["走過的路，會收在這裡。"].waitForExistence(timeout: 5))
    XCTAssertFalse(app.buttons["journalItem"].exists)
    selectTab(3)
    app.buttons["logout"].tap()
    enter(email)
    selectTab(2)
    XCTAssertTrue(app.buttons["journalItem"].waitForExistence(timeout: 5))
    selectTab(3)
    app.buttons["logout"].tap()
    app.textFields["email"].tap()
    app.textFields["email"].typeText(email)
    if !app.buttons["resetPassword"].isHittable { app.swipeUp() }
    app.buttons["resetPassword"].tap()
    XCTAssertTrue(app.staticTexts["authMessage"].waitForExistence(timeout: 10))
    XCTAssertTrue(app.staticTexts["authMessage"].label.contains("重設信"))
  }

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
    if !app.buttons["begin"].isHittable { app.swipeUp() }
    app.buttons["begin"].tap()
    XCTAssertTrue(app.staticTexts["stop"].waitForExistence(timeout: 8))
    let note = app.descendants(matching: .any)["note"]
    note.tap()
    note.typeText("Blue")
    app.buttons["close"].tap()
    app.terminate()
    app.launch()
    XCTAssertTrue(app.buttons["begin"].waitForExistence(timeout: 10))
    if !app.buttons["begin"].isHittable { app.swipeUp() }
    app.buttons["begin"].tap()
    XCTAssertTrue(app.buttons["next"].waitForExistence(timeout: 6))
    for _ in 0..<3 { app.buttons["next"].tap() }
    XCTAssertTrue(app.buttons["export"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.staticTexts["Blue"].exists)
    Thread.sleep(forTimeInterval: 5)
    capture("Journal")
    app.buttons["pdf"].tap()
    XCTAssertTrue(app.descendants(matching: .any)["sharePDF"].waitForExistence(timeout: 6))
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
    capture("Offline")
    let first = stop.label
    let next = app.buttons["next"]
    if !next.isHittable { app.swipeUp() }
    next.tap()
    let before = stop.label
    let coordinates = app.staticTexts["sceneStop"].label
    XCTAssertNotEqual(first, before)
    app.buttons["reroute"].tap()
    let after = stop.label
    XCTAssertNotEqual(after, before)
    XCTAssertNotEqual(after, first)
    XCTAssertNotEqual(app.staticTexts["sceneStop"].label, coordinates)
    let replacement = app.staticTexts["sceneStop"].label
    app.buttons["close"].tap()
    app.terminate()
    app.launch()
    XCTAssertTrue(app.buttons["resumeDrift"].waitForExistence(timeout: 15))
    app.buttons["resumeDrift"].tap()
    XCTAssertTrue(stop.waitForExistence(timeout: 6))
    XCTAssertEqual(stop.label, after)
    XCTAssertEqual(app.staticTexts["sceneStop"].label, replacement)
    for _ in 0..<2 {
      if !next.isHittable { app.swipeUp() }
      next.tap()
    }
    XCTAssertTrue(app.buttons["export"].waitForExistence(timeout: 6))
    app.swipeUp()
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
    XCTAssertTrue(app.buttons["next"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.staticTexts["sceneStop"].exists)
    Thread.sleep(forTimeInterval: 6)
    capture("FirstStop")
  }

  @MainActor private func capture(_ name: String) {
    let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }
}

extension WalkTests {
  @MainActor func testLongWalk() {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launchArguments = ["-owner", UUID().uuidString, "-testOffline"]
    app.launch()
    XCTAssertTrue(app.buttons["city2"].waitForExistence(timeout: 20))
    app.buttons["city2"].tap()
    app.buttons["drift"].tap()
    app.buttons["180 分"].tap()
    let generate = app.buttons["generate"]
    if !generate.isHittable { app.swipeUp() }
    generate.tap()
    XCTAssertTrue(app.buttons["reveal"].waitForExistence(timeout: 10))
    app.buttons["reveal"].tap()
    XCTAssertTrue(app.buttons["next"].waitForExistence(timeout: 8))
    for i in 0..<8 {
      if i == 6 { capture("Eight") }
      app.buttons["next"].tap()
    }
    XCTAssertTrue(app.buttons["pdf"].waitForExistence(timeout: 6))
    app.buttons["pdf"].tap()
    XCTAssertTrue(app.descendants(matching: .any)["sharePDF"].waitForExistence(timeout: 6))
  }
}
