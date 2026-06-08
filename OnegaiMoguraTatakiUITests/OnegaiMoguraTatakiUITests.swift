import XCTest

final class OnegaiMoguraTatakiUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override func tearDownWithError() throws {
        app = nil
    }

    func testPrimaryScreensLaunch() throws {
        assertScreen(route: "mode", contains: "モード")
        assertScreen(route: "stage", contains: "かんたんステージ")
        assertScreen(route: "game1", contains: "スコア")
        assertScreen(route: "result", contains: "しんきろく！")
    }

    func testParentGateUsesMultiplicationChallenge() throws {
        launch(route: "parentGate")

        XCTAssertTrue(app.staticTexts["保護者確認"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS '×'")).firstMatch.exists)
        XCTAssertTrue(app.staticTexts["ここを3秒長押し"].exists)
        XCTAssertTrue(app.textFields["答え"].exists)
    }

    func testGameStopMenuLaunchesFromE2EState() throws {
        app = XCUIApplication()
        app.launchArguments = ["--e2e-route", "game1", "--e2e-stop-menu"]
        app.launch()

        XCTAssertTrue(app.staticTexts["ストップ"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.buttons["つづける"].exists)
        XCTAssertTrue(app.buttons["ステージをえらぶ"].exists)
        XCTAssertTrue(app.buttons["ホームへ"].exists)
    }

    private func assertScreen(route: String, contains label: String) {
        launch(route: route)
        XCTAssertTrue(app.staticTexts[label].waitForExistence(timeout: 4), "Missing \(label) on route \(route)")
    }

    private func launch(route: String) {
        app = XCUIApplication()
        app.launchArguments = ["--e2e-route", route]
        app.launch()
    }
}
