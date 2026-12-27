enum PainDepth: String, CaseIterable, Codable, Sendable {
    case surface, deep
}

struct PainSpot: Hashable, Codable, Sendable {
    let region: PainRegion
    let depth: PainDepth
}

struct PainSelection: Equatable, Codable, Sendable {
    private var spots: Set<PainSpot> = []

    init(surface: Set<PainRegion> = [], deep: Set<PainRegion> = []) {
        spots = Set(surface.map { PainSpot(region: $0, depth: .surface) })
            .union(deep.map { PainSpot(region: $0, depth: .deep) })
    }

    var isEmpty: Bool { spots.isEmpty }

    func contains(_ region: PainRegion, at depth: PainDepth) -> Bool {
        spots.contains(PainSpot(region: region, depth: depth))
    }

    func regions(at depth: PainDepth) -> [PainRegion] {
        PainRegion.allCases.filter { contains($0, at: depth) }
    }

    func coversWholeHead(at depth: PainDepth) -> Bool {
        regions(at: depth).count == PainRegion.allCases.count
    }

    mutating func toggle(_ region: PainRegion, at depth: PainDepth) {
        spots.formSymmetricDifference([PainSpot(region: region, depth: depth)])
    }

    mutating func toggleWholeHead(at depth: PainDepth) {
        let whole = Set(PainRegion.allCases.map { PainSpot(region: $0, depth: depth) })
        if coversWholeHead(at: depth) {
            spots.subtract(whole)
        } else {
            spots.formUnion(whole)
        }
    }

    mutating func clear() {
        spots = []
    }
}
