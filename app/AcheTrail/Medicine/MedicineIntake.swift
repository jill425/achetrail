import Foundation

enum MedicineClass: String, CaseIterable, Codable, Sendable {
    case simpleAnalgesic, triptan, ergot, opioid, combination
}

struct MedicineIntake: Equatable, Sendable {
    let date: Date
    let medicines: Set<MedicineClass>
}

extension Sequence where Element == MedicineIntake {
    func inMonth(of month: Date, calendar: Calendar) -> [MedicineIntake] {
        filter { calendar.isDate($0.date, equalTo: month, toGranularity: .month) }
    }

    func days(with classes: Set<MedicineClass>, calendar: Calendar) -> Int {
        Set(filter { !$0.medicines.isDisjoint(with: classes) }.map { calendar.startOfDay(for: $0.date) }).count
    }
}
