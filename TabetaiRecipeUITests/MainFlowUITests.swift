import XCTest

/// 見本レシピを使い、AIを呼ばずに、主な操作を通しで確認する。
final class MainFlowUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        continueAfterFailure = false
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    func testCreateCookAndSave() {
        app.launchArguments = ["--sample-recipe"]
        app.launch()
        let create = app.buttons["レシピを作る"]
        XCTAssertTrue(create.waitForExistence(timeout: 20))
        capture("01-create")

        app.buttons["とろとろのオムライス"].tap()
        create.tap()

        let approve = app.buttons["同意してレシピを作る"]
        XCTAssertTrue(approve.waitForExistence(timeout: 5))
        capture("02-consent")
        approve.tap()

        let cook = app.buttons["調理を始める"]
        XCTAssertTrue(cook.waitForExistence(timeout: 15))
        capture("03-recipe")

        app.buttons["保存する"].tap()
        XCTAssertTrue(app.buttons["保存を取り消す"].waitForExistence(timeout: 5))

        app.swipeUp()
        capture("04-ingredients")
        app.swipeUp()
        capture("05-steps")
        app.swipeDown()
        app.swipeDown()
        app.swipeDown()

        cook.tap()
        let next = app.buttons["次へ"]
        XCTAssertTrue(next.waitForExistence(timeout: 5))
        next.tap()
        XCTAssertTrue(app.buttons["6分タイマー"].waitForExistence(timeout: 5))
        app.buttons["6分タイマー"].tap()
        let allow = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.buttons.element(boundBy: 1)
        if allow.waitForExistence(timeout: 5) { allow.tap() }
        XCTAssertTrue(app.buttons["リセット"].waitForExistence(timeout: 5))
        capture("06-cook")
        next.tap()
        next.tap()
        app.buttons["できあがり"].tap()

        XCTAssertTrue(app.buttons["レシピ帳"].waitForExistence(timeout: 5))
        app.buttons["レシピ帳"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["保存したレシピ"].waitForExistence(timeout: 5))
        capture("07-book")
    }

    @MainActor
    func testDarkModeWithLargeText() {
        XCUIDevice.shared.appearance = .dark
        defer { XCUIDevice.shared.appearance = .light }
        app.launchArguments = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"]
        app.launch()
        XCTAssertTrue(app.buttons["レシピを作る"].waitForExistence(timeout: 20))
        capture("08-dark-large-text")
    }
}
