import Foundation

enum MedicineOveruseLevel: Sendable {
    case belowThreshold, nearThreshold, reachedThreshold
}

struct MedicineMonth: Equatable, Sendable {
    static let simpleAnalgesicThreshold = 15
    static let otherAcuteThreshold = 10
    static let nearMargin = 3
    static let otherAcuteClasses: Set<MedicineClass> = [.triptan, .ergot, .opioid, .combination]

    let simpleAnalgesicDays: Int
    let otherAcuteDays: Int
    let allAcuteDays: Int
    let classesUsed: Int

    init(_ intakes: [MedicineIntake], month: Date, calendar: Calendar) {
        let intakes = intakes.inMonth(of: month, calendar: calendar)
        simpleAnalgesicDays = intakes.days(with: [.simpleAnalgesic], calendar: calendar)
        otherAcuteDays = intakes.days(with: MedicineMonth.otherAcuteClasses, calendar: calendar)
        allAcuteDays = intakes.days(with: Set(MedicineClass.allCases), calendar: calendar)
        classesUsed = intakes.reduce(into: Set<MedicineClass>()) { $0.formUnion($1.medicines) }.count
    }

    var level: MedicineOveruseLevel {
        if isWithin(0) { return .reachedThreshold }
        if isWithin(MedicineMonth.nearMargin) { return .nearThreshold }
        return .belowThreshold
    }

    private func isWithin(_ margin: Int) -> Bool {
        simpleAnalgesicDays >= MedicineMonth.simpleAnalgesicThreshold - margin
            || otherAcuteDays >= MedicineMonth.otherAcuteThreshold - margin
            || (classesUsed > 1 && allAcuteDays >= MedicineMonth.otherAcuteThreshold - margin)
    }
}

enum MedicineOveruse {
    static let sustainedForMoreThanMonths = 3

    static func monthsInARow(_ intakes: [MedicineIntake], endingIn month: Date, calendar: Calendar) -> Int {
        var count = 0
        var current = calendar.dateInterval(of: .month, for: month)?.start
        while let start = current, MedicineMonth(intakes, month: start, calendar: calendar).level == .reachedThreshold {
            count += 1
            current = calendar.date(byAdding: .month, value: -1, to: start)
        }
        return count
    }

    static func isSustained(_ intakes: [MedicineIntake], endingIn month: Date, calendar: Calendar) -> Bool {
        monthsInARow(intakes, endingIn: month, calendar: calendar) > sustainedForMoreThanMonths
    }
}
