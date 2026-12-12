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
