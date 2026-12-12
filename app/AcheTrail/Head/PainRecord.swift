import simd

struct PainPoint: Identifiable, Equatable, Sendable {
    let id: Int
    let azimuth: Float
    let elevation: Float
    var depths: Set<PainDepth>

    var region: PainRegion? {
        PainRegion.at(azimuth: azimuth, elevation: elevation)
    }

    var direction: SIMD3<Float> {
        HeadDirection.unit(azimuth: azimuth, elevation: elevation)
    }
}

enum PainFocus: Equatable, Sendable {
    case point(Int)
    case region(PainRegion)
    case wholeHead
}

struct PainRecord: Equatable, Sendable {
    private(set) var points: [PainPoint] = []
    private(set) var areas = PainSelection()
    private(set) var focus: PainFocus?
    private var nextPointID = 0

    static let reachDegrees: Float = 7

    init(areas: PainSelection = PainSelection(), points: [(azimuth: Float, elevation: Float, depths: Set<PainDepth>)] = [], focusedPoint: Int? = nil) {
        self.areas = areas
        for point in points where !point.depths.isEmpty {
            self.points.append(PainPoint(id: nextPointID, azimuth: point.azimuth, elevation: point.elevation, depths: point.depths))
            nextPointID += 1
        }
        if let focusedPoint, self.points.indices.contains(focusedPoint) {
            focus = .point(self.points[focusedPoint].id)
        }
    }

    var isEmpty: Bool { points.isEmpty && areas.isEmpty }

    func points(at depth: PainDepth) -> [PainPoint] {
        points.filter { $0.depths.contains(depth) }
    }

    func depths(of region: PainRegion) -> Set<PainDepth> {
        Set(PainDepth.allCases.filter { areas.contains(region, at: $0) })
    }

    var wholeHeadDepths: Set<PainDepth> {
        Set(PainDepth.allCases.filter { areas.coversWholeHead(at: $0) })
    }

    var focusDepths: Set<PainDepth> {
        switch focus {
        case .point(let id): points.first { $0.id == id }?.depths ?? []
        case .region(let region): depths(of: region)
        case .wholeHead: wholeHeadDepths
        case nil: []
        }
    }

    mutating func tapHead(azimuth: Float, elevation: Float, reachDegrees: Float = PainRecord.reachDegrees) {
        guard PainRegion.at(azimuth: azimuth, elevation: elevation) != nil else { return }
        let direction = HeadDirection.unit(azimuth: azimuth, elevation: elevation)
        let nearest = points
            .map { (point: $0, degrees: acos(min(max(simd_dot($0.direction, direction), -1), 1)) * 180 / .pi) }
            .filter { $0.degrees <= reachDegrees }
            .min { $0.degrees < $1.degrees }
        guard let nearest else {
            points.append(PainPoint(id: nextPointID, azimuth: azimuth, elevation: elevation, depths: [.surface]))
            focus = .point(nextPointID)
            nextPointID += 1
            return
        }
        if focus == .point(nearest.point.id) {
            removeFocus()
        } else {
            focus = .point(nearest.point.id)
        }
    }

    mutating func tap(_ region: PainRegion) {
        if depths(of: region).isEmpty {
            areas.toggle(region, at: .surface)
            focus = .region(region)
        } else if focus == .region(region) {
            removeFocus()
        } else {
            focus = .region(region)
        }
    }

    mutating func tapWholeHead() {
        if wholeHeadDepths.isEmpty {
            areas.toggleWholeHead(at: .surface)
            focus = .wholeHead
        } else if focus == .wholeHead {
            removeFocus()
        } else {
            focus = .wholeHead
        }
    }

    mutating func toggleFocus(_ depth: PainDepth) {
        switch focus {
        case .point(let id):
            guard let index = points.firstIndex(where: { $0.id == id }) else { return }
            points[index].depths.formSymmetricDifference([depth])
            if points[index].depths.isEmpty { removeFocus() }
        case .region(let region):
            areas.toggle(region, at: depth)
            if depths(of: region).isEmpty { focus = nil }
        case .wholeHead:
            areas.toggleWholeHead(at: depth)
            if wholeHeadDepths.isEmpty { focus = nil }
        case nil:
            return
        }
    }

    mutating func removeFocus() {
        switch focus {
        case .point(let id):
            points.removeAll { $0.id == id }
        case .region(let region):
            for depth in depths(of: region) { areas.toggle(region, at: depth) }
        case .wholeHead:
            for depth in wholeHeadDepths { areas.toggleWholeHead(at: depth) }
        case nil:
            return
        }
        focus = nil
    }

    mutating func clear() {
        points = []
        areas.clear()
        focus = nil
    }
}
