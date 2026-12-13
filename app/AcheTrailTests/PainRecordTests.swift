import Testing
@testable import AcheTrail

struct PainRecordTests {
    static let leftTemple: (azimuth: Float, elevation: Float) = (62, 14)
    static let leftForehead: (azimuth: Float, elevation: Float) = (20, 25)
    static let nose: (azimuth: Float, elevation: Float) = (0, -10)

    func record(with places: [(azimuth: Float, elevation: Float)]) -> PainRecord {
        var record = PainRecord()
        for place in places {
            record.tapHead(azimuth: place.azimuth, elevation: place.elevation)
        }
        return record
    }

    @Test func aNewRecordIsEmpty() {
        #expect(PainRecord().isEmpty)
        #expect(Copy.summary(of: PainRecord()) == "還沒選擇位置")
    }

    @Test func aTapOnTheHeadAddsASurfacePointAtThatPlaceAndFocusesIt() {
        let record = record(with: [PainRecordTests.leftTemple])
        #expect(record.points.count == 1)
        #expect(record.points[0].azimuth == 62)
        #expect(record.points[0].elevation == 14)
        #expect(record.points[0].depths == [.surface])
        #expect(record.focus == .point(record.points[0].id))
        #expect(Copy.summary(of: record) == "表層：左太陽穴（點）")
    }

    @Test func aTapOutsideEveryRegionAddsNothing() {
        #expect(record(with: [PainRecordTests.nose]).isEmpty)
    }

    @Test func aTapOnTheFocusedPointRemovesIt() {
        let record = record(with: [PainRecordTests.leftTemple, (63, 15)])
        #expect(record.isEmpty)
        #expect(record.focus == nil)
    }

    @Test func aTapNearAnotherPointFocusesItAndKeepsBothPoints() {
        let record = record(with: [PainRecordTests.leftTemple, PainRecordTests.leftForehead, (63, 15)])
        #expect(record.points.count == 2)
        #expect(record.focus == .point(record.points[0].id))
    }

    @Test func aTapFartherThanTheReachAddsASecondPoint() {
        let record = record(with: [PainRecordTests.leftTemple, (74, 14)])
        #expect(record.points.count == 2)
        #expect(Copy.summary(of: record) == "表層：左太陽穴（2 點）")
    }

    @Test func aSmallerReachSeparatesPointsThatAreCloseTogether() {
        var record = record(with: [PainRecordTests.leftTemple])
        record.tapHead(azimuth: 66, elevation: 14, reachDegrees: PainRecord.reachDegrees / 2.6)
        #expect(record.points.count == 2)
    }

    @Test func thePointInFocusCanBeAtTheSurfaceAndDeepAtTheSameTime() {
        var record = record(with: [PainRecordTests.leftTemple])
        record.toggleFocus(.deep)
        #expect(record.points[0].depths == [.surface, .deep])
        #expect(Copy.summary(of: record) == "表層：左太陽穴（點）\n深層：左太陽穴（點）")
    }

    @Test func thePointInFocusCanBeDeepOnly() {
        var record = record(with: [PainRecordTests.leftTemple])
        record.toggleFocus(.deep)
        record.toggleFocus(.surface)
        #expect(record.points[0].depths == [.deep])
        #expect(Copy.summary(of: record) == "深層：左太陽穴（點）")
    }

    @Test func aPointWithNoDepthIsRemoved() {
        var record = record(with: [PainRecordTests.leftTemple])
        record.toggleFocus(.surface)
        #expect(record.isEmpty)
        #expect(record.focus == nil)
    }

    @Test func removeDeletesOnlyThePointInFocus() {
        var record = record(with: [PainRecordTests.leftTemple, PainRecordTests.leftForehead])
        record.removeFocus()
        #expect(record.points.count == 1)
        #expect(record.points[0].region == .templeLeft)
    }

    @Test func aRegionButtonSelectsTheFullRegionAtTheSurfaceAndFocusesIt() {
        var record = PainRecord()
        record.tap(.vertex)
        #expect(record.depths(of: .vertex) == [.surface])
        #expect(record.focus == .region(.vertex))
        #expect(Copy.summary(of: record) == "表層：頭頂")
    }

    @Test func theRegionInFocusCanBeAtBothDepths() {
        var record = PainRecord()
        record.tap(.vertex)
        record.toggleFocus(.deep)
        #expect(record.depths(of: .vertex) == [.surface, .deep])
        #expect(Copy.summary(of: record) == "表層：頭頂\n深層：頭頂")
    }

    @Test func aSecondTapOnTheRegionInFocusRemovesIt() {
        var record = PainRecord()
        record.tap(.vertex)
        record.tap(.vertex)
        #expect(record.isEmpty)
    }

    @Test func aTapOnASelectedRegionThatIsNotInFocusOnlyFocusesIt() {
        var record = PainRecord()
        record.tap(.vertex)
        record.tap(.orbitLeft)
        record.tap(.vertex)
        #expect(record.focus == .region(.vertex))
        #expect(record.depths(of: .vertex) == [.surface])
        #expect(record.depths(of: .orbitLeft) == [.surface])
    }

    @Test func theWholeHeadSelectsEveryRegionAndCanBeAtBothDepths() {
        var record = PainRecord()
        record.tapWholeHead()
        #expect(record.focus == .wholeHead)
        #expect(Copy.summary(of: record) == "表層：整個頭")
        record.toggleFocus(.deep)
        #expect(Copy.summary(of: record) == "表層：整個頭\n深層：整個頭")
        record.tapWholeHead()
        #expect(record.isEmpty)
    }

    @Test func theSummaryListsFullRegionsBeforePoints() {
        var record = record(with: [PainRecordTests.leftForehead])
        record.tap(.occiputRight)
        #expect(Copy.summary(of: record) == "表層：右後腦、左前額（點）")
    }

    @Test func clearRemovesPointsAndRegions() {
        var record = record(with: [PainRecordTests.leftTemple])
        record.tap(.vertex)
        record.clear()
        #expect(record.isEmpty)
        #expect(record.focus == nil)
    }

    @Test func theTitleOfTheFocusNamesThePlace() {
        var record = record(with: [PainRecordTests.leftTemple])
        #expect(record.focus.map { Copy.title(of: $0, in: record) } == "左太陽穴的痛點")
        record.tap(.vertex)
        #expect(record.focus.map { Copy.title(of: $0, in: record) } == "頭頂整區")
        record.tapWholeHead()
        #expect(record.focus.map { Copy.title(of: $0, in: record) } == "整個頭")
    }
}

struct PainIntensityTests {
    static let leftTemple: (azimuth: Float, elevation: Float) = (62, 14)

    @Test func aHoldStartsAtMildAfterAShortTime() {
        #expect(PainIntensity.mild.secondsToHold == 0.35)
    }

    @Test func eachHigherIntensityNeedsALongerHold() {
        #expect(abs(PainIntensity.moderate.secondsToHold - 0.95) < 0.0001)
        #expect(abs(PainIntensity.severe.secondsToHold - 1.55) < 0.0001)
    }

    @Test func aTapPutsAMildPointThatDoesNotPulse() {
        var record = PainRecord()
        record.tapHead(azimuth: 62, elevation: 14)
        #expect(record.points[0].intensity == .mild)
        #expect(record.points[0].pulseSeconds == nil)
    }

    @Test func aHoldOnAnEmptyPlacePutsAMildPointAndFocusesIt() throws {
        var record = PainRecord()
        let began = record.holdHead(azimuth: 62, elevation: 14)
        #expect(began)
        try #require(record.points.count == 1)
        #expect(record.points[0].intensity == .mild)
        #expect(record.focus == .point(record.points[0].id))
    }

    @Test func aHoldOutsideAllRegionsPutsNoPoint() {
        var record = PainRecord()
        let began = record.holdHead(azimuth: 0, elevation: -10)
        #expect(!began)
        #expect(record.isEmpty)
    }

    @Test func aHoldOnAPointInFocusKeepsThePointAndStartsAgainFromMild() {
        var record = PainRecord()
        record.tapHead(azimuth: 62, elevation: 14)
        record.setFocusIntensity(.severe)
        record.holdHead(azimuth: 63, elevation: 14)
        #expect(record.points.count == 1)
        #expect(record.points[0].intensity == .mild)
        #expect(record.focus == .point(record.points[0].id))
    }

    @Test func aHoldOnAPointThatIsNotInFocusFocusesIt() {
        var record = PainRecord()
        record.tapHead(azimuth: 62, elevation: 14)
        record.tapHead(azimuth: 20, elevation: 25)
        record.holdHead(azimuth: 62, elevation: 14)
        #expect(record.points.count == 2)
        #expect(record.focus == .point(record.points[0].id))
    }

    @Test func aCanceledHoldOnAnEmptyPlaceRemovesThePoint() {
        var record = PainRecord()
        record.holdHead(azimuth: 62, elevation: 14)
        record.setFocusIntensity(.severe)
        record.cancelHold()
        #expect(record == PainRecord())
    }

    @Test func aCanceledHoldOnAPointGivesBackItsIntensityAndTheFocus() {
        var record = PainRecord()
        record.tapHead(azimuth: 62, elevation: 14)
        record.setFocusIntensity(.severe)
        record.tapHead(azimuth: 20, elevation: 25)
        let before = record
        record.holdHead(azimuth: 62, elevation: 14)
        record.cancelHold()
        #expect(record == before)
        #expect(record.points[0].intensity == .severe)
        #expect(record.focus == .point(record.points[1].id))
    }

    @Test func aCancelAfterTheHoldEndsKeepsThePoint() {
        var record = PainRecord()
        record.holdHead(azimuth: 62, elevation: 14)
        record.setFocusIntensity(.moderate)
        record.endHold()
        record.cancelHold()
        #expect(record.points.count == 1)
        #expect(record.focusedPoint?.intensity == .moderate)
    }

    @Test func theIntensityOfThePointInFocusCanChange() {
        var record = PainRecord()
        record.holdHead(azimuth: 62, elevation: 14)
        record.setFocusIntensity(.moderate)
        #expect(record.focusedPoint?.intensity == .moderate)
    }

    @Test func aRegionInFocusHasNoIntensityAndNoPulse() {
        var record = PainRecord()
        record.tap(.vertex)
        record.setFocusIntensity(.severe)
        record.setFocusPulse(seconds: 0.8)
        #expect(record.focusedPoint == nil)
        #expect(record.points.isEmpty)
    }

    @Test func thePulseOfThePointInFocusCanStartAndStop() {
        var record = PainRecord()
        record.tapHead(azimuth: 62, elevation: 14)
        record.setFocusPulse(seconds: 0.8)
        #expect(record.focusedPoint?.pulseSeconds == 0.8)
        record.setFocusPulse(seconds: nil)
        #expect(record.focusedPoint?.pulseSeconds == nil)
    }
}

struct PainPulseTests {
    @Test func oneTapGivesNoPulse() {
        #expect(PainPulse.seconds(fromTapsAt: []) == nil)
        #expect(PainPulse.seconds(fromTapsAt: [10]) == nil)
    }

    @Test func twoTapsGiveTheTimeBetweenThem() {
        let seconds = PainPulse.seconds(fromTapsAt: [10, 10.8])
        #expect(abs((seconds ?? 0) - 0.8) < 0.0001)
    }

    @Test func moreTapsGiveTheMeanTimeBetweenThem() {
        let seconds = PainPulse.seconds(fromTapsAt: [10, 11, 11.5])
        #expect(abs((seconds ?? 0) - 0.75) < 0.0001)
    }

    @Test func onlyTheLastFourGapsCount() {
        let seconds = PainPulse.seconds(fromTapsAt: [0, 1.9, 2.9, 3.9, 4.9, 5.9])
        #expect(abs((seconds ?? 0) - 1) < 0.0001)
    }

    @Test func aTapAfterALongStopStopsThePulse() {
        #expect(PainPulse.seconds(fromTapsAt: [10, 10.8, 15]) == nil)
    }

    @Test func tapsAfterALongStopStartANewPulse() {
        let seconds = PainPulse.seconds(fromTapsAt: [10, 10.8, 15, 15.5])
        #expect(abs((seconds ?? 0) - 0.5) < 0.0001)
    }

    @Test func veryFastTapsGiveTheShortestPulse() {
        #expect(PainPulse.seconds(fromTapsAt: [10, 10.05]) == PainPulse.shortestSeconds)
    }
}
