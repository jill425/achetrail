enum PainQuality: String, CaseIterable, Codable, Sendable {
    case stabbing, throbbing, pressing, tightening, burning, electric
}

enum PainExtent: String, CaseIterable, Codable, Sendable {
    case spot, patch, band, line
}

enum PainEdge: String, CaseIterable, Codable, Sendable {
    case sharp, diffuse
}

enum PainTimeCourse: String, CaseIterable, Codable, Sendable {
    case steady, throbbing, flash, waves
}

struct PainPattern: Equatable, Codable, Sendable {
    var qualities: Set<PainQuality> = []
    var extent: PainExtent?
    var edge: PainEdge?
    var timeCourse: PainTimeCourse?
}
