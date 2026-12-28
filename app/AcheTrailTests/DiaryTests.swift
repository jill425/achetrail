import Foundation
import Testing
@testable import AcheTrail

@MainActor
struct DiaryTests {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent("diary-test-\(UUID().uuidString)/diary.json")

    func entry(at seconds: Double = 0, qualities: Set<PainQuality> = [], dayBefore: Set<DayBeforeFactor> = []) -> DiaryEntry {
        var record = PainRecord()
        record.tapHead(azimuth: 62, elevation: 14)
        var details = AttackDetails()
        details.pattern.qualities = qualities
        details.dayBefore = dayBefore
        return DiaryEntry(startedAt: Date(timeIntervalSinceReferenceDate: seconds), record: record, details: details)
    }

    func fullEntry() -> DiaryEntry {
        var record = PainRecord()
        record.tapHead(azimuth: 62, elevation: 14)
        record.setFocusIntensity(.severe)
        record.setFocusPulse(seconds: 0.8)
        record.tap(.vertex)
        record.toggleFocus(.deep)
        let details = AttackDetails(
            pattern: PainPattern(qualities: [.throbbing, .stabbing], extent: .patch, edge: .diffuse, timeCourse: .waves),
            autonomicSigns: [.tears],
            otherPlaces: [.shoulder],
            scalpIsTender: true,
            dayBefore: [.poorSleep, .stressDrop]
        )
        return DiaryEntry(startedAt: Date(timeIntervalSinceReferenceDate: 1000), record: record, details: details)
    }

    @Test func aNewDiaryIsEmpty() {
        let diary = DiaryStore(file: file)
        #expect(diary.entries.isEmpty)
        #expect(diary.isReadable)
    }

    @Test func everyFieldOfAnEntryIsTheSameAfterTheAppOpensAgain() throws {
        let entry = fullEntry()
        try DiaryStore(file: file).add(entry)
        #expect(DiaryStore(file: file).entries == [entry])
    }

    @Test func theNewestAttackIsFirst() throws {
        let diary = DiaryStore(file: file)
        try diary.add(entry(at: 200))
        try diary.add(entry(at: 100))
        try diary.add(entry(at: 300))
        #expect(diary.entries.map(\.startedAt.timeIntervalSinceReferenceDate) == [300, 200, 100])
    }

    @Test func aDeletedEntryDoesNotComeBackAfterTheAppOpensAgain() throws {
        let diary = DiaryStore(file: file)
        try diary.add(entry(at: 100))
        try diary.add(entry(at: 200))
        try diary.delete(diary.entries[0].id)
        #expect(DiaryStore(file: file).entries.map(\.startedAt.timeIntervalSinceReferenceDate) == [100])
    }

    @Test func aChangedEntryReplacesTheOldOneAfterTheAppOpensAgain() throws {
        let diary = DiaryStore(file: file)
        let old = entry(at: 100)
        try diary.add(old)
        try diary.add(entry(at: 200))
        var record = old.record
        record.tapHead(azimuth: 20, elevation: 25)
        record.setFocusIntensity(.moderate)
        let changed = DiaryEntry(id: old.id, startedAt: Date(timeIntervalSinceReferenceDate: 300), record: record, details: fullEntry().details)
        try diary.update(changed)
        let entries = DiaryStore(file: file).entries
        #expect(entries.count == 2)
        #expect(entries.first == changed)
    }

    @Test func aChangeToADeletedEntryDoesNotBringItBack() throws {
        let diary = DiaryStore(file: file)
        let old = entry()
        try diary.add(old)
        try diary.delete(old.id)
        try diary.update(old)
        #expect(diary.entries.isEmpty)
    }

    @Test func theRecordOfAnEntryKeepsPlaceDepthIntensityAndPulse() throws {
        let record = fullEntry().record
        try #require(record.points.count == 1)
        #expect(record.points[0].azimuth == 62)
        #expect(record.points[0].elevation == 14)
        #expect(record.points[0].depths == [.surface])
        #expect(record.points[0].intensity == .severe)
        #expect(record.points[0].pulseSeconds == 0.8)
        #expect(record.depths(of: .vertex) == [.surface, .deep])
        #expect(record.focus == nil)
    }

    @Test func aSavedEntryOpensWithItsStrongestPointInFront() {
        var record = PainRecord()
        record.tapHead(azimuth: 62, elevation: 14)
        record.tapHead(azimuth: 150, elevation: 10)
        record.setFocusIntensity(.severe)
        #expect(HeadPose.showing(record) == .facing(azimuth: 150, elevation: 10, duration: 0))
    }

    @Test func aSavedEntryWithOnlyARegionOpensWithThatRegionInFront() {
        var record = PainRecord()
        record.tap(.neckRight)
        #expect(HeadPose.showing(record) == .facing(azimuth: -155, elevation: -30, duration: 0))
    }

    @Test func aSavedPointLowOnTheNeckOpensAtTheLowestAngleOfADrag() {
        var record = PainRecord()
        record.tapHead(azimuth: 150, elevation: -75)
        #expect(HeadPose.showing(record).pitch == HeadPose.pitchRange.lowerBound)
    }

    @Test func aSavedEntryWithTheWholeHeadOpensFromTheFront() {
        var record = PainRecord()
        record.tapWholeHead()
        #expect(HeadPose.showing(record) == .facing(azimuth: 0, elevation: 0, duration: 0))
    }

    @Test func anUnreadableFileIsNotOverwritten() throws {
        try DiaryStore(file: file).add(entry())
        let damaged = Data("not a diary".utf8)
        try damaged.write(to: file)
        let diary = DiaryStore(file: file)
        #expect(!diary.isReadable)
        #expect(throws: DiaryStore.Failure.self) { try diary.add(entry()) }
        #expect(try Data(contentsOf: file) == damaged)
    }

    @Test func theSummaryOfAnEntryListsEveryAnswerInAFixedOrder() {
        #expect(Copy.summary(of: fullEntry()) == """
        表層：頭頂、左太陽穴（點）
        深層：頭頂
        性質：刺痛、搏動
        樣式：一片、模糊散開、一波一波
        發作時：流淚
        也在痛：肩膀
        碰頭皮痛：會
        前一天：壓力剛降下來、睡不好
        """)
    }

    @Test func theSummaryLeavesOutQuestionsWithNoAnswer() {
        #expect(Copy.summary(of: entry()) == "表層：左太陽穴（點）")
    }

    @Test func fewerThanThreeEntriesGiveNoCounts() {
        #expect(DiaryCounts(entries: [entry(dayBefore: [.alcohol]), entry(dayBefore: [.alcohol])]).rows.isEmpty)
    }

    @Test func theCountsShowTheMostFrequentFactorFirst() throws {
        let counts = DiaryCounts(entries: [
            entry(dayBefore: [.highStress, .alcohol]),
            entry(dayBefore: [.alcohol, .poorSleep]),
            entry()
        ])
        try #require(counts.rows.count == 1)
        #expect(Copy.title(of: counts.rows[0]) == "全部（3 次）")
        #expect(Copy.factors(of: counts.rows[0]) == "酒精 2 次、壓力大 1 次、睡不好 1 次")
    }

    @Test func aQualityWithThreeEntriesGetsItsOwnCounts() {
        let throbbing = entry(qualities: [.throbbing], dayBefore: [.stressDrop])
        let pressing = entry(qualities: [.pressing], dayBefore: [.poorSleep])
        let counts = DiaryCounts(entries: [throbbing, throbbing, throbbing, pressing])
        #expect(counts.rows.map(\.quality) == [nil, .throbbing])
        #expect(counts.rows.map(\.entries) == [4, 3])
        #expect(counts.rows.last.map { Copy.factors(of: $0) } == "壓力剛降下來 3 次")
    }

    @Test func entriesWithNoFactorSaySo() {
        let counts = DiaryCounts(entries: [entry(), entry(), entry()])
        #expect(counts.rows.first.map { Copy.factors(of: $0) } == "沒有勾選任何狀況")
    }
}

struct QualityMotionTests {
    @Test func theMotionStartsAgainAfterItsTime() {
        for quality in PainQuality.allCases {
            let seconds = QualityMotion.seconds(for: quality)
            #expect(abs(QualityMotion.phase(at: seconds * 1.25, for: quality) - 0.25) < 0.0001)
        }
    }

    @Test func noMotionFlashesMoreThanOnceInASecond() {
        for quality in PainQuality.allCases {
            #expect(QualityMotion.seconds(for: quality) >= 1)
        }
    }

    @Test func aStrikeIsShortAndThenRests() {
        #expect(QualityMotion.strike(0.175, lasting: 0.35) > 0.99)
        #expect(QualityMotion.strike(0.5, lasting: 0.35) == 0)
    }
}
