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

    @MainActor
    private var entryScreen: XCUIElement {
        app.descendants(matching: .any)["entry-screen"]
    }

    @MainActor
    private var headOfTheEntry: XCUIElement {
        entryScreen.descendants(matching: .any)["head"]
    }

    @MainActor
    private func saveTheVertexAndOpenTheEntry() {
        recordTheVertex()
        app.buttons["pattern-save"].tap()
        XCTAssertTrue(app.staticTexts["還沒選擇位置"].waitForExistence(timeout: 5))
        openTheEntry()
    }

    @MainActor
    private func openTheEntry() {
        app.buttons["open-diary"].tap()
        let entry = app.buttons["entry"].firstMatch
        XCTAssertTrue(entry.waitForExistence(timeout: 5))
        entry.tap()
        XCTAssertTrue(app.staticTexts["entry-summary"].waitForExistence(timeout: 30))
    }

    @MainActor
    func testASavedEntryIsStillThereAfterTheAppStartsAgain() {
        app.terminate()
        app.launchArguments = ["-temporaryDiaryName", UUID().uuidString]
        app.launch()
        XCTAssertTrue(app.buttons["open-pattern"].waitForExistence(timeout: 30))
        recordTheVertex()
        app.buttons["pattern-save"].tap()
        XCTAssertTrue(app.staticTexts["還沒選擇位置"].waitForExistence(timeout: 5))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["open-diary"].waitForExistence(timeout: 30))
        openTheEntry()
        XCTAssertEqual(app.staticTexts["entry-summary"].label, "表層：頭頂")
    }

    @MainActor
    func testATapOnTheHeadOfASavedEntryChangesNothing() {
        saveTheVertexAndOpenTheEntry()
        sleep(2)
        headOfTheEntry.tap()
        sleep(1)
        XCTAssertEqual(app.staticTexts["entry-summary"].label, "表層：頭頂")
        XCTAssertFalse(app.staticTexts["focus-title"].exists)
    }

    @MainActor
    func testAVerticalDragTurnsTheHeadOfAnEntryAndKeepsTheScreenOpen() {
        saveTheVertexAndOpenTheEntry()
        sleep(2)
        let placeOfTheHead = headOfTheEntry.frame
        let low = headOfTheEntry.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.65))
        let high = headOfTheEntry.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4))
        low.press(forDuration: 0.05, thenDragTo: high)
        sleep(1)
        XCTAssertEqual(headOfTheEntry.frame, placeOfTheHead)
        app.buttons["entry-edit"].tap()
        headOfTheEntry.coordinate(withNormalizedOffset: CGVector(dx: 0.55, dy: 0.5)).tap()
        let summary = entryScreen.staticTexts["selected"]
        let hasPoint = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label CONTAINS %@ AND NOT label CONTAINS %@", "（點）", "頭頂（點）"), object: summary)
        XCTAssertEqual(XCTWaiter().wait(for: [hasPoint], timeout: 5), .completed, "summary is \(summary.label)")
    }

    @MainActor
    func testAnEditedLocationIsInTheSavedEntry() {
        saveTheVertexAndOpenTheEntry()
        app.buttons["entry-edit"].tap()
        entryScreen.buttons["chip-templeLeft"].tap()
        app.buttons["entry-next"].tap()
        XCTAssertTrue(app.buttons["pattern-save"].waitForExistence(timeout: 5))
        app.buttons["pattern-save"].tap()
        let summary = app.staticTexts["entry-summary"]
        XCTAssertTrue(summary.waitForExistence(timeout: 5))
        XCTAssertEqual(summary.label, "表層：左太陽穴、頭頂")
    }

    @MainActor
    func testCancelKeepsTheSavedEntry() {
        saveTheVertexAndOpenTheEntry()
        app.buttons["entry-edit"].tap()
        entryScreen.buttons["chip-templeLeft"].tap()
        app.buttons["entry-cancel"].tap()
        let summary = app.staticTexts["entry-summary"]
        XCTAssertTrue(summary.waitForExistence(timeout: 5))
        XCTAssertEqual(summary.label, "表層：頭頂")
    }
}
