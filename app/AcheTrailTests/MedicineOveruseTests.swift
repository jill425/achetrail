import Foundation
import Testing
@testable import AcheTrail

struct MedicineOveruseTests {
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Taipei")!
        return calendar
    }()

    static let march = date(2027, 3, 1)

    static func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    func intakes(_ days: ClosedRange<Int>, _ medicines: Set<MedicineClass>, year: Int = 2027, month: Int = 3) -> [MedicineIntake] {
        days.map { MedicineIntake(date: Self.date(year, month, $0), medicines: medicines) }
    }

    func check(_ intakes: [MedicineIntake]) -> MedicineMonth {
        MedicineMonth(intakes, month: Self.march, calendar: Self.calendar)
    }

    @Test func aMonthWithNoMedicineIsBelowTheThreshold() {
        #expect(check([]).level == .belowThreshold)
    }

    @Test(arguments: [
        (11, MedicineOveruseLevel.belowThreshold), (12, .nearThreshold), (14, .nearThreshold), (15, .reachedThreshold),
    ])
    func simpleAnalgesicsReachTheThresholdOn15Days(days: Int, level: MedicineOveruseLevel) {
        #expect(check(intakes(1...days, [.simpleAnalgesic])).level == level)
    }

    @Test(arguments: [MedicineClass.triptan, .ergot, .opioid, .combination])
    func eachOtherClassReachesTheThresholdOn10Days(medicine: MedicineClass) {
        #expect(check(intakes(1...6, [medicine])).level == .belowThreshold)
        #expect(check(intakes(1...7, [medicine])).level == .nearThreshold)
        #expect(check(intakes(1...9, [medicine])).level == .nearThreshold)
        #expect(check(intakes(1...10, [medicine])).level == .reachedThreshold)
    }

    @Test func twoClassesOnDifferentDaysReachTheThresholdOn10DaysInTotal() {
        #expect(check(intakes(1...4, [.simpleAnalgesic]) + intakes(5...6, [.triptan])).level == .belowThreshold)
        #expect(check(intakes(1...6, [.simpleAnalgesic]) + intakes(7...9, [.triptan])).level == .nearThreshold)
        #expect(check(intakes(1...6, [.simpleAnalgesic]) + intakes(7...10, [.triptan])).level == .reachedThreshold)
    }

    @Test func twoClassesOnTheSameDayCountAsOneDay() {
        let month = check(intakes(1...6, [.simpleAnalgesic, .triptan]))
        #expect(month.allAcuteDays == 6)
        #expect(month.level == .belowThreshold)
    }

    @Test func twoIntakesOnTheSameDayCountAsOneDay() {
        let morning = MedicineIntake(date: Self.date(2027, 3, 1, hour: 8), medicines: [.triptan])
        let evening = MedicineIntake(date: Self.date(2027, 3, 1, hour: 20), medicines: [.triptan])
        #expect(check([morning, evening]).otherAcuteDays == 1)
    }

    @Test func intakesBeforeAndAfterMidnightCountAsTwoDays() {
        let before = MedicineIntake(date: Self.date(2027, 3, 1, hour: 23), medicines: [.triptan])
        let after = MedicineIntake(date: Self.date(2027, 3, 2, hour: 0), medicines: [.triptan])
        #expect(check([before, after]).otherAcuteDays == 2)
    }

    @Test func aRecordWithNoMedicineIsNotAMedicineDay() {
        #expect(check(intakes(1...20, [])).allAcuteDays == 0)
    }

    @Test func daysInOtherMonthsAreNotCounted() {
        let intakes = intakes(1...10, [.triptan], month: 2)
            + intakes(1...10, [.triptan], year: 2026)
            + intakes(1...2, [.triptan])
        #expect(check(intakes).otherAcuteDays == 2)
    }

    @Test func onlyMoreThanThreeMonthsInARowIsSustainedAcrossAYearChange() {
        let intakes = intakes(1...10, [.triptan], year: 2026, month: 11)
            + intakes(1...10, [.triptan], year: 2026, month: 12)
            + intakes(1...10, [.triptan], month: 1)
            + intakes(1...10, [.triptan], month: 2)
        let january = Self.date(2027, 1, 31)
        let february = Self.date(2027, 2, 28)
        #expect(MedicineOveruse.monthsInARow(intakes, endingIn: january, calendar: Self.calendar) == 3)
        #expect(!MedicineOveruse.isSustained(intakes, endingIn: january, calendar: Self.calendar))
        #expect(MedicineOveruse.monthsInARow(intakes, endingIn: february, calendar: Self.calendar) == 4)
        #expect(MedicineOveruse.isSustained(intakes, endingIn: february, calendar: Self.calendar))
    }

    @Test func aMonthBelowTheThresholdStopsTheCount() {
        let intakes = intakes(1...10, [.triptan], month: 1)
            + intakes(1...9, [.triptan], month: 2)
            + intakes(1...10, [.triptan])
        #expect(MedicineOveruse.monthsInARow(intakes, endingIn: Self.march, calendar: Self.calendar) == 1)
    }
}

struct MedicineCopyTests {
    static let forbidden = ["診斷", "治療", "預測你", "你會偏頭痛", "你即將", "diagnos", "treat", "predict"]

    @Test func aNoticeShowsOnlyNearOrAtTheThreshold() {
        #expect(Copy.notice(for: .belowThreshold) == nil)
        #expect(Copy.notice(for: .nearThreshold)?.contains("接近") == true)
        #expect(Copy.notice(for: .reachedThreshold)?.contains("已達到") == true)
    }

    @Test func theMedicineTextMakesNoDiagnosticOrTreatmentClaims() {
        let texts = MedicineClass.allCases.map { Copy.name($0) }
            + [MedicineOveruseLevel.nearThreshold, .reachedThreshold].compactMap { Copy.notice(for: $0) }
        #expect(texts.count == 7)
        for text in texts {
            for word in MedicineCopyTests.forbidden {
                #expect(!text.lowercased().contains(word), "\(text): \(word)")
            }
        }
    }
}
