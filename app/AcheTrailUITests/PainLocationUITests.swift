import XCTest

final class PainLocationUITests: XCTestCase {
    private var app: XCUIApplication!

    @MainActor
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        XCTAssertTrue(head.waitForExistence(timeout: 30))
        XCTAssertTrue(app.staticTexts["還沒選擇位置"].waitForExistence(timeout: 30))
        sleep(2)
    }

    @MainActor
    private var head: XCUIElement {
        app.descendants(matching: .any)["head"]
    }

    @MainActor
    private func point(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
        head.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y))
    }

    @MainActor
    private func expectSummary(_ text: String, file: StaticString = #filePath, line: UInt = #line) {
        let summary = app.staticTexts["selected"]
        let matches = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label == %@", text), object: summary)
        XCTAssertEqual(XCTWaiter().wait(for: [matches], timeout: 5), .completed, "summary is \(summary.label), not \(text)", file: file, line: line)
    }

    @MainActor
    func testATapOnTheViewersRightOfTheForeheadPutsASurfacePointOnTheLeftForehead() {
        point(0.58, 0.28).tap()
        expectSummary("表層：左前額（點）")
        XCTAssertEqual(app.staticTexts["focus-title"].label, "左前額的痛點")
    }

    @MainActor
    func testASecondTapOnTheSamePlaceRemovesThePoint() {
        point(0.58, 0.28).tap()
        expectSummary("表層：左前額（點）")
        point(0.58, 0.28).tap()
        expectSummary("還沒選擇位置")
    }

    @MainActor
    func testATapOnTheNosePutsNoPoint() {
        point(0.5, 0.47).tap()
        sleep(1)
        expectSummary("還沒選擇位置")
    }

    @MainActor
    func testFromTheBackTheViewersRightIsThePatientsRight() {
        app.buttons["view-back"].tap()
        sleep(1)
        point(0.60, 0.30).tap()
        expectSummary("表層：右後腦（點）")
    }

    @MainActor
    func testADragTurnsTheHeadAndPutsNoPoint() {
        point(0.70, 0.45).press(forDuration: 0.05, thenDragTo: point(0.295, 0.45))
        sleep(1)
        expectSummary("還沒選擇位置")
    }

    @MainActor
    func testAfterADragToTheLeftATapInFrontOfTheEarPutsAPointOnTheLeftTemple() {
        point(0.70, 0.45).press(forDuration: 0.05, thenDragTo: point(0.295, 0.45))
        sleep(1)
        point(0.42, 0.33).tap()
        expectSummary("表層：左太陽穴（點）")
    }

    @MainActor
    func testThePointInFocusCanBeAtTheSurfaceAndDeepAtTheSameTime() {
        point(0.58, 0.28).tap()
        app.buttons["depth-deep"].tap()
        expectSummary("表層：左前額（點）\n深層：左前額（點）")
        app.buttons["depth-surface"].tap()
        expectSummary("深層：左前額（點）")
    }

    @MainActor
    func testAPointWithNoDepthIsRemoved() {
        point(0.58, 0.28).tap()
        app.buttons["depth-surface"].tap()
        expectSummary("還沒選擇位置")
        XCTAssertFalse(app.buttons["depth-surface"].exists)
    }

    @MainActor
    func testTheRemoveButtonDeletesThePointInFocus() {
        point(0.58, 0.28).tap()
        app.buttons["focus-remove"].tap()
        expectSummary("還沒選擇位置")
    }

    @MainActor
    func testTwoPointsOnTwoSidesOfTheForeheadAreListedInAFixedOrder() {
        point(0.42, 0.28).tap()
        expectSummary("表層：右前額（點）")
        point(0.58, 0.28).tap()
        expectSummary("表層：左前額（點）、右前額（點）")
    }

    @MainActor
    func testARegionButtonSelectsTheFullRegionAndClearRemovesAll() {
        app.buttons["chip-vertex"].tap()
        expectSummary("表層：頭頂")
        app.buttons["depth-deep"].tap()
        expectSummary("表層：頭頂\n深層：頭頂")
        app.buttons["clear"].tap()
        expectSummary("還沒選擇位置")
    }

    @MainActor
    func testTheWholeHeadButtonSelectsEveryRegionAndASecondTapRemovesThem() {
        app.buttons["chip-wholeHead"].tap()
        expectSummary("表層：整個頭")
        app.buttons["chip-wholeHead"].tap()
        expectSummary("還沒選擇位置")
    }

    @MainActor
    private func expectIntensity(_ text: String, file: StaticString = #filePath, line: UInt = #line) {
        let intensity = app.staticTexts["focus-intensity"]
        let matches = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label == %@", text), object: intensity)
        XCTAssertEqual(XCTWaiter().wait(for: [matches], timeout: 5), .completed, "intensity is not \(text)", file: file, line: line)
    }

    @MainActor
    func testATapPutsAMildPoint() {
        point(0.58, 0.28).tap()
        expectIntensity("輕")
    }

    @MainActor
    func testALongHoldPutsASeverePointAndTheReleaseKeepsIt() {
        point(0.58, 0.28).press(forDuration: 3)
        expectIntensity("重")
        expectSummary("表層：左前額（點）")
    }

    @MainActor
    func testAShortHoldPutsAMildPoint() {
        point(0.58, 0.28).press(forDuration: 0.55)
        expectIntensity("輕")
    }

    @MainActor
    func testAHoldOfMoreThanOneSecondPutsAModeratePoint() {
        point(0.58, 0.28).press(forDuration: 1.15)
        expectIntensity("中")
    }

    @MainActor
    func testAHoldOnASeverePointKeepsThePointAndStartsAgainFromMild() {
        point(0.58, 0.28).press(forDuration: 3)
        expectIntensity("重")
        point(0.58, 0.28).press(forDuration: 0.55)
        expectIntensity("輕")
        expectSummary("表層：左前額（點）")
    }

    @MainActor
    func testAFingerThatMovesAfterAHoldStartsKeepsThePointAndDoesNotTurnTheHead() {
        point(0.58, 0.28).press(forDuration: 1.2, thenDragTo: point(0.30, 0.28))
        sleep(1)
        expectSummary("表層：左前額（點）")
        point(0.58, 0.28).tap()
        expectSummary("還沒選擇位置")
    }

    @MainActor
    func testTapsOnThePulseButtonSetTheRhythmAndOneLaterTapSetsTheSlowRhythmAgain() {
        point(0.58, 0.28).tap()
        let pulse = app.buttons["focus-pulse"]
        XCTAssertTrue(pulse.waitForExistence(timeout: 5))
        XCTAssertFalse(pulse.isSelected)
        pulse.tap()
        pulse.tap()
        pulse.tap()
        XCTAssertTrue(pulse.isSelected)
        sleep(3)
        pulse.tap()
        XCTAssertFalse(pulse.isSelected)
    }

    @MainActor
    func testARegionInFocusHasNoPulseButton() {
        point(0.58, 0.28).tap()
        XCTAssertTrue(app.buttons["focus-pulse"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["focus-intensity"].exists)
        app.buttons["chip-vertex"].tap()
        expectSummary("表層：頭頂、左前額（點）")
        XCTAssertFalse(app.buttons["focus-pulse"].exists)
        XCTAssertFalse(app.staticTexts["focus-intensity"].exists)
    }

    @MainActor
    func testAPinchOutMakesTheHeadLargerAndDoesNotTurnIt() {
        app.buttons["view-back"].tap()
        sleep(1)
        head.pinch(withScale: 1.8, velocity: 1.5)
        sleep(1)
        XCTAssertTrue(app.buttons["zoom-reset"].waitForExistence(timeout: 5))
        expectSummary("還沒選擇位置")
        point(0.5, 0.35).tap()
        let summary = app.staticTexts["selected"]
        let hasPoint = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label CONTAINS %@", "後腦（點）"), object: summary)
        XCTAssertEqual(XCTWaiter().wait(for: [hasPoint], timeout: 5), .completed, "summary is \(summary.label)")
        app.buttons["zoom-reset"].tap()
        sleep(1)
        XCTAssertFalse(app.buttons["zoom-reset"].exists)
    }
}
