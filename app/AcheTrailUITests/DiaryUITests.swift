import XCTest

final class DiaryUITests: XCTestCase {
    private var app: XCUIApplication!

    @MainActor
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-temporaryDiary", "YES"]
        app.launch()
        XCTAssertTrue(app.buttons["open-pattern"].waitForExistence(timeout: 30))
    }

    @MainActor
    private func recordTheVertex() {
        app.buttons["chip-vertex"].tap()
        app.buttons["open-pattern"].tap()
        XCTAssertTrue(app.buttons["quality-throbbing"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testThePatternNeedsALocationFirst() {
        XCTAssertFalse(app.buttons["open-pattern"].isEnabled)
        app.buttons["chip-vertex"].tap()
        XCTAssertTrue(app.buttons["open-pattern"].isEnabled)
    }

    @MainActor
    func testASavedPatternIsInTheDiaryAndTheNextRecordStartsEmpty() {
        recordTheVertex()
        app.buttons["quality-throbbing"].tap()
        XCTAssertTrue(app.buttons["quality-throbbing"].isSelected)
        XCTAssertFalse(app.buttons["quality-stabbing"].isSelected)
        app.buttons["pattern-save"].tap()
        XCTAssertTrue(app.staticTexts["還沒選擇位置"].waitForExistence(timeout: 5))
        app.buttons["open-diary"].tap()
        let entry = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@ AND label CONTAINS %@", "表層：頭頂", "性質：搏動")).firstMatch
        XCTAssertTrue(entry.waitForExistence(timeout: 5))
    }

    @MainActor
    func testBackKeepsTheAnswersAndSavesNothing() {
        recordTheVertex()
        app.buttons["quality-burning"].tap()
        app.buttons["pattern-back"].tap()
        XCTAssertTrue(app.buttons["open-diary"].waitForExistence(timeout: 5))
        app.buttons["open-diary"].tap()
        XCTAssertTrue(app.staticTexts["還沒有紀錄"].waitForExistence(timeout: 5))
        app.buttons["diary-done"].tap()
        app.buttons["open-pattern"].tap()
        XCTAssertTrue(app.buttons["quality-burning"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["quality-burning"].isSelected)
    }
}
