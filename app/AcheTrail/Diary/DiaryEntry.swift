import Foundation

enum AutonomicSign: String, CaseIterable, Codable, Sendable {
    case tears, redEye, swollenEyelid, flushOrSweat, blockedNose
}

enum BodyPlace: String, CaseIterable, Codable, Sendable {
    case jaw, shoulder, upperBack, arm, elsewhere
}

enum DayBeforeFactor: String, CaseIterable, Codable, Sendable {
    case highStress, stressDrop, poorSleep, caffeine, alcohol, period, scheduleChange, painkiller
}

struct AttackDetails: Equatable, Codable, Sendable {
    var pattern = PainPattern()
    var autonomicSigns: Set<AutonomicSign> = []
    var otherPlaces: Set<BodyPlace> = []
    var scalpIsTender: Bool?
    var dayBefore: Set<DayBeforeFactor> = []
}

struct DiaryEntry: Identifiable, Equatable, Codable, Sendable {
    let id: UUID
    let startedAt: Date
    let points: [PainPoint]
    let areas: PainSelection
    let details: AttackDetails

    init(id: UUID = UUID(), startedAt: Date, record: PainRecord, details: AttackDetails) {
        self.id = id
        self.startedAt = startedAt
        points = record.points
        areas = record.areas
        self.details = details
    }

    var record: PainRecord {
        PainRecord(areas: areas, points: points.map { ($0.azimuth, $0.elevation, $0.depths, $0.intensity, $0.pulseSeconds) })
    }
}
