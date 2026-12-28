import simd

enum PainIntensity: Int, CaseIterable, Codable, Sendable {
    case mild = 1, moderate, severe

    static let secondsToStartAHold = 0.35
    static let secondsForEachStep = 0.6

    var secondsToHold: Double {
        PainIntensity.secondsToStartAHold + Double(rawValue - 1) * PainIntensity.secondsForEachStep
    }
}

enum PainPulse {
    static let restingSeconds = 1.6
    static let longestSecondsBetweenTaps = 2.0
    static let shortestSeconds = 0.25
    static let tapsToAverage = 4

    static func seconds(fromTapsAt times: [Double]) -> Double? {
        var gaps: [Double] = []
        for (earlier, later) in zip(times, times.dropFirst()).reversed() {
            let gap = later - earlier
            if gap > longestSecondsBetweenTaps || gaps.count == tapsToAverage { break }
            gaps.append(gap)
        }
        if gaps.isEmpty { return nil }
        return max(gaps.reduce(0, +) / Double(gaps.count), shortestSeconds)
    }
}

struct PainPoint: Equatable, Codable, Sendable {
    let id: Int
    let azimuth: Float
    let elevation: Float
    var depths: Set<PainDepth>
    var intensity = PainIntensity.mild
    var pulseSeconds: Double?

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
    private var beforeTheHold: BeforeTheHold?

    private struct BeforeTheHold: Equatable, Sendable {
        let points: [PainPoint]
        let focus: PainFocus?
        let nextPointID: Int
    }

    static let reachDegrees: Float = 7

    init(
        areas: PainSelection = PainSelection(),
        points: [(azimuth: Float, elevation: Float, depths: Set<PainDepth>, intensity: PainIntensity, pulseSeconds: Double?)] = [],
        focusedPoint: Int? = nil
    ) {
        self.areas = areas
        for point in points where !point.depths.isEmpty {
            self.points.append(PainPoint(
                id: nextPointID,
                azimuth: point.azimuth,
                elevation: point.elevation,
                depths: point.depths,
                intensity: point.intensity,
                pulseSeconds: point.pulseSeconds
            ))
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
        case .point: focusedPoint?.depths ?? []
        case .region(let region): depths(of: region)
        case .wholeHead: wholeHeadDepths
        case nil: []
        }
    }

    private var focusedPointIndex: Int? {
        guard case .point(let id) = focus else { return nil }
        return points.firstIndex { $0.id == id }
    }

    var focusedPoint: PainPoint? {
        focusedPointIndex.map { points[$0] }
    }

    private func pointID(nearAzimuth azimuth: Float, elevation: Float, reachDegrees: Float) -> Int? {
        let direction = HeadDirection.unit(azimuth: azimuth, elevation: elevation)
        return points
            .map { (id: $0.id, degrees: acos(min(max(simd_dot($0.direction, direction), -1), 1)) * 180 / .pi) }
            .filter { $0.degrees <= reachDegrees }
            .min { $0.degrees < $1.degrees }?
            .id
    }

    private mutating func addPoint(azimuth: Float, elevation: Float) {
        points.append(PainPoint(id: nextPointID, azimuth: azimuth, elevation: elevation, depths: [.surface]))
        focus = .point(nextPointID)
        nextPointID += 1
    }

    mutating func tapHead(azimuth: Float, elevation: Float, reachDegrees: Float = PainRecord.reachDegrees) {
        guard PainRegion.at(azimuth: azimuth, elevation: elevation) != nil else { return }
        guard let near = pointID(nearAzimuth: azimuth, elevation: elevation, reachDegrees: reachDegrees) else {
            addPoint(azimuth: azimuth, elevation: elevation)
            return
        }
        if focus == .point(near) {
            removeFocus()
        } else {
            focus = .point(near)
        }
    }

    @discardableResult
    mutating func holdHead(azimuth: Float, elevation: Float, reachDegrees: Float = PainRecord.reachDegrees) -> Bool {
        guard PainRegion.at(azimuth: azimuth, elevation: elevation) != nil else { return false }
        beforeTheHold = BeforeTheHold(points: points, focus: focus, nextPointID: nextPointID)
        if let near = pointID(nearAzimuth: azimuth, elevation: elevation, reachDegrees: reachDegrees) {
            focus = .point(near)
            setFocusIntensity(.mild)
        } else {
            addPoint(azimuth: azimuth, elevation: elevation)
        }
        return true
    }

    mutating func endHold() {
        beforeTheHold = nil
    }

    mutating func cancelHold() {
        guard let before = beforeTheHold else { return }
        points = before.points
        focus = before.focus
        nextPointID = before.nextPointID
        beforeTheHold = nil
    }

    mutating func setFocusIntensity(_ intensity: PainIntensity) {
        guard let index = focusedPointIndex else { return }
        points[index].intensity = intensity
    }

    mutating func setFocusPulse(seconds: Double?) {
        guard let index = focusedPointIndex else { return }
        points[index].pulseSeconds = seconds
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
        case .point:
            guard let index = focusedPointIndex else { return }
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
